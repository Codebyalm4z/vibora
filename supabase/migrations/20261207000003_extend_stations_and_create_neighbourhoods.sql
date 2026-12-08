-- Milestone 3.1 (Migration 003): Extend existing stations table for Mumbai Suburban Railway
-- coverage (Western, Central, Harbour, Trans-Harbour) and create neighbourhoods table.
-- Preserves existing stations rows and columns created in 20261207000001_create_stations_table.sql.

set local search_path = public, extensions;

alter table public.stations
  add column if not exists municipality text not null default 'BMC (Mumbai)',
  add column if not exists corridors text[] not null default array['western']::text[],
  add column if not exists editorial_persona text not null default 'Mumbai Neighbourhood',
  add column if not exists tagline text not null default 'Independent station discovery zone.',
  add column if not exists introduction text not null default '',
  add column if not exists palette_json jsonb not null default '{}'::jsonb,
  add column if not exists research_status text not null default 'pending_dossier',
  add column if not exists location geography(Point, 4326),
  add column if not exists updated_at timestamptz not null default now();

-- Add table constraints safely only if absent.
do $$
begin
  if not exists (
    select 1 from pg_constraint where conname = 'stations_mmr_city_check'
  ) then
    alter table public.stations
      add constraint stations_mmr_city_check
      check (city in ('Mumbai', 'Thane', 'Navi Mumbai', 'Palghar', 'Raigad'));
  end if;

  if not exists (
    select 1 from pg_constraint where conname = 'stations_corridors_valid_check'
  ) then
    alter table public.stations
      add constraint stations_corridors_valid_check
      check (
        cardinality(corridors) >= 1
        and corridors <@ array['western', 'central', 'harbour', 'trans_harbour']::text[]
      );
  end if;

  if not exists (
    select 1 from pg_constraint where conname = 'stations_research_status_check'
  ) then
    alter table public.stations
      add constraint stations_research_status_check
      check (research_status in ('verified_editorial', 'pending_dossier'));
  end if;

  if not exists (
    select 1 from pg_constraint where conname = 'profiles_home_station_fk'
  ) then
    alter table public.profiles
      add constraint profiles_home_station_fk
      foreign key (home_station_id)
      references public.stations(id)
      on delete set null;
  end if;
end;
$$;

create index if not exists idx_stations_slug on public.stations (slug);
create index if not exists idx_stations_corridors on public.stations using gin (corridors);
create index if not exists idx_stations_active on public.stations (is_active);
create index if not exists idx_stations_location on public.stations using gist (location);

drop trigger if exists trg_stations_updated_at on public.stations;
create trigger trg_stations_updated_at
  before update on public.stations
  for each row
  execute function public.set_updated_at();

-- Rich source-verified neighbourhood storytelling dossiers linked to stations.
create table if not exists public.neighbourhoods (
  id uuid primary key default gen_random_uuid(),
  station_id uuid not null references public.stations(id) on delete cascade,
  name text not null,
  slug text not null unique,
  story_development text not null default '',
  story_culture text not null default '',
  story_architecture text not null default '',
  story_landmarks text not null default '',
  story_cafe_culture text not null default '',
  known_for text[] not null default '{}'::text[],
  facts_json jsonb not null default '[]'::jsonb,
  source_note text not null default '',
  last_verified_at timestamptz,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint neighbourhoods_station_unique unique (station_id),
  constraint neighbourhoods_known_for_check check (
    known_for <@ array[
      'architecture',
      'heritage',
      'street_culture',
      'food',
      'beaches',
      'art',
      'nightlife',
      'shopping',
      'independent_businesses',
      'nature'
    ]::text[]
  ),
  constraint neighbourhoods_facts_is_array check (jsonb_typeof(facts_json) = 'array')
);

create index if not exists idx_neighbourhoods_station_id on public.neighbourhoods (station_id);
create index if not exists idx_neighbourhoods_slug on public.neighbourhoods (slug);

drop trigger if exists trg_neighbourhoods_updated_at on public.neighbourhoods;
create trigger trg_neighbourhoods_updated_at
  before update on public.neighbourhoods
  for each row
  execute function public.set_updated_at();
