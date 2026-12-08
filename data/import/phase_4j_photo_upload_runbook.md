# VIBORA — Phase 4J: Safe Cafe Photo Upload Runbook

**Scope:** Documentation only. Execute only after physical Bandra photography (`vibora_curated`) or written venue owner clearance (`owner_verified`) is completed. **Never place Supabase `service_role` keys inside Flutter `lib/`, `config/env.json`, or committed files.**

---

## 1. Pre-Upload Bucket Verification & Provisioning (One-Time Setup)

Because repository migrations do not create `cafe-photos` or Storage RLS policies yet, verify the bucket in the **Supabase Dashboard (`Storage -> Buckets`)** or via a read-only SQL check first:

```sql
-- Read-only preflight check (Supabase SQL Editor)
select id, name, public, file_size_limit, allowed_mime_types
from storage.buckets
where id = 'cafe-photos';

select policyname, cmd, roles, qual, with_check
from pg_policies
where schemaname = 'storage'
  and tablename = 'objects'
  and (policyname ilike '%cafe%' or qual ilike '%cafe-photos%' or with_check ilike '%cafe-photos%');
```

**Required Storage Bucket Configuration (Must Match Before Uploading):**
- **Bucket ID / Name:** `cafe-photos`
- **Visibility:** **`public = true`** *(Required because Flutter uses `.storage.from('cafe-photos').getPublicUrl(...)`)*
- **File Size Limit:** `5242880` bytes (`5 MiB`)
- **Allowed MIME Types:** `image/jpeg`, `image/webp`, `image/png`
- **Required `storage.objects` Policies (via Migration / Dashboard):**
  - Public `SELECT` where `bucket_id = 'cafe-photos'`
  - `INSERT` / `UPDATE` / `DELETE` on `bucket_id = 'cafe-photos'` restricted strictly to `public.is_admin()` (with `service_role` server-side upload support); **deny `anon` writes**.

---

## 2. Image Preparation, Format, Size & Naming Standards

| Parameter | Launch Standard | Reason / Enforcement |
|---|---|---|
| **Format** | Progressive `.jpg` (`image/jpeg`) preferred; `.webp` (`image/webp`) accepted | Fast mobile decode inside `CachedNetworkImage`; avoids uncompressed PNG bloat. |
| **Aspect Ratio & Resolution** | **Cover:** Landscape `16:10` or `16:9` (`1600x1000` to `2048x1280` px); **Gallery:** `1600–2048 px` long edge | Matches `CafePreviewCard` (`16/10`) and `CafeDetailsScreen` (`16/8.5`) without cropping distortion. |
| **Target Weight** | `250 KB – 1.2 MB` per photo (`<= 2 MB` recommended; `5 MiB` hard ceiling) | Prevents slow mobile loads and avoids bucket ceiling rejections. |
| **Privacy / EXIF Hygiene** | Strip GPS EXIF metadata from exported JPEGs *after* logging field entrance GPS separately; verify no identifiable customer faces or vehicle plates | Protects visitor & photographer privacy while preserving offline GPS logs. |
| **Deterministic Storage Key (`storage_path`)** | `bandra/<cafe_slug>/01-cover.jpg`<br>`bandra/<cafe_slug>/02-interior.jpg`<br>`bandra/<cafe_slug>/03-food.jpg`<br>`bandra/<cafe_slug>/04-ambience.jpg` | Relative key only — **no leading `/`**, **no `cafe-photos/` prefix**, **no hardcoded URL**. |

**Allowed Slugs for Bandra Phase 4/5:**
`araku-coffee-bandra`, `art-and-charlie-bandra`, `bombay-brioche-bandra`, `subko-mary-lodge-bandra`, `veronicas-bandra`.

---

## 3. How Storage Paths Connect to `public.cafe_photos` & Flutter

1. Object uploaded to Storage bucket `cafe-photos` at key:  
   `bandra/veronicas-bandra/01-cover.jpg`
2. Row inserted into `public.cafe_photos`:  
   - `storage_path = 'bandra/veronicas-bandra/01-cover.jpg'`
   - `source_type = 'vibora_curated'` *(or `'owner_verified'`)*
   - `attribution_text = 'VIBORA Editorial'` *(or `'Kashvi Gidwani / Hunger Inc.'`)*
   - `is_cover = true`, `display_order = 1`, `is_approved = false` *(pending QA; `true` after approval)*
3. Flutter resolves `storage_path` inside `SupabaseCafeRepository.resolvePublicPhotoUrl()` ([L258-L267](file:///c:/Dev/Vibora/lib/features/cafes/data/repositories/supabase_cafe_repository.dart#L258-L267)):  
   `_client.storage.from('cafe-photos').getPublicUrl('bandra/veronicas-bandra/01-cover.jpg')`  
   returning `https://<project-ref>.supabase.co/storage/v1/object/public/cafe-photos/bandra/veronicas-bandra/01-cover.jpg`.

*(Note: Never insert `http://` / `https://` Google Maps or third-party listing URLs into `storage_path` — `import_bandra_cafes.sql` explicitly blocks Google domains, and external CDN hotlinks risk 403/breakage.)*

---

## 4. Step-by-Step Safe Upload Procedure

1. **Verify Photo Readiness:** Confirm shot matches [phase_4i_photo_collection_checklist.md](file:///c:/Dev/Vibora/data/import/phase_4i_photo_collection_checklist.md) (not a banned Google/AI/wrong-branch asset) and record photographer + permission evidence.
2. **Optimize & Name Locally:** Export JPEG (`1600–2048 px` wide, `<= 1.2 MB`, landscape `16:10` for cover) named `01-cover.jpg`.
3. **Upload Object (Admin Dashboard OR Short-Lived Server CLI):**
   - **Option A (Recommended — Zero Local Key Exposure):** Open Supabase Dashboard -> `Storage` -> `cafe-photos` -> create folder `bandra/<cafe_slug>/` -> upload `01-cover.jpg` (`contentType: image/jpeg`, `cacheControl: 31536000`).
   - **Option B (Authorized Admin Script / CLI):** Upload via Supabase Storage REST API / JS admin script in a secure temporary environment reading `SUPABASE_SERVICE_ROLE_KEY` from process memory (`never` saved to `.json`/`.env`/git) using `x-upsert: false` to prevent accidental overwrites.
4. **Verify Storage Object Exists & Loads:** Check the public URL returns HTTP `200 OK` with `Content-Type: image/jpeg` before creating any `public.cafe_photos` row.
5. **Insert Unapproved Metadata Row First (`is_approved = false`):** Create the `public.cafe_photos` row as `is_approved = false` (via admin session / `service_role` REST or SQL — see approval workflow regarding `enforce_cafe_photo_moderation()`), then verify before approving (`is_approved = true`).
