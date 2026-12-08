# VIBORA — Phase 4O: Five Bandra Cafes Photo Readiness Report

**Audit Date:** 2026-12-08  
**Scope:** Read-only readiness inspection across existing repository records and confirmed live Phase 4K audit findings. Zero images uploaded, zero `cafe_photos` rows inserted, zero photos approved, and zero SQL/Flutter edits made.  
**Reference Sources:** [phase_4i_photo_collection_checklist.md](file:///c:/Dev/Vibora/data/import/phase_4i_photo_collection_checklist.md), [phase_4j_photo_storage_audit.md](file:///c:/Dev/Vibora/data/import/phase_4j_photo_storage_audit.md), [phase_4j_photo_upload_runbook.md](file:///c:/Dev/Vibora/data/import/phase_4j_photo_upload_runbook.md), [phase_4l_storage_configuration_plan.md](file:///c:/Dev/Vibora/data/import/phase_4l_storage_configuration_plan.md), [bandra_cafe_photos_import.csv](file:///c:/Dev/Vibora/data/import/bandra_cafe_photos_import.csv).

---

## Executive Readiness Summary

- **Infrastructure Gate (Applies to All 5 Cafes):** Live Phase 4K audit confirmed bucket `cafe-photos` and `storage.objects` policies do **not** exist yet. Phase 4L bucket creation (`public = true`, `5 MiB` max, `image/jpeg | image/png | image/webp`) + `4` Storage policies must be completed before uploading any object.
- **UUID Note:** `public.cafes.id` uses `gen_random_uuid()` at import time in live Supabase and is **not** hardcoded inside local repository files (CSVs/scripts match deterministically by `slug`). To fetch the five live UUIDs read-only from Supabase:
  ```sql
  select id, slug from public.cafes
  where slug in (
    'araku-coffee-bandra',
    'art-and-charlie-bandra',
    'veronicas-bandra',
    'bombay-brioche-bandra',
    'subko-mary-lodge-bandra'
  )
  order by slug;
  ```

| # | Cafe (`slug`) | Publication Status | `cafe_photos` Rows | Approved Count | Required Cover `storage_path` | Upload Readiness |
|---|---|---|---|---|---|---|
| 1 | `araku-coffee-bandra` | `is_active = true`, `is_published = false`, `is_verified = false` | `0` | `0` | `bandra/araku-coffee-bandra/01-cover.jpg` | **Not Ready** *(Blocked: Storage + original shoot / ARAKU license)* |
| 2 | `art-and-charlie-bandra` | `is_active = true`, `is_published = false`, `is_verified = false` | `0` | `0` | `bandra/art-and-charlie-bandra/01-cover.jpg` | **Not Ready** *(Blocked: Storage + original shoot / gallery & Subko license)* |
| 3 | `veronicas-bandra` | `is_active = true`, `is_published = false`, `is_verified = false` | `0` | `0` | `bandra/veronicas-bandra/01-cover.jpg` | **Not Ready** *(Blocked: Storage + Ranwar photo license / shoot)* |
| 4 | `bombay-brioche-bandra` | `is_active = true`, `is_published = false`, `is_verified = false` | `0` | `0` | `bandra/bombay-brioche-bandra/01-cover.jpg` | **Not Ready** *(Blocked: Storage + Bandra branch check & license / shoot)* |
| 5 | `subko-mary-lodge-bandra` | `is_active = true`, `is_published = false`, `is_verified = false` | `0` | `0` | `bandra/subko-mary-lodge-bandra/01-cover.jpg` | **Not Ready** *(Blocked: Storage + original shoot / `brand@subko.coffee` license)* |

---

## Detailed Per-Cafe Photo Readiness Audit

### 1. ARAKU Coffee Bandra
- **Cafe ID:** Live DB UUID (`gen_random_uuid()`; not stored in local repo)
- **Slug:** `araku-coffee-bandra`
- **Current Cafe Publication Status:** `is_active = true`, `is_published = false`, `is_verified = false`
- **Existing `cafe_photos` Rows:** `0`
- **Approved Photo Count:** `0`
- **Required Storage Path:**
  - Mandatory Cover: `bandra/araku-coffee-bandra/01-cover.jpg` (`is_cover = true`, `display_order = 1`)
  - Optional Gallery (`2–3`): `bandra/araku-coffee-bandra/02-interior.jpg`, `03-food.jpg`, `04-ambience.jpg`
- **Existing Photo Permission / Attribution Requirements:**
  - **Reject** `ChatGPT_Image_Sep_5_2026_01_56_02_PM.png` from `/pages/araku-coffee-bandra` (AI-generated web asset) and any Google Places photos.
  - Real `Bandra_Cafe_2048x.jpg` observed on `arakucoffee.in/pages/locations` requires written owner clearance from `restaurant@arakuoriginals.com` / `+91-9949211173` + attribution (`source_type = 'owner_verified'`), **or** original in-person storefront/Modbar capture (`source_type = 'vibora_curated'`, `attribution_text = 'VIBORA Editorial / <Photographer>'`).
  - Record photographer, permission status, capture date, `attribution_text`, and `attribution_url` (if owner-provided).
- **Upload Readiness:** **`Not Ready (Blocked)`** — Needs (1) Phase 4L `cafe-photos` bucket + policies, and (2) original Bandra photography or written ARAKU license.

---

### 2. Subko Mini at Art & Charlie
- **Cafe ID:** Live DB UUID (`gen_random_uuid()`; not stored in local repo)
- **Slug:** `art-and-charlie-bandra`
- **Current Cafe Publication Status:** `is_active = true`, `is_published = false`, `is_verified = false`
- **Existing `cafe_photos` Rows:** `0`
- **Approved Photo Count:** `0`
- **Required Storage Path:**
  - Mandatory Cover: `bandra/art-and-charlie-bandra/01-cover.jpg` (`is_cover = true`, `display_order = 1`)
  - Optional Gallery (`2–3`): `bandra/art-and-charlie-bandra/02-interior.jpg`, `03-food.jpg`, `04-ambience.jpg`
- **Existing Photo Permission / Attribution Requirements:**
  - Official candidate web assets (`artandcharlie.com` `a_c_banner.png`, `subko.coffee` `art_and_charlie.png`) require written reuse clearance from `team@artandcharlie.com` / `brand@subko.coffee` with explicit attribution (`source_type = 'owner_verified'`), **or** original on-site `71A Pali Village` red bungalow & coffee counter capture (`source_type = 'vibora_curated'`).
  - Exclude third-party copyrighted exhibition artwork/posters, Mary Lodge/Byculla Subko photos, and Google Places photos.
- **Upload Readiness:** **`Not Ready (Blocked)`** — Needs (1) Phase 4L `cafe-photos` bucket + policies, and (2) written Art & Charlie / Subko license or on-site original photography.

---

### 3. Veronica's Bandra
- **Cafe ID:** Live DB UUID (`gen_random_uuid()`; not stored in local repo)
- **Slug:** `veronicas-bandra`
- **Current Cafe Publication Status:** `is_active = true`, `is_published = false`, `is_verified = false`
- **Existing `cafe_photos` Rows:** `0`
- **Approved Photo Count:** `0`
- **Required Storage Path:**
  - Mandatory Cover: `bandra/veronicas-bandra/01-cover.jpg` (`is_cover = true`, `display_order = 1`)
  - Optional Gallery (`2–3`): `bandra/veronicas-bandra/02-interior.jpg`, `03-food.jpg`, `04-ambience.jpg`
- **Existing Photo Permission / Attribution Requirements:**
  - Official Ranwar assets (`Veronica_s-Kashvi-Gidwani-_January-2023_-32.jpg`, `The_Big_Floyd_-_Fried_Chicken_Sandwich_at_Veronica_s.jpg`) require written confirmation from `hello@veronicasbombay.com` (`+91 9372981697`) verifying Ranwar Bandra depiction + Hunger Inc. / photographer credit (`Kashvi Gidwani`, `source_type = 'owner_verified'`), **or** original Waroda Rd capture (`source_type = 'vibora_curated'`).
  - Strictly **exclude** `VERO_LP_CAFE_MOCHA.jpg` and all Lower Parel (`LP`) or Google Places assets.
- **Upload Readiness:** **`Not Ready (Bucket & License/Capture Pending)`** — Coordinates and street address are already verified (`19.0541125, 72.8267344`), making this the closest candidate once Phase 4L Storage exists and Ranwar photo clearance/capture is complete.

---

### 4. Bombay Brioche
- **Cafe ID:** Live DB UUID (`gen_random_uuid()`; not stored in local repo)
- **Slug:** `bombay-brioche-bandra`
- **Current Cafe Publication Status:** `is_active = true`, `is_published = false`, `is_verified = false` *(Menu `'Main Menu'` safely deactivated via Phase 4D with `122` rows preserved)*
- **Existing `cafe_photos` Rows:** `0`
- **Approved Photo Count:** `0`
- **Required Storage Path:**
  - Mandatory Cover: `bandra/bombay-brioche-bandra/01-cover.jpg` (`is_cover = true`, `display_order = 1`)
  - Optional Gallery (`2–3`): `bandra/bombay-brioche-bandra/02-interior.jpg`, `03-food.jpg`, `04-ambience.jpg`
- **Existing Photo Permission / Attribution Requirements:**
  - Official CDN images (`pkb-catalog-s3.b-cdn.net` / `peekaboo.b-cdn.net`) require written confirmation from `xquisehospitality@gmail.com` / `+91 95948 48950` confirming they depict the **16th Road Bandra** outlet (not Versova JP Road) + reuse permission (`source_type = 'owner_verified'`), **or** original Bandra storefront/interior capture (`source_type = 'vibora_curated'`).
  - Strictly **exclude** Versova outlet photos, food-delivery thumbnails, and Google Places assets.
- **Upload Readiness:** **`Not Ready (Blocked)`** — Needs (1) Phase 4L `cafe-photos` bucket + policies, and (2) written Bandra-branch verification & license or on-site original photography.

---

### 5. Subko Mary Lodge
- **Cafe ID:** Live DB UUID (`gen_random_uuid()`; not stored in local repo)
- **Slug:** `subko-mary-lodge-bandra`
- **Current Cafe Publication Status:** `is_active = true`, `is_published = false`, `is_verified = false`
- **Existing `cafe_photos` Rows:** `0`
- **Approved Photo Count:** `0`
- **Required Storage Path:**
  - Mandatory Cover: `bandra/subko-mary-lodge-bandra/01-cover.jpg` (`is_cover = true`, `display_order = 1`)
  - Optional Gallery (`2–3`): `bandra/subko-mary-lodge-bandra/02-interior.jpg`, `03-food.jpg`, `04-ambience.jpg`
- **Existing Photo Permission / Attribution Requirements:**
  - Official card asset `mlb-1-min.png` (`subko.coffee/pages/locations`) requires written Subko permission from `brand@subko.coffee` with attribution (`source_type = 'owner_verified'`), **or** original `21A Chapel Road` bungalow photography (`source_type = 'vibora_curated'`).
  - Exclude generic Byculla/Bengaluru/Art & Charlie Subko assets and Google Places photos.
- **Upload Readiness:** **`Not Ready (Blocked)`** — Needs (1) Phase 4L `cafe-photos` bucket + policies, and (2) written `brand@subko.coffee` license or on-site original photography.

---

## Safe Pre-Upload Sequence (When Ready)

1. Provision `cafe-photos` (`public = true`, `5 MiB`, `image/jpeg | image/png | image/webp`) and apply [phase_4l_storage_policies.sql](file:///c:/Dev/Vibora/data/import/phase_4l_storage_policies.sql).
2. Capture original Bandra photos (`vibora_curated`) or archive written venue licenses (`owner_verified`) per [phase_4i_photo_collection_checklist.md](file:///c:/Dev/Vibora/data/import/phase_4i_photo_collection_checklist.md).
3. Export optimized `<= 1.2 MB` landscape JPEGs (`01-cover.jpg`), strip GPS EXIF, upload to `bandra/<slug>/`, insert pending `is_approved = false` metadata rows via admin/`service_role` channel (per `enforce_cafe_photo_moderation()`), and approve (`is_approved = true`) after QA before setting any cafe `is_published = true`.
