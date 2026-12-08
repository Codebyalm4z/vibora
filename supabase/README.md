# VIBORA — Supabase Database Foundation (Milestone 3.1)

This directory contains the PostgreSQL + PostGIS database migrations and idempotent seed files for **VIBORA** (Mumbai Metropolitan Region cafe discovery platform).

> [!IMPORTANT]
> Migrations and seed files are prepared locally only. They have **not** been applied to a live Supabase project, and no secrets or `service_role` credentials are stored in this repository.

---

## 1. Architecture & Policy Principles

- **Mumbai Metropolitan Region (MMR) Boundary**: `stations` and `cafes` constrain `city` to `'Mumbai'`, `'Thane'`, `'Navi Mumbai'`, `'Palghar'`, or `'Raigad'` and store `municipality` separately from suburban railway `corridors` (`western`, `central`, `harbour`, `trans_harbour`).
- **Multi-Station Cafes**: Cafes connect to one or more railway stations through `public.cafe_station_links` instead of a rigid single-station foreign key.
- **PostGIS Geographic Support**: `extensions.postgis` enables `extensions.geography(Point, 4326)` columns on `stations.location` and `cafes.location` with `GIST` indexes and the `public.find_nearby_cafes` radius RPC.
- **Google Places Policy Readiness**:
  - `google_place_id` values are isolated in `public.cafe_sources`.
  - Google-sourced attributions and `last_verified_at` timestamps are tracked distinctly from original VIBORA editorial copy.
  - `public.cafe_photos` stores only curated/community/owner-verified Supabase Storage paths (`vibora_curated`, `community_upload`, `owner_verified`) — **no permanent Google photo warehousing**.
  - `public.cafe_reviews` stores only original VIBORA user reviews — **no permanent Google review warehousing**.

---

## 2. Migration & Seed Inventory

### Migrations (`supabase/migrations/`)

1. `20261207000001_create_stations_table.sql` *(Milestone 0 — preserved untouched)*: Initial `public.stations` table & baseline read policy.
2. `20261207000002_enable_extensions_and_helpers.sql`: Enables `pgcrypto`, `postgis`, and `pg_trgm` in `extensions`; creates `public.set_updated_at()`, `public.profiles`, role-protection trigger `public.protect_profile_role()`, `public.handle_new_user()`, and `public.is_admin()`.
3. `20261207000003_extend_stations_and_create_neighbourhoods.sql`: Safely alters `public.stations` (`municipality`, `corridors`, `editorial_persona`, `tagline`, `introduction`, `palette_json`, `research_status`, `location`, `updated_at`), adds MMR/corridor constraints + GIST/GIN indexes, and creates `public.neighbourhoods`.
4. `20261207000004_create_discovery_collections_and_cafes.sql`: Creates `discovery_collections`, `cafes`, `cafe_station_links`, `cafe_collection_links`, `cafe_photos`, `cafe_menus`, `cafe_menu_items`, `cafe_facilities`, `cafe_sources`, `saved_cafes`, `cafe_reviews`, and `public.refresh_cafe_review_stats()`.
5. `20261207000005_enable_rls_policies.sql`: Enables RLS and applies baseline policies across all 14 tables.
6. `20261207000006_create_find_nearby_cafes_rpc.sql`: Creates initial `public.find_nearby_cafes(...)` PostGIS radius RPC.
7. `20261207000007_security_and_integrity_patch.sql`: Enforces `is_approved = false` community photo moderation, isolates `cafe_sources` (`google_place_id`) to admins with `public_cafe_attributions` view, validates `NULL`/`NaN`/MMR bounds in `find_nearby_cafes`, blocks non-admin modification of `is_published`/`is_flagged`/`user_id`/`cafe_id` on `cafe_reviews` with dual OLD/NEW stats refresh, and adds `is_public boolean not null default false` opt-in on `profiles` with `public_profiles` exposing only opted-in rows.

### Seeds (`supabase/seed/`)

1. `001_seed_stations.sql`: 43 Mumbai/MMR suburban stations (`Western`, `Central`, `Harbour`, `Trans-Harbour`), preserving existing slugs and editorial metadata.
2. `002_seed_discovery_collections.sql`: All 20 prioritized VIBORA discovery collections.
3. `003_seed_neighbourhoods.sql`: All 16 source-verified neighbourhood storytelling dossiers (without inventing facts for `pending_dossier` stations).

---

## 3. Table Relationship Diagram

```mermaid
erDiagram
  stations ||--o| neighbourhoods : "has dossier"
  stations ||--o{ cafe_station_links : "serves"
  cafes ||--o{ cafe_station_links : "near"
  neighbourhoods ||--o{ cafes : "primary area"
  cafes ||--o{ cafe_collection_links : "belongs to"
  discovery_collections ||--o{ cafe_collection_links : "curates"
  cafes ||--o{ cafe_photos : "gallery"
  cafes ||--o{ cafe_menus : "offers"
  cafe_menus ||--o{ cafe_menu_items : "contains"
  cafes ||--o| cafe_facilities : "amenities"
  cafes ||--o{ cafe_sources : "provenance & Google Place ID"
  cafes ||--o{ saved_cafes : "bookmarked in"
  cafes ||--o{ cafe_reviews : "reviewed in"
  profiles ||--o{ cafe_photos : "uploads"
  profiles }o--o| stations : "home station"
```

### Key Foreign Keys & Cardinality

- `neighbourhoods.station_id` → `stations.id` (`UNIQUE`, `ON DELETE CASCADE`, 1:0..1)
- `cafes.primary_neighbourhood_id` → `neighbourhoods.id` (`ON DELETE SET NULL`, nullable)
- `cafe_station_links.(cafe_id, station_id)` → `cafes.id`, `stations.id` (`M:N`, allows multiple stations per cafe)
- `cafe_collection_links.(cafe_id, collection_id)` → `cafes.id`, `discovery_collections.id` (`M:N`)
- `cafe_photos.cafe_id` → `cafes.id` (`1:N`) and `cafe_photos.uploaded_by` → `profiles.id` (`ON DELETE SET NULL`)
- `cafe_menus.cafe_id` → `cafes.id` (`1:N`); `cafe_menu_items.menu_id` → `cafe_menus.id` (`1:N`)
- `cafe_facilities.cafe_id` → `cafes.id` (`1:1`, PK = FK)
- `cafe_sources.cafe_id` → `cafes.id` (`1:N`, isolates `google_place_id` with `UNIQUE` constraint)
- `saved_cafes.(user_id, cafe_id)` → `auth.users.id`, `cafes.id` (`M:N`)
- `cafe_reviews.(cafe_id, user_id)` → `cafes.id`, `auth.users.id` (`UNIQUE (cafe_id, user_id)`)
- `profiles.id` → `auth.users.id` (`1:1`); `profiles.home_station_id` → `stations.id`

---

## 4. Row Level Security (RLS) Policy Summary

| Table | `anon` (Public) | `authenticated` (Member) | `admin` (`public.is_admin()`) |
|---|---|---|---|
| `stations` | `SELECT` where `is_active = true` | `SELECT` where `is_active = true` | Full `ALL` |
| `neighbourhoods` | `SELECT` where `is_active = true` | `SELECT` where `is_active = true` | Full `ALL` |
| `discovery_collections` | `SELECT` where `is_active = true` | `SELECT` where `is_active = true` | Full `ALL` |
| `cafes` | `SELECT` where `is_published = true AND is_active = true` | `SELECT` where `is_published = true AND is_active = true` | Full `ALL` |
| `cafe_station_links` | `SELECT` for published & active cafes | `SELECT` for published & active cafes | Full `ALL` |
| `cafe_collection_links` | `SELECT` for published & active cafes | `SELECT` for published & active cafes | Full `ALL` |
| `cafe_photos` | `SELECT` where `is_approved = true` on published cafes | `SELECT` + `INSERT` (`community_upload`, `is_approved = false`) / `DELETE` own | Full `ALL` (approves/rejects & manages curated) |
| `cafe_menus` / `cafe_menu_items` | `SELECT` active/available on published cafes | `SELECT` active/available on published cafes | Full `ALL` |
| `cafe_facilities` | `SELECT` for published & active cafes | `SELECT` for published & active cafes | Full `ALL` |
| `cafe_sources` | Denied directly (`public_cafe_attributions` view exposes attribution only) | Denied directly (`public_cafe_attributions` view exposes attribution only) | Full `ALL` (only admins read `google_place_id`) |
| `saved_cafes` | Denied | `SELECT`, `INSERT` (published cafes), `DELETE` where `auth.uid() = user_id` | Owner policies apply |
| `cafe_reviews` | `SELECT` where `is_published = true AND is_flagged = false` | `SELECT` + `INSERT`/`UPDATE`/`DELETE` own unflagged published review (`protect_review_immutability` blocks changing `user_id`/`cafe_id`/`is_published`/`is_flagged`) | Full `ALL` (moderation) |
| `profiles` | Denied directly (`public_profiles` view exposes `id, username, display_name, avatar_storage_path` only where `is_public = true`) | `SELECT`/`INSERT` (`role='member'`, `is_public=false` default)/`UPDATE` own row (`protect_profile_role` blocks role escalation) | Full `ALL` |

---

## 5. Commands to Apply Migrations & Seeds (Manual Review Step)

When you are ready to connect a Supabase project using the **Supabase CLI**:

```bash
# 1. Authenticate CLI and link your project (run locally; never commit credentials)
supabase login
supabase link --project-ref <YOUR_PROJECT_REF>

# 2. Preview pending migrations before applying
supabase db push --dry-run

# 3. Apply all migrations in supabase/migrations/
supabase db push

# 4. Run seed files in order via psql (or Supabase Studio SQL Editor)
psql "<YOUR_POOLER_OR_DIRECT_DB_URL>" -v ON_ERROR_STOP=1 -f supabase/seed/001_seed_stations.sql
psql "<YOUR_POOLER_OR_DIRECT_DB_URL>" -v ON_ERROR_STOP=1 -f supabase/seed/002_seed_discovery_collections.sql
psql "<YOUR_POOLER_OR_DIRECT_DB_URL>" -v ON_ERROR_STOP=1 -f supabase/seed/003_seed_neighbourhoods.sql
```

> [!TIP]
> For local Docker-based testing without touching production, run `supabase start` and `supabase db reset` (or execute the migrations + seeds against the local Postgres container).

---

## 6. Post-Apply Verification Checklist

After applying migrations and seeds to your Supabase project, verify every item below in the Supabase SQL Editor:

1. **Extensions Enabled**:
   ```sql
   select extname, extnamespace::regnamespace
   from pg_extension
   where extname in ('pgcrypto', 'postgis', 'pg_trgm');
   ```
2. **Table Count & RLS Enabled**:
   ```sql
   select tablename, rowsecurity
   from pg_tables
   where schemaname = 'public'
   order by tablename;
   ```
   Confirm `rowsecurity = true` on all 14 application tables (`stations`, `neighbourhoods`, `discovery_collections`, `cafes`, `cafe_station_links`, `cafe_collection_links`, `cafe_photos`, `cafe_menus`, `cafe_menu_items`, `cafe_facilities`, `cafe_sources`, `saved_cafes`, `cafe_reviews`, `profiles`).
3. **Seed Counts**:
   ```sql
   select
     (select count(*) from public.stations) as stations_count,
     (select count(*) from public.discovery_collections) as collections_count,
     (select count(*) from public.neighbourhoods) as neighbourhoods_count;
   ```
   Expected: `43` stations, `20` discovery collections, `16` neighbourhoods.
4. **Role Escalation Guard**:
   Confirm that updating `profiles.role = 'admin'` as an authenticated non-admin user fails with `Only administrators may change profile roles.`
5. **PostGIS RPC & Boundary Smoke Test**:
   ```sql
   select * from public.find_nearby_cafes(19.0544, 72.8402, null, null);
   select * from public.find_nearby_cafes(null, null, 3000, 10);
   select * from public.find_nearby_cafes(28.6139, 77.2090, 3000, 10); -- non-MMR returns 0 rows
   ```
   Expected: executes cleanly without error and returns `0` rows while `public.cafes` has no published records yet.
6. **Public Read & Privacy Isolation**:
   - Confirm `anon` receives `0` rows from `public.cafes` when `is_published = false`, and `43` rows from `public.stations`.
   - Confirm `anon` and normal `authenticated` users receive permission denied on `public.cafe_sources`, and `anon` receives permission denied on `public.profiles` (while `public_cafe_attributions` and `public_profiles` expose only safe public columns).
   - Confirm inserting into `public.cafe_photos` as a non-admin with `is_approved = true` is rejected by RLS and `enforce_cafe_photo_moderation()`.
