# Phase 4D SQL Review — Safe Bombay Brioche Menu Deactivation

- **Target Cafe Slug:** `bombay-brioche-bandra` (Bombay Brioche Bandra)
- **Target Table / Column:** `public.cafe_menus.is_active` (`true` -> `false`)
- **Primary Script:** [phase_4d_deactivate_bombay_brioche_menu.sql](file:///c:/Dev/Vibora/data/import/phase_4d_deactivate_bombay_brioche_menu.sql)
- **Basis:** [phase_4c_bombay_brioche_menu_audit.md](file:///c:/Dev/Vibora/data/import/phase_4c_bombay_brioche_menu_audit.md), [20261207000004_create_discovery_collections_and_cafes.sql](file:///c:/Dev/Vibora/supabase/migrations/20261207000004_create_discovery_collections_and_cafes.sql), and [20261207000005_enable_rls_policies.sql](file:///c:/Dev/Vibora/supabase/migrations/20261207000005_enable_rls_policies.sql)

---

## 1. Scope & Target Isolation

The transaction modifies **only** the single `public.cafe_menus` row belonging to `bombay-brioche-bandra` (`UPDATE 1`):

- **Cafe precondition (`public.cafes`):** Confirms `count(*) = 1` where `slug = 'bombay-brioche-bandra'`, `is_verified = false`, `is_published = false`, and `is_active = true`.
- **Menu precondition (`public.cafe_menus`):** Confirms `count(*) = 1` for that `cafe_id` with `title = 'Main Menu'`, `is_active = true`, and `last_verified_at is null`.
- **Menu items precondition (`public.cafe_menu_items`):** Confirms `count(*) = 122` linked to that `menu_id`.
- **Update statement isolation:** Uses a scalar subquery `where id = (select m.id ...)` joined to `c.slug = 'bombay-brioche-bandra'` with `m.title = 'Main Menu'`, `m.is_active = true`, and `m.last_verified_at is null`. PostgreSQL rejects scalar subqueries returning more than one row, preventing accidental multi-row updates.

**Explicitly untouched tables and columns:**
- `public.cafes`: no changes to `is_verified`, `is_published`, `is_active`, `budget_bracket`, `price_level`, coordinates, station links, or editorial fields.
- `public.cafe_menu_items`: zero `DELETE` or `UPDATE` statements; all `122` items remain preserved under the inactive `Main Menu` row.
- All other cafes (including `araku-coffee-bandra`, `art-and-charlie-bandra`, `subko-mary-lodge-bandra`, and `veronicas-bandra`): untouched and post-checked in the postcondition `do $$` guard.

---

## 2. Schema, Triggers & RLS Alignment

### `public.cafe_menus` (`20261207000004_create_discovery_collections_and_cafes.sql`)
- Columns: `id`, `cafe_id`, `title` (default `'Main Menu'`), `currency` (`'INR'`), `source_origin` (`'curator_verified' | 'owner_submitted' | 'official_menu'`), `source_attribution`, `last_verified_at`, `is_active` (default `true`), `created_at`, `updated_at`.
- Trigger: `trg_cafe_menus_updated_at` (`BEFORE UPDATE` executing `public.set_updated_at()`) automatically bumps `cafe_menus.updated_at = now()` on commit. `public.cafes` and `public.cafe_menu_items` triggers are not fired.

### Row-Level Security (`20261207000005_enable_rls_policies.sql`)
- Public `anon` / `authenticated` `SELECT` policies require `cafe_menus.is_active = true` and `cafe_menu_items.is_available = true`.
- Setting `cafe_menus.is_active = false` prevents public reads (including via `cafe_menu_items` RLS joins) while retaining all `122` rows in storage for curator inspection and later Bandra 16th Road verification.
- Note on execution role: write policies require `public.is_admin()` (or `postgres` with `BYPASSRLS` in `psql`).

---

## 3. Before vs. After State

| Entity / Field | Before Transaction | After `COMMIT` |
|---|---|---|
| `cafes` (`bombay-brioche-bandra`) `is_verified` / `is_published` / `is_active` | `false` / `false` / `true` | `false` / `false` / `true` (unchanged) |
| `cafe_menus` (`Main Menu`) `is_active` | `true` | `false` |
| `cafe_menus` (`Main Menu`) `source_origin` | `'official_menu'` | `'official_menu'` (unchanged) |
| `cafe_menus` (`Main Menu`) `last_verified_at` | `NULL` | `NULL` (unchanged) |
| `cafe_menus` (`Main Menu`) `updated_at` | Prior timestamp | `now()` (via `trg_cafe_menus_updated_at`) |
| `cafe_menu_items` count | `122` | `122` (all preserved) |
| Other 4 Bandra cafes (`is_verified` / `is_published` / `is_active`) | `false` / `false` / `true` | `false` / `false` / `true` (unchanged) |

---

## 4. Transaction & Guard Guarantees

- Runs inside `begin; ... commit;` with `set local search_path = public, extensions;`.
- Any mismatch in preconditions (missing cafe, wrong verification/publish/active flags, non-1 menu count, inactive menu, non-null `last_verified_at`, or menu item count != `122`) raises an exception and aborts before modifying data.
- Any mismatch in postconditions (active menu count != `0`, inactive menu count != `1`, preserved items != `122`, or altered status flags on `bombay-brioche-bandra` or any of the 4 sibling Bandra cafes) raises an exception and rolls back the transaction before `commit;`.
- Post-commit read-only `SELECT` query outputs the final counts and flags for operator verification.

---

## 5. Rollback, Re-Activation & CSV Re-Run Considerations

1. **Rollback / Re-Activation Options (commented in Section 5 of the SQL script):**
   - **Option A (Immediate Compensating Rollback):** Re-sets `is_active = true` on `bombay-brioche-bandra`'s inactive `Main Menu` (`where m.title = 'Main Menu' and m.is_active = false`). Note that `cafe_menus.updated_at` was bumped by `trg_cafe_menus_updated_at` and does not revert automatically without a prior row snapshot.
   - **Option B (Controlled Post-Verification Re-Activation):** Intended for use only after verifying item parity at Bombay Brioche's 16th Road, Bandra outlet — sets `is_active = true`, `source_origin = 'curator_verified'`, updated `source_attribution`, and `last_verified_at = now()`.
2. **CSV / Import Idempotency Caveat:**
   - [bandra_cafe_menus_import.csv](file:///c:/Dev/Vibora/data/import/bandra_cafe_menus_import.csv) still sets `menu_is_active = true` for `bombay-brioche-bandra`, and `supabase/import/import_bandra_cafes.sql` permits updates while `c.is_verified = false`, `c.is_published = false`, `m.last_verified_at is null`, and `m.source_origin = 'official_menu'`.
   - Re-running `import_bandra_cafes.sql` before Bandra outlet parity verification would therefore flip `is_active` back to `true` unless the CSV row's `menu_is_active` is updated to `false` or the CSV import is held until parity verification.
