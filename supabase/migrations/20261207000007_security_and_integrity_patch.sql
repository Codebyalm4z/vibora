-- Milestone 3.1 (Migration 007): SQL Security & Integrity Patch.
--
-- Applies:
-- 1. Community photo moderation defaults & strict non-admin upload constraints.
-- 2. Google Place ID isolation & tightened cafe_sources_google_id_check constraint.
-- 3. PostGIS find_nearby_cafes validation (NULL/NaN/bounds/radius/limit) & schema-agnostic search_path.
-- 4. Review immutability trigger & dual OLD/NEW cafe_id review stats refresh.
-- 5. Profile privacy: remove anonymous table read, expose minimal public_profiles view.

set local search_path = public, extensions;

-- ============================================================================
-- 1. COMMUNITY PHOTO APPROVAL
-- ============================================================================

alter table public.cafe_photos
  alter column is_approved set default false;

drop policy if exists "Authenticated users upload own community photos" on public.cafe_photos;
create policy "Authenticated users upload own community photos"
  on public.cafe_photos for insert
  to authenticated
  with check (
    auth.uid() = uploaded_by
    and source_type = 'community_upload'
    and is_approved = false
  );

create or replace function public.enforce_cafe_photo_moderation()
returns trigger
language plpgsql
security definer
set search_path = public, auth
as $$
begin
  if coalesce(auth.role(), '') = 'service_role' or public.is_admin() then
    return new;
  end if;

  if tg_op = 'INSERT' then
    if new.source_type <> 'community_upload'
       or new.uploaded_by is distinct from auth.uid()
       or new.is_approved is distinct from false then
      raise exception 'Community photo uploads must be unapproved and owned by the uploader.';
    end if;
    return new;
  end if;

  if tg_op = 'UPDATE' then
    if new.is_approved is distinct from old.is_approved
       or new.source_type is distinct from old.source_type
       or new.uploaded_by is distinct from old.uploaded_by
       or new.cafe_id is distinct from old.cafe_id then
      raise exception 'Only administrators may approve or reassign cafe photos.';
    end if;
    return new;
  end if;

  return new;
end;
$$;

drop trigger if exists trg_cafe_photos_moderation on public.cafe_photos;
create trigger trg_cafe_photos_moderation
  before insert or update on public.cafe_photos
  for each row
  execute function public.enforce_cafe_photo_moderation();

-- ============================================================================
-- 2. GOOGLE PLACE ID SECURITY & ATTRIBUTION VIEW
-- ============================================================================

alter table public.cafe_sources
  drop constraint if exists cafe_sources_google_id_check;

alter table public.cafe_sources
  add constraint cafe_sources_google_id_check check (
    (
      source_type = 'google_places'
      and google_place_id is not null
      and char_length(trim(google_place_id)) > 0
    )
    or (
      source_type <> 'google_places'
      and google_place_id is null
    )
  );

drop policy if exists "Sources for published cafes are readable" on public.cafe_sources;
drop policy if exists "Admins manage cafe sources" on public.cafe_sources;
create policy "Admins manage cafe sources"
  on public.cafe_sources for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- Public attribution view exposing ONLY safe attribution labels (never google_place_id).
create or replace view public.public_cafe_attributions
with (security_invoker = false)
as
select
  cs.id,
  cs.cafe_id,
  cs.source_type,
  cs.attribution_required,
  cs.attribution_label,
  cs.last_verified_at
from public.cafe_sources cs
join public.cafes c on c.id = cs.cafe_id
where c.is_published = true
  and c.is_active = true
  and cs.attribution_required = true;

revoke all on public.public_cafe_attributions from public;
grant select on public.public_cafe_attributions to anon, authenticated;

-- ============================================================================
-- 3. NEARBY RPC VALIDATION & MMR COORDINATE CONSTRAINTS
-- ============================================================================

do $$
begin
  if not exists (
    select 1 from pg_constraint where conname = 'stations_mmr_location_bounds_check'
  ) then
    alter table public.stations
      add constraint stations_mmr_location_bounds_check
      check (
        location is null
        or (
          ST_Y(location::geometry) between 18.85 and 19.55
          and ST_X(location::geometry) between 72.70 and 73.25
        )
      );
  end if;

  if not exists (
    select 1 from pg_constraint where conname = 'cafes_mmr_location_bounds_check'
  ) then
    alter table public.cafes
      add constraint cafes_mmr_location_bounds_check
      check (
        location is null
        or (
          ST_Y(location::geometry) between 18.85 and 19.55
          and ST_X(location::geometry) between 72.70 and 73.25
        )
      );
  end if;
end;
$$;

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
language plpgsql
stable
security invoker
set search_path = public, extensions
as $$
declare
  effective_radius integer;
  effective_limit integer;
  user_point geography;
begin
  -- Reject NULL, NaN, Infinity, or out-of-MMR user coordinates cleanly.
  if user_lat is null
     or user_lng is null
     or user_lat = 'NaN'::double precision
     or user_lng = 'NaN'::double precision
     or user_lat = 'Infinity'::double precision
     or user_lat = '-Infinity'::double precision
     or user_lng = 'Infinity'::double precision
     or user_lng = '-Infinity'::double precision
     or user_lat < 18.85
     or user_lat > 19.55
     or user_lng < 72.70
     or user_lng > 73.25 then
    return;
  end if;

  effective_radius := least(greatest(coalesce(radius_meters, 3000), 500), 15000);
  effective_limit := least(greatest(coalesce(max_results, 30), 1), 100);
  user_point := ST_SetSRID(ST_MakePoint(user_lng, user_lat), 4326)::geography;

  return query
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
      (ST_Distance(c.location, user_point) / 1000.0)::numeric,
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
  left join public.cafe_station_links csl on csl.cafe_id = c.id
  left join public.stations s on s.id = csl.station_id and s.is_active = true
  where c.is_published = true
    and c.is_active = true
    and c.location is not null
    and ST_Y(c.location::geometry) between 18.85 and 19.55
    and ST_X(c.location::geometry) between 72.70 and 73.25
    and ST_DWithin(c.location, user_point, effective_radius)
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
  group by c.id
  order by distance_km asc, c.vibora_rating_avg desc
  limit effective_limit;
end;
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

-- ============================================================================
-- 4. REVIEW MODERATION SECURITY, IMMUTABILITY & DUAL OLD/NEW STATS REFRESH
-- ============================================================================

drop policy if exists "Users create own review on published cafes" on public.cafe_reviews;
create policy "Users create own review on published cafes"
  on public.cafe_reviews for insert
  to authenticated
  with check (
    auth.uid() = user_id
    and is_published = true
    and is_flagged = false
    and exists (
      select 1 from public.cafes c
      where c.id = cafe_id
        and c.is_published = true
        and c.is_active = true
    )
  );

drop policy if exists "Users update own review" on public.cafe_reviews;
create policy "Users update own review"
  on public.cafe_reviews for update
  to authenticated
  using (auth.uid() = user_id and is_flagged = false and is_published = true)
  with check (auth.uid() = user_id and is_flagged = false and is_published = true);

create or replace function public.protect_review_immutability()
returns trigger
language plpgsql
security definer
set search_path = public, auth
as $$
begin
  if coalesce(auth.role(), '') = 'service_role' or public.is_admin() then
    return new;
  end if;

  if new.user_id is distinct from old.user_id then
    raise exception 'Review ownership cannot be reassigned.';
  end if;

  if new.cafe_id is distinct from old.cafe_id then
    raise exception 'Reviews cannot be moved to a different cafe.';
  end if;

  if new.is_published is distinct from old.is_published then
    raise exception 'Only administrators may modify review publication status.';
  end if;

  if new.is_flagged is distinct from old.is_flagged then
    raise exception 'Only administrators may modify review moderation flags.';
  end if;

  return new;
end;
$$;

drop trigger if exists trg_cafe_reviews_immutability on public.cafe_reviews;
create trigger trg_cafe_reviews_immutability
  before update on public.cafe_reviews
  for each row
  execute function public.protect_review_immutability();

create or replace function public.refresh_cafe_review_stats()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  affected_cafe_ids uuid[];
  cid uuid;
begin
  if tg_op = 'INSERT' then
    affected_cafe_ids := array[new.cafe_id];
  elsif tg_op = 'DELETE' then
    affected_cafe_ids := array[old.cafe_id];
  elsif tg_op = 'UPDATE' then
    if new.cafe_id is distinct from old.cafe_id then
      affected_cafe_ids := array[old.cafe_id, new.cafe_id];
    else
      affected_cafe_ids := array[new.cafe_id];
    end if;
  end if;

  foreach cid in array affected_cafe_ids loop
    if cid is not null then
      update public.cafes c
      set
        vibora_rating_avg = coalesce((
          select round(avg(r.rating)::numeric, 1)
          from public.cafe_reviews r
          where r.cafe_id = cid
            and r.is_published = true
            and r.is_flagged = false
        ), 0.0),
        vibora_review_count = (
          select count(*)::integer
          from public.cafe_reviews r
          where r.cafe_id = cid
            and r.is_published = true
            and r.is_flagged = false
        )
      where c.id = cid;
    end if;
  end loop;

  return coalesce(new, old);
end;
$$;

-- ============================================================================
-- 5. PROFILE PRIVACY & EXPLICIT PUBLIC OPT-IN
-- ============================================================================

alter table public.profiles
  add column if not exists is_public boolean not null default false;

drop policy if exists "Public can read basic profiles" on public.profiles;
drop policy if exists "Users read own profile" on public.profiles;
create policy "Users read own profile"
  on public.profiles for select
  to authenticated
  using (auth.uid() = id);

-- Privacy-safe public profile display view:
-- returns ONLY explicitly opted-in profiles (`is_public = true`) and hides
-- role, home_station_id, bio, is_public, and timestamps.
create or replace view public.public_profiles
with (security_invoker = false)
as
select
  p.id,
  p.username,
  p.display_name,
  p.avatar_storage_path
from public.profiles p
where p.is_public = true;

revoke all on public.public_profiles from public;
grant select on public.public_profiles to anon, authenticated;
