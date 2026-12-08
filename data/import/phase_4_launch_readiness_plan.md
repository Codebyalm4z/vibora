# VIBORA — Phase 4: Five Cafe Launch Readiness Plan (Bandra)

**Date:** 2026-12-08  
**Portfolio:** First 5 Bandra Cafes (`araku-coffee-bandra`, `art-and-charlie-bandra`, `bombay-brioche-bandra`, `subko-mary-lodge-bandra`, `veronicas-bandra`)  
**Goal:** Shortest safe path to publish all five cafes (`is_verified = true`, `is_published = true`) **without misleading users** in the Flutter app.  
**Current State Guarded:** All 5 remain `is_active = true`, `is_verified = false`, `is_published = false`. No SQL or database updates were executed.

---

## 1. Master Prioritization: Mandatory Before Launch (A) vs. Post-Launch (B)

### Category A — Mandatory Before Launch *(Prevents Misleading Users or Broken Discovery)*

| Priority Area | Mandatory Requirement | Why Mandatory (App & Trust Impact) | Current Blocker Status |
|---|---|---|---|
| **1. Data Hygiene & Encoding (Phase 3D)** | Run [phase_3d_data_quality_audit.sql](file:///c:/Dev/Vibora/data/import/phase_3d_data_quality_audit.sql) read-only; repair any CP1252 mojibake (`â€“`/`â€”`) in `things_to_know` if present | Prevents garbled typography on `CafeDetailsScreen` (`veronicas-bandra` notes #2–#3, `art-and-charlie-bandra` note #2) | Suspected if Phase 3C ran on Windows `psql` without `PGCLIENTENCODING=UTF8` |
| **2. Coordinates & Verified Street Addresses** | Complete verified entrance `location` (`geography(Point,4326)`) on **5/5** cafes; verify street address text for **ARAKU** (`Drego House`) & confirm PIN `400050` on `bombay-brioche`, `subko-mary-lodge`, `art-and-charlie` | Cafes with `location IS NULL` are **excluded from PostGIS `find_nearby_cafes`**. `ARAKU` would render `"Pending verified venue onboarding"` if `verified_address` stays `NULL` | **Verified (2):** ARAKU, Veronica's (Phase 2B). **Blocked (3):** Bombay Brioche (door pin), Subko Mary Lodge, Art & Charlie |
| **3. Opening Hours** | Resolve conflicting hours & weekday off-days for **Subko Mini at Art & Charlie** (`opening_hours_json`) | `CafeDetailsScreen` shows `"Hours pending verified venue data"` when `NULL`, and Art & Charlie currently conflicts (`11 AM–8 PM` vs `9:30 AM–6:30 PM` + Mon–Tue) | **Verified (4).** **Blocked (1):** `art-and-charlie-bandra` |
| **4. Budget Bracket & Price Level *(CRITICAL UI BUG GUARD)*** | Assign verified `budget_bracket` (`under_300` \| `under_500` \| `premium`) and `price_level` (`1–4`) on **all 5 cafes** from actual Bandra dine-in prices | **Critical:** [BudgetBracket.fromWire](file:///c:/Dev/Vibora/lib/features/cafes/domain/entities/cafe_preview.dart#L41-L43) silently defaults `NULL` -> **`"Under ₹500"`** on both `CafePreviewCard` and `CafeDetailsScreen`. Publishing `NULL` falsely advertises pricing! | **Blocked (5/5):** All 5 currently `NULL` |
| **5. Menu Availability *(Split Risk)*** | **Bombay Brioche:** Verify Bandra outlet parity for its **122** imported rows (or set `cafe_menus.is_active = false` until verified). **Other 4 Cafes:** Confirm indicative beverage/food pricing tier on-site even before full item entry | `CafeDetailsScreen` labels active `cafe_menus` rows `"Verified Menu Highlights"`, which would mislead users if unconfirmed Bombay Brioche Versova items appear. Conversely, `0` menu rows renders honestly as *"Menu items for `<cafe>` are pending verification."* | **Blocked (1):** Bombay Brioche 122-item parity; other 4 degrade honestly |
| **6. Minimum Photo Requirements** | At least **1 verified cover photo (`is_cover = true`, `is_approved = true`)** per cafe uploaded to Supabase `cafe-photos` Storage (zero Google Places URLs) | While app falls back to an editorial tone plate without crashing, publishing 5 flagship Bandra cards with zero photography fails VIBORA launch quality | **Blocked (5/5):** Currently `0` approved photos |
| **7. Minimum Editorial Descriptions** | Concise, strictly truthful `editorial_summary` (**4** missing) + `description` (**5** missing) grounded in verified facts | `CafePreviewCard` (`editorialSummary`) and `CafeDetailsScreen` (`description`) render blank vertical gaps when empty | **Blocked:** `4` summaries, `5` descriptions |
| **8. Flutter App Data Compatibility Check** | Verify `food_categories` arrays match `CafePreview`, verify no `budget_bracket = NULL` rows exist, verify `cafe_sources` provenance, and run smoke check in app staging/read query post-publish | Prevents UI card blankness, false `"Under ₹500"` badges, and broken filters | Tied to items #1–#7 above |

### Category B — Can Safely Be Completed After Launch *(Honest UI Empty/Pending States Exist)*

| Priority Area | Post-Launch Task | Why Safe After Launch (`CafeDetailsScreen` Behavior) |
|---|---|---|
| **1. Station Walking Distances & Times** | Field-measure `walking_minutes_verified` & `distance_meters_verified` for `bandra` (`5` cafes) and `khar-road` (`ARAKU`, plus `Bombay Brioche` / `Art & Charlie` once pins finalized) | `CafeDetailsScreen` shows station name without invented walking minutes; `find_nearby_cafes` shows live PostGIS `distance_km` cleanly |
| **2. Granular & Full Itemized Menus (`4` Cafes)** | Capture complete dine-in food/drink/bar menus & INR prices for **ARAKU**, **Veronica's** (prices + vector PDF sandwiches), **Subko Mary Lodge**, and **Subko Mini at Art & Charlie**; enrich Bombay Brioche row 107 notes & structured `dietary_tags` | `CafeDetailsScreen` renders *"Menu items for `<cafe>` are pending verification."* cleanly when `cafe_menus` is empty (`0` rows) |
| **3. Basic & Extended Cafe Facilities** | Complete on-site audit of all 7 `cafe_facilities` booleans (`has_wifi`, `has_charging_points`, `work_friendly_seating`, `quiet_seating`, `outdoor_seating`, `pet_friendly`, `step_free_access`) + `seating_note`, `pet_policy_note`, `accessibility_note` | `CafeDetailsScreen` honestly renders *"Facility verification for `<cafe>` is still pending."* and *"pending venue verification"* placeholders when `NULL`. *(Note: Checking basic Wi-Fi/pets/outdoor/accessibility takes ~5 min during the mandatory GPS/photo visit — strongly recommended in the same field run, though technically non-blocking in UI if still `NULL`!)* |
| **4. Multi-Photo Galleries** | Add `2–4` extra interior, seating, and beverage plates per cafe beyond the mandatory cover image | `1` cover photo already anchors cards and gallery hero cleanly |
| **5. Extended Editorial & Collection Expansion** | Populate `why_people_love_it`, `best_suited_for`, and verified `cafe_collection_links` beyond initial core tags (`independent-homegrown`, `coffee-conversations`, `matcha-moments`) | `CafeDetailsScreen` hides empty `whyPeopleLoveIt` / `bestSuitedFor` blocks cleanly (`if (isNotEmpty)`) |

---

## 2. Shortest Safe Path to Launch (1 Field Run + 1 Controlled Batch)

Because `Bombay Brioche`, `ARAKU`, `Art & Charlie`, `Subko Mary Lodge`, and `Veronica's` sit within a **~1.5 km Bandra West cluster** (Pali Naka / 16th Rd / Pali Village <-> Ranwar Chapel Rd / Waroda Rd), a **single 2–3 hour physical walk + direct call check** clears **100% of Category A blockers** simultaneously:

1. **Step 1 — Desk Pre-Check (`15 min`, Read-Only + Calls):**
   - Run [phase_3d_data_quality_audit.sql](file:///c:/Dev/Vibora/data/import/phase_3d_data_quality_audit.sql) with `PGCLIENTENCODING=UTF8`; verify Phase 2B applied (`veronicas-bandra` coords, `araku` `khar-road`) & Phase 3C encoding status.
   - Call **ARAKU** (`+91-9949211173`), **Art & Charlie** (`+91 99135 68686`), and **Bombay Brioche** (`+91 95948 48950`) to confirm Drego House address text, Mon–Tue Subko Mini schedule, and photo reuse permissions.
2. **Step 2 — Single Bandra Field Walk (`2 hrs`, GPS + Cover Photos + Prices + Basic Facilities):**
   - Walk loop: **16th Rd (`Bombay Brioche`) -> Pali Naka (`ARAKU`) -> 71A Pali Village (`Subko Mini at Art & Charlie`) -> 21A Chapel Rd (`Subko Mary Lodge`) -> Waroda Rd (`Veronica's Bandra`)**.
   - At each stop capture: (a) entrance GPS (`5–7` decimals for the 3 missing/door-check venues), (b) 1 clean exterior/interior cover photo (if owner license unavailable), (c) dine-in menu photo/prices (`budget_bracket` + Bombay Brioche Bandra parity check), and (d) quick 5-minute basic facilities check.
3. **Step 3 — Controlled Pre-Publish DB Batch (Transactional SQL + Storage Upload):**
   - Upload verified cover photos to `cafe-photos` bucket (`is_cover = true, is_approved = true`).
   - Apply verified `location`, `verified_address`, `opening_hours_json`, `budget_bracket`, `price_level`, `editorial_summary`, `description`, basic `cafe_facilities`, and `things_to_know` encoding cleanup (if needed), keeping `Bombay Brioche` menu parity confirmed.
4. **Step 4 — Pre-Publish UI & QA Gate -> Flip `is_verified = true, is_published = true`:**
   - Verify no cafe renders `"Under ₹500"` by mistake (`budget_bracket IS NOT NULL`), no mojibake appears, all 5 appear in `find_nearby_cafes`, and all 5 cards display cover images + truthful summaries before publishing.

---

## 3. Cafe-by-Cafe Launch Checklist & Exact Remaining Blockers

### 1. ARAKU Coffee Bandra (`araku-coffee-bandra`)
- **Already Verified:** Entrance coords (`19.063621, 72.8294407`), hours (`08:00 AM – 11:00 PM` daily), website/contact (`+91-9949211173`, `restaurant@arakuoriginals.com`), Bandra primary + Khar Road secondary link (via Phase 2B), `things_to_know`.
- **Mandatory Launch Blockers (Category A):**
  - [ ] Confirm `verified_address` (`Plot No. 3, 57/116, Drego House, Pali Naka, Dr. Ambedkar Road, Bandra West, Mumbai 400050`) directly with ARAKU & confirm active Bandra status.
  - [ ] Capture dine-in coffee/food price range -> assign `budget_bracket` + `price_level`.
  - [ ] Upload at least `1` real approved cover photo to `cafe-photos` Storage (replace generated `ChatGPT_Image...png` web asset).
  - [ ] Write grounded `editorial_summary` + `description`.
- **Post-Launch (Category B):** Full itemized Bandra dine-in menu rows, Bandra/Khar Road verified walk times, full 7 facilities (note: grab basics on same visit), extra gallery plates, extended editorial/collections.

### 2. Subko Mini at Art & Charlie (`art-and-charlie-bandra`)
- **Already Verified:** Street address (`71A Pali Village, Bandra (West), Mumbai`), `editorial_summary`, `things_to_know` + secondary `subko.coffee/pages/locations` source (via Phase 3C).
- **Mandatory Launch Blockers (Category A):**
  - [ ] Verify entrance WGS-84 coordinates at `71A Pali Village` + confirm PIN `400050`.
  - [ ] Resolve opening hours conflict (`artandcharlie.com` `11 AM–8 PM` vs `subko.coffee` `9:30 AM–6:30 PM` daily + Mon–Tue gallery closure) -> populate `opening_hours_json`.
  - [ ] Check hatch drink/bake prices -> assign `budget_bracket` + `price_level`.
  - [ ] Check Phase 3D `things_to_know` note #2 for Windows CP1252 mojibake (`–` / `—`).
  - [ ] Upload at least `1` approved cover photo to `cafe-photos` Storage.
  - [ ] Write grounded `description`.
- **Post-Launch (Category B):** Full Subko Mini hatch menu rows, `khar-road` secondary station evaluation & walk times, facility checklist, extra gallery plates, extended editorial.

### 3. Bombay Brioche (`bombay-brioche-bandra`)
- **Already Verified:** Address (`1, Simple Apartments, 16th Road, Bandra (West), Mumbai`), hours (`8:00 AM – 12:00 AM` daily), Bandra phone (`+91 95948 48950`), `things_to_know` (Phase 3C).
- **Mandatory Launch Blockers (Category A):**
  - [ ] Confirm Shop 1 entrance GPS aligns with `19.0650863, 72.8311296` + verify PIN `400050` -> populate `location` (and add `khar-road` link if confirmed).
  - [ ] Complete Bandra outlet parity check on the **122** active `cafe_menu_items` (so `CafeDetailsScreen` does not label unverified Versova items `"Verified Menu Highlights"` — or set `cafe_menus.is_active = false` temporarily).
  - [ ] Assign `budget_bracket` + `price_level` from verified Bandra prices.
  - [ ] Upload at least `1` Bandra-confirmed approved cover photo to `cafe-photos` Storage.
  - [ ] Write grounded `editorial_summary` + `description`.
- **Post-Launch (Category B):** Bandra & Khar Road verified walk times, fill row 107 (`Aerated Drinks`) notes, structure `Vegan`/`Gluten Free` `dietary_tags`, full facilities audit, extra gallery plates, extended editorial.

### 4. Subko Mary Lodge (`subko-mary-lodge-bandra`)
- **Already Verified:** Official address (`Mary Lodge 21A, Chapel Road, Bandra (W), Mumbai`), hours (`Mon–Thu 7:30 AM–10:00 PM`, `Fri–Sun 7:30 AM–9:30 PM`), `things_to_know` (Phase 3C).
- **Mandatory Launch Blockers (Category A):**
  - [ ] Capture entrance WGS-84 GPS pin at `21A Chapel Road` bungalow gate + confirm `Ranwar` / PIN `400050`.
  - [ ] Check in-cafe dine-in coffee/bakehouse pricing -> assign `budget_bracket` + `price_level`.
  - [ ] Upload at least `1` approved cover photo to `cafe-photos` Storage (license `mlb-1-min.png` or original shoot).
  - [ ] Write grounded `editorial_summary` + `description`.
- **Post-Launch (Category B):** Full itemized dine-in cafe menu rows + expand `food_categories` (`cold_brew`, `desserts`, `breakfast`), Bandra Station walk time, full facilities audit (courtyard, pets, Wi-Fi, steps), extra gallery plates, extended editorial.

### 5. Veronica's Bandra (`veronicas-bandra`)
- **Already Verified:** Full address (`3R3G+JMX, Waroda Rd, Ranwar, Bandra West, Mumbai 400050`), entrance coords (`19.0541125, 72.8267344` via Phase 2B), split service hours, dish/drink names across 4 Bandra PDFs, Bandra phone (`+91 9372981697`), valet parking & `things_to_know` (Phase 3C).
- **Mandatory Launch Blockers (Category A):**
  - [ ] Verify/repair Phase 3D encoding check on `things_to_know` notes #2–#3 (`–` en-dashes).
  - [ ] Check Bandra dine-in INR menu prices -> assign accurate `budget_bracket` + `price_level`.
  - [ ] Upload at least `1` Ranwar-verified approved cover photo to `cafe-photos` Storage (strictly exclude `VERO_LP_...`).
  - [ ] Write grounded `editorial_summary` + `description`.
- **Post-Launch (Category B):** Populate full itemized `cafe_menus` + INR prices (including vector-font Food PDF sandwich pages), Bandra Station walk time, facilities audit (courtyard/sidewalk seating, pets, Wi-Fi, step access), extra gallery plates, extended editorial.
