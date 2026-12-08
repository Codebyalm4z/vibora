-- VIBORA Phase 3.3: Reusable, Idempotent Bandra Cafe Import Script
--
-- Usage (from repository root C:\Dev\Vibora using psql with admin/postgres privileges):
--   psql "<SUPABASE_DB_CONNECTION_STRING>" -v ON_ERROR_STOP=1 -f supabase/import/import_bandra_cafes.sql
--
-- IMPORTANT:
-- - Atomic transaction: any validation or SQL constraint error rolls back all changes.
-- - Empty CSV cells stay NULL on new inserts and NEVER overwrite existing verified fields.
-- - Curated/owner photos only: Google photo URLs are explicitly rejected.
-- - Safe and idempotent across re-runs without duplicate sources, menus, items, or photos.
-- - Preserves trigger-managed review stats (vibora_rating_avg, vibora_review_count).

begin;

set local search_path = public, extensions;

-- ----------------------------------------------------------------------------
-- 1. TEMPORARY STAGING TABLES (Automatically dropped on commit or rollback)
-- ----------------------------------------------------------------------------

create temp table staging_bandra_cafes (
  slug text,
  name text,
  primary_neighbourhood_slug text,
  cafe_type text,
  budget_bracket text,
  food_categories text,
  editorial_summary text,
  description text,
  why_people_love_it text,
  best_suited_for text,
  things_to_know text,
  verified_address text,
  city text,
  municipality text,
  latitude text,
  longitude text,
  price_level text,
  opening_hours_summary text,
  official_website_url text,
  is_featured text,
  is_verified text,
  is_published text,
  is_active text,
  last_verified_at text,
  primary_station_slug text,
  walking_minutes_verified text,
  distance_meters_verified text,
  secondary_station_slugs text,
  collection_slugs text,
  has_wifi text,
  has_charging_points text,
  work_friendly_seating text,
  quiet_seating text,
  outdoor_seating text,
  pet_friendly text,
  step_free_access text,
  seating_note text,
  pet_policy_note text,
  accessibility_note text,
  facilities_source_origin text,
  source_type text,
  google_place_id text,
  source_url text,
  source_fields text,
  attribution_required text,
  attribution_label text
) on commit drop;

create temp table staging_bandra_cafe_menus (
  cafe_slug text,
  menu_title text,
  currency text,
  source_origin text,
  source_attribution text,
  menu_last_verified_at text,
  menu_is_active text,
  item_name text,
  category text,
  price_inr text,
  is_signature text,
  dietary_tags text,
  notes text,
  display_order text,
  is_available text
) on commit drop;

create temp table staging_bandra_cafe_photos (
  cafe_slug text,
  source_type text,
  storage_path text,
  caption text,
  attribution_text text,
  attribution_url text,
  display_order text,
  is_cover text,
  is_approved text
) on commit drop;

-- Load CSV files from repository root via psql client-side \copy.
\copy staging_bandra_cafes from 'data/import/bandra_cafes_import.csv' with (format csv, header true, null '');
\copy staging_bandra_cafe_menus from 'data/import/bandra_cafe_menus_import.csv' with (format csv, header true, null '');
\copy staging_bandra_cafe_photos from 'data/import/bandra_cafe_photos_import.csv' with (format csv, header true, null '');

-- ----------------------------------------------------------------------------
-- 2. PRE-FLIGHT SAFETY & REFERENTIAL VALIDATIONS (Fail fast -> full rollback)
-- ----------------------------------------------------------------------------

do $$
declare
  bad_value text;
begin
  -- Reject duplicate cafe slugs inside the same CSV batch.
  select lower(trim(slug))
    into bad_value
  from staging_bandra_cafes
  where nullif(trim(slug), '') is not null
  group by lower(trim(slug))
  having count(*) > 1
  limit 1;
  if bad_value is not null then
    raise exception 'Duplicate cafe slug in bandra_cafes_import.csv: %', bad_value;
  end if;

  -- Reject cafes missing a name when slug is set (or missing slug when name is set).
  if exists (
    select 1
    from staging_bandra_cafes
    where (nullif(trim(slug), '') is not null and nullif(trim(name), '') is null)
       or (nullif(trim(slug), '') is null and nullif(trim(name), '') is not null)
  ) then
    raise exception 'Every non-empty row in bandra_cafes_import.csv must include both slug and name.';
  end if;

  -- Reject duplicate menu item keys inside the same menu CSV batch.
  select lower(trim(cafe_slug)) || ' / ' || coalesce(nullif(trim(menu_title), ''), 'Main Menu') || ' / ' || trim(category) || ' / ' || trim(item_name)
    into bad_value
  from staging_bandra_cafe_menus
  where nullif(trim(cafe_slug), '') is not null
    and nullif(trim(category), '') is not null
    and nullif(trim(item_name), '') is not null
  group by
    lower(trim(cafe_slug)),
    coalesce(nullif(trim(menu_title), ''), 'Main Menu'),
    trim(category),
    trim(item_name)
  having count(*) > 1
  limit 1;
  if bad_value is not null then
    raise exception 'Duplicate menu item in bandra_cafe_menus_import.csv: %', bad_value;
  end if;

  -- Reject duplicate photo storage paths per cafe inside the same photo CSV batch.
  select lower(trim(cafe_slug)) || ' / ' || trim(storage_path)
    into bad_value
  from staging_bandra_cafe_photos
  where nullif(trim(cafe_slug), '') is not null
    and nullif(trim(storage_path), '') is not null
  group by lower(trim(cafe_slug)), trim(storage_path)
  having count(*) > 1
  limit 1;
  if bad_value is not null then
    raise exception 'Duplicate photo storage_path in bandra_cafe_photos_import.csv: %', bad_value;
  end if;

  -- Prohibit Google photo URLs in cafe_photos.
  if exists (
    select 1
    from staging_bandra_cafe_photos p
    where nullif(trim(p.storage_path), '') ~* '(googleusercontent\.com|maps\.googleapis\.com|places\.googleapis\.com|ggpht\.com)'
  ) then
    raise exception 'Google photo URLs are prohibited in cafe_photos. Use Supabase Storage or curated/owner URLs.';
  end if;

  -- Require latitude & longitude together.
  if exists (
    select 1
    from staging_bandra_cafes c
    where nullif(trim(c.slug), '') is not null
      and (
        (nullif(trim(c.latitude), '') is not null and nullif(trim(c.longitude), '') is null)
        or (nullif(trim(c.latitude), '') is null and nullif(trim(c.longitude), '') is not null)
      )
  ) then
    raise exception 'Both latitude and longitude must be provided together, or both left blank (NULL).';
  end if;

  -- Enforce Google Place ID rule before insert/update.
  if exists (
    select 1
    from staging_bandra_cafes c
    where trim(coalesce(c.source_type, '')) = 'google_places'
      and nullif(trim(c.google_place_id), '') is null
  ) then
    raise exception 'google_place_id is required when source_type = google_places.';
  end if;

  -- Validate neighbourhood slugs strictly.
  select lower(trim(s.primary_neighbourhood_slug))
    into bad_value
  from staging_bandra_cafes s
  left join public.neighbourhoods n
    on n.slug = lower(trim(s.primary_neighbourhood_slug))
  where nullif(trim(s.primary_neighbourhood_slug), '') is not null
    and n.id is null
  limit 1;
  if bad_value is not null then
    raise exception 'Unknown primary_neighbourhood_slug in bandra_cafes_import.csv: %', bad_value;
  end if;

  -- Validate primary station slugs strictly.
  select lower(trim(s.primary_station_slug))
    into bad_value
  from staging_bandra_cafes s
  left join public.stations st
    on st.slug = lower(trim(s.primary_station_slug))
  where nullif(trim(s.primary_station_slug), '') is not null
    and st.id is null
  limit 1;
  if bad_value is not null then
    raise exception 'Unknown primary_station_slug in bandra_cafes_import.csv: %', bad_value;
  end if;

  -- Validate secondary station slugs strictly.
  select lower(trim(sec.station_slug))
    into bad_value
  from staging_bandra_cafes s
  cross join lateral unnest(
    coalesce(
      array_remove(string_to_array(nullif(trim(s.secondary_station_slugs), ''), '|'), ''),
      '{}'::text[]
    )
  ) as sec(station_slug)
  left join public.stations st on st.slug = lower(trim(sec.station_slug))
  where st.id is null
  limit 1;
  if bad_value is not null then
    raise exception 'Unknown secondary_station_slug in bandra_cafes_import.csv: %', bad_value;
  end if;

  -- Validate collection slugs strictly.
  select lower(trim(col.collection_slug))
    into bad_value
  from staging_bandra_cafes s
  cross join lateral unnest(
    coalesce(
      array_remove(string_to_array(nullif(trim(s.collection_slugs), ''), '|'), ''),
      '{}'::text[]
    )
  ) as col(collection_slug)
  left join public.discovery_collections dc on dc.slug = lower(trim(col.collection_slug))
  where dc.id is null
  limit 1;
  if bad_value is not null then
    raise exception 'Unknown collection_slug in bandra_cafes_import.csv: %', bad_value;
  end if;

  -- Validate menu cafe_slugs exist either in staging_bandra_cafes or public.cafes.
  select lower(trim(sm.cafe_slug))
    into bad_value
  from staging_bandra_cafe_menus sm
  where nullif(trim(sm.cafe_slug), '') is not null
    and not exists (
      select 1 from staging_bandra_cafes s
      where lower(trim(s.slug)) = lower(trim(sm.cafe_slug))
    )
    and not exists (
      select 1 from public.cafes c
      where c.slug = lower(trim(sm.cafe_slug))
    )
  limit 1;
  if bad_value is not null then
    raise exception 'Unknown cafe_slug in bandra_cafe_menus_import.csv: %', bad_value;
  end if;

  -- Validate photo cafe_slugs exist either in staging_bandra_cafes or public.cafes.
  select lower(trim(sp.cafe_slug))
    into bad_value
  from staging_bandra_cafe_photos sp
  where nullif(trim(sp.cafe_slug), '') is not null
    and not exists (
      select 1 from staging_bandra_cafes s
      where lower(trim(s.slug)) = lower(trim(sp.cafe_slug))
    )
    and not exists (
      select 1 from public.cafes c
      where c.slug = lower(trim(sp.cafe_slug))
    )
  limit 1;
  if bad_value is not null then
    raise exception 'Unknown cafe_slug in bandra_cafe_photos_import.csv: %', bad_value;
  end if;
end;
$$;

-- ----------------------------------------------------------------------------
-- 3. CAFES (`public.cafes`) — Update non-blank fields, Insert new rows safely
--    Blank CSV cells NEVER overwrite existing verified columns or status flags.
--    Unverified CSV rows NEVER overwrite or downgrade verified/published cafes.
-- ----------------------------------------------------------------------------

update public.cafes c
set
  primary_neighbourhood_id = coalesce(n.id, c.primary_neighbourhood_id),
  name = coalesce(nullif(trim(s.name), ''), c.name),
  cafe_type = coalesce(nullif(trim(s.cafe_type), ''), c.cafe_type),
  budget_bracket = coalesce(nullif(trim(s.budget_bracket), ''), c.budget_bracket),
  food_categories = case
    when nullif(trim(s.food_categories), '') is not null
    then array_remove(string_to_array(trim(s.food_categories), '|'), '')
    else c.food_categories
  end,
  editorial_summary = coalesce(nullif(trim(s.editorial_summary), ''), c.editorial_summary),
  description = coalesce(nullif(trim(s.description), ''), c.description),
  why_people_love_it = coalesce(nullif(trim(s.why_people_love_it), ''), c.why_people_love_it),
  best_suited_for = case
    when nullif(trim(s.best_suited_for), '') is not null
    then array_remove(string_to_array(trim(s.best_suited_for), '|'), '')
    else c.best_suited_for
  end,
  things_to_know = case
    when nullif(trim(s.things_to_know), '') is not null
    then array_remove(string_to_array(trim(s.things_to_know), '|'), '')
    else c.things_to_know
  end,
  verified_address = coalesce(nullif(trim(s.verified_address), ''), c.verified_address),
  city = coalesce(nullif(trim(s.city), ''), c.city),
  municipality = coalesce(nullif(trim(s.municipality), ''), c.municipality),
  location = case
    when nullif(trim(s.latitude), '') is not null
     and nullif(trim(s.longitude), '') is not null
    then ST_SetSRID(
      ST_MakePoint(
        trim(s.longitude)::double precision,
        trim(s.latitude)::double precision
      ),
      4326
    )::geography
    else c.location
  end,
  price_level = coalesce(nullif(trim(s.price_level), '')::smallint, c.price_level),
  opening_hours_json = case
    when nullif(trim(s.opening_hours_summary), '') is not null
    then jsonb_build_object('summary', trim(s.opening_hours_summary))
    else c.opening_hours_json
  end,
  official_website_url = coalesce(nullif(trim(s.official_website_url), ''), c.official_website_url),
  is_featured = c.is_featured or coalesce(nullif(trim(s.is_featured), '')::boolean, false),
  is_verified = c.is_verified or coalesce(nullif(trim(s.is_verified), '')::boolean, false),
  is_published = c.is_published or coalesce(nullif(trim(s.is_published), '')::boolean, false),
  is_active = coalesce(nullif(trim(s.is_active), '')::boolean, c.is_active),
  last_verified_at = case
    when c.is_verified or c.is_published
    then coalesce(c.last_verified_at, nullif(trim(s.last_verified_at), '')::timestamptz)
    else coalesce(nullif(trim(s.last_verified_at), '')::timestamptz, c.last_verified_at)
  end
from staging_bandra_cafes s
left join public.neighbourhoods n
  on n.slug = lower(nullif(trim(s.primary_neighbourhood_slug), ''))
where c.slug = lower(trim(s.slug))
  and nullif(trim(s.slug), '') is not null
  and (
    (c.is_verified = false and c.is_published = false)
    or coalesce(nullif(trim(s.is_verified), '')::boolean, false) = true
  );

insert into public.cafes (
  primary_neighbourhood_id,
  name,
  slug,
  cafe_type,
  budget_bracket,
  food_categories,
  editorial_summary,
  description,
  why_people_love_it,
  best_suited_for,
  things_to_know,
  verified_address,
  city,
  municipality,
  location,
  price_level,
  opening_hours_json,
  official_website_url,
  is_featured,
  is_verified,
  is_published,
  is_active,
  last_verified_at
)
select
  n.id as primary_neighbourhood_id,
  trim(s.name) as name,
  lower(trim(s.slug)) as slug,
  coalesce(nullif(trim(s.cafe_type), ''), 'neighbourhood_cafe') as cafe_type,
  nullif(trim(s.budget_bracket), '') as budget_bracket,
  coalesce(
    array_remove(string_to_array(nullif(trim(s.food_categories), ''), '|'), ''),
    '{}'::text[]
  ) as food_categories,
  coalesce(nullif(trim(s.editorial_summary), ''), '') as editorial_summary,
  coalesce(nullif(trim(s.description), ''), '') as description,
  coalesce(nullif(trim(s.why_people_love_it), ''), '') as why_people_love_it,
  coalesce(
    array_remove(string_to_array(nullif(trim(s.best_suited_for), ''), '|'), ''),
    '{}'::text[]
  ) as best_suited_for,
  coalesce(
    array_remove(string_to_array(nullif(trim(s.things_to_know), ''), '|'), ''),
    '{}'::text[]
  ) as things_to_know,
  nullif(trim(s.verified_address), '') as verified_address,
  coalesce(nullif(trim(s.city), ''), 'Mumbai') as city,
  coalesce(nullif(trim(s.municipality), ''), 'BMC (Mumbai)') as municipality,
  case
    when nullif(trim(s.latitude), '') is not null
     and nullif(trim(s.longitude), '') is not null
    then ST_SetSRID(
      ST_MakePoint(
        trim(s.longitude)::double precision,
        trim(s.latitude)::double precision
      ),
      4326
    )::geography
    else null
  end as location,
  nullif(trim(s.price_level), '')::smallint as price_level,
  case
    when nullif(trim(s.opening_hours_summary), '') is not null
    then jsonb_build_object('summary', trim(s.opening_hours_summary))
    else null
  end as opening_hours_json,
  nullif(trim(s.official_website_url), '') as official_website_url,
  coalesce(nullif(trim(s.is_featured), '')::boolean, false) as is_featured,
  coalesce(nullif(trim(s.is_verified), '')::boolean, false) as is_verified,
  coalesce(nullif(trim(s.is_published), '')::boolean, false) as is_published,
  coalesce(nullif(trim(s.is_active), '')::boolean, true) as is_active,
  nullif(trim(s.last_verified_at), '')::timestamptz as last_verified_at
from staging_bandra_cafes s
left join public.neighbourhoods n
  on n.slug = lower(nullif(trim(s.primary_neighbourhood_slug), ''))
where nullif(trim(s.slug), '') is not null
  and nullif(trim(s.name), '') is not null
on conflict (slug) do nothing;

-- ----------------------------------------------------------------------------
-- 4. STATION LINKS (`public.cafe_station_links`) — Primary & Secondary
-- ----------------------------------------------------------------------------

insert into public.cafe_station_links (
  cafe_id,
  station_id,
  is_primary,
  walking_minutes_verified,
  distance_meters_verified
)
select
  c.id as cafe_id,
  st.id as station_id,
  true as is_primary,
  nullif(trim(s.walking_minutes_verified), '')::integer as walking_minutes_verified,
  nullif(trim(s.distance_meters_verified), '')::integer as distance_meters_verified
from staging_bandra_cafes s
join public.cafes c on c.slug = lower(trim(s.slug))
join public.stations st on st.slug = lower(trim(s.primary_station_slug))
where nullif(trim(s.primary_station_slug), '') is not null
  and (
    (c.is_verified = false and c.is_published = false)
    or coalesce(nullif(trim(s.is_verified), '')::boolean, false) = true
  )
on conflict (cafe_id, station_id) do update set
  is_primary = excluded.is_primary,
  walking_minutes_verified = coalesce(
    excluded.walking_minutes_verified,
    public.cafe_station_links.walking_minutes_verified
  ),
  distance_meters_verified = coalesce(
    excluded.distance_meters_verified,
    public.cafe_station_links.distance_meters_verified
  );

insert into public.cafe_station_links (
  cafe_id,
  station_id,
  is_primary
)
select
  c.id as cafe_id,
  st.id as station_id,
  false as is_primary
from staging_bandra_cafes s
join public.cafes c on c.slug = lower(trim(s.slug))
cross join lateral unnest(
  coalesce(
    array_remove(string_to_array(nullif(trim(s.secondary_station_slugs), ''), '|'), ''),
    '{}'::text[]
  )
) as sec(station_slug)
join public.stations st on st.slug = lower(trim(sec.station_slug))
where lower(trim(sec.station_slug)) is distinct from lower(nullif(trim(s.primary_station_slug), ''))
  and (
    (c.is_verified = false and c.is_published = false)
    or coalesce(nullif(trim(s.is_verified), '')::boolean, false) = true
  )
on conflict (cafe_id, station_id) do nothing;

-- ----------------------------------------------------------------------------
-- 5. COLLECTION LINKS (`public.cafe_collection_links`)
-- ----------------------------------------------------------------------------

insert into public.cafe_collection_links (
  cafe_id,
  collection_id,
  display_order
)
select
  c.id as cafe_id,
  dc.id as collection_id,
  col.ord::integer - 1 as display_order
from staging_bandra_cafes s
join public.cafes c on c.slug = lower(trim(s.slug))
cross join lateral unnest(
  coalesce(
    array_remove(string_to_array(nullif(trim(s.collection_slugs), ''), '|'), ''),
    '{}'::text[]
  )
) with ordinality as col(collection_slug, ord)
join public.discovery_collections dc on dc.slug = lower(trim(col.collection_slug))
where (
  (c.is_verified = false and c.is_published = false)
  or coalesce(nullif(trim(s.is_verified), '')::boolean, false) = true
)
on conflict (cafe_id, collection_id) do update set
  display_order = excluded.display_order;

-- ----------------------------------------------------------------------------
-- 6. FACILITIES (`public.cafe_facilities`) — Unknown values remain NULL
-- ----------------------------------------------------------------------------

update public.cafe_facilities cf
set
  has_wifi = coalesce(nullif(trim(s.has_wifi), '')::boolean, cf.has_wifi),
  has_charging_points = coalesce(nullif(trim(s.has_charging_points), '')::boolean, cf.has_charging_points),
  work_friendly_seating = coalesce(nullif(trim(s.work_friendly_seating), '')::boolean, cf.work_friendly_seating),
  quiet_seating = coalesce(nullif(trim(s.quiet_seating), '')::boolean, cf.quiet_seating),
  outdoor_seating = coalesce(nullif(trim(s.outdoor_seating), '')::boolean, cf.outdoor_seating),
  pet_friendly = coalesce(nullif(trim(s.pet_friendly), '')::boolean, cf.pet_friendly),
  step_free_access = coalesce(nullif(trim(s.step_free_access), '')::boolean, cf.step_free_access),
  seating_note = coalesce(nullif(trim(s.seating_note), ''), cf.seating_note),
  pet_policy_note = coalesce(nullif(trim(s.pet_policy_note), ''), cf.pet_policy_note),
  accessibility_note = coalesce(nullif(trim(s.accessibility_note), ''), cf.accessibility_note),
  source_origin = coalesce(nullif(trim(s.facilities_source_origin), ''), cf.source_origin),
  last_verified_at = case
    when (
      nullif(trim(s.has_wifi), '') is not null
      or nullif(trim(s.has_charging_points), '') is not null
      or nullif(trim(s.work_friendly_seating), '') is not null
      or nullif(trim(s.quiet_seating), '') is not null
      or nullif(trim(s.outdoor_seating), '') is not null
      or nullif(trim(s.pet_friendly), '') is not null
      or nullif(trim(s.step_free_access), '') is not null
      or nullif(trim(s.seating_note), '') is not null
      or nullif(trim(s.pet_policy_note), '') is not null
      or nullif(trim(s.accessibility_note), '') is not null
      or nullif(trim(s.facilities_source_origin), '') is not null
    )
    then coalesce(nullif(trim(s.last_verified_at), '')::timestamptz, cf.last_verified_at)
    else cf.last_verified_at
  end
from staging_bandra_cafes s
join public.cafes c on c.slug = lower(trim(s.slug))
where cf.cafe_id = c.id
  and (
    (c.is_verified = false and c.is_published = false)
    or coalesce(nullif(trim(s.is_verified), '')::boolean, false) = true
  );

insert into public.cafe_facilities (
  cafe_id,
  has_wifi,
  has_charging_points,
  work_friendly_seating,
  quiet_seating,
  outdoor_seating,
  pet_friendly,
  step_free_access,
  seating_note,
  pet_policy_note,
  accessibility_note,
  source_origin,
  last_verified_at
)
select
  c.id as cafe_id,
  nullif(trim(s.has_wifi), '')::boolean,
  nullif(trim(s.has_charging_points), '')::boolean,
  nullif(trim(s.work_friendly_seating), '')::boolean,
  nullif(trim(s.quiet_seating), '')::boolean,
  nullif(trim(s.outdoor_seating), '')::boolean,
  nullif(trim(s.pet_friendly), '')::boolean,
  nullif(trim(s.step_free_access), '')::boolean,
  nullif(trim(s.seating_note), ''),
  nullif(trim(s.pet_policy_note), ''),
  nullif(trim(s.accessibility_note), ''),
  coalesce(nullif(trim(s.facilities_source_origin), ''), 'curator_verified'),
  nullif(trim(s.last_verified_at), '')::timestamptz
from staging_bandra_cafes s
join public.cafes c on c.slug = lower(trim(s.slug))
where nullif(trim(s.slug), '') is not null
on conflict (cafe_id) do nothing;

-- ----------------------------------------------------------------------------
-- 7. PROVENANCE & GOOGLE PLACE ID (`public.cafe_sources`)
--    Respects cafe_sources_google_id_check and remains idempotent across runs.
-- ----------------------------------------------------------------------------

update public.cafe_sources cs
set
  google_place_id = case
    when trim(s.source_type) = 'google_places'
    then coalesce(nullif(trim(s.google_place_id), ''), cs.google_place_id)
    else null
  end,
  source_url = coalesce(nullif(trim(s.source_url), ''), cs.source_url),
  source_fields = case
    when nullif(trim(s.source_fields), '') is not null
    then array_remove(string_to_array(trim(s.source_fields), '|'), '')
    else cs.source_fields
  end,
  attribution_required = coalesce(
    nullif(trim(s.attribution_required), '')::boolean,
    cs.attribution_required
  ),
  attribution_label = coalesce(
    nullif(trim(s.attribution_label), ''),
    cs.attribution_label
  ),
  last_verified_at = coalesce(
    nullif(trim(s.last_verified_at), '')::timestamptz,
    cs.last_verified_at
  )
from staging_bandra_cafes s
join public.cafes c on c.slug = lower(trim(s.slug))
where cs.cafe_id = c.id
  and nullif(trim(s.source_type), '') is not null
  and cs.source_type = trim(s.source_type)
  and (
    (c.is_verified = false and c.is_published = false)
    or coalesce(nullif(trim(s.is_verified), '')::boolean, false) = true
  );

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
  c.id as cafe_id,
  trim(s.source_type) as source_type,
  case
    when trim(s.source_type) = 'google_places' then nullif(trim(s.google_place_id), '')
    else null
  end as google_place_id,
  nullif(trim(s.source_url), '') as source_url,
  coalesce(
    array_remove(string_to_array(nullif(trim(s.source_fields), ''), '|'), ''),
    '{}'::text[]
  ) as source_fields,
  coalesce(nullif(trim(s.attribution_required), '')::boolean, false) as attribution_required,
  nullif(trim(s.attribution_label), '') as attribution_label,
  coalesce(nullif(trim(s.last_verified_at), '')::timestamptz, now()) as last_verified_at
from staging_bandra_cafes s
join public.cafes c on c.slug = lower(trim(s.slug))
where nullif(trim(s.source_type), '') is not null
  and (
    (c.is_verified = false and c.is_published = false)
    or coalesce(nullif(trim(s.is_verified), '')::boolean, false) = true
  )
  and not exists (
    select 1
    from public.cafe_sources cs
    where cs.cafe_id = c.id
      and cs.source_type = trim(s.source_type)
  );

-- ----------------------------------------------------------------------------
-- 8. MENUS & MENU ITEMS (`public.cafe_menus`, `public.cafe_menu_items`)
--    Preserves existing prices/notes/availability when CSV cells are blank.
--    An unverified import NEVER overwrites verified/published cafe menus or
--    manually verified menus (`last_verified_at` set or curator/owner origin).
-- ----------------------------------------------------------------------------

update public.cafe_menus m
set
  currency = coalesce(nullif(trim(sm.currency), ''), m.currency),
  source_origin = case
    when m.source_origin in ('curator_verified', 'owner_submitted')
     and coalesce(nullif(trim(sm.source_origin), ''), 'official_menu') = 'official_menu'
    then m.source_origin
    else coalesce(nullif(trim(sm.source_origin), ''), m.source_origin)
  end,
  source_attribution = coalesce(nullif(trim(sm.source_attribution), ''), m.source_attribution),
  last_verified_at = coalesce(nullif(trim(sm.menu_last_verified_at), '')::timestamptz, m.last_verified_at),
  is_active = coalesce(nullif(trim(sm.menu_is_active), '')::boolean, m.is_active)
from (
  select distinct on (lower(trim(cafe_slug)), coalesce(nullif(trim(menu_title), ''), 'Main Menu'))
    cafe_slug,
    coalesce(nullif(trim(menu_title), ''), 'Main Menu') as resolved_title,
    currency,
    source_origin,
    source_attribution,
    menu_last_verified_at,
    menu_is_active
  from staging_bandra_cafe_menus
  where nullif(trim(cafe_slug), '') is not null
) sm
join public.cafes c on c.slug = lower(trim(sm.cafe_slug))
left join staging_bandra_cafes s on lower(trim(s.slug)) = c.slug
where m.cafe_id = c.id
  and m.title = sm.resolved_title
  and (
    (
      c.is_verified = false
      and c.is_published = false
      and m.last_verified_at is null
      and m.source_origin = 'official_menu'
    )
    or (
      nullif(trim(sm.menu_last_verified_at), '') is not null
      and (s.slug is null or coalesce(nullif(trim(s.is_verified), '')::boolean, false) = true)
    )
  );

insert into public.cafe_menus (
  cafe_id,
  title,
  currency,
  source_origin,
  source_attribution,
  last_verified_at,
  is_active
)
select
  c.id as cafe_id,
  sm.resolved_title as title,
  coalesce(nullif(trim(sm.currency), ''), 'INR') as currency,
  coalesce(nullif(trim(sm.source_origin), ''), 'curator_verified') as source_origin,
  nullif(trim(sm.source_attribution), '') as source_attribution,
  nullif(trim(sm.menu_last_verified_at), '')::timestamptz as last_verified_at,
  coalesce(nullif(trim(sm.menu_is_active), '')::boolean, true) as is_active
from (
  select distinct on (lower(trim(cafe_slug)), coalesce(nullif(trim(menu_title), ''), 'Main Menu'))
    cafe_slug,
    coalesce(nullif(trim(menu_title), ''), 'Main Menu') as resolved_title,
    currency,
    source_origin,
    source_attribution,
    menu_last_verified_at,
    menu_is_active
  from staging_bandra_cafe_menus
  where nullif(trim(cafe_slug), '') is not null
) sm
join public.cafes c on c.slug = lower(trim(sm.cafe_slug))
left join staging_bandra_cafes s on lower(trim(s.slug)) = c.slug
where (
    (c.is_verified = false and c.is_published = false)
    or (
      nullif(trim(sm.menu_last_verified_at), '') is not null
      and (s.slug is null or coalesce(nullif(trim(s.is_verified), '')::boolean, false) = true)
    )
  )
  and not exists (
    select 1
    from public.cafe_menus m
    where m.cafe_id = c.id
      and m.title = sm.resolved_title
  );

update public.cafe_menu_items mi
set
  price_inr = coalesce(nullif(trim(sm.price_inr), '')::integer, mi.price_inr),
  is_signature = coalesce(nullif(trim(sm.is_signature), '')::boolean, mi.is_signature),
  dietary_tags = case
    when nullif(trim(sm.dietary_tags), '') is not null
    then array_remove(string_to_array(trim(sm.dietary_tags), '|'), '')
    else mi.dietary_tags
  end,
  notes = coalesce(nullif(trim(sm.notes), ''), mi.notes),
  display_order = coalesce(nullif(trim(sm.display_order), '')::integer, mi.display_order),
  is_available = coalesce(nullif(trim(sm.is_available), '')::boolean, mi.is_available)
from staging_bandra_cafe_menus sm
join public.cafes c on c.slug = lower(trim(sm.cafe_slug))
left join staging_bandra_cafes s on lower(trim(s.slug)) = c.slug
join public.cafe_menus m
  on m.cafe_id = c.id
 and m.title = coalesce(nullif(trim(sm.menu_title), ''), 'Main Menu')
where mi.menu_id = m.id
  and nullif(trim(sm.item_name), '') is not null
  and nullif(trim(sm.category), '') is not null
  and mi.category = trim(sm.category)
  and mi.name = trim(sm.item_name)
  and (
    (
      c.is_verified = false
      and c.is_published = false
      and m.last_verified_at is null
      and m.source_origin = 'official_menu'
    )
    or (
      nullif(trim(sm.menu_last_verified_at), '') is not null
      and (s.slug is null or coalesce(nullif(trim(s.is_verified), '')::boolean, false) = true)
    )
  );

insert into public.cafe_menu_items (
  menu_id,
  name,
  category,
  price_inr,
  is_signature,
  dietary_tags,
  notes,
  display_order,
  is_available
)
select
  m.id as menu_id,
  trim(sm.item_name) as name,
  trim(sm.category) as category,
  nullif(trim(sm.price_inr), '')::integer as price_inr,
  coalesce(nullif(trim(sm.is_signature), '')::boolean, false) as is_signature,
  coalesce(
    array_remove(string_to_array(nullif(trim(sm.dietary_tags), ''), '|'), ''),
    '{}'::text[]
  ) as dietary_tags,
  nullif(trim(sm.notes), '') as notes,
  coalesce(nullif(trim(sm.display_order), '')::integer, 0) as display_order,
  coalesce(nullif(trim(sm.is_available), '')::boolean, true) as is_available
from staging_bandra_cafe_menus sm
join public.cafes c on c.slug = lower(trim(sm.cafe_slug))
left join staging_bandra_cafes s on lower(trim(s.slug)) = c.slug
join public.cafe_menus m
  on m.cafe_id = c.id
 and m.title = coalesce(nullif(trim(sm.menu_title), ''), 'Main Menu')
where nullif(trim(sm.item_name), '') is not null
  and nullif(trim(sm.category), '') is not null
  and (
    (
      c.is_verified = false
      and c.is_published = false
      and m.last_verified_at is null
      and m.source_origin = 'official_menu'
    )
    or (
      nullif(trim(sm.menu_last_verified_at), '') is not null
      and (s.slug is null or coalesce(nullif(trim(s.is_verified), '')::boolean, false) = true)
    )
  )
  and not exists (
    select 1
    from public.cafe_menu_items mi
    where mi.menu_id = m.id
      and mi.category = trim(sm.category)
      and mi.name = trim(sm.item_name)
  );

-- ----------------------------------------------------------------------------
-- 9. APPROVED CURATED / OWNER PHOTOS (`public.cafe_photos`)
--    Never stores Google photo URLs. Preserves existing approval/captions on
--    re-runs when blank; blank is_approved defaults to false on new inserts.
-- ----------------------------------------------------------------------------

update public.cafe_photos cp
set
  source_type = coalesce(nullif(trim(sp.source_type), ''), cp.source_type),
  caption = coalesce(nullif(trim(sp.caption), ''), cp.caption),
  attribution_text = coalesce(nullif(trim(sp.attribution_text), ''), cp.attribution_text),
  attribution_url = coalesce(nullif(trim(sp.attribution_url), ''), cp.attribution_url),
  display_order = coalesce(nullif(trim(sp.display_order), '')::integer, cp.display_order),
  is_cover = coalesce(nullif(trim(sp.is_cover), '')::boolean, cp.is_cover),
  is_approved = cp.is_approved or coalesce(nullif(trim(sp.is_approved), '')::boolean, false)
from staging_bandra_cafe_photos sp
join public.cafes c on c.slug = lower(trim(sp.cafe_slug))
left join staging_bandra_cafes s on lower(trim(s.slug)) = c.slug
where cp.cafe_id = c.id
  and nullif(trim(sp.storage_path), '') is not null
  and cp.storage_path = trim(sp.storage_path)
  and (
    (c.is_verified = false and c.is_published = false and cp.is_approved = false)
    or (s.slug is null or coalesce(nullif(trim(s.is_verified), '')::boolean, false) = true)
  );

insert into public.cafe_photos (
  cafe_id,
  source_type,
  storage_path,
  caption,
  attribution_text,
  attribution_url,
  display_order,
  is_cover,
  is_approved
)
select
  c.id as cafe_id,
  coalesce(nullif(trim(sp.source_type), ''), 'vibora_curated') as source_type,
  trim(sp.storage_path) as storage_path,
  nullif(trim(sp.caption), '') as caption,
  coalesce(nullif(trim(sp.attribution_text), ''), 'VIBORA Editorial') as attribution_text,
  nullif(trim(sp.attribution_url), '') as attribution_url,
  coalesce(nullif(trim(sp.display_order), '')::integer, 0) as display_order,
  coalesce(nullif(trim(sp.is_cover), '')::boolean, false) as is_cover,
  coalesce(nullif(trim(sp.is_approved), '')::boolean, false) as is_approved
from staging_bandra_cafe_photos sp
join public.cafes c on c.slug = lower(trim(sp.cafe_slug))
left join staging_bandra_cafes s on lower(trim(s.slug)) = c.slug
where nullif(trim(sp.storage_path), '') is not null
  and (
    (c.is_verified = false and c.is_published = false)
    or (s.slug is not null and coalesce(nullif(trim(s.is_verified), '')::boolean, false) = true)
  )
  and not exists (
    select 1
    from public.cafe_photos cp
    where cp.cafe_id = c.id
      and cp.storage_path = trim(sp.storage_path)
  );

commit;
