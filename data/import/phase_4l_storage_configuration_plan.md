# VIBORA — Phase 4L: Safe Cafe Photo Storage Configuration Plan

**Date:** 2026-12-08  
**Baseline Facts (Live Phase 4K Audit):**
- Bucket `cafe-photos`: Does **not** exist yet (`0` `storage.objects` policies exist).
- Table `public.cafe_photos`: Exists (`0` rows) with `trg_cafe_photos_moderation` enabled.
- Target Cafes: All five Bandra cafes remain `is_active = true`, `is_published = false`, `is_verified = false`.

---

## Part A — Pre-Configuration Investigation Findings

1. **`public.is_admin()` Function Audit ([20261207000002](file:///c:/Dev/Vibora/supabase/migrations/20261207000002_enable_extensions_and_helpers.sql#L102-L120)):**
   - Signature: `public.is_admin() returns boolean`, `LANGUAGE sql`, `STABLE`, `SECURITY DEFINER`, `set search_path = public, auth`.
   - Logic: Returns `true` when `(auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'` **OR** a `public.profiles` row exists where `id = auth.uid()` and `role = 'admin'` (role escalation blocked by `trg_profiles_protect_role`).
   - Permissions: Default `PUBLIC` `EXECUTE` applies (no `REVOKE` exists in migrations). `SECURITY DEFINER` + explicit `set search_path = public, auth` allows safe execution from `storage.objects` RLS policies without exposing direct `profiles` table reads.
2. **Existing Storage Schema & RLS State:**
   - Supabase creates `storage.buckets` and `storage.objects` with `rowsecurity = true` enabled by default and internal `supabase_storage_admin` table ownership.
   - Zero repository migrations (`20261207000001` through `20261208000008`) create `cafe-photos` or `storage.objects` policies.
   - Live audit confirms `0` existing `storage.objects` policies -> **zero conflicts** with existing policies.
3. **Exact Required Storage Permissions:**
   - **Bucket Visibility (`public = true`):** Required because Flutter calls `_client.storage.from('cafe-photos').getPublicUrl(trimmed)` ([supabase_cafe_repository.dart](file:///c:/Dev/Vibora/lib/features/cafes/data/repositories/supabase_cafe_repository.dart#L266)).
   - **Public Read (`SELECT`):** `to public` (includes `anon` and `authenticated`), strictly `bucket_id = 'cafe-photos'`.
   - **Admin Curated Management (`INSERT`, `UPDATE`, `DELETE`):** `to authenticated`, strictly `bucket_id = 'cafe-photos' and public.is_admin()`.
   - **Normal Authenticated Users & `anon`:** Zero write (`INSERT`/`UPDATE`/`DELETE`) access to `cafe-photos`.
   - **`service_role`:** Server-side Storage uploads/updates/deletes bypass `storage.objects` RLS automatically in Supabase Storage (`BYPASSRLS`).

---

## Part B — Step 1: Create Bucket in Supabase Dashboard (Separate From Policy SQL)

Do **not** create the bucket inside raw user SQL migrations if managing Storage settings in Dashboard UI. Create it cleanly in **Supabase Dashboard -> Storage -> New bucket**:

1. Open your Supabase project -> **Storage** -> **Buckets** -> **New bucket**.
2. Set exact bucket properties:
   - **Name / ID:** `cafe-photos`
   - **Public bucket:** **`ON` (`true`)**
   - **File size limit:** **`5` MB (`5242880` bytes)**
   - **Allowed MIME types:** `image/jpeg`, `image/png`, `image/webp`
3. Save the bucket and confirm it appears in `Storage -> Buckets` with `Public` badge active before applying storage policies.

---

## Part C — Step 2: Apply `cafe-photos` Policies (`storage.objects`)

Once the bucket exists:
- **Primary Method:** Run [phase_4l_storage_policies.sql](file:///c:/Dev/Vibora/data/import/phase_4l_storage_policies.sql) via Supabase SQL Editor (Dashboard -> SQL Editor) or authorized PostgreSQL CLI inside a transaction (`begin; ... commit;`).
- **Ownership Fallback Note (`42501: must be owner of table objects`):** On hosted Supabase, `storage.objects` is owned by `supabase_storage_admin`. If running `CREATE POLICY ON storage.objects` over an external `psql` `postgres` connection returns `42501`, **do not change table ownership or disable RLS**; instead create the exact four policies listed in [phase_4l_storage_policies.sql](file:///c:/Dev/Vibora/data/import/phase_4l_storage_policies.sql) via **Supabase Dashboard -> Storage -> Policies -> `cafe-photos`** (or Supabase CLI dashboard session).

---

## Verification After Setup

Re-run [phase_4k_live_photo_storage_audit.sql](file:///c:/Dev/Vibora/data/import/phase_4k_live_photo_storage_audit.sql) (read-only) and verify:
- `bucket_cafe_photos_exists = true`, `bucket_cafe_photos_is_public = true`
- `file_size_limit_bytes = 5242880`, `allowed_mime_types = {image/jpeg, image/png, image/webp}`
- Exact `4` `cafe-photos` policies (`SELECT`, `INSERT`, `UPDATE`, `DELETE`) reported in Query 2B/2C
- `total_cafe_photos_rows = 0` and `all_five_bandra_active_unpublished_unverified = true`.
