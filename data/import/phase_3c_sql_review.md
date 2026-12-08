# VIBORA — Phase 3C SQL Review & Safety Audit

**Reviewed SQL File:** `data/import/phase_3c_official_enrichment.sql`  
**Date:** 2026-12-08  
**Execution Status:** Not executed (static pre-execution review only).

---

## 1. Schema & Constraint Inspection ([20261207000004](file:///c:/Dev/Vibora/supabase/migrations/20261207000004_create_discovery_collections_and_cafes.sql), [20261207000007](file:///c:/Dev/Vibora/supabase/migrations/20261207000007_security_and_integrity_patch.sql))

1. **`public.cafes.things_to_know`:**
   - Column definition: `things_to_know text[] not null default '{}'::text[]`.
   - Trigger impact: `trg_cafes_updated_at` (`BEFORE UPDATE`) sets `updated_at = now()` whenever a row actually updates. The SQL includes `c.things_to_know is distinct from m.merged_notes` so re-runs skip no-op updates.
   - Status protection: `is_verified = false and is_published = false and is_active = true` ensures verified or published cafes are never modified.
2. **`public.cafe_sources`:**
   - Constraints:
     - `cafe_sources_type_check`: `source_type in ('vibora_editorial', 'google_places', 'official_website', 'curator_visit', 'owner_submission')` -> `'official_website'` passes.
     - `cafe_sources_google_id_check` (Migration `007`): requires `google_place_id is null` when `source_type <> 'google_places'` -> `null` passes.
     - Unique constraint check: `google_place_id text unique` is the **only** unique key besides PK `id`. `idx_cafe_sources_cafe_id` on `(cafe_id, source_type)` is **non-unique**.
   - Attribution: `attribution_required = false`, `attribution_label = null` (does not expose non-attributed source row to `public_cafe_attributions` view).
3. **Excluded Items (Not Repeated / Held):**
   - **Phase 2B exclusions:** `veronicas-bandra.location` and `araku-coffee-bandra`'s `khar-road` secondary link are already handled in [phase_2b_location_station_update.sql](file:///c:/Dev/Vibora/data/import/phase_2b_location_station_update.sql) and are **not repeated**.
   - **Deferred exclusions:** `budget_bracket`, `price_level`, `editorial_summary`, `description`, `why_people_love_it`, `best_suited_for`, `verified_address` (`araku`), `opening_hours_json` (`art-and-charlie`), remaining `location` pins (`3`), `cafe_facilities` (`50` cells), `cafe_collection_links`, `cafe_menus`, and `cafe_photos` remain untouched pending physical verification.

---

## 2. Exact Proposed Changes (Before / After & Evidence)

### Change Set A — `public.cafes.things_to_know` (5 Rows Updated)

| Cafe Slug | Before Value | Proposed After Value *(Merged, Preserving Existing)* | Official Evidence URL |
|---|---|---|---|
| `veronicas-bandra` | `{}` *(initially imported blank)* | `{'Valet car parking available in Ranwar lanes; pickup can take a few minutes.', 'Closed 11:00 AM–12:00 PM and 3:30 PM–5:00 PM on Fridays, Saturdays, and Sundays.', 'Evening dinner service (5:00 PM–11:00 PM) runs till stocks last.'}` | `https://veronicasbombay.com/pages/contact` |
| `araku-coffee-bandra` | `{}` | `{'Features India''s first Modbar espresso system and a manual-brew sensory bar (French Press, V60, AeroPress, Moka Pot, Chemex).', 'Second-level space hosts private tasting menus on booking query (+91-9949211173 / restaurant@arakuoriginals.com).'}` | `https://www.arakucoffee.in/pages/araku-coffee-bandra` |
| `art-and-charlie-bandra` | `{}` | `{'Subko Mini specialty coffee counter operates inside Art & Charlie contemporary art gallery (New Red House, Pali Village).', 'Official gallery hours (11:00 AM–8:00 PM) and Subko counter hours (9:30 AM–6:30 PM daily) conflict on days/times — confirm Monday/Tuesday availability before visiting.'}` | `https://artandcharlie.com/contact/` & `https://www.subko.coffee/pages/locations` |
| `bombay-brioche-bandra` | `{}` | `{'Walk-in seating (reservations not accepted per official site metadata).', '7.5% staff welfare levy applies in addition to applicable taxes and charges.', 'Online catalogue covers both Bandra and Versova outlets; Bandra-specific item availability may vary.'}` | `https://bombaybrioche.com/` & `https://bombaybrioche.com/menu` |
| `subko-mary-lodge-bandra` | `{}` | `{'Flagship Subko Specialty Coffee Roasters, Craft Bakehouse, and Fine Cacao venue housed at Mary Lodge, Chapel Road.'}` | `https://www.subko.coffee/pages/locations` |

### Change Set B — `public.cafe_sources` (`art-and-charlie-bandra`, `INSERT 0 1`)

| Field | Before (`cafe_sources` rows for `art-and-charlie-bandra`) | Proposed New Row | Evidence Source URL |
|---|---|---|---|
| Rows | `1` row: `source_type = 'official_website'`, `source_url = 'https://artandcharlie.com/contact/'` | Add `1` row: `source_type = 'official_website'`, `google_place_id = NULL`, `source_url = 'https://www.subko.coffee/pages/locations'`, `source_fields = {'name','verified_address','food_categories'}`, `attribution_required = false`, `attribution_label = NULL`, `last_verified_at = '2026-12-08T00:00:00Z'` | `https://www.subko.coffee/pages/locations` |

---

## 3. Conflict Handling & Idempotency Analysis

1. **Why `ON CONFLICT` is intentionally NOT used on `public.cafe_sources`:**
   - Because `public.cafe_sources` has no unique index covering `(cafe_id, source_type)` or `(cafe_id, source_type, source_url)` (`idx_cafe_sources_cafe_id` is non-unique), adding an `ON CONFLICT (...)` clause would fail PostgreSQL compilation with SQLSTATE `42P10`.
   - Instead, Statement 3 uses `WHERE NOT EXISTS` matching `(cafe_id, source_type = 'official_website', lower(trim(coalesce(source_url, ''))) = 'https://www.subko.coffee/pages/locations')`. Re-running yields `INSERT 0 0` and creates zero duplicate provenance rows.
2. **Array preservation & deduplication on `public.cafes.things_to_know`:**
   - `unnest(coalesce(c.things_to_know, '{}'::text[]) || d.new_notes) with ordinality` + `group by elem` ordered by `min(ord)` appends new notes after any existing notes, preserves existing text verbatim, eliminates duplicate strings on re-runs, and skips updating rows where `things_to_know` already contains the merged result (`c.things_to_know is distinct from m.merged_notes`).
3. **Transaction safety:**
   - Wrapped in `begin; ... commit;` with precondition guards (`5` active/unverified/unpublished Bandra slugs + primary `artandcharlie.com` source check) and in-transaction postcondition assertions before `commit;`. Any failure aborts the entire batch cleanly under `psql -v ON_ERROR_STOP=1`.
4. **Verification status invariance:**
   - All five cafes remain `is_verified = false` and `is_published = false` (`UPDATE` touches only `things_to_know` + trigger-managed `updated_at`).

---

## 4. Rollback Limitations

1. **Automatic Pre-Commit Rollback:** Fully guaranteed inside `begin; ... commit;` before commit completes.
2. **Post-Commit Compensation Limitations:**
   - **`updated_at` mutation:** `trg_cafes_updated_at` advances `public.cafes.updated_at = now()` on updated rows. SQL rollback cannot restore the exact prior `updated_at` timestamp unless captured beforehand via backup (`pg_dump` or pre-execution row export).
   - **String-level `array_remove` hazard:** Removing Phase 3C notes post-commit via `array_remove(things_to_know, '<note>')` cannot distinguish whether an identical string was already present before Phase 3C vs added by Phase 3C (though initial Bandra import had `{}`).
   - **`cafe_sources` deletion assumption:** Deleting `(cafe_id, source_type = 'official_website', source_url = 'https://www.subko.coffee/pages/locations')` assumes no separate workflow edited or referenced that specific provenance `id` after Phase 3C.
   - **Recommended safeguard:** Take a local `pg_dump` table backup (as in pre-import procedure) before running Phase 3C against production.

---

## 5. Expected Execution Counts

- **`UPDATE public.cafes` (`things_to_know`):** **`UPDATE 5`** on first run (`UPDATE 0` on subsequent re-runs).
- **`INSERT INTO public.cafe_sources`:** **`INSERT 0 1`** on first run (`INSERT 0 0` if `https://www.subko.coffee/pages/locations` already exists for `art-and-charlie-bandra`).
- **Role required:** `psql` connected as `postgres` (`BYPASSRLS`) with working directory `C:\Dev\Vibora`.
