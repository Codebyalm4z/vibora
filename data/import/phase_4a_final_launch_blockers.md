# VIBORA — Phase 4A: Final Launch Blockers (Corrected)

**Date:** 2026-12-08  
**Supersedes Blocker Priority in:** [phase_4_launch_readiness_plan.md](file:///c:/Dev/Vibora/data/import/phase_4_launch_readiness_plan.md)  
**Confirmed Live Audit Baseline (Phase 3D):**
- `suspected_mojibake = false`
- `duplicate_notes = false`
- UTF-8 bytes in `public.cafes.things_to_know` are valid and intact -> **Encoding corruption is REMOVED as a launch blocker.**
- All 5 Bandra cafes remain `is_active = true`, `is_verified = false`, `is_published = false`.  
*(Note: No Supabase connection, SQL execution, publication, or Flutter code edits were made during this audit.)*

---

## 1. Flutter UI Audit: `NULL` `budget_bracket` & `price_level` Findings

### A. `price_level`
- [supabase_cafe_repository.dart](file:///c:/Dev/Vibora/lib/features/cafes/data/repositories/supabase_cafe_repository.dart#L55) fetches `price_level`, **but `CafePreview`, `CafePreviewCard`, and `CafeDetailsScreen` do not parse or display `price_level` anywhere.**
- Result: `price_level = NULL` displays **no assumed value** in the Flutter UI and is **not** a misleading UI risk.

### B. `budget_bracket` (`NULL` -> Silent Assumed `"Under ₹500"` Bug)
Unlike `price_level`, a `NULL` `budget_bracket` in Supabase **actively displays a false `"Under ₹500"` label** across five exact code locations:

| # | File & Line | Exact Behavior When DB `budget_bracket` is `NULL` | User-Facing Misleading Output |
|---|---|---|---|
| 1 | [cafe_preview.dart](file:///c:/Dev/Vibora/lib/features/cafes/domain/entities/cafe_preview.dart#L41-L43), [#L456](file:///c:/Dev/Vibora/lib/features/cafes/domain/entities/cafe_preview.dart#L456), [#L470-L474](file:///c:/Dev/Vibora/lib/features/cafes/domain/entities/cafe_preview.dart#L470-L474) | `CafePreview.fromSupabaseJson` calls `BudgetBracket.fromWire(json['budget_bracket'])`, which runs `tryParse(raw) ?? BudgetBracket.under500`, setting `budgetBracket = under500` and `samplePriceTier = 'Under ₹500'`. | Fabricates `"Under ₹500"` for unpriced or premium venues (`ARAKU`, `Subko Mary Lodge`, `Veronica's`, `Bombay Brioche`). |
| 2 | [cafe_preview.dart](file:///c:/Dev/Vibora/lib/features/cafes/domain/entities/cafe_preview.dart#L541), [#L554-L555](file:///c:/Dev/Vibora/lib/features/cafes/domain/entities/cafe_preview.dart#L554-L555) | `CafePreview.fromNearbyRpcJson` calls the same `BudgetBracket.fromWire(json['budget_bracket'])` fallback. | Near-Me cards falsely display `"Under ₹500"`. |
| 3 | [cafe_preview_card.dart](file:///c:/Dev/Vibora/lib/core/widgets/cafe_preview_card.dart#L123-L131) | Renders `cafe.samplePriceTier` (`"Under ₹500"`) unconditionally on Home, Explore, Search, and Saved cards. | Card metadata asserts an unverified price tier. |
| 4 | [cafe_details_screen.dart](file:///c:/Dev/Vibora/lib/features/cafes/presentation/screens/cafe_details_screen.dart#L562-L570) | Under the **Verified Venue Information** panel (`'Budget Bracket'`), renders `cafe.budgetBracket.label` unconditionally (`"Under ₹500"`). | Displays an assumed `"Under ₹500"` inside a panel titled **Verified Venue Information**. |
| 5 | [discovery_providers.dart](file:///c:/Dev/Vibora/lib/features/explore/presentation/providers/discovery_providers.dart#L456-L457) & [search_screen.dart](file:///c:/Dev/Vibora/lib/features/explore/presentation/screens/search_screen.dart#L126-L127) | Client-side budget filter (`filter.budgetBracket == cafe.budgetBracket`) matches `NULL`-budget venues when filtering for `"Under ₹500"`. | Premium/unpriced venues pollute `"Under ₹500"` filter & search results. |

### Recommended Honest UI Fallback (Future Small Flutter Patch — Do Not Invent Prices)
1. Use the existing nullable parser `BudgetBracket.tryParse(json['budget_bracket'])` ([cafe_preview.dart](file:///c:/Dev/Vibora/lib/features/cafes/domain/entities/cafe_preview.dart#L46-L54)) and make `CafePreview.budgetBracket` nullable (`BudgetBracket? budgetBracket`, `String? samplePriceTier`).
2. In **`CafePreviewCard`**: when `budgetBracket == null`, show `'Pricing pending'` (or show only `distanceKm` when present and omit the budget label when `distanceKm == null`), **never** `"Under ₹500"`.
3. In **`CafeDetailsScreen`**: under `Budget Bracket`, when `budgetBracket == null`, show **`'Pricing pending verification'`** — matching existing honest pending labels (`'Hours pending verified venue data'`, `'Pending verified venue onboarding'`).
4. **Effect on Launch Scope:** Fixing `BudgetBracket?` in Flutter **OR** populating verified `budget_bracket` values in DB eliminates the misleading UI bug. Setting verified `budget_bracket` from quick price checks also ensures `"Under ₹300"` / `"Under ₹500"` / `"Premium"` discovery filters work properly at launch.

---

## 2. Corrected Mandatory Launch Blockers vs. Post-Launch Improvements

### A. Truly Mandatory Launch Blockers *(Must Complete Before Setting `is_published = true`)*

1. **Verified Entrance Coordinates (`3` Remaining Cafes):**
   - Required for PostGIS `find_nearby_cafes` nearby discovery & map distance sorting.
   - `araku-coffee-bandra` (`19.063621, 72.8294407`) & `veronicas-bandra` (`19.0541125, 72.8267344`) are verified.
   - **Still required:**
     - `bombay-brioche-bandra`: Verify Shop 1, Plot 375 door pin matches `Simple Apartments` (`19.0650863, 72.8311296`).
     - `subko-mary-lodge-bandra`: Capture entrance WGS-84 pin at `21A Chapel Road`.
     - `art-and-charlie-bandra`: Capture entrance WGS-84 pin at `71A Pali Village`.
2. **ARAKU Primary Street Address Verification (`1` Cafe):**
   - `araku-coffee-bandra` still has `verified_address = NULL` (only third-party listings report `Plot 3, 57/116, Drego House, Pali Naka, Dr. Ambedkar Road, Bandra West, Mumbai 400050`). Confirm directly with ARAKU (`+91-9949211173` / `restaurant@arakuoriginals.com`) so `CafeDetailsScreen` does not render `"Pending verified venue onboarding"`.
3. **Subko Mini at Art & Charlie Opening-Hours Conflict Resolution (`1` Cafe):**
   - `art-and-charlie-bandra` has `opening_hours_json = NULL` due to conflicting gallery (`11 AM–8 PM`, Mon–Tue closures reported) vs. Subko Mini (`9:30 AM–6:30 PM` daily) schedules. Must be reconciled before launch.
4. **Prevent False `"Under ₹500"` Display (`5/5` Cafes):**
   - Either **verify and populate `budget_bracket`** (`under_300` | `under_500` | `premium`) from Bandra dine-in prices on all 5 cafes, **OR** ship the honest `BudgetBracket?` -> `'Pricing pending verification'` Flutter UI fallback before launch (verified `budget_bracket` preferred for filter accuracy).
5. **Bombay Brioche 122-Item Menu Parity Guard (`1` Cafe):**
   - `CafeDetailsScreen` displays active `cafe_menus` items under **`"Verified Menu Highlights"`** ([cafe_details_screen.dart](file:///c:/Dev/Vibora/lib/features/cafes/presentation/screens/cafe_details_screen.dart#L378)).
   - **Mandatory choice before publishing `bombay-brioche-bandra`:**
     - **Option 1 (Recommended):** Verify all 122 items against Bandra's 16th Road dine-in menu and set `last_verified_at`, **OR**
     - **Option 2 (Shortest Safe Launch):** Temporarily set `cafe_menus.is_active = false` for `bombay-brioche-bandra` until parity is checked so the screen honestly shows *"Menu items for Bombay Brioche are pending verification."*
   - *(The other 4 cafes already have `0` menu rows and degrade honestly without modification.)*
6. **Minimum 1 Approved Cover Photo Per Cafe (`5/5` Cafes):**
   - Upload at least `1` real, owner-licensed or original VIBORA cover photo (`is_cover = true`, `is_approved = true`) to Supabase `cafe-photos` Storage per cafe (never Google Places URLs; replace ARAKU's generated `ChatGPT_Image...png` web asset).
7. **Minimal Truthful Card & Header Copy (`editorial_summary` on `4`, `description` on `5`):**
   - Short 1–2 sentence factual copy grounded strictly in verified facts so `CafePreviewCard` and `CafeDetailsScreen` headers have no blank vertical gaps (`editorial_summary` is already populated on `art-and-charlie-bandra`).

### B. Improvements & Safe Post-Launch Work *(Does Not Mislead Users If Left Pending at Launch)*

1. **Encoding Hygiene (`things_to_know`):** **DONE / VERIFIED CLEAN** (`suspected_mojibake = false`, `duplicate_notes = false` in live Phase 3D audit; no remediation blocker).
2. **Station Walking Distances & Times (`walking_minutes_verified`, `distance_meters_verified`):** Safe to measure and backfill post-launch (`bandra` on all 5 + `khar-road` on `araku-coffee-bandra`, plus `bombay-brioche` / `art-and-charlie` if linked later).
3. **Full Itemized Menus for the Other 4 Cafes:** `ARAKU`, `Veronica's` (INR prices + vector PDF sandwich transcription), `Subko Mary Lodge`, and `Subko Mini at Art & Charlie` cleanly display *"Menu items for `<cafe>` are pending verification."* until captured. *(Plus enriching Bombay Brioche row 107 `Aerated Drinks` notes & structuring `dietary_tags`.)*
4. **Basic & Extended Facilities (`cafe_facilities`):** Because `CafeDetailsScreen` honestly shows *"Facility verification... is still pending."* and *"pending venue verification"* when `NULL`, missing facilities do not mislead users — capture core basics (`has_wifi`, `outdoor_seating`, `pet_friendly`, `step_free_access`, `seating_note`) during the same Bandra field walk as a high-value improvement, and refine outlets / quietness / policy notes anytime post-launch.
5. **PIN `400050` Confirmation on `Subko Mary Lodge`, `Bombay Brioche`, `Art & Charlie`:** Street addresses already render clearly (`Mary Lodge 21A, Chapel Road...`, `1, Simple Apartments, 16th Road...`, `71A Pali Village...`); confirming `400050` directly is clean polish rather than a launch blocker.
6. **`price_level` (`1–4`), Multi-Photo Galleries (`2–4` extra shots), Extended Editorial (`why_people_love_it`, `best_suited_for`), & Collection Expansion:** Safe post-launch polish (`whyPeopleLoveIt` / `bestSuitedFor` hide when empty, and `price_level` is not rendered in UI).

---

## 3. Exact Cafe-by-Cafe Blocker Summary

| Cafe (`slug`) | Remaining Mandatory Launch Blockers (`Category A`) | Post-Launch Improvements (`Category B`) |
|---|---|---|
| **Veronica's Bandra** (`veronicas-bandra`) | • Fix `budget_bracket` (`NULL -> Under ₹500` UI risk)<br>• `1` Ranwar cover photo (`cafe-photos`)<br>• Short factual `editorial_summary` + `description` | • Full INR prices across Brekkie/Food/Bar/Kids PDFs<br>• Bandra walk distance/mins<br>• Facilities, extra photos, extended editorial |
| **ARAKU Coffee Bandra** (`araku-coffee-bandra`) | • Official confirm of `verified_address` (`Drego House...`)<br>• Fix `budget_bracket` (`NULL -> Under ₹500` UI risk)<br>• `1` real Modbar/exterior cover photo<br>• Short factual `editorial_summary` + `description` | • Full Bandra dine-in menu + INR prices<br>• Bandra & Khar Road walk distances/mins<br>• Facilities, extra photos, extended editorial |
| **Bombay Brioche** (`bombay-brioche-bandra`) | • Shop 1 door GPS check (`Simple Apartments`) -> set `location`<br>• Verify **122**-item Bandra parity **or** set `cafe_menus.is_active = false`<br>• Fix `budget_bracket` (`NULL -> Under ₹500` UI risk)<br>• `1` Bandra cover photo<br>• Short factual `editorial_summary` + `description` | • `khar-road` secondary link + Bandra/Khar walk times<br>• Row 107 notes + `dietary_tags` cleanup + PIN `400050`<br>• Facilities, extra photos, extended editorial |
| **Subko Mary Lodge** (`subko-mary-lodge-bandra`) | • Capture entrance GPS at `21A Chapel Road`<br>• Fix `budget_bracket` (`NULL -> Under ₹500` UI risk)<br>• `1` cover photo (`cafe-photos`)<br>• Short factual `editorial_summary` + `description` | • Full dine-in cafe menu + INR prices + expand `food_categories`<br>• Bandra walk distance/mins + PIN `400050`<br>• Facilities, extra photos, extended editorial |
| **Subko Mini at Art & Charlie** (`art-and-charlie-bandra`) | • Capture entrance GPS at `71A Pali Village`<br>• Reconcile Mon–Tue & counter vs gallery hours -> set `opening_hours_json`<br>• Fix `budget_bracket` (`NULL -> Under ₹500` UI risk)<br>• `1` cover photo (`cafe-photos`)<br>• Short factual `description` | • Full coffee hatch menu + INR prices<br>• Bandra walk distance/mins + `khar-road` review + PIN `400050`<br>• Facilities, extra photos, extended editorial |
