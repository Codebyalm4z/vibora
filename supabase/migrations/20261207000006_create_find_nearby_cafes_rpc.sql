-- Milestone 3.1 (Migration 006): PostGIS radius search RPC for Mumbai Metropolitan Region.
-- Uses `set search_path = public, extensions` and schema-agnostic PostGIS references
-- so it succeeds whether PostGIS is installed in `public` or `extensions`, and
-- executes cleanly before migration 007.

create or replace function public.find_nearby_cafes(
  user_lat double precision,
  user_lng double precision,
  radius_meters integer default 3000,
  max_results integer default 30,
  station_slug_filter text default null,
  collection_slug_filter text default null,
  budget_filter text default null
)
returns table (
  cafe_id uuid,
  name text,
  slug text,
  cafe_type text,
  budget_bracket text,
  editorial_summary text,
  verified_address text,
  city text,
  municipality text,
  latitude double precision,
  longitude double precision,
  distance_km double precision,
  vibora_rating_avg numeric(2,1),
  vibora_review_count integer,
  station_slugs text[],
  station_names text[]
)
language sql
stable
security invoker
set search_path = public, extensions
as $$
  with user_point as (
    select ST_SetSRID(
      ST_MakePoint(user_lng, user_lat),
      4326
    )::geography as geom
  )
  select
    c.id as cafe_id,
    c.name,
    c.slug,
    c.cafe_type,
    c.budget_bracket,
    c.editorial_summary,
    c.verified_address,
    c.city,
    c.municipality,
    ST_Y(c.location::geometry) as latitude,
    ST_X(c.location::geometry) as longitude,
    round(
      (ST_Distance(c.location, up.geom) / 1000.0)::numeric,
      2
    )::double precision as distance_km,
    c.vibora_rating_avg,
    c.vibora_review_count,
    coalesce(
      array_agg(distinct s.slug) filter (where s.slug is not null),
      '{}'::text[]
    ) as station_slugs,
    coalesce(
      array_agg(distinct s.name) filter (where s.name is not null),
      '{}'::text[]
    ) as station_names
  from public.cafes c
  cross join user_point up
  left join public.cafe_station_links csl on csl.cafe_id = c.id
  left join public.stations s on s.id = csl.station_id and s.is_active = true
  where c.is_published = true
    and c.is_active = true
    and c.location is not null
    -- Guardrail: restrict radius queries to Mumbai Metropolitan Region bounds.
    and user_lat between 18.85 and 19.55
    and user_lng between 72.70 and 73.25
    and radius_meters between 500 and 15000
    and ST_DWithin(c.location, up.geom, radius_meters)
    and (
      budget_filter is null
      or c.budget_bracket = budget_filter
    )
    and (
      station_slug_filter is null
      or exists (
        select 1
        from public.cafe_station_links csl2
        join public.stations s2 on s2.id = csl2.station_id
        where csl2.cafe_id = c.id
          and s2.slug = station_slug_filter
      )
    )
    and (
      collection_slug_filter is null
      or exists (
        select 1
        from public.cafe_collection_links ccl
        join public.discovery_collections dc on dc.id = ccl.collection_id
        where ccl.cafe_id = c.id
          and dc.slug = collection_slug_filter
      )
    )
  group by c.id, up.geom
  order by distance_km asc, c.vibora_rating_avg desc
  limit least(greatest(max_results, 1), 100);
$$;

grant execute on function public.find_nearby_cafes(
  double precision,
  double precision,
  integer,
  integer,
  text,
  text,
  text
) to anon, authenticated;
