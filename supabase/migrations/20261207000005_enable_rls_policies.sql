-- Milestone 3.1 (Migration 005): Comprehensive Row Level Security (RLS) policies.
--
-- Security Model:
-- - Public (anon & authenticated): read-only access to active/published curated data.
-- - Admins (`public.is_admin()`): full CRUD on curated editorial & venue tables.
-- - Authenticated members: full control only over their own saved_cafes, cafe_reviews,
--   community photo uploads, and profile fields (role protected by trigger).

-- Enable RLS across all tables.
alter table public.profiles enable row level security;
alter table public.stations enable row level security;
alter table public.neighbourhoods enable row level security;
alter table public.discovery_collections enable row level security;
alter table public.cafes enable row level security;
alter table public.cafe_station_links enable row level security;
alter table public.cafe_collection_links enable row level security;
alter table public.cafe_photos enable row level security;
alter table public.cafe_menus enable row level security;
alter table public.cafe_menu_items enable row level security;
alter table public.cafe_facilities enable row level security;
alter table public.cafe_sources enable row level security;
alter table public.saved_cafes enable row level security;
alter table public.cafe_reviews enable row level security;

-- 1. PROFILES
drop policy if exists "Public can read basic profiles" on public.profiles;
create policy "Public can read basic profiles"
  on public.profiles for select
  to anon, authenticated
  using (true);

drop policy if exists "Users can insert own profile" on public.profiles;
create policy "Users can insert own profile"
  on public.profiles for insert
  to authenticated
  with check (auth.uid() = id and role = 'member');

drop policy if exists "Users can update own profile" on public.profiles;
create policy "Users can update own profile"
  on public.profiles for update
  to authenticated
  using (auth.uid() = id)
  with check (auth.uid() = id);

drop policy if exists "Admins manage all profiles" on public.profiles;
create policy "Admins manage all profiles"
  on public.profiles for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- 2. STATIONS
drop policy if exists "Stations are publicly readable when active" on public.stations;
create policy "Stations are publicly readable when active"
  on public.stations for select
  to anon, authenticated
  using (is_active = true or public.is_admin());

drop policy if exists "Admins manage stations" on public.stations;
create policy "Admins manage stations"
  on public.stations for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- 3. NEIGHBOURHOODS
drop policy if exists "Active neighbourhoods are publicly readable" on public.neighbourhoods;
create policy "Active neighbourhoods are publicly readable"
  on public.neighbourhoods for select
  to anon, authenticated
  using (is_active = true or public.is_admin());

drop policy if exists "Admins manage neighbourhoods" on public.neighbourhoods;
create policy "Admins manage neighbourhoods"
  on public.neighbourhoods for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- 4. DISCOVERY COLLECTIONS
drop policy if exists "Active collections are publicly readable" on public.discovery_collections;
create policy "Active collections are publicly readable"
  on public.discovery_collections for select
  to anon, authenticated
  using (is_active = true or public.is_admin());

drop policy if exists "Admins manage discovery collections" on public.discovery_collections;
create policy "Admins manage discovery collections"
  on public.discovery_collections for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- 5. CAFES (Public sees only published & active cafes)
drop policy if exists "Published cafes are publicly readable" on public.cafes;
create policy "Published cafes are publicly readable"
  on public.cafes for select
  to anon, authenticated
  using ((is_published = true and is_active = true) or public.is_admin());

drop policy if exists "Admins manage cafes" on public.cafes;
create policy "Admins manage cafes"
  on public.cafes for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- 6. CAFE STATION LINKS
drop policy if exists "Links for published cafes are publicly readable" on public.cafe_station_links;
create policy "Links for published cafes are publicly readable"
  on public.cafe_station_links for select
  to anon, authenticated
  using (
    public.is_admin()
    or exists (
      select 1 from public.cafes c
      where c.id = cafe_id
        and c.is_published = true
        and c.is_active = true
    )
  );

drop policy if exists "Admins manage cafe station links" on public.cafe_station_links;
create policy "Admins manage cafe station links"
  on public.cafe_station_links for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- 7. CAFE COLLECTION LINKS
drop policy if exists "Collection links for published cafes are readable" on public.cafe_collection_links;
create policy "Collection links for published cafes are readable"
  on public.cafe_collection_links for select
  to anon, authenticated
  using (
    public.is_admin()
    or exists (
      select 1 from public.cafes c
      where c.id = cafe_id
        and c.is_published = true
        and c.is_active = true
    )
  );

drop policy if exists "Admins manage cafe collection links" on public.cafe_collection_links;
create policy "Admins manage cafe collection links"
  on public.cafe_collection_links for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- 8. CAFE PHOTOS
drop policy if exists "Approved photos for published cafes are readable" on public.cafe_photos;
create policy "Approved photos for published cafes are readable"
  on public.cafe_photos for select
  to anon, authenticated
  using (
    public.is_admin()
    or (
      is_approved = true
      and exists (
        select 1 from public.cafes c
        where c.id = cafe_id
          and c.is_published = true
          and c.is_active = true
      )
    )
  );

drop policy if exists "Authenticated users upload own community photos" on public.cafe_photos;
create policy "Authenticated users upload own community photos"
  on public.cafe_photos for insert
  to authenticated
  with check (
    auth.uid() = uploaded_by
    and source_type = 'community_upload'
  );

drop policy if exists "Users delete own community photos" on public.cafe_photos;
create policy "Users delete own community photos"
  on public.cafe_photos for delete
  to authenticated
  using (auth.uid() = uploaded_by and source_type = 'community_upload');

drop policy if exists "Admins manage all cafe photos" on public.cafe_photos;
create policy "Admins manage all cafe photos"
  on public.cafe_photos for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- 9. CAFE MENUS & MENU ITEMS
drop policy if exists "Active menus for published cafes are readable" on public.cafe_menus;
create policy "Active menus for published cafes are readable"
  on public.cafe_menus for select
  to anon, authenticated
  using (
    public.is_admin()
    or (
      is_active = true
      and exists (
        select 1 from public.cafes c
        where c.id = cafe_id
          and c.is_published = true
          and c.is_active = true
      )
    )
  );

drop policy if exists "Admins manage cafe menus" on public.cafe_menus;
create policy "Admins manage cafe menus"
  on public.cafe_menus for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists "Available menu items for published cafes are readable" on public.cafe_menu_items;
create policy "Available menu items for published cafes are readable"
  on public.cafe_menu_items for select
  to anon, authenticated
  using (
    public.is_admin()
    or (
      is_available = true
      and exists (
        select 1
        from public.cafe_menus m
        join public.cafes c on c.id = m.cafe_id
        where m.id = menu_id
          and m.is_active = true
          and c.is_published = true
          and c.is_active = true
      )
    )
  );

drop policy if exists "Admins manage cafe menu items" on public.cafe_menu_items;
create policy "Admins manage cafe menu items"
  on public.cafe_menu_items for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- 10. CAFE FACILITIES
drop policy if exists "Facilities for published cafes are readable" on public.cafe_facilities;
create policy "Facilities for published cafes are readable"
  on public.cafe_facilities for select
  to anon, authenticated
  using (
    public.is_admin()
    or exists (
      select 1 from public.cafes c
      where c.id = cafe_id
        and c.is_published = true
        and c.is_active = true
    )
  );

drop policy if exists "Admins manage cafe facilities" on public.cafe_facilities;
create policy "Admins manage cafe facilities"
  on public.cafe_facilities for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- 11. CAFE SOURCES (Attribution readable publicly for published cafes; Google Place IDs admin-managed)
drop policy if exists "Sources for published cafes are readable" on public.cafe_sources;
create policy "Sources for published cafes are readable"
  on public.cafe_sources for select
  to anon, authenticated
  using (
    public.is_admin()
    or exists (
      select 1 from public.cafes c
      where c.id = cafe_id
        and c.is_published = true
        and c.is_active = true
    )
  );

drop policy if exists "Admins manage cafe sources" on public.cafe_sources;
create policy "Admins manage cafe sources"
  on public.cafe_sources for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- 12. SAVED CAFES (Strictly owner-only)
drop policy if exists "Users read own saved cafes" on public.saved_cafes;
create policy "Users read own saved cafes"
  on public.saved_cafes for select
  to authenticated
  using (auth.uid() = user_id);

drop policy if exists "Users save published cafes" on public.saved_cafes;
create policy "Users save published cafes"
  on public.saved_cafes for insert
  to authenticated
  with check (
    auth.uid() = user_id
    and exists (
      select 1 from public.cafes c
      where c.id = cafe_id
        and c.is_published = true
        and c.is_active = true
    )
  );

drop policy if exists "Users delete own saved cafes" on public.saved_cafes;
create policy "Users delete own saved cafes"
  on public.saved_cafes for delete
  to authenticated
  using (auth.uid() = user_id);

-- 13. CAFE REVIEWS (Public reads published/unflagged; users manage only their own)
drop policy if exists "Published reviews are publicly readable" on public.cafe_reviews;
create policy "Published reviews are publicly readable"
  on public.cafe_reviews for select
  to anon, authenticated
  using ((is_published = true and is_flagged = false) or auth.uid() = user_id or public.is_admin());

drop policy if exists "Users create own review on published cafes" on public.cafe_reviews;
create policy "Users create own review on published cafes"
  on public.cafe_reviews for insert
  to authenticated
  with check (
    auth.uid() = user_id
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
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users delete own review" on public.cafe_reviews;
create policy "Users delete own review"
  on public.cafe_reviews for delete
  to authenticated
  using (auth.uid() = user_id);

drop policy if exists "Admins moderate reviews" on public.cafe_reviews;
create policy "Admins moderate reviews"
  on public.cafe_reviews for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());
