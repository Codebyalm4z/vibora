# VIBORA Phase 3.3 — Bandra Cafe Import Guide

This directory contains empty, schema-aligned CSV templates for importing real verified Mumbai cafes starting with the first 20 Bandra venues.

> **Important rules:**
> - **Never invent data.** Leave unknown coordinates, prices, addresses, opening hours, walking minutes, or facilities **blank** (`NULL`).
> - **Never paste Google photo URLs** into `bandra_cafe_photos_import.csv`. Use Supabase Storage paths (`cafes/...`) or approved VIBORA-curated / owner-verified URLs only.
> - **Do not expose secrets.** Never commit database connection strings or `service_role` keys.

---

## Files in This Import System

1. `data/import/bandra_cafes_import.csv` — One row per cafe (`public.cafes`, `cafe_station_links`, `cafe_collection_links`, `cafe_facilities`, `cafe_sources`).
2. `data/import/bandra_cafe_menus_import.csv` — Menu items per cafe (`public.cafe_menus`, `public.cafe_menu_items`).
3. `data/import/bandra_cafe_photos_import.csv` — Curated or owner-verified photos (`public.cafe_photos`).
4. `supabase/import/import_bandra_cafes.sql` — Repeatable, transactional SQL script resolving `slug` -> `id` across all tables using `ON CONFLICT` / idempotent merges.

---

## Column Reference

### 1. `bandra_cafes_import.csv`

- **Required:**
  - `slug` — Unique lowercase slug (e.g., `venue-name-bandra`)
  - `name` — Official venue name
- **Recommended Bandra fields:**
  - `primary_neighbourhood_slug` — `bandra` (resolves `primary_neighbourhood_id` via `public.neighbourhoods`)
  - `primary_station_slug` — `bandra` (resolves `public.cafe_station_links` with `is_primary = true`)
  - `secondary_station_slugs` — Optional pipe-separated station slugs (e.g., `khar-road`)
  - `walking_minutes_verified`, `distance_meters_verified` — Positive integers (`> 0`) or blank (`NULL`)
- **Enums & Arrays (case-sensitive):**
  - `cafe_type`: `independent_roastery` | `neighbourhood_cafe` | `bakery_patisserie` | `all_day_cafe`
  - `budget_bracket`: `under_300` | `under_500` | `premium` (or blank)
  - `food_categories` (pipe `|` separated): `coffee` | `matcha` | `cold_brew` | `desserts` | `brunch` | `breakfast`
  - `best_suited_for`, `things_to_know`, `collection_slugs`, `source_fields`: pipe `|` separated values
  - `collection_slugs` must match slugs from [`002_seed_discovery_collections.sql`](../../supabase/seed/002_seed_discovery_collections.sql) (e.g. `hidden-gems|coffee-conversations|independent-homegrown`)
- **Location & Transparency:**
  - `city` (default `Mumbai`), `municipality` (default `BMC (Mumbai)`)
  - `latitude`, `longitude`: Verified WGS-84 coordinates within MMR bounds (`lat 18.85..19.55`, `lng 72.70..73.25`), or leave **both** blank.
  - `price_level`: `1`–`4` or blank.
  - `opening_hours_summary`: Short verified hours string (converted to `{"summary": "..."}`), or blank.
  - `is_featured`, `is_verified`, `is_published`, `is_active`: `true` or `false` (`is_published` defaults to `false`; set `true` to show in VIBORA).
  - `last_verified_at`: ISO timestamp (e.g., `2026-12-08T00:00:00Z`) or blank.
- **Facilities (leave blank for `NULL` / unverified):**
  - `has_wifi`, `has_charging_points`, `work_friendly_seating`, `quiet_seating`, `outdoor_seating`, `pet_friendly`, `step_free_access`: `true`, `false`, or blank.
  - `facilities_source_origin`: e.g., `curator_verified`
- **Provenance (`public.cafe_sources`):**
  - `source_type`: `vibora_editorial` | `google_places` | `official_website` | `curator_visit` | `owner_submission`
  - `google_place_id`: **Required & unique** when `source_type = google_places`; automatically forced to `NULL` for all other `source_type`s to satisfy `cafe_sources_google_id_check`.
  - `attribution_required`: `true` or `false`
  - `attribution_label`: Public credit text shown via `public_cafe_attributions` (never exposes `google_place_id`).

### 2. `bandra_cafe_menus_import.csv`
- `cafe_slug`: Must match `slug` in `bandra_cafes_import.csv` (or an existing cafe in `public.cafes`).
- `menu_title`: Defaults to `Main Menu`.
- `currency`: Defaults to `INR`.
- `source_origin`: `curator_verified` | `owner_submitted` | `official_menu`.
- `item_name`, `category`: Required per menu item row.
- `price_inr`: Integer `>= 0` or blank.
- `is_signature`, `is_available`, `menu_is_active`: `true` / `false`.
- `dietary_tags`: Pipe `|` separated (or blank).

### 3. `bandra_cafe_photos_import.csv`
- `cafe_slug`: Matching cafe slug.
- `source_type`: `vibora_curated` | `owner_verified` (`community_upload` requires a user upload flow).
- `storage_path`: Relative path inside the `cafe-photos` Storage bucket (or non-Google curated URL). Google URLs fail validation.
- `is_cover`, `is_approved`: `true` / `false` (blank `is_approved` stays `false`).

---

## How to Run the Import (When Verified Data Is Ready)

1. Populate only **verified** records in the three CSVs inside `data/import/`. Leave unknown columns blank.
2. Connect from the repository root (`C:\Dev\Vibora`) with a PostgreSQL client (`psql`) using your database connection string (with admin/postgres privileges so `cafe_photos` moderation triggers allow curated imports):

```bash
psql "<YOUR_SUPABASE_POSTGRES_URI>" -v ON_ERROR_STOP=1 -f supabase/import/import_bandra_cafes.sql
```

3. Verify imported counts without modifying existing stations or review aggregates:

```sql
select c.slug, c.name, c.is_published, c.is_verified,
       count(distinct csl.station_id) as station_count,
       count(distinct ccl.collection_id) as collection_count
from public.cafes c
left join public.cafe_station_links csl on csl.cafe_id = c.id
left join public.cafe_collection_links ccl on ccl.cafe_id = c.id
group by c.id
order by c.name;
```

4. Re-running the same command after editing any CSV row updates matching records safely without creating duplicate cafes, station links, collection links, menus, or photos.
