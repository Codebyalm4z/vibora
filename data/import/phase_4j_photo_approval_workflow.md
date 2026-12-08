# VIBORA — Phase 4J: Cafe Photo Moderation & Approval Workflow

**Purpose:** Ensure every photo shown on VIBORA passes licensing verification, branch verification, and visual QA before becoming publicly visible.

---

## 1. Security & Moderation Enforcement Stack

| Layer | Enforcement Mechanism | Protection Guaranteed |
|---|---|---|
| **DB Default** (`007` L16–17) | `cafe_photos.is_approved` defaults to `false` | New rows are never accidentally live unless explicitly approved. |
| **Trigger** (`007` L29–67) | `enforce_cafe_photo_moderation()` (`BEFORE INSERT OR UPDATE`) | Non-admin / non-`service_role` sessions can only insert `community_upload` with `is_approved = false`, and **cannot run any `UPDATE`** (`is_approved`, `is_cover`, `cafe_id`, `source_type`). |
| **Table Grants** (`008` L37) | `authenticated` has `INSERT, DELETE` only (no `UPDATE`) | Client sessions cannot attempt row approval or caption tampering. |
| **DB RLS** (`005` L153–190) | Public `SELECT` requires `is_approved = true` AND parent cafe `is_published = true AND is_active = true` | Unapproved photos (`is_approved = false`) AND photos for draft cafes remain invisible to `anon` & `authenticated` queries. |
| **Flutter Client** (`cafe_preview.dart` L402) | `.where((p) => asBool(p['is_approved'], fallback: false))` | Second-layer filter prevents UI rendering even if a privileged admin token returns unapproved rows. |

---

## 2. Critical Execution Detail for `vibora_curated` / `owner_verified` Rows & Approvals

Because `public.enforce_cafe_photo_moderation()` checks:
```sql
if coalesce(auth.role(), '') = 'service_role' or public.is_admin() then
  return new;
end if;
```
raw `psql` sessions connected as `postgres` **without** PostgREST/Supabase JWT context have `auth.role() = NULL` and `auth.uid() = NULL`, causing `INSERT` with `source_type in ('vibora_curated', 'owner_verified')` or `UPDATE ... SET is_approved = true` to raise an exception!

**Approved Execution Channels Only:**
1. **Admin User Authenticated via Supabase Studio / PostgREST (`public.is_admin() = true`):** User holds `app_metadata.role = 'admin'` or `profiles.role = 'admin'`.
2. **Trusted Server-Side Admin Session / Script (`service_role` in CI/local terminal memory — never in Flutter):** Sets `auth.role() = 'service_role'` via PostgREST / Supabase Admin API (or scoped transaction session claim only where authorized).
3. *(Note for `supabase/import/import_bandra_cafes.sql` Section 9:)* Running Section 9 over `postgres` without JWT claims will likewise trip `trg_cafe_photos_moderation` unless executed in a `service_role` / `is_admin()` context. Document this before running bulk CSV photo imports.

---

## 3. Five-Stage Approval Workflow (Upload -> Live Cover)

1. **Stage 1 — Asset & License Gate (Offline):**
   - Confirm exact branch match (e.g. Ranwar vs. Lower Parel for Veronica's; 16th Rd Bandra vs. Versova for Bombay Brioche; non-AI image for ARAKU).
   - Confirm either original VIBORA capture (`vibora_curated`) or archived written venue/photographer grant (`owner_verified`).
2. **Stage 2 — Storage Object Upload (`cafe-photos`):**
   - Upload `bandra/<slug>/01-cover.jpg` to `cafe-photos` (`public = true`) and verify HTTP `200 OK` public resolution.
3. **Stage 3 — Stage Pending Row (`is_approved = false`):**
   - Insert into `public.cafe_photos` with:
     - `cafe_id`, `source_type`, `storage_path = 'bandra/<slug>/01-cover.jpg'`, `caption`, `attribution_text`, `attribution_url`, `display_order = 1`, `is_cover = true`, `is_approved = false`.
   - Confirm `is_approved = false` keeps the row completely invisible via public `anon` REST queries.
4. **Stage 4 — Moderator / Admin Approval (`is_approved = true`):**
   - Using an authenticated `is_admin()` session or `service_role` admin workflow:
     - Inspect rendered image quality, framing (`16:10` card / `16:8.5` hero), zero customer faces, and correct attribution string.
     - Update the existing single cover row (`is_approved = true`) and verify only **1** `is_cover = true` row exists per cafe.
5. **Stage 5 — Cafe Publication Readiness:**
   - Note that setting `cafe_photos.is_approved = true` while `cafes.is_published = false` **still keeps the cafe and photo private**. Photos only surface in `CafePreviewCard` and `CafeDetailsScreen` once the cafe passes all launch gates (Phase 4E/4H/4I) and transitions to `is_published = true`.
