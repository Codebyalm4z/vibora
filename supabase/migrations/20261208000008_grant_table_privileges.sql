-- Milestone 3.2 (Migration 008): Explicit minimum-privilege table GRANTs for
-- anon and authenticated roles while keeping all RLS policies enabled and intact.
--
-- Fixes PostgreSQL 42501 ("permission denied for table ...") on public discovery
-- queries when default public schema privileges are restricted.
--
-- Security invariants preserved:
-- - RLS remains enabled on every table.
-- - public.cafe_sources (`google_place_id`) is NEVER granted to anon.
-- - public.profiles, public.saved_cafes, and write privileges remain restricted
--   to authenticated users under owner-scoped RLS & immutability triggers.

set local search_path = public, extensions;

grant usage on schema public to anon, authenticated;

-- Public read-only discovery tables (RLS enforces is_active / is_published /
-- is_approved / is_flagged filtering automatically for anon & authenticated).
grant select on table
  public.stations,
  public.neighbourhoods,
  public.discovery_collections,
  public.cafes,
  public.cafe_station_links,
  public.cafe_collection_links,
  public.cafe_photos,
  public.cafe_menus,
  public.cafe_menu_items,
  public.cafe_facilities,
  public.cafe_reviews
to anon, authenticated;

-- Authenticated user-owned data & moderated contributions (owner/trigger RLS).
grant select, insert, update on table public.profiles to authenticated;
grant select, insert, delete on table public.saved_cafes to authenticated;
grant insert, update, delete on table public.cafe_reviews to authenticated;
grant insert, delete on table public.cafe_photos to authenticated;
