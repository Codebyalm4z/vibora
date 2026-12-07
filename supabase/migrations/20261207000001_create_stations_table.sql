-- Milestone 0 foundational schema: independent Mumbai railway stations.
-- Stations are never grouped into Western, Central, or Harbour categories.
-- No fake coordinates, distances, or cafe listings are seeded here.

create extension if not exists pgcrypto;

create table if not exists public.stations (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  slug text not null unique,
  city text not null default 'Mumbai',
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.stations enable row level security;

create policy "Stations are publicly readable when active"
  on public.stations
  for select
  to anon, authenticated
  using (is_active = true);
