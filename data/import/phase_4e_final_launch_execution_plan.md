# VIBORA — Phase 4E: Final Five Cafe Launch Execution Plan

**Date:** 2026-12-08  
**Portfolio:** `araku-coffee-bandra`, `art-and-charlie-bandra`, `bombay-brioche-bandra`, `subko-mary-lodge-bandra`, `veronicas-bandra`  
**Goal:** Launch all five Bandra cafes with accurate, honest information and minimum unnecessary delay.

---

## Completed Baseline (Do Not Repeat)

The following blockers and safety patches are already complete and verified:
- **Phase 2B (Location & Station Links):** Verified entrance coordinates in place for `araku-coffee-bandra` (`19.063621, 72.8294407`) + `khar-road` secondary link, and `veronicas-bandra` (`19.0541125, 72.8267344`).
- **Phase 3C / 3D (Advisory & Encoding Audit):** `things_to_know` updated cleanly (`suspected_mojibake = false`, `duplicate_notes = false`), and Subko official locations URL added to `cafe_sources` for `art-and-charlie-bandra`.
- **Phase 4B (Nullable Budget Fix):** `CafePreview.budgetBracket` is nullable (`BudgetBracket.tryParse`), `CafePreviewCard` displays `'Pricing pending'` when `NULL`, `CafeDetailsScreen` displays `'Pricing pending verification'`, and `NULL` budgets are excluded from budget filters. Verified with `flutter analyze` (passed) and `flutter test` (`60/60` passed).
- **Phase 4D (Bombay Brioche Menu Safeguard):** `bombay-brioche-bandra` `'Main Menu'` deactivated (`cafe_menus.is_active = false`); all `122` `cafe_menu_items` rows preserved; `CafeDetailsScreen` safely shows `"Menu items for Bombay Brioche are pending verification."`; cafe remains active, unpublished, and unverified.

> [!NOTE]
> **Impact on Minimum Launch Scope:** Because **Phase 4B** and **Phase 4D** eliminated the silent `"Under ₹500"` bug and the unverified `"Verified Menu Highlights"` risk, **`budget_bracket` backfill and Bombay Brioche's 122-item parity audit are no longer mandatory pre-launch blockers** and move safely to post-launch completion.

---

## 1. Mandatory Before Launch (`is_published = true` Gate)

Every item below is required before setting `is_published = true` on the five Bandra cafes so nearby discovery, addresses, opening hours, photos, and cards are accurate and complete:

1. **Verified Entrance Coordinates (`3` Cafes Remaining):**
   - **`bombay-brioche-bandra`:** Confirm `Shop 1, Plot 375, Simple Apartments, 16th Road` front-door GPS matches `19.0650863, 72.8311296` and populate `public.cafes.location`.
   - **`subko-mary-lodge-bandra`:** Capture entrance WGS-84 GPS pin at `Mary Lodge 21A, Chapel Road` and populate `public.cafes.location`.
   - **`art-and-charlie-bandra`:** Capture entrance WGS-84 GPS pin at `71A Pali Village` and populate `public.cafes.location`.
   *(Already satisfied: `araku-coffee-bandra` and `veronicas-bandra`.)*
2. **Primary Street Address Confirmation (`1` Cafe Remaining):**
   - **`araku-coffee-bandra`:** Confirm `Plot No. 3, 57/116, Drego House, Pali Naka, Dr. Ambedkar Road, Bandra West, Mumbai 400050` directly with ARAKU Originals (and confirm Bandra outlet continuity despite its omission on `arakucoffee.in/pages/locations`) -> populate `verified_address`.
   *(Already satisfied on the other 4 cafes.)*
3. **Opening-Hours Conflict Resolution (`1` Cafe Remaining):**
   - **`art-and-charlie-bandra`:** Reconcile `artandcharlie.com/contact/` (`11:00 AM – 8:00 PM`, third-party reports of Mon–Tue closures) against `subko.coffee/pages/locations` (`All Days 9:30 AM – 6:30 PM`) -> populate `opening_hours_json`.
   *(Already satisfied on the other 4 cafes.)*
4. **Minimum `1` Approved Cover Photo Per Cafe (`5/5` Cafes):**
   - Upload `1` real, owner-licensed or original VIBORA cover photo (`is_cover = true`, `is_approved = true`) into Supabase `cafe-photos` Storage for each cafe.
   - **Strict exclusions:** No Google Places URLs, no ARAKU `ChatGPT_Image...png` generated graphic, no `VERO_LP_...` Lower Parel shots for Veronica's, and no unconfirmed Versova shots for Bombay Brioche.
5. **Minimal Truthful Card & Header Copy (`editorial_summary` on `4`, `description` on `5`):**
   - Populate `editorial_summary` (`araku-coffee-bandra`, `bombay-brioche-bandra`, `subko-mary-lodge-bandra`, `veronicas-bandra`; `art-and-charlie-bandra` already populated) and concise factual `description` (all `5`), grounded strictly in verified facts.
6. **Launch Publication Transaction & CSV Safeguard:**
   - Run a guarded SQL update populating only the newly verified mandatory fields above and transitioning launch-ready cafes to `is_published = true` (with `is_verified = true` only when verified against the launch standard).
   - **Guard:** Do **not** re-run `import_bandra_cafes.sql` against [bandra_cafe_menus_import.csv](file:///c:/Dev/Vibora/data/import/bandra_cafe_menus_import.csv) while `menu_is_active = true` on `bombay-brioche-bandra`, or it will re-expose unverified menu items.

---

## 2. Can Be Completed With Official Online Research / Direct Outreach

Complete remotely via official phone/email channels ahead of (or in parallel with) the field walk:

- **`araku-coffee-bandra`:** Contact `+91-9949211173` / `restaurant@arakuoriginals.com` to confirm the `Drego House` street address, confirm Bandra active status, request licensed storefront/Modbar photos, and request the Bandra dine-in menu/prices.
- **`art-and-charlie-bandra`:** Contact Art & Charlie (`+91 99135 68686` / `team@artandcharlie.com` / `gallery@artandcharlie.com`) and Subko (`brand@subko.coffee`) to resolve Monday/Tuesday gallery vs. Subko Mini counter hours, request hatch menu/prices, and request license for `a_c_banner.png` / `art_and_charlie.png`.
- **`subko-mary-lodge-bandra`:** Email `brand@subko.coffee` for written permission on `mlb-1-min.png` and official dine-in cafe/bakehouse prices.
- **`veronicas-bandra`:** Contact `+91 9372981697` / `hello@veronicasbombay.com` to confirm Ranwar Bandra attribution & reuse permission (`Veronica_s-Kashvi-Gidwani...jpg`, `The_Big_Floyd...jpg`) and request priced Bandra PDFs (plus missing Sandwich/Small Bites names from the vector-outlined PDF pages).
- **`bombay-brioche-bandra`:** Contact `+91 95948 48950` / `xquisehospitality@gmail.com` to confirm Bandra-branch depiction & permission for official CDN assets and verify PIN `400050`.
- **`subko-mary-lodge-bandra` & `art-and-charlie-bandra` PIN Polish:** Confirm `400050` directly alongside the outreach above.
- **Draft Verified Copy:** Author factual `editorial_summary` (`4` cafes) and `description` (`5` cafes) using already-verified Phase 3 details.

---

## 3. Requires Physical Field Verification (Single Bandra Loop)

Execute in one physical visit across Bandra West (`Chapel Rd -> Waroda Rd -> Pali Village -> Pali Naka -> 16th Rd`):

### Mandatory Field Tasks (Launch-Gating)
- **`subko-mary-lodge-bandra`:** Capture entrance WGS-84 pin at `21A Chapel Road` bungalow gate.
- **`art-and-charlie-bandra`:** Capture entrance WGS-84 pin at `71A Pali Village` (`New Red House`) gate, and photograph posted front-gate operating hours placard if Mon–Tue counter hours remain unresolved remotely.
- **`bombay-brioche-bandra`:** Verify Shop 1, Plot 375 door GPS against `19.0650863, 72.8311296`.
- **Original Cover Photography (`cafe-photos`):** Shoot real storefront/interior cover photos on-site — **mandatory for `araku-coffee-bandra`** (no authentic non-AI web image available) and backup/primary cover shots for any cafe whose owner email permission has not arrived before launch.

### Opportunistic Field Captures (Same Walk, Non-Blocking for Launch)
- Check the 7 `cafe_facilities` booleans (`has_wifi`, `has_charging_points`, `work_friendly_seating`, `quiet_seating`, `outdoor_seating`, `pet_friendly`, `step_free_access`) + `seating_note`, `pet_policy_note`, and `accessibility_note` across all 5 cafes.
- Measure `walking_minutes_verified` and `distance_meters_verified` from Bandra Station (all 5) and Khar Road (`araku-coffee-bandra`, plus `bombay-brioche-bandra` / `art-and-charlie-bandra` if linked).
- Capture in-cafe dine-in menus & INR prices for `araku-coffee-bandra`, `subko-mary-lodge-bandra`, `art-and-charlie-bandra`, and `veronicas-bandra` (including vector-outlined sandwich/small-bites list), and audit `bombay-brioche-bandra`'s `122`-item printed Bandra menu (`7.5%` levy, oat/almond `+₹99`, row 107 `Aerated Drinks` note).
- Capture `2–3` extra space/craft shots per cafe for detail galleries.

---

## 4. Can Safely Be Deferred Until After Launch

Because the app degrades cleanly without fabricating data, all of the following can ship in Wave 2 post-launch updates with zero misleading risk:

- **`budget_bracket` & `price_level` (`5/5` cafes):** Phase 4B guarantees `NULL` displays `'Pricing pending'` / `'Pricing pending verification'` instead of `"Under ₹500"` and keeps unpriced venues out of budget filters. Populate calibrated `budget_bracket` and `price_level` once dine-in prices are verified so budget filtering includes these cafes.
- **Bombay Brioche 122-Item Parity Audit & Reactivation (`bombay-brioche-bandra`):** Phase 4D safely hides the unconfirmed menu behind `"Menu items for Bombay Brioche are pending verification."` while preserving all `122` items. Complete [phase_3b_field_verification_checklist.md](file:///c:/Dev/Vibora/data/import/phase_3b_field_verification_checklist.md) Section 2 (plus slice/whole-cake notes, `dietary_tags` normalization, and row 107 `Aerated Drinks`), then run **Option B** in [phase_4d_deactivate_bombay_brioche_menu.sql](file:///c:/Dev/Vibora/data/import/phase_4d_deactivate_bombay_brioche_menu.sql).
- **Itemized Menus for the Other 4 Cafes:** `araku-coffee-bandra`, `art-and-charlie-bandra`, `subko-mary-lodge-bandra`, and `veronicas-bandra` cleanly show `"Menu items for <cafe> are pending verification."` until verified dine-in prices are ingested.
- **Facilities (`cafe_facilities`, `5/5` cafes):** Detail screens display honest pending facility notices when `NULL`.
- **Station Walk Times & Secondary Station Links:** Verified `walking_minutes_verified` / `distance_meters_verified` (`5/5` cafes) and adding `khar-road` links for `bombay-brioche-bandra` and `art-and-charlie-bandra` once their entrance pins are set.
- **Address PIN Polish & Rich Editorial:** Confirming `400050` on the remaining 3 venues (if deferred), expanding `food_categories`, writing `why_people_love_it` / `best_suited_for` (hidden when empty), uploading `2–3` secondary gallery photos per cafe, and assigning `cafe_collection_links`.

---

## Minimum-Scope Cafe-by-Cafe Launch Checklist

| Cafe (`slug`) | Remaining Mandatory Tasks Before `is_published = true` | Launch Execution Track |
|---|---|---|
| **Veronica's Bandra** (`veronicas-bandra`) | - [ ] `1` approved Ranwar cover photo (`cafe-photos`)<br>- [ ] Factual `editorial_summary` + `description` | Online outreach + draft copy (field optional if Hunger Inc. grants Ranwar photo license) |
| **ARAKU Coffee Bandra** (`araku-coffee-bandra`) | - [ ] Official confirm of `Drego House` `verified_address` & active status<br>- [ ] `1` real Modbar/exterior cover photo (`cafe-photos`)<br>- [ ] Factual `editorial_summary` + `description` | Online outreach + field photo capture (unless ARAKU emails authentic photos) |
| **Bombay Brioche** (`bombay-brioche-bandra`) | - [ ] Confirm Shop 1 door GPS vs `19.0650863, 72.8311296` -> set `location`<br>- [ ] `1` Bandra cover photo (`cafe-photos`)<br>- [ ] Factual `editorial_summary` + `description` | Online outreach + quick door GPS check in field walk *(menu already safely deactivated via Phase 4D)* |
| **Subko Mary Lodge** (`subko-mary-lodge-bandra`) | - [ ] Capture entrance GPS at `21A Chapel Road` -> set `location`<br>- [ ] `1` cover photo (`cafe-photos`)<br>- [ ] Factual `editorial_summary` + `description` | Field walk GPS + cover photo (or Subko email license) + draft copy |
| **Subko Mini at Art & Charlie** (`art-and-charlie-bandra`) | - [ ] Capture entrance GPS at `71A Pali Village` -> set `location`<br>- [ ] Reconcile Mon–Tue & counter vs. gallery hours -> set `opening_hours_json`<br>- [ ] `1` cover photo (`cafe-photos`)<br>- [ ] Factual `description` | Online outreach + field walk GPS/placard check & cover photo |

---

## Recommended Execution Order (Shortest Safe Path)

1. **Today (Remote):** Send outreach emails/calls to ARAKU, Art & Charlie/Subko, Bombay Brioche, and Veronica's for address/hours confirmations and written cover-photo permissions; draft `editorial_summary` (`4`) and `description` (`5`) from verified facts.
2. **One Field Walk (Bandra West):** Capture mandatory entrance GPS (`Subko Mary Lodge`, `Art & Charlie`, `Bombay Brioche` check), verify `Art & Charlie` gate hours if needed, shoot original cover photos (starting with `ARAKU` and any cafe lacking photo permission), and opportunistically log facilities, walk distances, and menus/prices.
3. **Database Stage & Publish:** Upload `5` approved cover photos to `cafe-photos`, commit one guarded pre-launch SQL transaction for mandatory fields + `is_published = true` (`bandra_cafe_menus_import.csv` held until Bombay Brioche parity check), and schedule facilities/menus/budgets/`khar-road` links as Wave 2 enrichment.
