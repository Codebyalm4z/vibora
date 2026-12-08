# Phase 4K Guide: Running the Live Supabase Photo Storage Audit Safely

**Audit Script:** [phase_4k_live_photo_storage_audit.sql](file:///c:/Dev/Vibora/data/import/phase_4k_live_photo_storage_audit.sql)  
**Target Client:** PostgreSQL 19 `psql.exe` (`C:\Program Files\PostgreSQL\19\bin\psql.exe`) on Windows PowerShell 5.1  
**Mode:** Strictly read-only (`SELECT` statements only — zero writes, zero DDL, zero storage uploads).

---

## 1. Prerequisites (Terminal Only — Never Commit Credentials)

1. Confirm your PostgreSQL 19 `psql.exe` binary is installed at `C:\Program Files\PostgreSQL\19\bin\psql.exe`.
2. Set `PGCLIENTENCODING=UTF8` and set `$env:SUPABASE_DB_URL` only in your temporary PowerShell session using the **Session Pooler / Direct Postgres URI** from the Supabase Dashboard (`Connect` -> `Session pooler` for IPv4 Windows networks, or direct `db.<project-ref>.supabase.co:5432` if IPv6 is active). Do **not** embed `service_role` keys or commit credentials to the repo.

```powershell
Set-Location C:\Dev\Vibora
$env:PGCLIENTENCODING = "UTF8"
$env:SUPABASE_DB_URL = "<YOUR_SESSION_POOLER_OR_DIRECT_POSTGRES_URI>"
```

---

## 2. Recommended Execution Commands

### Option A: Interactive Terminal Review (`ON_ERROR_STOP=1` + Pager Disabled)
```powershell
& 'C:\Program Files\PostgreSQL\19\bin\psql.exe' $env:SUPABASE_DB_URL -v ON_ERROR_STOP=1 -P pager=off -f data/import/phase_4k_live_photo_storage_audit.sql
```

### Option B: Save Output Report Locally to Scratch Folder (Outside Git Repo)
```powershell
& 'C:\Program Files\PostgreSQL\19\bin\psql.exe' $env:SUPABASE_DB_URL -v ON_ERROR_STOP=1 -P pager=off -f data/import/phase_4k_live_photo_storage_audit.sql | Out-File -Encoding utf8 "$env:TEMP\phase_4k_audit_output.txt"
```

---

## 3. What to Check in the Output

1. **Section 1 (`storage.buckets` — Queries 1A & 1B):**
   - Check `cafe_photos_bucket_exists = true`, **`is_public = true`** (required because Flutter calls `getPublicUrl()`), `file_size_limit_bytes` (recommended `5242880` / `5 MiB`), and `allowed_mime_types` (`image/jpeg`, `image/webp`, `image/png`).
   - If `cafe_photos_bucket_exists = false`, create and configure `cafe-photos` before any photo upload.
2. **Section 2 (`storage.objects` `pg_policies` — Queries 2A, 2B & 2C):**
   - Verify `rls_enabled = true` on `storage.objects`.
   - Confirm public `SELECT` exists for `cafe-photos`, while `INSERT`, `UPDATE`, and `DELETE` are restricted to `public.is_admin()` (or server-side `service_role`) — **never** `anon`.
3. **Section 3 (`public.cafe_photos` Schema, Constraints, Grants & Triggers — Queries 3A–3E):**
   - Confirm columns include `is_cover`, `is_approved` (default `false`), `source_type`, `storage_path`, `attribution_text`.
   - Confirm `trg_cafe_photos_moderation` (`enforce_cafe_photo_moderation()`) is `ENABLED`, and note its session check (`auth.role() = 'service_role' or public.is_admin()`) before staging future curated photo inserts.
4. **Section 4 (`public.cafe_photos` Data — Queries 4A–4E):**
   - Inspect live counts globally and for each of the 5 Bandra cafes (`0` expected initially).
   - Confirm Query 4D (duplicate `storage_path`) and Query 4E (multiple covers or Google URLs) return **`0` rows**.
5. **Section 5 (Cafe Status & Summary Gate — Queries 5A & 5B):**
   - Confirm `all_five_bandra_active_unpublished_unverified = true`.

---

## 4. Cleanup After Inspection

Clear the temporary session connection string when finished:
```powershell
Remove-Item Env:SUPABASE_DB_URL -ErrorAction SilentlyContinue
```
