-- VIBORA — Phase 4G: Controlled Editorial Content Update SQL
--
-- Scope (strictly Phase 4F.1 verified editorial_summary and description):
--   - Update BOTH editorial_summary and description for:
--       1. araku-coffee-bandra
--       2. veronicas-bandra
--       3. bombay-brioche-bandra
--       4. subko-mary-lodge-bandra
--   - Update ONLY description for:
--       5. art-and-charlie-bandra (preserving existing editorial_summary untouched)
--   - Preserve all existing things_to_know entries, location, hours, budgets,
--     photos, menus/items, and publication/verification flags.
--
-- Usage (from C:\Dev\Vibora as postgres role):
--   $env:PGCLIENTENCODING = "UTF8"
--   psql $env:SUPABASE_DB_URL -v ON_ERROR_STOP=1 -f data/import/phase_4g_editorial_update.sql

begin;

set local search_path = public, extensions;

-- ----------------------------------------------------------------------------
-- 1. PRECONDITION GUARDS & PRE-UPDATE SNAPSHOT (Fail fast before any write)
-- ----------------------------------------------------------------------------

create temp table temp_pre_phase4g_cafes on commit drop as
select
  c.id,
  c.slug,
  c.editorial_summary,
  c.description,
  c.things_to_know,
  c.verified_address,
  ST_AsBinary(c.location) as location_wkb,
  c.opening_hours_json,
  c.budget_bracket,
  c.price_level,
  c.is_verified,
  c.is_published,
  c.is_active,
  (select count(*) from public.cafe_photos cp where cp.cafe_id = c.id) as photo_count
from public.cafes c
where c.slug in (
  'araku-coffee-bandra',
  'art-and-charlie-bandra',
  'veronicas-bandra',
  'bombay-brioche-bandra',
  'subko-mary-lodge-bandra'
);

do $$
declare
  v_target_count integer;
  v_subko_mini_summary text;
  v_non_empty_summaries integer;
  v_non_empty_descriptions integer;
  v_bb_active_menus integer;
  v_bb_inactive_menus integer;
  v_bb_item_count integer;
begin
  -- Verify exact 5 target cafes exist and remain active, unverified, unpublished.
  select count(*)
    into v_target_count
  from temp_pre_phase4g_cafes
  where is_verified = false
    and is_published = false
    and is_active = true;

  if v_target_count <> 5 then
    raise exception
      'Precondition failed: expected 5 active, unverified, unpublished Bandra cafes; found %.',
      v_target_count;
  end if;

  -- Confirm Subko Mini's existing verified editorial_summary matches verbatim.
  select editorial_summary
    into v_subko_mini_summary
  from temp_pre_phase4g_cafes
  where slug = 'art-and-charlie-bandra';

  if v_subko_mini_summary is distinct from
     'Subko Mini is a coffee counter operating inside Art & Charlie, a contemporary art gallery in Pali Village, Bandra.' then
    raise exception
      'Precondition failed: art-and-charlie-bandra editorial_summary drifted from expected verified value (%).',
      v_subko_mini_summary;
  end if;

  -- Confirm the other 4 cafes currently have empty editorial_summary before updating.
  select count(*)
    into v_non_empty_summaries
  from temp_pre_phase4g_cafes
  where slug <> 'art-and-charlie-bandra'
    and coalesce(editorial_summary, '') <> '';

  if v_non_empty_summaries <> 0 then
    raise exception
      'Precondition failed: expected empty editorial_summary on the other 4 cafes; found % non-empty.',
      v_non_empty_summaries;
  end if;

  -- Confirm all 5 cafes currently have empty description before updating.
  select count(*)
    into v_non_empty_descriptions
  from temp_pre_phase4g_cafes
  where coalesce(description, '') <> '';

  if v_non_empty_descriptions <> 0 then
    raise exception
      'Precondition failed: expected empty description on all 5 cafes; found % non-empty.',
      v_non_empty_descriptions;
  end if;

  -- Confirm Phase 3C things_to_know entries are already present across all 5 cafes.
  if (
    select count(*)
    from temp_pre_phase4g_cafes
    where (slug = 'araku-coffee-bandra' and cardinality(things_to_know) = 2)
       or (slug = 'art-and-charlie-bandra' and cardinality(things_to_know) = 2)
       or (slug = 'veronicas-bandra' and cardinality(things_to_know) = 3)
       or (slug = 'bombay-brioche-bandra' and cardinality(things_to_know) = 3)
       or (slug = 'subko-mary-lodge-bandra' and cardinality(things_to_know) = 1)
  ) <> 5 then
    raise exception 'Precondition failed: expected Phase 3C things_to_know counts did not match.';
  end if;

  -- Confirm Phase 4D Bombay Brioche menu remains inactive with 122 preserved items.
  select
    count(*) filter (where m.is_active = true),
    count(*) filter (where m.is_active = false and m.title = 'Main Menu')
    into v_bb_active_menus, v_bb_inactive_menus
  from public.cafe_menus m
  join temp_pre_phase4g_cafes p on p.id = m.cafe_id
  where p.slug = 'bombay-brioche-bandra';

  select count(*)
    into v_bb_item_count
  from public.cafe_menu_items mi
  join public.cafe_menus m on m.id = mi.menu_id
  join temp_pre_phase4g_cafes p on p.id = m.cafe_id
  where p.slug = 'bombay-brioche-bandra';

  if v_bb_active_menus <> 0 or v_bb_inactive_menus <> 1 or v_bb_item_count <> 122 then
    raise exception
      'Precondition failed: Bombay Brioche menu baseline drifted (active=%, inactive=%, items=%).',
      v_bb_active_menus,
      v_bb_inactive_menus,
      v_bb_item_count;
  end if;
end;
$$;

-- ----------------------------------------------------------------------------
-- 2. CONTROLLED EDITORIAL UPDATES (Phase 4F.1 Approved Copy Only)
-- ----------------------------------------------------------------------------

-- 2A. Update editorial_summary + description for the 4 cafes without summaries.
with desired_four (slug, new_editorial_summary, new_description) as (
  values
    (
      'araku-coffee-bandra',
      'A specialty coffee roastery and cafe in Bandra serving 100% organic Araku Valley Arabica through Modbar espresso and manual-brew methods.',
      'ARAKU Coffee Bandra centres on 100% organic Araku Valley Arabica brewed on an espresso Modbar and a sensory manual-brew bar. Official offerings cover espresso, cappuccinos, and manual brewing methods including French Press, V60 pour-over, AeroPress, Moka Pot, and Chemex. Alongside coffee, the venue serves circular-economy traceable food and uses a second-level space for private tasting menus by booking enquiry. It operates daily from 8:00 AM to 11:00 PM, though official street-address text and itemized dine-in prices are not published online.'
    ),
    (
      'veronicas-bandra',
      'An all-day neighbourhood cafe, sandwich shop, bakery, and wine-and-beer bar by Hunger Inc. Hospitality on Waroda Road in Ranwar, Bandra West. Its official Bandra menus cover breakfast dishes, sandwiches, bakes, desserts, specialty coffee, ceremonial-grade matcha, kombuchas, and bar pours across scheduled dayparts.',
      'Set on Waroda Road in Ranwar, Bandra West, Veronica''s occupies the former St. Jude''s Bakery site as an all-day cafe, sandwich shop, bakery, and bar from Hunger Inc. Hospitality. Across four official Bandra PDF menus—Brekkie, Food, Bar, and Kids—offerings include breakfast eggs and toasts, sandwiches, bakes, desserts such as Coffee Rasgulla Tiramisu, coffee, cold brews, matcha drinks, kombuchas, beers, and wines. Service runs in scheduled blocks from 8:00 AM to 11:00 PM, spanning breakfast, bakes and coffee, lunch, and dinner till stocks last. Valet car parking is available in Ranwar lanes, Friday-to-Sunday service closes from 11:00 AM–12:00 PM and 3:30 PM–5:00 PM, and dine-in INR prices are not published in the online PDFs.'
    ),
    (
      'bombay-brioche-bandra',
      'A walk-in all-day cafe, bakery, and deli whose official Bandra address is 1, Simple Apartments on 16th Road in Bandra West, open daily from 8:00 AM to 12:00 AM. While its combined Bandra-and-Versova online menu lists brunch, sandwiches, bakes, coffee, and matcha, Bandra-specific item parity and exact shopfront entrance coordinates remain under verification.',
      'Bombay Brioche lists its Bandra West outlet at the Simple Apartments building on 16th Road (1, Simple Apartments, 16th Road, Bandra (West)), while the specific ground-level entrance referenced as Shop 1 in third-party directories and exact entrance coordinates remain unverified on-site. Operating hours on the official site run Monday through Sunday from 8:00 AM to 12:00 AM, with seating listed as walk-in only and no advance reservations accepted. Its official online catalogue includes brunch plates, deli sandwiches, meal bowls, bakes, desserts, coffee, cold brew, and matcha, though it combines Bandra and Versova offerings without outlet-specific filters. Because the website notes that actual items may vary, Bandra dine-in availability is still awaiting verification alongside applicable taxes and a 7.5% staff welfare levy.'
    ),
    (
      'subko-mary-lodge-bandra',
      'A flagship Subko venue at Mary Lodge, 21A Chapel Road in Bandra West, housing the brand''s specialty coffee roastery, craft bakehouse, and fine cacao offerings. Open daily from 7:30 AM, its itemized Bandra dine-in menu, INR prices, and exact entrance coordinates await verification.',
      'Located at Mary Lodge, 21A Chapel Road in Bandra West, this flagship Subko venue houses the brand''s specialty coffee roastery, craft bakehouse, and fine cacao programmes. Official Bandra operating hours run from 7:30 AM to 10:00 PM Monday through Thursday and 7:30 AM to 9:30 PM Friday through Sunday. While Subko''s brand pages describe espresso, pour-overs, artisanal baked goods, and craft cacao, no itemized dine-in cafe menu or pricing is published online specifically for Mary Lodge. Exact entrance coordinates at 21A Chapel Road and on-site seating or facility details also await physical field verification.'
    )
)
update public.cafes c
set
  editorial_summary = d.new_editorial_summary,
  description = d.new_description
from desired_four d
where c.slug = d.slug
  and c.is_verified = false
  and c.is_published = false
  and c.is_active = true;

-- 2B. Update ONLY description for art-and-charlie-bandra (do NOT touch editorial_summary).
update public.cafes c
set description =
  'Subko Mini operates inside Art & Charlie, a contemporary multidisciplinary art gallery located at New Red House, 71A Pali Village in Bandra West. Subko''s locations directory lists the Pali Village counter for both dine-in and takeaway coffee service. No itemized coffee menu, INR pricing, or verified seating details are published on either official website. Because official opening hours differ between Art & Charlie (11:00 AM–8:00 PM) and Subko (9:30 AM–6:30 PM daily), exact days and hours remain under verification.'
where c.slug = 'art-and-charlie-bandra'
  and c.is_verified = false
  and c.is_published = false
  and c.is_active = true;

-- ----------------------------------------------------------------------------
-- 3. IN-TRANSACTION POSTCONDITION GUARDS (Abort & rollback on any drift)
-- ----------------------------------------------------------------------------

do $$
declare
  v_verified_final_count integer;
  v_unchanged_non_editorial_count integer;
  v_bb_active_menus integer;
  v_bb_inactive_menus integer;
  v_bb_item_count integer;
begin
  -- Verify all 5 final editorial_summary and description values exactly.
  with expected_final (slug, exp_summary, exp_description) as (
    values
      (
        'araku-coffee-bandra',
        'A specialty coffee roastery and cafe in Bandra serving 100% organic Araku Valley Arabica through Modbar espresso and manual-brew methods.',
        'ARAKU Coffee Bandra centres on 100% organic Araku Valley Arabica brewed on an espresso Modbar and a sensory manual-brew bar. Official offerings cover espresso, cappuccinos, and manual brewing methods including French Press, V60 pour-over, AeroPress, Moka Pot, and Chemex. Alongside coffee, the venue serves circular-economy traceable food and uses a second-level space for private tasting menus by booking enquiry. It operates daily from 8:00 AM to 11:00 PM, though official street-address text and itemized dine-in prices are not published online.'
      ),
      (
        'art-and-charlie-bandra',
        'Subko Mini is a coffee counter operating inside Art & Charlie, a contemporary art gallery in Pali Village, Bandra.',
        'Subko Mini operates inside Art & Charlie, a contemporary multidisciplinary art gallery located at New Red House, 71A Pali Village in Bandra West. Subko''s locations directory lists the Pali Village counter for both dine-in and takeaway coffee service. No itemized coffee menu, INR pricing, or verified seating details are published on either official website. Because official opening hours differ between Art & Charlie (11:00 AM–8:00 PM) and Subko (9:30 AM–6:30 PM daily), exact days and hours remain under verification.'
      ),
      (
        'veronicas-bandra',
        'An all-day neighbourhood cafe, sandwich shop, bakery, and wine-and-beer bar by Hunger Inc. Hospitality on Waroda Road in Ranwar, Bandra West. Its official Bandra menus cover breakfast dishes, sandwiches, bakes, desserts, specialty coffee, ceremonial-grade matcha, kombuchas, and bar pours across scheduled dayparts.',
        'Set on Waroda Road in Ranwar, Bandra West, Veronica''s occupies the former St. Jude''s Bakery site as an all-day cafe, sandwich shop, bakery, and bar from Hunger Inc. Hospitality. Across four official Bandra PDF menus—Brekkie, Food, Bar, and Kids—offerings include breakfast eggs and toasts, sandwiches, bakes, desserts such as Coffee Rasgulla Tiramisu, coffee, cold brews, matcha drinks, kombuchas, beers, and wines. Service runs in scheduled blocks from 8:00 AM to 11:00 PM, spanning breakfast, bakes and coffee, lunch, and dinner till stocks last. Valet car parking is available in Ranwar lanes, Friday-to-Sunday service closes from 11:00 AM–12:00 PM and 3:30 PM–5:00 PM, and dine-in INR prices are not published in the online PDFs.'
      ),
      (
        'bombay-brioche-bandra',
        'A walk-in all-day cafe, bakery, and deli whose official Bandra address is 1, Simple Apartments on 16th Road in Bandra West, open daily from 8:00 AM to 12:00 AM. While its combined Bandra-and-Versova online menu lists brunch, sandwiches, bakes, coffee, and matcha, Bandra-specific item parity and exact shopfront entrance coordinates remain under verification.',
        'Bombay Brioche lists its Bandra West outlet at the Simple Apartments building on 16th Road (1, Simple Apartments, 16th Road, Bandra (West)), while the specific ground-level entrance referenced as Shop 1 in third-party directories and exact entrance coordinates remain unverified on-site. Operating hours on the official site run Monday through Sunday from 8:00 AM to 12:00 AM, with seating listed as walk-in only and no advance reservations accepted. Its official online catalogue includes brunch plates, deli sandwiches, meal bowls, bakes, desserts, coffee, cold brew, and matcha, though it combines Bandra and Versova offerings without outlet-specific filters. Because the website notes that actual items may vary, Bandra dine-in availability is still awaiting verification alongside applicable taxes and a 7.5% staff welfare levy.'
      ),
      (
        'subko-mary-lodge-bandra',
        'A flagship Subko venue at Mary Lodge, 21A Chapel Road in Bandra West, housing the brand''s specialty coffee roastery, craft bakehouse, and fine cacao offerings. Open daily from 7:30 AM, its itemized Bandra dine-in menu, INR prices, and exact entrance coordinates await verification.',
        'Located at Mary Lodge, 21A Chapel Road in Bandra West, this flagship Subko venue houses the brand''s specialty coffee roastery, craft bakehouse, and fine cacao programmes. Official Bandra operating hours run from 7:30 AM to 10:00 PM Monday through Thursday and 7:30 AM to 9:30 PM Friday through Sunday. While Subko''s brand pages describe espresso, pour-overs, artisanal baked goods, and craft cacao, no itemized dine-in cafe menu or pricing is published online specifically for Mary Lodge. Exact entrance coordinates at 21A Chapel Road and on-site seating or facility details also await physical field verification.'
      )
  )
  select count(*)
    into v_verified_final_count
  from public.cafes c
  join expected_final e on e.slug = c.slug
  where c.editorial_summary = e.exp_summary
    and c.description = e.exp_description;

  if v_verified_final_count <> 5 then
    raise exception
      'Postcondition failed: expected 5 cafes matching final Phase 4F.1 editorial copy; matched %.',
      v_verified_final_count;
  end if;

  -- Verify things_to_know, status flags, address, location, hours, budgets, and photo counts did not change.
  select count(*)
    into v_unchanged_non_editorial_count
  from public.cafes c
  join temp_pre_phase4g_cafes p on p.id = c.id
  where c.things_to_know is not distinct from p.things_to_know
    and c.verified_address is not distinct from p.verified_address
    and ST_AsBinary(c.location) is not distinct from p.location_wkb
    and c.opening_hours_json is not distinct from p.opening_hours_json
    and c.budget_bracket is not distinct from p.budget_bracket
    and c.price_level is not distinct from p.price_level
    and c.is_verified = false
    and c.is_published = false
    and c.is_active = true
    and (select count(*) from public.cafe_photos cp where cp.cafe_id = c.id) = p.photo_count;

  if v_unchanged_non_editorial_count <> 5 then
    raise exception
      'Postcondition failed: non-editorial fields or status flags drifted on % cafe(s).',
      5 - v_unchanged_non_editorial_count;
  end if;

  -- Confirm Bombay Brioche menu remains inactive and all 122 menu items remain intact.
  select
    count(*) filter (where m.is_active = true),
    count(*) filter (where m.is_active = false and m.title = 'Main Menu')
    into v_bb_active_menus, v_bb_inactive_menus
  from public.cafe_menus m
  join temp_pre_phase4g_cafes p on p.id = m.cafe_id
  where p.slug = 'bombay-brioche-bandra';

  select count(*)
    into v_bb_item_count
  from public.cafe_menu_items mi
  join public.cafe_menus m on m.id = mi.menu_id
  join temp_pre_phase4g_cafes p on p.id = m.cafe_id
  where p.slug = 'bombay-brioche-bandra';

  if v_bb_active_menus <> 0 or v_bb_inactive_menus <> 1 or v_bb_item_count <> 122 then
    raise exception
      'Postcondition failed: Bombay Brioche menu/item state changed (active=%, inactive=%, items=%).',
      v_bb_active_menus,
      v_bb_inactive_menus,
      v_bb_item_count;
  end if;
end;
$$;

commit;

-- ----------------------------------------------------------------------------
-- 4. READ-ONLY FINAL VERIFICATION QUERY
-- ----------------------------------------------------------------------------

select
  c.slug,
  c.is_active,
  c.is_verified,
  c.is_published,
  char_length(c.editorial_summary) as summary_chars,
  char_length(c.description) as description_chars,
  cardinality(c.things_to_know) as things_to_know_count,
  c.editorial_summary,
  c.description,
  (
    select coalesce(bool_and(not m.is_active), true)
    from public.cafe_menus m
    where m.cafe_id = c.id
  ) as all_menus_inactive,
  (
    select count(*)
    from public.cafe_menu_items mi
    join public.cafe_menus m on m.id = mi.menu_id
    where m.cafe_id = c.id
  ) as menu_item_count
from public.cafes c
where c.slug in (
  'araku-coffee-bandra',
  'art-and-charlie-bandra',
  'veronicas-bandra',
  'bombay-brioche-bandra',
  'subko-mary-lodge-bandra'
)
order by c.slug;

-- ----------------------------------------------------------------------------
-- 5. OPTIONAL COMPENSATING ROLLBACK (Manual Execution Only)
-- ----------------------------------------------------------------------------
-- begin;
-- set local search_path = public, extensions;
-- update public.cafes
-- set editorial_summary = '', description = ''
-- where slug in (
--   'araku-coffee-bandra',
--   'veronicas-bandra',
--   'bombay-brioche-bandra',
--   'subko-mary-lodge-bandra'
-- )
--   and is_verified = false
--   and is_published = false;
-- update public.cafes
-- set description = ''
-- where slug = 'art-and-charlie-bandra'
--   and is_verified = false
--   and is_published = false;
-- commit;
