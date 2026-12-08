# VIBORA — Phase 4J: Supabase Cafe Photo Storage & Flutter Integration Audit

**Audit Date:** 2026-12-08  
**Scope:** Read-only code, schema, RLS, Storage, and Flutter inspection. Zero photos uploaded, zero SQL executed, zero buckets/policies/code modified.  
**Sources Reviewed:**
- Migrations: [20261207000002](file:///c:/Dev/Vibora/supabase/migrations/20261207000002_enable_extensions_and_helpers.sql), [20261207000004](file:///c:/Dev/Vibora/supabase/migrations/20261207000004_create_discovery_collections_and_cafes.sql#L121-L148), [20261207000005](file:///c:/Dev/Vibora/supabase/migrations/20261207000005_enable_rls_policies.sql#L152-L191), [20261207000007](file:///c:/Dev/Vibora/supabase/migrations/20261207000007_security_and_integrity_patch.sql#L13-L67), [20261208000008](file:///c:/Dev/Vibora/supabase/migrations/20261208000008_grant_table_privileges.sql)
- Import Pipeline: [import_bandra_cafes.sql](file:///c:/Dev/Vibora/supabase/import/import_bandra_cafes.sql#L153-L173), [bandra_cafe_photos_import.csv](file:///c:/Dev/Vibora/data/import/bandra_cafe_photos_import.csv), [validate_bandra_import.py](file:///c:/Dev/Vibora/supabase/import/validate_bandra_import.py#L65-L70)
- Flutter App: [supabase_cafe_repository.dart](file:///c:/Dev/Vibora/lib/features/cafes/data/repositories/supabase_cafe_repository.dart#L66-L73), [#L258-L267](file:///c:/Dev/Vibora/lib/features/cafes/data/repositories/supabase_cafe_repository.dart#L258-L267), [cafe_preview.dart](file:///c:/Dev/Vibora/lib/features/cafes/domain/entities/cafe_preview.dart#L236-L274), [#L401-L430](file:///c:/Dev/Vibora/lib/features/cafes/domain/entities/cafe_preview.dart#L401-L430), [#L557](file:///c:/Dev/Vibora/lib/features/cafes/domain/entities/cafe_preview.dart#L557), [cafe_preview_card.dart](file:///c:/Dev/Vibora/lib/core/widgets/cafe_preview_card.dart#L32-L61), [editorial_photo_frame.dart](file:///c:/Dev/Vibora/lib/core/widgets/editorial_photo_frame.dart#L10-L126), [cafe_details_screen.dart](file:///c:/Dev/Vibora/lib/features/cafes/presentation/screens/cafe_details_screen.dart#L828-L866)

---

## 1. Supabase Storage Audit (`cafe-photos` Bucket & `storage.objects` Policies)

| Audit Question | Repository Code Finding | Required Live Check / Remediation Status |
|---|---|---|
| Does bucket `cafe-photos` exist in migrations? | **Not provisioned in repo SQL.** Zero `storage.buckets` statements exist in `supabase/migrations/` or `supabase/seed/`. | Must inspect live Supabase Storage (`Storage -> Buckets` or read-only `select * from storage.buckets where id = 'cafe-photos';`) before first upload. |
| Must `cafe-photos` be public or private? | Flutter calls `_client.storage.from('cafe-photos').getPublicUrl(trimmed)` ([supabase_cafe_repository.dart](file:///c:/Dev/Vibora/lib/features/cafes/data/repositories/supabase_cafe_repository.dart#L266)), which requires unauthenticated public URL reads (`createSignedUrl` is not used). | Bucket **must be `public = true`** with explicit MIME (`image/jpeg`, `image/png`, `image/webp`) and file-size (`5 MiB`) restrictions. |
| Existing `storage.objects` policies? | **None defined in repo SQL.** Zero `storage.objects` policies exist in `supabase/migrations/`. | Live project must enforce: (1) public `SELECT` for `bucket_id = 'cafe-photos'`, and (2) `INSERT` / `UPDATE` / `DELETE` restricted to `public.is_admin()` (plus `service_role` server-side). Block `anon` writes. |
| Can Flutter clients upload photos directly? | No client photo upload method calls `storage.from('cafe-photos').upload(...)` today (`UserPhotoContribution` is a domain model only). | Curated editorial/owner photos must be uploaded via Dashboard / server-side CLI (`service_role` in terminal only, never in Flutter). |

---

## 2. Database Audit (`public.cafe_photos`)

### A. Columns, Types & Constraints ([20261207000004](file:///c:/Dev/Vibora/supabase/migrations/20261207000004_create_discovery_collections_and_cafes.sql#L123-L148) & [20261207000007](file:///c:/Dev/Vibora/supabase/migrations/20261207000007_security_and_integrity_patch.sql#L16-L67))

- **Primary Keys & FKs:** `id uuid PK default gen_random_uuid()`, `cafe_id uuid NOT NULL references cafes(id) on delete cascade`, `uploaded_by uuid references profiles(id) on delete set null`.
- **Required / Moderation Columns:**
  - `source_type text NOT NULL default 'vibora_curated'` (`check (source_type in ('vibora_curated', 'community_upload', 'owner_verified'))`)
  - `storage_path text NOT NULL`
  - `caption text`
  - `attribution_text text NOT NULL default 'VIBORA Editorial'`
  - `attribution_url text`
  - `display_order integer NOT NULL default 0`
  - `is_cover boolean NOT NULL default false` *(Supported)*
  - `is_approved boolean NOT NULL default false` *(Supported; tightened from `true` -> `false` in Migration 007 L16–17)*
  - `created_at`, `updated_at timestamptz NOT NULL default now()`
- **Indexes:** `idx_cafe_photos_cafe_order on public.cafe_photos (cafe_id, is_approved, display_order)`.
- **Schema Observation (No DB Unique Constraint on Path / Single Cover):** PostgreSQL enforces no unique constraint on `(cafe_id, storage_path)` or `where is_cover = true`; idempotency relies on guarded SQL checks (such as `where not exists (...)` in `import_bandra_cafes.sql`).

### B. Triggers & Critical Execution Caveat

1. **`trg_cafe_photos_updated_at` (`BEFORE UPDATE`):** Sets `new.updated_at = now()`.
2. **`trg_cafe_photos_moderation` (`BEFORE INSERT OR UPDATE` -> `public.enforce_cafe_photo_moderation()`, Migration 007 L29–67):**
   - Permits bypass **only** if `coalesce(auth.role(), '') = 'service_role' or public.is_admin()`.
   - Otherwise, `INSERT` rejects `source_type <> 'community_upload'`, `uploaded_by is distinct from auth.uid()`, or `is_approved is distinct from false`, and `UPDATE` rejects every update (`Only administrators may approve or reassign cafe photos.`).
   - **CRITICAL RUNBOOK FINDING:** Unlike RLS (which `postgres` bypasses via `BYPASSRLS`), **triggers always execute for `postgres` too**. In a direct `psql` connection outside Supabase HTTP JWT context, `auth.role()` and `auth.uid()` are `NULL`, so inserting `'vibora_curated'` / `'owner_verified'` rows or updating `is_approved = true` via raw `psql` will fail `enforce_cafe_photo_moderation()` unless executed using an authenticated admin session (`public.is_admin()`) or a `service_role` claim/API session! *(Verified directly in [20261207000007](file:///c:/Dev/Vibora/supabase/migrations/20261207000007_security_and_integrity_patch.sql#L36-L58).)*

### C. RLS & Privilege Grants ([20261207000005](file:///c:/Dev/Vibora/supabase/migrations/20261207000005_enable_rls_policies.sql#L153-L190) & [20261208000008](file:///c:/Dev/Vibora/supabase/migrations/20261208000008_grant_table_privileges.sql#L19-L37))

- **`anon`:** `SELECT` only (RLS restricts to `is_approved = true` on `is_published = true AND is_active = true` cafes).
- **`authenticated`:** `SELECT` + `INSERT` (`community_upload`, `uploaded_by = auth.uid()`, `is_approved = false`) + `DELETE` (own `community_upload`). **No `UPDATE` grant** to `authenticated` (`grant insert, delete on table public.cafe_photos to authenticated`).
- **`public.is_admin()`:** `ALL` policy for admin users (`app_metadata.role = 'admin'` or `profiles.role = 'admin'`).

### D. Existing Photo Records for the Five Bandra Cafes

- [bandra_cafe_photos_import.csv](file:///c:/Dev/Vibora/data/import/bandra_cafe_photos_import.csv) contains **`0` data rows** (header only), enforced by [validate_bandra_import.py](file:///c:/Dev/Vibora/supabase/import/validate_bandra_import.py#L65-L70) (`assert len(photos) == 0`).
- All five Bandra cafes currently have **`0` `cafe_photos` rows**.

---

## 3. Flutter Photo Pipeline Audit

1. **Fetching (`supabase_cafe_repository.dart`):**
   - Both `_cafeSummarySelect` (Home, Explore, Station/Neighbourhood, Search, Saved) and `_cafeDetailSelect` (`CafeDetailsScreen`) nest `cafe_photos(id, storage_path, caption, attribution_text, display_order, is_cover, is_approved)`.
   - `resolvePublicPhotoUrl(storagePath)` passes relative paths (without leading `/`) to `_client.storage.from('cafe-photos').getPublicUrl(trimmed)`.
   - **Nearby RPC Gap Found:** `public.find_nearby_cafes` ([20261207000007](file:///c:/Dev/Vibora/supabase/migrations/20261207000007_security_and_integrity_patch.sql#L153-L274)) does **not** return `cafe_photos`, and `CafePreview.fromNearbyRpcJson` ([cafe_preview.dart](file:///c:/Dev/Vibora/lib/features/cafes/domain/entities/cafe_preview.dart#L557)) sets `gallery: const <DemoGalleryPlate>[]`. Nearby search cards therefore show the fallback plate even when `cafe_photos` rows exist, whereas all standard summary & detail queries display approved cover and gallery photos.
2. **Cover Selection & Sorting (`cafe_preview.dart` L401–430):**
   - Filters strictly `.where((p) => JsonParseUtils.asBool(p['is_approved'], fallback: false))`.
   - Sorts `is_cover == true` first (`0` vs `1`), then ascending `display_order`.
   - `CafePreviewCard` ([L32-L61](file:///c:/Dev/Vibora/lib/core/widgets/cafe_preview_card.dart#L32-L61)) renders `cafe.gallery.first` inside `EditorialPhotoFrame(aspectRatio: 16 / 10)`.
   - `CafeDetailsScreen` ([L830-L866](file:///c:/Dev/Vibora/lib/features/cafes/presentation/screens/cafe_details_screen.dart#L830-L866)) renders all approved `cafe.gallery` slides in a `PageView.builder` carousel (`16 / 8.5`).
3. **Unapproved Photo Isolation:**
   - **Double-enforced:** Postgres RLS blocks non-admins from selecting `is_approved = false` rows (and any photos on `is_published = false` cafes), **and** `CafePreview.fromSupabaseJson` discards any row without `is_approved == true`.
4. **Fallback Behaviour (`EditorialPhotoFrame` & `_EditorialPlateArt`):**
   - When `cafe.gallery` is empty, `imageUrl` is null/empty, or `CachedNetworkImage` hits placeholder/error, `EditorialPhotoFrame` renders `_EditorialPlateArt` (architectural arch illustration on `0xFFDCCBB5` tone with `cafe.name` badge pill and `showDemoBadge = false` on live cafes). Nothing crashes, and zero fake photographs appear.
