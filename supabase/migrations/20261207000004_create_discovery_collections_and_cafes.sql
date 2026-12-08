-- Milestone 3.1 (Migration 004): Core discovery collections, cafes, station links,
-- photos, menus, facilities, provenance sources, saved cafes, and VIBORA user reviews.
--
-- Google Places Policy Compliance:
-- - Google Place IDs are isolated in public.cafe_sources (`google_place_id`).
-- - No permanent Google photo or Google review warehousing tables are created.

set local search_path = public, extensions;

create table if not exists public.discovery_collections (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  slug text not null unique,
  eyebrow text not null,
  tagline text not null,
  editorial_note text not null,
  surface_hex text not null,
  accent_hex text not null,
  treatment text not null
    constraint discovery_collections_treatment_check
    check (treatment in ('editorial_hero', 'mood_tint', 'budget_bracket', 'craft_spotlight')),
  priority_order integer not null default 99 check (priority_order > 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_discovery_collections_priority
  on public.discovery_collections (is_active, priority_order);

drop trigger if exists trg_discovery_collections_updated_at on public.discovery_collections;
create trigger trg_discovery_collections_updated_at
  before update on public.discovery_collections
  for each row
  execute function public.set_updated_at();

create table if not exists public.cafes (
  id uuid primary key default gen_random_uuid(),
  primary_neighbourhood_id uuid references public.neighbourhoods(id) on delete set null,
  name text not null,
  slug text not null unique,
  cafe_type text not null default 'neighbourhood_cafe'
    constraint cafes_type_check
    check (cafe_type in ('independent_roastery', 'neighbourhood_cafe', 'bakery_patisserie', 'all_day_cafe')),
  budget_bracket text
    constraint cafes_budget_check
    check (budget_bracket is null or budget_bracket in ('under_300', 'under_500', 'premium')),
  food_categories text[] not null default '{}'::text[]
    constraint cafes_food_categories_check
    check (food_categories <@ array['coffee', 'matcha', 'cold_brew', 'desserts', 'brunch', 'breakfast']::text[]),
  editorial_summary text not null default '',
  description text not null default '',
  why_people_love_it text not null default '',
  best_suited_for text[] not null default '{}'::text[],
  things_to_know text[] not null default '{}'::text[],
  verified_address text,
  city text not null default 'Mumbai'
    constraint cafes_mmr_city_check
    check (city in ('Mumbai', 'Thane', 'Navi Mumbai', 'Palghar', 'Raigad')),
  municipality text not null default 'BMC (Mumbai)',
  location geography(Point, 4326),
  price_level smallint check (price_level is null or price_level between 1 and 4),
  opening_hours_json jsonb,
  vibora_rating_avg numeric(2,1) not null default 0.0
    check (vibora_rating_avg >= 0.0 and vibora_rating_avg <= 5.0),
  vibora_review_count integer not null default 0 check (vibora_review_count >= 0),
  official_website_url text,
  is_published boolean not null default false,
  is_verified boolean not null default false,
  is_featured boolean not null default false,
  is_active boolean not null default true,
  last_verified_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_cafes_published_active
  on public.cafes (is_published, is_active, is_featured);
create index if not exists idx_cafes_budget_active
  on public.cafes (budget_bracket, is_published, is_active);
create index if not exists idx_cafes_food_categories
  on public.cafes using gin (food_categories);
create index if not exists idx_cafes_name_trgm
  on public.cafes using gin (name gin_trgm_ops);
create index if not exists idx_cafes_location
  on public.cafes using gist (location);

drop trigger if exists trg_cafes_updated_at on public.cafes;
create trigger trg_cafes_updated_at
  before update on public.cafes
  for each row
  execute function public.set_updated_at();

-- Many-to-many links allowing a cafe to connect to multiple Mumbai railway stations.
create table if not exists public.cafe_station_links (
  cafe_id uuid not null references public.cafes(id) on delete cascade,
  station_id uuid not null references public.stations(id) on delete cascade,
  is_primary boolean not null default false,
  walking_minutes_verified integer check (walking_minutes_verified is null or walking_minutes_verified > 0),
  distance_meters_verified integer check (distance_meters_verified is null or distance_meters_verified > 0),
  created_at timestamptz not null default now(),
  primary key (cafe_id, station_id)
);

create index if not exists idx_cafe_station_links_station
  on public.cafe_station_links (station_id, is_primary);

-- Many-to-many links associating cafes with the 20 curated discovery collections.
create table if not exists public.cafe_collection_links (
  cafe_id uuid not null references public.cafes(id) on delete cascade,
  collection_id uuid not null references public.discovery_collections(id) on delete cascade,
  curator_note text,
  display_order integer not null default 0,
  created_at timestamptz not null default now(),
  primary key (cafe_id, collection_id)
);

create index if not exists idx_cafe_collection_links_collection
  on public.cafe_collection_links (collection_id, display_order);

-- Original / curated / community cafe photos stored in Supabase Storage.
-- Never stores permanent Google Places photos.
create table if not exists public.cafe_photos (
  id uuid primary key default gen_random_uuid(),
  cafe_id uuid not null references public.cafes(id) on delete cascade,
  uploaded_by uuid references public.profiles(id) on delete set null,
  source_type text not null default 'vibora_curated'
    constraint cafe_photos_source_type_check
    check (source_type in ('vibora_curated', 'community_upload', 'owner_verified')),
  storage_path text not null,
  caption text,
  attribution_text text not null default 'VIBORA Editorial',
  attribution_url text,
  display_order integer not null default 0,
  is_cover boolean not null default false,
  is_approved boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_cafe_photos_cafe_order
  on public.cafe_photos (cafe_id, is_approved, display_order);

drop trigger if exists trg_cafe_photos_updated_at on public.cafe_photos;
create trigger trg_cafe_photos_updated_at
  before update on public.cafe_photos
  for each row
  execute function public.set_updated_at();

create table if not exists public.cafe_menus (
  id uuid primary key default gen_random_uuid(),
  cafe_id uuid not null references public.cafes(id) on delete cascade,
  title text not null default 'Main Menu',
  currency text not null default 'INR',
  source_origin text not null default 'curator_verified'
    constraint cafe_menus_source_origin_check
    check (source_origin in ('curator_verified', 'owner_submitted', 'official_menu')),
  source_attribution text,
  last_verified_at timestamptz,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_cafe_menus_cafe_id
  on public.cafe_menus (cafe_id, is_active);

drop trigger if exists trg_cafe_menus_updated_at on public.cafe_menus;
create trigger trg_cafe_menus_updated_at
  before update on public.cafe_menus
  for each row
  execute function public.set_updated_at();

create table if not exists public.cafe_menu_items (
  id uuid primary key default gen_random_uuid(),
  menu_id uuid not null references public.cafe_menus(id) on delete cascade,
  name text not null,
  category text not null,
  price_inr integer check (price_inr is null or price_inr >= 0),
  is_signature boolean not null default false,
  dietary_tags text[] not null default '{}'::text[],
  notes text,
  display_order integer not null default 0,
  is_available boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_cafe_menu_items_menu_category
  on public.cafe_menu_items (menu_id, category, display_order);

drop trigger if exists trg_cafe_menu_items_updated_at on public.cafe_menu_items;
create trigger trg_cafe_menu_items_updated_at
  before update on public.cafe_menu_items
  for each row
  execute function public.set_updated_at();

create table if not exists public.cafe_facilities (
  cafe_id uuid primary key references public.cafes(id) on delete cascade,
  has_wifi boolean,
  has_charging_points boolean,
  work_friendly_seating boolean,
  quiet_seating boolean,
  outdoor_seating boolean,
  pet_friendly boolean,
  step_free_access boolean,
  pet_policy_note text,
  accessibility_note text,
  seating_note text,
  source_origin text not null default 'curator_verified',
  last_verified_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

drop trigger if exists trg_cafe_facilities_updated_at on public.cafe_facilities;
create trigger trg_cafe_facilities_updated_at
  before update on public.cafe_facilities
  for each row
  execute function public.set_updated_at();

-- Provenance, Google Place ID isolation, and attribution tracking.
create table if not exists public.cafe_sources (
  id uuid primary key default gen_random_uuid(),
  cafe_id uuid not null references public.cafes(id) on delete cascade,
  source_type text not null
    constraint cafe_sources_type_check
    check (source_type in ('vibora_editorial', 'google_places', 'official_website', 'curator_visit', 'owner_submission')),
  google_place_id text unique,
  source_url text,
  source_fields text[] not null default '{}'::text[],
  attribution_required boolean not null default false,
  attribution_label text,
  last_verified_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint cafe_sources_google_id_check check (
    (source_type = 'google_places' and google_place_id is not null)
    or source_type <> 'google_places'
  )
);

create index if not exists idx_cafe_sources_cafe_id
  on public.cafe_sources (cafe_id, source_type);

drop trigger if exists trg_cafe_sources_updated_at on public.cafe_sources;
create trigger trg_cafe_sources_updated_at
  before update on public.cafe_sources
  for each row
  execute function public.set_updated_at();

create table if not exists public.saved_cafes (
  user_id uuid not null references auth.users(id) on delete cascade,
  cafe_id uuid not null references public.cafes(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, cafe_id)
);

create index if not exists idx_saved_cafes_user_created
  on public.saved_cafes (user_id, created_at desc);

-- Original VIBORA community reviews only (never warehouses Google reviews).
create table if not exists public.cafe_reviews (
  id uuid primary key default gen_random_uuid(),
  cafe_id uuid not null references public.cafes(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  rating smallint not null check (rating between 1 and 5),
  title text,
  body text not null check (char_length(trim(body)) >= 10),
  visit_mood text,
  is_flagged boolean not null default false,
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint cafe_reviews_one_per_user_cafe unique (cafe_id, user_id)
);

create index if not exists idx_cafe_reviews_cafe_created
  on public.cafe_reviews (cafe_id, is_published, is_flagged, created_at desc);
create index if not exists idx_cafe_reviews_user_id
  on public.cafe_reviews (user_id);

drop trigger if exists trg_cafe_reviews_updated_at on public.cafe_reviews;
create trigger trg_cafe_reviews_updated_at
  before update on public.cafe_reviews
  for each row
  execute function public.set_updated_at();

-- Keep cafes.vibora_rating_avg and vibora_review_count synchronized from VIBORA reviews.
create or replace function public.refresh_cafe_review_stats()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  target_cafe_id uuid;
begin
  target_cafe_id := coalesce(new.cafe_id, old.cafe_id);

  update public.cafes c
  set
    vibora_rating_avg = coalesce((
      select round(avg(r.rating)::numeric, 1)
      from public.cafe_reviews r
      where r.cafe_id = target_cafe_id
        and r.is_published = true
        and r.is_flagged = false
    ), 0.0),
    vibora_review_count = (
      select count(*)::integer
      from public.cafe_reviews r
      where r.cafe_id = target_cafe_id
        and r.is_published = true
        and r.is_flagged = false
    )
  where c.id = target_cafe_id;

  return coalesce(new, old);
end;
$$;

drop trigger if exists trg_cafe_reviews_stats on public.cafe_reviews;
create trigger trg_cafe_reviews_stats
  after insert or update or delete on public.cafe_reviews
  for each row
  execute function public.refresh_cafe_review_stats();
