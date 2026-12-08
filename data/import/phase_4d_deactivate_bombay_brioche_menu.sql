-- VIBORA — Phase 4D: Controlled Deactivation of Unverified Bombay Brioche Menu
--
-- Scope (strictly isolated to 'bombay-brioche-bandra' menu visibility):
--   - Temporarily set public.cafe_menus.is_active = false for
--     'bombay-brioche-bandra' ('Main Menu') while Bandra vs. Versova outlet
--     parity remains unverified.
--   - Preserves all 122 public.cafe_menu_items rows intact (zero deletes).
--   - Preserves is_verified = false, is_published = false, and is_active = true on
--     public.cafes, and leaves all other cafes/menus untouched.
--
-- Usage (from C:\Dev\Vibora as postgres role):
--   $env:PGCLIENTENCODING = "UTF8"
--   psql $env:SUPABASE_DB_URL -v ON_ERROR_STOP=1 -f data/import/phase_4d_deactivate_bombay_brioche_menu.sql

begin;

set local search_path = public, extensions;

-- ----------------------------------------------------------------------------
-- 1. PRECONDITION GUARDS (Fail fast before any write)
-- ----------------------------------------------------------------------------

do $$
declare
  v_cafe_id uuid;
  v_menu_count integer;
  v_is_active boolean;
  v_last_verified_at timestamptz;
  v_item_count integer;
begin
  -- Verify exactly one target cafe row exists and remains unpublished/unverified.
  if (
    select count(*)
    from public.cafes
    where slug = 'bombay-brioche-bandra'
  ) <> 1 then
    raise exception 'Precondition failed: cafe bombay-brioche-bandra missing or duplicated.';
  end if;

  select id
    into v_cafe_id
  from public.cafes
  where slug = 'bombay-brioche-bandra'
    and is_verified = false
    and is_published = false
    and is_active = true;

  if v_cafe_id is null then
    raise exception 'Precondition failed: bombay-brioche-bandra is not active/unpublished/unverified as expected.';
  end if;

  -- Verify exactly one target menu row exists for bombay-brioche-bandra.
  select count(*)
    into v_menu_count
  from public.cafe_menus
  where cafe_id = v_cafe_id;

  if v_menu_count <> 1 then
    raise exception
      'Precondition failed: expected exactly 1 cafe_menus row for bombay-brioche-bandra, found %.',
      v_menu_count;
  end if;

  -- Confirm that target menu is currently active and unverified (last_verified_at is NULL).
  select is_active, last_verified_at
    into v_is_active, v_last_verified_at
  from public.cafe_menus
  where cafe_id = v_cafe_id
    and title = 'Main Menu';

  if v_is_active is distinct from true then
    raise exception
      'Precondition failed: target Main Menu for bombay-brioche-bandra is not currently active (is_active=%).',
      v_is_active;
  end if;

  if v_last_verified_at is not null then
    raise exception
      'Precondition failed: target Main Menu already has last_verified_at = %; aborting deactivation.',
      v_last_verified_at;
  end if;

  -- Confirm all 122 expected menu items are present before deactivation.
  select count(*)
    into v_item_count
  from public.cafe_menu_items mi
  join public.cafe_menus m on m.id = mi.menu_id
  where m.cafe_id = v_cafe_id;

  if v_item_count <> 122 then
    raise exception
      'Precondition failed: expected 122 cafe_menu_items for bombay-brioche-bandra, found %.',
      v_item_count;
  end if;
end;
$$;

-- ----------------------------------------------------------------------------
-- 2. DEACTIVATE ONLY `public.cafe_menus.is_active` FOR BOMBAY BRIOCHE BANDRA
--    Scalar target subquery raises an error if more than 1 menu matches.
-- ----------------------------------------------------------------------------

update public.cafe_menus
set is_active = false
where id = (
  select m.id
  from public.cafe_menus m
  join public.cafes c on c.id = m.cafe_id
  where c.slug = 'bombay-brioche-bandra'
    and m.title = 'Main Menu'
    and m.is_active = true
    and m.last_verified_at is null
);

-- ----------------------------------------------------------------------------
-- 3. IN-TRANSACTION POSTCONDITION GUARDS (Abort & rollback on any drift)
-- ----------------------------------------------------------------------------

do $$
declare
  v_cafe_id uuid;
  v_active_count integer;
  v_inactive_count integer;
  v_preserved_items integer;
begin
  select id
    into v_cafe_id
  from public.cafes
  where slug = 'bombay-brioche-bandra'
    and is_verified = false
    and is_published = false
    and is_active = true;

  if v_cafe_id is null then
    raise exception 'Postcondition failed: bombay-brioche-bandra cafe status flags drifted.';
  end if;

  select
    count(*) filter (where is_active = true),
    count(*) filter (where is_active = false and title = 'Main Menu')
    into v_active_count, v_inactive_count
  from public.cafe_menus
  where cafe_id = v_cafe_id;

  if v_active_count <> 0 or v_inactive_count <> 1 then
    raise exception
      'Postcondition failed: expected 0 active and 1 inactive Main Menu (got active=%, inactive=%).',
      v_active_count,
      v_inactive_count;
  end if;

  -- Confirm zero menu items were deleted or detached.
  select count(*)
    into v_preserved_items
  from public.cafe_menu_items mi
  join public.cafe_menus m on m.id = mi.menu_id
  where m.cafe_id = v_cafe_id;

  if v_preserved_items <> 122 then
    raise exception
      'Postcondition failed: expected 122 preserved menu items, found %.',
      v_preserved_items;
  end if;

  -- Confirm the other 4 Bandra cafes remain unverified, unpublished, active.
  if (
    select count(*)
    from public.cafes
    where slug in (
      'araku-coffee-bandra',
      'art-and-charlie-bandra',
      'subko-mary-lodge-bandra',
      'veronicas-bandra'
    )
      and is_verified = false
      and is_published = false
      and is_active = true
  ) <> 4 then
    raise exception 'Postcondition failed: sibling Bandra cafes status flags unexpectedly changed.';
  end if;
end;
$$;

commit;

-- ----------------------------------------------------------------------------
-- 4. READ-ONLY VERIFICATION QUERY
-- ----------------------------------------------------------------------------

select
  c.slug as cafe_slug,
  c.is_active as cafe_is_active,
  c.is_verified as cafe_is_verified,
  c.is_published as cafe_is_published,
  m.id as menu_id,
  m.title as menu_title,
  m.is_active as menu_is_active,
  m.source_origin,
  m.last_verified_at,
  count(mi.id) as preserved_menu_items
from public.cafes c
join public.cafe_menus m on m.cafe_id = c.id
left join public.cafe_menu_items mi on mi.menu_id = m.id
where c.slug = 'bombay-brioche-bandra'
group by c.id, m.id;

-- ----------------------------------------------------------------------------
-- 5. SEPARATE ROLLBACK / RE-ACTIVATION SQL SECTION (Manual Execution Only)
-- ----------------------------------------------------------------------------

-- OPTION A — Immediate Compensating Rollback (Restores exact prior active=true state):
-- begin;
--
-- set local search_path = public, extensions;
--
-- update public.cafe_menus
-- set is_active = true
-- where id = (
--   select m.id
--   from public.cafe_menus m
--   join public.cafes c on c.id = m.cafe_id
--   where c.slug = 'bombay-brioche-bandra'
--     and m.title = 'Main Menu'
--     and m.is_active = false
-- );
--
-- commit;

-- OPTION B — Controlled Re-Activation AFTER Bandra 16th Road Parity Verification:
-- begin;
--
-- set local search_path = public, extensions;
--
-- update public.cafe_menus
-- set
--   is_active = true,
--   source_origin = 'curator_verified',
--   source_attribution = 'https://bombaybrioche.com/menu (Verified against 16th Road Bandra dine-in menu)',
--   last_verified_at = now()
-- where id = (
--   select m.id
--   from public.cafe_menus m
--   join public.cafes c on c.id = m.cafe_id
--   where c.slug = 'bombay-brioche-bandra'
--     and m.title = 'Main Menu'
--     and m.is_active = false
-- );
--
-- commit;
