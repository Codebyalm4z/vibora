# Phase 4L SQL Review — `cafe-photos` Storage Policies

- **SQL File:** [phase_4l_storage_policies.sql](file:///c:/Dev/Vibora/data/import/phase_4l_storage_policies.sql)
- **Plan Reference:** [phase_4l_storage_configuration_plan.md](file:///c:/Dev/Vibora/data/import/phase_4l_storage_configuration_plan.md)
- **Function Basis:** `public.is_admin()` in [20261207000002](file:///c:/Dev/Vibora/supabase/migrations/20261207000002_enable_extensions_and_helpers.sql#L102-L120)

---

## 1. Policy Isolation & Least-Privilege Review

| Policy Name | Command | Role | `USING` | `WITH CHECK` |
|---|---|---|---|---|
| `Public read access for cafe-photos` | `SELECT` | `public` (`anon`, `authenticated`) | `bucket_id = 'cafe-photos'` | — |
| `Admins upload cafe-photos` | `INSERT` | `authenticated` | — | `bucket_id = 'cafe-photos' and public.is_admin()` |
| `Admins update cafe-photos` | `UPDATE` | `authenticated` | `bucket_id = 'cafe-photos' and public.is_admin()` | `bucket_id = 'cafe-photos' and public.is_admin()` |
| `Admins delete cafe-photos` | `DELETE` | `authenticated` | `bucket_id = 'cafe-photos' and public.is_admin()` | — |

- **Normal `authenticated` & `anon` users:** Cannot upload, update, or delete objects in `cafe-photos` (`public.is_admin()` evaluates `false`).
- **`service_role` operations:** Server-side Storage uploads and updates retain full permission (`BYPASSRLS`).
- **Unrelated buckets / policies:** Untouched; `DROP POLICY IF EXISTS` targets only the four exact policy names above, and every policy clause filters on `bucket_id = 'cafe-photos'`.

---

## 2. Precondition & Postcondition Safety Guards

1. **Precondition Snapshot & Assertions (`Section 1`):**
   - Captures initial `public.cafe_photos` row count into transaction-scoped `temp_pre_phase4l_counts` (`on commit drop`) prior to any policy modifications.
   - Verifies `public.is_admin()` exists via `to_regprocedure('public.is_admin()')`.
   - Verifies `storage.objects` already has `rowsecurity = true` (without issuing `ALTER TABLE storage.objects`).
   - Verifies bucket `cafe-photos` exists in `storage.buckets` with `public = true`, `file_size_limit = 5242880` (`5 MiB`), and exact `allowed_mime_types = {image/jpeg, image/png, image/webp}` (`@>` and `<@`, including explicit `NULL` check).
   - **Fail-Closed Write-Policy Guard:** Checks `pg_policies` for `storage.objects` (`cmd in ('INSERT', 'UPDATE', 'DELETE', 'ALL')`) excluding the four exact Phase 4L policy names. Because permissive PostgreSQL RLS policies combine with `OR`, any unexpected external write policy could widen access to `cafe-photos`; if any is found, the script raises an exception naming the conflicting policy/command pairs and aborts before dropping or creating anything (never modifying unrelated policies).
2. **Postcondition Assertions (`Section 3`):**
   - Confirms all `4` named `cafe-photos` policies exist on `storage.objects` with `cafe-photos` scoping.
   - Compares final `public.cafe_photos` count against `temp_pre_phase4l_counts.initial_photo_count` (`is distinct from`) and raises an exception only if rows were added or removed during the transaction.
   - Confirms all `5` Bandra cafes stay `is_active = true`, `is_published = false`, `is_verified = false`.
3. **Zero Side-Effects on App Tables:** Script makes zero changes to `public.cafe_photos`, `public.cafes`, menus, locations, or Flutter code.

---

## 3. Execution & Idempotency Considerations

- **Safely Rerunnable Across Phases:** Replacing the earlier hardcoded `= 0` `public.cafe_photos` postcondition check with a pre/post count comparison (`temp_pre_phase4l_counts`) ensures `phase_4l_storage_policies.sql` can be safely re-run even after cafe photo rows exist in `public.cafe_photos`. `drop policy if exists ...; create policy ...;` refreshes only the four named `cafe-photos` policies inside `begin; ... commit;`.
- **Supabase Table-Owner Caveat:** Because `storage.objects` is managed by Supabase (`supabase_storage_admin`), execute via **Supabase Dashboard -> SQL Editor**; if an external `psql` role raises `42501: must be owner of table objects`, create the identical 4 policies directly in **Supabase Dashboard -> Storage -> Policies -> `cafe-photos`**.
