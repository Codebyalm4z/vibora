-- VIBORA — Phase 3C: Controlled Official-Source Enrichment SQL
--
-- Scope (strictly Tier A official primary sources; Phase 2B operations NOT repeated):
--   1. Append/merge factual official advisories into public.cafes.things_to_know
--      for the five unverified, unpublished Bandra cafes while preserving any
--      pre-existing entries in things_to_know.
--   2. Insert https://www.subko.coffee/pages/locations as a secondary
--      'official_website' provenance row in public.cafe_sources for
--      'art-and-charlie-bandra' only if not already present.
--
-- Safety guarantees:
--   - Single atomic transaction (`begin; ... commit;`).
--   - Preserves is_verified = false, is_published = false, location, station links,
--     menus, budgets, facilities, photos, and all other editorial columns.
--   - NOTE: public.cafe_sources has NO unique constraint on (cafe_id, source_type)
--     or (cafe_id, source_type, source_url) (`idx_cafe_sources_cafe_id` is non-unique),
--     so duplicate avoidance on cafe_sources uses `WHERE NOT EXISTS` rather than
--     an unsupported ON CONFLICT clause.
--
-- Usage (from C:\Dev\Vibora as postgres role):
--   psql "$env:SUPABASE_DB_URL" -v ON_ERROR_STOP=1 -f data/import/phase_3c_official_enrichment.sql

begin;

set local search_path = public, extensions;

-- ----------------------------------------------------------------------------
-- 1. PRECONDITION GUARDS (Fail fast before any write)
-- ----------------------------------------------------------------------------

do $$
declare
  found_count integer;
begin
  -- Verify all 5 Bandra cafe slugs exist once each and remain unverified & unpublished.
  select count(*)
    into found_count
  from public.cafes
  where slug in (
    'araku-coffee-bandra',
    'art-and-charlie-bandra',
    'bombay-brioche-bandra',
    'subko-mary-lodge-bandra',
    'veronicas-bandra'
  )
    and is_verified = false
    and is_published = false
    and is_active = true;

  if found_count <> 5 then
    raise exception
      'Precondition failed: expected 5 active, unverified, unpublished Bandra cafes; found %.',
      found_count;
  end if;

  -- Verify existing art-and-charlie-bandra provenance row is present.
  if not exists (
    select 1
    from public.cafe_sources cs
    join public.cafes c on c.id = cs.cafe_id
    where c.slug = 'art-and-charlie-bandra'
      and cs.source_type = 'official_website'
      and cs.source_url = 'https://artandcharlie.com/contact/'
  ) then
    raise exception
      'Precondition failed: expected primary official_website source missing for art-and-charlie-bandra.';
  end if;
end;
$$;

-- ----------------------------------------------------------------------------
-- 2. MERGE OFFICIAL PRIMARY `things_to_know` NOTES (All 5 Bandra Cafes)
--    Preserves any existing array items in original order; skips no-op updates;
--    never overwrites verified or published records.
-- ----------------------------------------------------------------------------

with desired_notes (slug, new_notes) as (
  values
    (
      'veronicas-bandra',
      array[
        'Valet car parking available in Ranwar lanes; pickup can take a few minutes.',
        'Closed 11:00 AM–12:00 PM and 3:30 PM–5:00 PM on Fridays, Saturdays, and Sundays.',
        'Evening dinner service (5:00 PM–11:00 PM) runs till stocks last.'
      ]::text[]
    ),
    (
      'araku-coffee-bandra',
      array[
        'Features India''s first Modbar espresso system and a manual-brew sensory bar (French Press, V60, AeroPress, Moka Pot, Chemex).',
        'Second-level space hosts private tasting menus on booking query (+91-9949211173 / restaurant@arakuoriginals.com).'
      ]::text[]
    ),
    (
      'art-and-charlie-bandra',
      array[
        'Subko Mini specialty coffee counter operates inside Art & Charlie contemporary art gallery (New Red House, Pali Village).',
        'Official gallery hours (11:00 AM–8:00 PM) and Subko counter hours (9:30 AM–6:30 PM daily) conflict on days/times — confirm Monday/Tuesday availability before visiting.'
      ]::text[]
    ),
    (
      'bombay-brioche-bandra',
      array[
        'Walk-in seating (reservations not accepted per official site metadata).',
        '7.5% staff welfare levy applies in addition to applicable taxes and charges.',
        'Online catalogue covers both Bandra and Versova outlets; Bandra-specific item availability may vary.'
      ]::text[]
    ),
    (
      'subko-mary-lodge-bandra',
      array[
        'Flagship Subko Specialty Coffee Roasters, Craft Bakehouse, and Fine Cacao venue housed at Mary Lodge, Chapel Road.'
      ]::text[]
    )
),
merged as (
  select
    c.id as cafe_id,
    (
      select coalesce(array_agg(item order by first_ord), '{}'::text[])
      from (
        select elem as item, min(ord) as first_ord
        from unnest(coalesce(c.things_to_know, '{}'::text[]) || d.new_notes)
             with ordinality as u(elem, ord)
        where nullif(trim(elem), '') is not null
        group by elem
      ) dedup
    ) as merged_notes
  from desired_notes d
  join public.cafes c on c.slug = d.slug
  where c.is_verified = false
    and c.is_published = false
    and c.is_active = true
)
update public.cafes c
set things_to_know = m.merged_notes
from merged m
where c.id = m.cafe_id
  and c.things_to_know is distinct from m.merged_notes;

-- ----------------------------------------------------------------------------
-- 3. INSERT SUBKO OFFICIAL LOCATIONS SOURCE FOR `art-and-charlie-bandra`
--    Uses NOT EXISTS because cafe_sources has no unique constraint on
--    (cafe_id, source_type, source_url). Respects cafe_sources_google_id_check.
-- ----------------------------------------------------------------------------

insert into public.cafe_sources (
  cafe_id,
  source_type,
  google_place_id,
  source_url,
  source_fields,
  attribution_required,
  attribution_label,
  last_verified_at
)
select
  c.id,
  'official_website',
  null,
  'https://www.subko.coffee/pages/locations',
  array['name', 'verified_address', 'food_categories']::text[],
  false,
  null,
  '2026-12-08T00:00:00Z'::timestamptz
from public.cafes c
where c.slug = 'art-and-charlie-bandra'
  and c.is_verified = false
  and c.is_published = false
  and c.is_active = true
  and not exists (
    select 1
    from public.cafe_sources existing
    where existing.cafe_id = c.id
      and existing.source_type = 'official_website'
      and lower(trim(coalesce(existing.source_url, ''))) = 'https://www.subko.coffee/pages/locations'
  );

-- ----------------------------------------------------------------------------
-- 4. IN-TRANSACTION POSTCONDITION CHECKS (Abort & rollback if any invariant fails)
-- ----------------------------------------------------------------------------

do $$
begin
  -- Verify all 5 cafes stay unverified, unpublished, active, and have non-empty things_to_know.
  if (
    select count(*)
    from public.cafes
    where slug in (
      'araku-coffee-bandra',
      'art-and-charlie-bandra',
      'bombay-brioche-bandra',
      'subko-mary-lodge-bandra',
      'veronicas-bandra'
    )
      and is_verified = false
      and is_published = false
      and is_active = true
      and cardinality(things_to_know) >= 1
  ) <> 5 then
    raise exception 'Postcondition failed: Bandra cafes missing things_to_know or status flags drifted.';
  end if;

  -- Verify exact 1 secondary Subko source exists alongside Art & Charlie contact source.
  if (
    select count(*)
    from public.cafe_sources cs
    join public.cafes c on c.id = cs.cafe_id
    where c.slug = 'art-and-charlie-bandra'
      and cs.source_type = 'official_website'
      and lower(trim(coalesce(cs.source_url, ''))) = 'https://www.subko.coffee/pages/locations'
      and cs.google_place_id is null
  ) <> 1 then
    raise exception 'Postcondition failed: expected exactly 1 Subko official_website source row for art-and-charlie-bandra.';
  end if;
end;
$$;

commit;

-- ----------------------------------------------------------------------------
-- 5. READ-ONLY VERIFICATION QUERIES
-- ----------------------------------------------------------------------------

select
  slug,
  name,
  is_verified,
  is_published,
  cardinality(things_to_know) as things_to_know_count,
  things_to_know
from public.cafes
where slug in (
  'araku-coffee-bandra',
  'art-and-charlie-bandra',
  'bombay-brioche-bandra',
  'subko-mary-lodge-bandra',
  'veronicas-bandra'
)
order by slug;

select
  c.slug as cafe_slug,
  cs.source_type,
  cs.source_url,
  cs.source_fields,
  cs.attribution_required,
  cs.google_place_id,
  cs.last_verified_at
from public.cafe_sources cs
join public.cafes c on c.id = cs.cafe_id
where c.slug = 'art-and-charlie-bandra'
order by cs.created_at, cs.source_url;
