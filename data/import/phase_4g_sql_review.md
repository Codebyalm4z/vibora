# Phase 4G SQL Review — Controlled Editorial Content Update

- **Script Under Review:** [phase_4g_editorial_update.sql](file:///c:/Dev/Vibora/data/import/phase_4g_editorial_update.sql)
- **Editorial Source:** [phase_4f_1_final_editorial_drafts.md](file:///c:/Dev/Vibora/data/import/phase_4f_1_final_editorial_drafts.md)
- **Schema & Policy Basis:** [20261207000004_create_discovery_collections_and_cafes.sql](file:///c:/Dev/Vibora/supabase/migrations/20261207000004_create_discovery_collections_and_cafes.sql) and [20261207000005_enable_rls_policies.sql](file:///c:/Dev/Vibora/supabase/migrations/20261207000005_enable_rls_policies.sql)

---

## 1. Schema & Trigger Alignment (`public.cafes`)

- **`editorial_summary`:** `text not null default ''` (no check constraint or character limit).
- **`description`:** `text not null default ''` (no check constraint or character limit).
- **`things_to_know`:** `text[] not null default '{}'::text[]` (not included in any `SET` clause).
- **Trigger:** `trg_cafes_updated_at` (`BEFORE UPDATE` executing `public.set_updated_at()`) automatically bumps `public.cafes.updated_at = now()` for each updated row.
- **RLS / Execution Role:** Public writes are disallowed; script is executed with `postgres` (`BYPASSRLS`) or an admin role satisfying `public.is_admin()`. Setting `$env:PGCLIENTENCODING = "UTF8"` preserves UTF-8 en-dashes (`–`) and em-dashes (`—`) cleanly.

---

## 2. Exact Update Scope & Field Isolation

| Cafe Slug | `editorial_summary` Action | `description` Action | Expected Pre-Update State | Expected Post-Update State |
|---|---|---|---|---|
| `araku-coffee-bandra` | Updated from `''` to Phase 4F.1 summary | Updated from `''` to Phase 4F.1 description | `summary = ''`, `description = ''`, `2` `things_to_know` | Refined copy set; `2` `things_to_know` preserved |
| `art-and-charlie-bandra` | **Not touched (omitted from `SET` clause)** | Updated from `''` to Phase 4F.1 description | Verified Subko Mini summary, `description = ''`, `2` `things_to_know` | Existing `editorial_summary` preserved verbatim; description set; `2` `things_to_know` preserved |
| `veronicas-bandra` | Updated from `''` to Phase 4F.1 summary | Updated from `''` to Phase 4F.1 description | `summary = ''`, `description = ''`, `3` `things_to_know` | Refined copy set; `3` `things_to_know` preserved |
| `bombay-brioche-bandra` | Updated from `''` to Phase 4F.1 summary | Updated from `''` to Phase 4F.1 description | `summary = ''`, `description = ''`, `3` `things_to_know`; menu `is_active = false` (`122` items) | Refined copy set; `3` `things_to_know` preserved; menu still inactive (`122` items) |
| `subko-mary-lodge-bandra` | Updated from `''` to Phase 4F.1 summary | Updated from `''` to Phase 4F.1 description | `summary = ''`, `description = ''`, `1` `things_to_know` | Refined copy set; `1` `things_to_know` preserved |

**Explicitly untouched columns & tables:**
- `things_to_know`, `verified_address`, `location`, `opening_hours_json`, `budget_bracket`, `price_level`, `is_verified`, `is_published`, `is_active`, `cafe_photos`, `cafe_facilities`, `cafe_station_links`, `cafe_sources`, `cafe_menus`, and `cafe_menu_items`.

---

## 3. Transaction, Precondition & Postcondition Guards

1. **Pre-Update Snapshot (`temp_pre_phase4g_cafes on commit drop`):** Captures existing `editorial_summary`, `description`, `things_to_know`, `verified_address`, `location::bytea`, `opening_hours_json`, `budget_bracket`, `price_level`, status flags, and `cafe_photos` count for the 5 target slugs.
2. **Precondition Assertions (`Section 1`):**
   - Requires exact `5` matching rows with `is_verified = false`, `is_published = false`, `is_active = true`.
   - Asserts `art-and-charlie-bandra.editorial_summary` equals the existing verified Subko Mini string verbatim, the other `4` `editorial_summary` columns equal `''`, and all `5` `description` columns equal `''`.
   - Asserts exact Phase 3C `things_to_know` array lengths (`2, 2, 3, 3, 1`).
   - Asserts `bombay-brioche-bandra` still has `0` active menus, `1` inactive `'Main Menu'`, and `122` `cafe_menu_items`.
3. **Postcondition Assertions (`Section 3`):**
   - Verifies all `5` final `editorial_summary` and `description` values against the exact Phase 4F.1 text (including `art-and-charlie-bandra.editorial_summary` unchanged).
   - Diffs `things_to_know`, `verified_address`, `location::bytea`, `opening_hours_json`, `budget_bracket`, `price_level`, status flags, and `cafe_photos` count against `temp_pre_phase4g_cafes` (`is not distinct from`), raising an exception and rolling back the entire transaction on any drift.
   - Re-verifies `bombay-brioche-bandra` menu remains inactive with `122` preserved items.
4. **Read-Only Post-Commit Check & Rollback:**
   - `Section 4` outputs final `slug`, flags, character counts, `things_to_know` cardinality, copy columns, `all_menus_inactive`, and `menu_item_count`.
   - `Section 5` provides a commented manual compensating rollback restoring `''` on updated fields without clearing `art-and-charlie-bandra.editorial_summary`.
