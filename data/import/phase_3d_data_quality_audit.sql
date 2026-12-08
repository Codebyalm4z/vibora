-- VIBORA — Phase 3D: Post-Commit Data Quality Audit (READ-ONLY SELECT QUERIES ONLY)
--
-- Purpose:
--   1. Audit all 5 Bandra cafes' things_to_know strings, UTF-8 integrity, and duplicates.
--   2. Detect garbled en-dash / em-dash / Windows-1252 mojibake (`â€“`, `â€”`, U+FFFD, etc.).
--   3. Verify public.cafe_sources for art-and-charlie-bandra (expected: 2 official_website rows).
--   4. Confirm all 5 cafes remain is_active = true, is_published = false, is_verified = false.
--   5. Confirm Phase 2B coordinates & station links remain intact.
--
-- Safety: Contains ONLY read-only SELECT statements. No writes, DDL, or transactions.

-- ----------------------------------------------------------------------------
-- QUERY 1: Cafe Status, Location Coordinates, and things_to_know Counts
-- ----------------------------------------------------------------------------

select
  c.slug,
  c.name,
  c.is_active,
  c.is_published,
  c.is_verified,
  round(extensions.ST_Y(c.location::geometry)::numeric, 7) as latitude,
  round(extensions.ST_X(c.location::geometry)::numeric, 7) as longitude,
  cardinality(c.things_to_know) as things_to_know_count,
  c.updated_at
from public.cafes c
where c.slug in (
  'araku-coffee-bandra',
  'art-and-charlie-bandra',
  'bombay-brioche-bandra',
  'subko-mary-lodge-bandra',
  'veronicas-bandra'
)
order by c.slug;

-- ----------------------------------------------------------------------------
-- QUERY 2: Element-by-Element things_to_know Encoding & Mojibake Audit
--   Flags:
--     - suspected_mojibake: matches common Win-1252/CP437 UTF-8 misdecoding patterns
--       (`â€“` for U+2013 en-dash, `â€”` for U+2014 em-dash, `Ã`/`Â`, or U+FFFD)
--     - has_non_ascii: true when octet_length <> char_length (inspect UTF-8 hex bytes)
-- ----------------------------------------------------------------------------

select
  c.slug,
  t.ord as note_index,
  t.elem as advisory_text,
  char_length(t.elem) as char_len,
  octet_length(t.elem) as byte_len,
  (octet_length(t.elem) <> char_length(t.elem)) as has_non_ascii,
  (
    t.elem ~ '(â€|â€“|â€”|â€™|Ã|Â|ÔÇ|ΓÇ)'
    or position(chr(65533) in t.elem) > 0
  ) as suspected_mojibake,
  encode(convert_to(t.elem, 'UTF8'), 'hex') as utf8_hex
from public.cafes c
cross join lateral unnest(c.things_to_know) with ordinality as t(elem, ord)
where c.slug in (
  'araku-coffee-bandra',
  'art-and-charlie-bandra',
  'bombay-brioche-bandra',
  'subko-mary-lodge-bandra',
  'veronicas-bandra'
)
order by c.slug, t.ord;

-- ----------------------------------------------------------------------------
-- QUERY 3: Duplicate Advisory Strings Within Any Cafe's things_to_know
--   Expected result when healthy: 0 rows.
-- ----------------------------------------------------------------------------

select
  c.slug,
  lower(trim(t.elem)) as normalized_note,
  count(*) as occurrence_count
from public.cafes c
cross join lateral unnest(c.things_to_know) as t(elem)
where c.slug in (
  'araku-coffee-bandra',
  'art-and-charlie-bandra',
  'bombay-brioche-bandra',
  'subko-mary-lodge-bandra',
  'veronicas-bandra'
)
group by c.slug, lower(trim(t.elem))
having count(*) > 1
order by c.slug;

-- ----------------------------------------------------------------------------
-- QUERY 4: public.cafe_sources Integrity Check (Focus: art-and-charlie-bandra)
--   Expected for art-and-charlie-bandra: 2 'official_website' rows:
--     1. https://artandcharlie.com/contact/
--     2. https://www.subko.coffee/pages/locations
-- ----------------------------------------------------------------------------

select
  c.slug as cafe_slug,
  cs.id as source_id,
  cs.source_type,
  cs.source_url,
  cs.source_fields,
  cs.google_place_id,
  cs.attribution_required,
  cs.last_verified_at
from public.cafe_sources cs
join public.cafes c on c.id = cs.cafe_id
where c.slug in (
  'araku-coffee-bandra',
  'art-and-charlie-bandra',
  'bombay-brioche-bandra',
  'subko-mary-lodge-bandra',
  'veronicas-bandra'
)
order by c.slug, cs.created_at, cs.source_url;

-- ----------------------------------------------------------------------------
-- QUERY 5: Phase 2B Location & Station-Link Preservation Audit
--   Expected:
--     - araku-coffee-bandra: 2 links (bandra primary=true, khar-road primary=false)
--     - veronicas-bandra + 3 others: 1 link each (bandra primary=true)
--     - walking_minutes_verified & distance_meters_verified remain NULL on all
-- ----------------------------------------------------------------------------

select
  c.slug as cafe_slug,
  round(extensions.ST_Y(c.location::geometry)::numeric, 7) as latitude,
  round(extensions.ST_X(c.location::geometry)::numeric, 7) as longitude,
  st.slug as station_slug,
  csl.station_id,
  csl.is_primary,
  csl.walking_minutes_verified,
  csl.distance_meters_verified
from public.cafes c
left join public.cafe_station_links csl on csl.cafe_id = c.id
left join public.stations st on st.id = csl.station_id
where c.slug in (
  'araku-coffee-bandra',
  'art-and-charlie-bandra',
  'bombay-brioche-bandra',
  'subko-mary-lodge-bandra',
  'veronicas-bandra'
)
order by c.slug, csl.is_primary desc, st.slug;

-- ----------------------------------------------------------------------------
-- QUERY 6: Single-Row Quality Gate Summary Across All 5 Bandra Cafes
-- ----------------------------------------------------------------------------

with target_cafes as (
  select *
  from public.cafes
  where slug in (
    'araku-coffee-bandra',
    'art-and-charlie-bandra',
    'bombay-brioche-bandra',
    'subko-mary-lodge-bandra',
    'veronicas-bandra'
  )
),
note_flags as (
  select
    tc.slug,
    t.elem,
    (
      t.elem ~ '(â€|â€“|â€”|â€™|Ã|Â|ÔÇ|ΓÇ)'
      or position(chr(65533) in t.elem) > 0
    ) as is_mojibake
  from target_cafes tc
  left join lateral unnest(tc.things_to_know) as t(elem) on true
),
dup_notes as (
  select slug, lower(trim(elem))
  from note_flags
  where elem is not null
  group by slug, lower(trim(elem))
  having count(*) > 1
)
select
  (select count(*) from target_cafes) = 5 as has_all_five_cafes,
  (
    select count(*) from target_cafes
    where is_active = true and is_published = false and is_verified = false
  ) = 5 as all_active_unpublished_unverified,
  coalesce((select bool_or(is_mojibake) from note_flags), false) as any_suspected_mojibake,
  exists (select 1 from dup_notes) as any_duplicate_notes,
  (
    select count(*)
    from public.cafe_sources cs
    join target_cafes tc on tc.id = cs.cafe_id
    where tc.slug = 'art-and-charlie-bandra'
      and cs.source_type = 'official_website'
      and lower(trim(coalesce(cs.source_url, ''))) in (
        'https://artandcharlie.com/contact/',
        'https://www.subko.coffee/pages/locations'
      )
  ) = 2 as art_charlie_has_expected_2_official_sources,
  (
    select count(*) = 1
    from target_cafes
    where slug = 'veronicas-bandra'
      and round(extensions.ST_Y(location::geometry)::numeric, 7) = 19.0541125
      and round(extensions.ST_X(location::geometry)::numeric, 7) = 72.8267344
  ) as veronicas_phase_2b_location_intact,
  (
    select count(*) = 2
    from public.cafe_station_links csl
    join target_cafes tc on tc.id = csl.cafe_id
    where tc.slug = 'araku-coffee-bandra'
  ) as araku_has_2_station_links;
