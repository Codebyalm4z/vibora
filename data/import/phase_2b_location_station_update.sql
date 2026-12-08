-- VIBORA — Phase 2B: Controlled Bandra Location & Station Link Update
--
-- Scope (strictly limited):
--   1. Set verified location (Plus Code 7JFJ3R3G+JMX) on public.cafes for 'veronicas-bandra'.
--   2. Add secondary station link ('khar-road', is_primary = false) for 'araku-coffee-bandra'.
--
-- Safety guarantees:
--   - Single atomic transaction (rolls back completely on any precondition/postcondition error).
--   - Does NOT touch Bombay Brioche, Subko Mary Lodge, or Subko Mini at Art & Charlie.
--   - Does NOT change is_verified, is_published, is_active, or any editorial fields.
--   - Preserves ARAKU's existing coordinates (19.063621, 72.8294407) and primary 'bandra' link.
--   - Leaves walking_minutes_verified and distance_meters_verified NULL.
--
-- Usage (from C:\Dev\Vibora as postgres role):
--   psql "$env:SUPABASE_DB_URL" -v ON_ERROR_STOP=1 -f data/import/phase_2b_location_station_update.sql

begin;

set local search_path = public, extensions;

-- ----------------------------------------------------------------------------
-- 1. PRECONDITION GUARDS (Fail fast before any write)
-- ----------------------------------------------------------------------------

do $$
declare
  v_lat double precision;
  v_lng double precision;
begin
  -- Verify Veronica's Bandra exists, is still unverified/unpublished, and has NULL location (or exact target).
  if (select count(*) from public.cafes where slug = 'veronicas-bandra') <> 1 then
    raise exception 'Precondition failed: cafe veronicas-bandra missing or duplicated.';
  end if;

  if not exists (
    select 1
    from public.cafes
    where slug = 'veronicas-bandra'
      and is_verified = false
      and is_published = false
      and is_active = true
      and (
        location is null
        or (
          round(ST_Y(location::geometry)::numeric, 7) = 19.0541125
          and round(ST_X(location::geometry)::numeric, 7) = 72.8267344
        )
      )
  ) then
    raise exception 'Precondition failed: veronicas-bandra state or existing location differs from expected preflight.';
  end if;

  -- Verify ARAKU Coffee Bandra exists, is unverified/unpublished, and retains confirmed coordinates.
  if (select count(*) from public.cafes where slug = 'araku-coffee-bandra') <> 1 then
    raise exception 'Precondition failed: cafe araku-coffee-bandra missing or duplicated.';
  end if;

  select ST_Y(location::geometry), ST_X(location::geometry)
    into v_lat, v_lng
  from public.cafes
  where slug = 'araku-coffee-bandra'
    and is_verified = false
    and is_published = false
    and is_active = true;

  if v_lat is null or v_lng is null
     or round(v_lat::numeric, 6) <> 19.063621
     or round(v_lng::numeric, 7) <> 72.8294407 then
    raise exception 'Precondition failed: araku-coffee-bandra coordinates/state do not match preflight (got %, %).', v_lat, v_lng;
  end if;

  -- Verify confirmed Khar Road station UUID and active status.
  if not exists (
    select 1
    from public.stations
    where id = '25ef6cef-e537-4fb7-96fc-4aed449b497d'::uuid
      and slug = 'khar-road'
      and is_active = true
  ) then
    raise exception 'Precondition failed: station khar-road (25ef6cef-e537-4fb7-96fc-4aed449b497d) missing or inactive.';
  end if;

  -- Verify ARAKU already has its primary Bandra link preserved.
  if not exists (
    select 1
    from public.cafe_station_links csl
    join public.cafes c on c.id = csl.cafe_id
    join public.stations st on st.id = csl.station_id
    where c.slug = 'araku-coffee-bandra'
      and st.slug = 'bandra'
      and csl.is_primary = true
  ) then
    raise exception 'Precondition failed: araku-coffee-bandra missing primary bandra link.';
  end if;
end;
$$;

-- ----------------------------------------------------------------------------
-- 2. UPDATE VERONICA'S BANDRA VERIFIED LOCATION ONLY
--    PostGIS geography(Point, 4326) expects ST_MakePoint(longitude, latitude).
-- ----------------------------------------------------------------------------

update public.cafes
set
  location = ST_SetSRID(
    ST_MakePoint(72.8267344::double precision, 19.0541125::double precision),
    4326
  )::geography
where slug = 'veronicas-bandra'
  and is_verified = false
  and is_published = false;

-- ----------------------------------------------------------------------------
-- 3. INSERT ARAKU COFFEE BANDRA -> KHAR ROAD SECONDARY STATION LINK
--    Idempotent via ON CONFLICT DO NOTHING; walking metrics stay NULL.
-- ----------------------------------------------------------------------------

insert into public.cafe_station_links (
  cafe_id,
  station_id,
  is_primary,
  walking_minutes_verified,
  distance_meters_verified
)
select
  c.id,
  st.id,
  false,
  null,
  null
from public.cafes c
join public.stations st
  on st.id = '25ef6cef-e537-4fb7-96fc-4aed449b497d'::uuid
 and st.slug = 'khar-road'
 and st.is_active = true
where c.slug = 'araku-coffee-bandra'
on conflict (cafe_id, station_id) do nothing;

-- ----------------------------------------------------------------------------
-- 4. IN-TRANSACTION POSTCONDITION GUARDS (Abort & rollback if anything drifted)
-- ----------------------------------------------------------------------------

do $$
begin
  -- Confirm Veronica's updated coordinates and untouched flags.
  if not exists (
    select 1
    from public.cafes
    where slug = 'veronicas-bandra'
      and location is not null
      and round(ST_Y(location::geometry)::numeric, 7) = 19.0541125
      and round(ST_X(location::geometry)::numeric, 7) = 72.8267344
      and is_verified = false
      and is_published = false
      and is_active = true
  ) then
    raise exception 'Postcondition failed: veronicas-bandra location or flags invalid after update.';
  end if;

  -- Confirm ARAKU preserved existing coords, primary Bandra link, and new Khar Road secondary link.
  if not exists (
    select 1
    from public.cafes
    where slug = 'araku-coffee-bandra'
      and round(ST_Y(location::geometry)::numeric, 6) = 19.063621
      and round(ST_X(location::geometry)::numeric, 7) = 72.8294407
      and is_verified = false
      and is_published = false
      and is_active = true
  ) then
    raise exception 'Postcondition failed: araku-coffee-bandra location or status unexpectedly changed.';
  end if;

  if not exists (
    select 1
    from public.cafe_station_links csl
    join public.cafes c on c.id = csl.cafe_id
    where c.slug = 'araku-coffee-bandra'
      and csl.station_id = '25ef6cef-e537-4fb7-96fc-4aed449b497d'::uuid
      and csl.is_primary = false
      and csl.walking_minutes_verified is null
      and csl.distance_meters_verified is null
  ) then
    raise exception 'Postcondition failed: khar-road secondary link invalid for araku-coffee-bandra.';
  end if;

  if (
    select count(*)
    from public.cafe_station_links csl
    join public.cafes c on c.id = csl.cafe_id
    where c.slug = 'araku-coffee-bandra'
  ) <> 2 then
    raise exception 'Postcondition failed: araku-coffee-bandra should have exactly 2 station links.';
  end if;

  -- Confirm the remaining 3 Bandra cafes remain completely untouched (NULL coords, unpublished/unverified, 1 primary link).
  if exists (
    select 1
    from public.cafes
    where slug in ('bombay-brioche-bandra', 'subko-mary-lodge-bandra', 'art-and-charlie-bandra')
      and (location is not null or is_verified <> false or is_published <> false)
  ) then
    raise exception 'Postcondition failed: untouched cafes were unexpectedly modified.';
  end if;
end;
$$;

commit;

-- ----------------------------------------------------------------------------
-- 5. READ-ONLY POSTCONDITION VERIFICATION QUERIES
-- ----------------------------------------------------------------------------

select
  slug,
  name,
  is_verified,
  is_published,
  is_active,
  round(ST_Y(location::geometry)::numeric, 7) as latitude,
  round(ST_X(location::geometry)::numeric, 7) as longitude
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
  st.slug as station_slug,
  st.id as station_id,
  csl.is_primary,
  csl.walking_minutes_verified,
  csl.distance_meters_verified
from public.cafe_station_links csl
join public.cafes c on c.id = csl.cafe_id
join public.stations st on st.id = csl.station_id
where c.slug in (
  'araku-coffee-bandra',
  'art-and-charlie-bandra',
  'bombay-brioche-bandra',
  'subko-mary-lodge-bandra',
  'veronicas-bandra'
)
order by c.slug, csl.is_primary desc, st.slug;

-- ----------------------------------------------------------------------------
-- 6. SAFE COMPENSATING ROLLBACK STRATEGY (Run ONLY if reverting Phase 2B later)
--    Never deletes pre-existing primary station links or ARAKU coordinates.
-- ----------------------------------------------------------------------------
-- begin;
--
-- -- Restore Veronica's Bandra location back to preflight NULL:
-- update public.cafes
-- set location = null
-- where slug = 'veronicas-bandra'
--   and round(ST_Y(location::geometry)::numeric, 7) = 19.0541125
--   and round(ST_X(location::geometry)::numeric, 7) = 72.8267344;
--
-- -- Remove ONLY the added Khar Road secondary link for ARAKU (preserves Bandra primary link):
-- delete from public.cafe_station_links csl
-- using public.cafes c
-- where csl.cafe_id = c.id
--   and c.slug = 'araku-coffee-bandra'
--   and csl.station_id = '25ef6cef-e537-4fb7-96fc-4aed449b497d'::uuid
--   and csl.is_primary = false;
--
-- commit;
