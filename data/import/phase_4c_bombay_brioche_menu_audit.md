# VIBORA — Phase 4C: Bombay Brioche Menu Launch Safety Audit

**Date:** 2026-12-08  
**Target Cafe:** `Bombay Brioche` (`slug = bombay-brioche-bandra`)  
**Menu Under Review:** `Main Menu` (`122` `cafe_menu_items` rows; `source_origin = 'official_menu'`; `last_verified_at = NULL`; currently `is_active = true`)  
**Recommendation:** **`TEMPORARILY DEACTIVATE`** (`cafe_menus.is_active = false`) before any publication of `bombay-brioche-bandra`, unless full Bandra outlet parity is verified first. **Do not delete the 122 menu rows.**  
*(Read-only audit only: no SQL executed, no Supabase records modified, no Flutter files modified, no cafe published.)*

---

## 1. Can All 122 Imported Menu Items Be Verified as Belonging to Bombay Brioche Bandra?

**Answer: No.**

1. **Unified Two-Outlet Website Source:** All `122` unique items (`128` raw JSON-LD entries deduplicated cleanly) originate from `https://bombaybrioche.com/menu`, which presents one unified menu titled **`Bandra & Versova`**. Both `#versova` and `#bandra` Schema.org `Restaurant` objects point to the exact same `"hasMenu": "https://bombaybrioche.com/menu.html"`.
2. **Zero Per-Outlet Availability Metadata:** The page's inline `MENU DATA` array has `0` outlet filters (`bandra`-only vs `versova`-only), references `"JP Road"` (Versova) on the menu page, and includes an explicit footer disclaimer: *"Menu images are for representation; actual items may vary."*
3. **Unverified Audit State in Dataset:** In [bandra_cafe_menus_import.csv](file:///c:/Dev/Vibora/data/import/bandra_cafe_menus_import.csv), `menu_last_verified_at` is intentionally blank (`NULL`) and `source_attribution` states: `https://bombaybrioche.com/menu (Unified Bandra & Versova catalogue; Bandra-specific availability unconfirmed)`.

---

## 2. Does the Current App Present These Items as Verified Menu Highlights?

**Answer: Yes — unconditionally.** Tracing every layer from PostgreSQL RLS to Flutter UI confirms there is no check for `last_verified_at` or `source_attribution`:

| Layer | Exact Observed Behavior | File & Line |
|---|---|---|
| **1. Database RLS (`cafe_menus` & `cafe_menu_items`)** | Exposes every row with `cafe_menus.is_active = true` and `cafe_menu_items.is_available = true` to `anon` and `authenticated` users as soon as the parent cafe has `is_published = true` and `is_active = true`. **Does not inspect `last_verified_at`.** | [20261207000005](file:///c:/Dev/Vibora/supabase/migrations/20261207000005_enable_rls_policies.sql#L193-L235) |
| **2. Repository Query (`_cafeDetailSelect`)** | Selects `cafe_menus(id, title, currency, source_origin, source_attribution, is_active, cafe_menu_items(...))`. **Omits `last_verified_at` completely.** | [supabase_cafe_repository.dart](file:///c:/Dev/Vibora/lib/features/cafes/data/repositories/supabase_cafe_repository.dart#L69-L73) |
| **3. Entity Mapper (`CafePreview.fromSupabaseJson`)** | Includes every active menu (`is_active == true`) into `sampleMenu` (`122` items) and collects all `is_signature == true` items (`5` items) into `whatToTry`. **Ignores `last_verified_at` and `source_attribution`.** | [cafe_preview.dart](file:///c:/Dev/Vibora/lib/features/cafes/domain/entities/cafe_preview.dart#L373-L399) |
| **4. Detail UI (`CafeDetailsScreen`)** | Displays the heading **`"Verified Menu Highlights"`** directly above all `122` items (and **`"SIGNATURES TO TRY"`** when `whyPeopleLoveIt` + `whatToTry` are non-empty), without showing `source_attribution` or any outlet-parity warning. | [cafe_details_screen.dart](file:///c:/Dev/Vibora/lib/features/cafes/presentation/screens/cafe_details_screen.dart#L298-L315), [#L370-L457](file:///c:/Dev/Vibora/lib/features/cafes/presentation/screens/cafe_details_screen.dart#L370-L457) |

Because `is_active = true` on `bombay-brioche-bandra`'s `Main Menu`, flipping `bombay-brioche-bandra` to `is_published = true` would immediately advertise 122 unconfirmed items to users as **`Verified Menu Highlights`**.

---

## 3. What Happens in the UI if `cafe_menus.is_active` Is `false`?

Both the database security layer and the Flutter mapper handle `cafe_menus.is_active = false` cleanly:

1. **Blocked at Database RLS Layer:** Both `"Active menus for published cafes are readable"` (`cafe_menus`) and `"Available menu items for published cafes are readable"` (`cafe_menu_items`) require `is_active = true` for `anon` and standard `authenticated` users. Neither the menu nor any of the 122 items is returned by Supabase queries.
2. **Filtered in Flutter Mapper (`Admin` defense-in-depth):** Even if a privileged session returns an inactive menu row, [CafePreview.fromSupabaseJson](file:///c:/Dev/Vibora/lib/features/cafes/domain/entities/cafe_preview.dart#L376-L378) explicitly skips it:
   ```dart
   if (!JsonParseUtils.asBool(menuMap['is_active'], fallback: true)) {
     continue;
   }
   ```
3. **Graceful UI Rendering on `CafeDetailsScreen`:**
   - `cafe.sampleMenu` becomes empty (`[]`), and `cafe.whatToTry` becomes empty (`[]`).
   - `CafeDetailsScreen` ([lines 382–397](file:///c:/Dev/Vibora/lib/features/cafes/presentation/screens/cafe_details_screen.dart#L382-L397)) renders a styled bordered notice box:
     > **`"Menu items for Bombay Brioche are pending verification."`**
   - `SIGNATURES TO TRY` is cleanly omitted (`if (cafe.whatToTry.isNotEmpty)`).

---

## 4. Does Temporarily Deactivating This Menu Safely Hide Unverified Items Without Affecting the Cafe Listing?

**Answer: Yes — completely safe and reversible.**

- **Zero Impact on Discovery Cards or Nearby Search:**
  - `SupabaseCafeRepository.selectPublishedCafes` (`_cafeSummarySelect`, [supabase_cafe_repository.dart](file:///c:/Dev/Vibora/lib/features/cafes/data/repositories/supabase_cafe_repository.dart#L52-L68)) does **not** join `cafe_menus`.
  - `find_nearby_cafes` PostGIS RPC ([migration 007](file:///c:/Dev/Vibora/supabase/migrations/20261207000007_security_and_integrity_patch.sql#L153-L274)) does **not** join `cafe_menus`.
  - `fetchCafeById` uses a nested `left join` (`_cafeDetailSelect`), so the `cafes` record loads normally when `cafe_menus` returns `[]`.
- **All 122 Items Preserved Intact:** Setting `cafe_menus.is_active = false` leaves all `122` `cafe_menu_items` rows, prices, descriptions, `display_order`, `is_signature`, and IDs intact in PostgreSQL so zero scraping/re-entry work is lost.
- **Operational Caveat for CSV Re-runs:** Keep `menu_is_active` aligned if re-running [import_bandra_cafes.sql](file:///c:/Dev/Vibora/supabase/import/import_bandra_cafes.sql) later, or wait to reactivate `is_active = true` + populate `last_verified_at` until the 16th Road Bandra parity check completes.

---

## 5. Final Recommendation

### **`TEMPORARILY DEACTIVATE`**

- Before publishing `bombay-brioche-bandra` (assuming all Category A blockers — entrance pin, `budget_bracket`, cover photo, factual copy — are ready first), set `cafe_menus.is_active = false` for `bombay-brioche-bandra`'s `'Main Menu'` rather than keeping it `is_active = true` *(or complete the 16th Road Bandra outlet-parity audit on all 122 items first and set `last_verified_at` at the same time)*.
- This ensures zero unverified Versova/shared items are ever presented under **`"Verified Menu Highlights"`**, while keeping the Bombay Brioche listing, card, station link, and all 122 preserved menu rows cleanly intact for rapid post-parity activation.
