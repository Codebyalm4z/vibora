# VIBORA — Phase 3B: Field Verification, Outlet-Parity & Facility Checklist

**Date:** 2026-12-08  
**Total Pending Physical / External Verification Slots:** **`111`** across the 5 Bandra cafes *(paired with `8` official-source enrichments ready now)*.  
**Rule:** Do not set `is_verified = true` or `is_published = true` on any cafe until every applicable checklist section below passes.

---

## 1. Subko Mini at Art & Charlie — Opening-Hours Conflict Resolution Checklist

- **Target Record:** `art-and-charlie-bandra` (`Subko Mini at Art & Charlie`, `71A Pali Village, Bandra (West)`)
- **Known Conflict:**
  - `artandcharlie.com/contact/` lists **`11:00 AM – 8:00 PM`** (days omitted; TimeOut / Urbanaut / BrewAtlas list **Mon–Tue Closed**, Wed–Sun open).
  - `subko.coffee/pages/locations` lists **`All Days (Dine in & Takeaway): 9:30 AM – 6:30 PM`**.
- **Checklist to Resolve:**
  - [ ] Contact Art & Charlie directly (`+91 99135 68686` / `team@artandcharlie.com` / `gallery@artandcharlie.com`) and verify whether the **gallery doors are closed Mondays & Tuesdays**.
  - [ ] Confirm with **Subko** (`brand@subko.coffee` / `@subkocoffee`) and on-site staff whether the **Subko Mini walk-up hatch opens on Mondays & Tuesdays** even when exhibition halls are closed, or operates **Wed–Sun only**.
  - [ ] Photograph or record posted front-gate operating hours placard at `71A Pali Village` (`New Red House`).
  - [ ] Record exact café counter weekday + weekend hours in `opening_hours_json` (`summary` + structured breakouts if gallery and hatch hours differ) and note exhibition schedule nuance in `things_to_know`.

---

## 2. Bombay Brioche — 122-Item Bandra Outlet-Parity Verification Checklist

- **Target Record:** `bombay-brioche-bandra` (`1, Simple Apartments, 16th Road, Bandra (West)`)
- **Current Menu State:** `122` unique items (`Main Menu`, `INR`, `source_origin = 'official_menu'`, `last_verified_at = NULL`), imported from `bombaybrioche.com/menu` (shared **Bandra & Versova** JSON-LD catalog; `"Menu images are for representation; actual items may vary"`).
- **Pre-Audit Quality Findings (`bandra_cafe_menus_import.csv`):**
  - `0` missing item names, `0` missing categories, `0` missing prices (`₹89`–`₹1,999`).
  - `5` signature flags (`is_signature = true`: `New York Chicken Melt`, `Korean Egg Sando`, `Caprese Sandwich`, `Cubano`, `San Sebastian Cheesecake` slice).
  - `90` tagged `vegetarian`; `32` untagged.
- **Category-by-Category Bandra Parity Audit (At 16th Road Outlet / `+91 95948 48950`):**
  - [ ] **Brunch (`14` items, `₹199–₹599`):** Confirm all 14 egg/toast/smoothie bowl/pancake dishes are served dine-in at Bandra (especially `Smoked Salmon Toast` ₹599, `Turkish Eggs` ₹399, `London Pancakes` ₹349).
  - [ ] **Deli Favourites (`18` items, `₹189–₹599`):** Confirm all 18 wraps/melts/croissants (`Salli Boti Wrap`, `Lamb Croissant`, `Korean Cream Cheese Bun`, `New York Chicken Melt`*, `Korean Egg Sando`*) match Bandra's printed menu & INR prices.
  - [ ] **Specials (`8` items, `₹179–₹749`):** Confirm `Bombay Vada Pao` ₹179, `Caprese Sandwich` ₹329*, `Chicken Ghee Roast` ₹429, `Monte Cristo Sandwich` ₹499, `Pulled Lamb Melt` ₹629, `Avo Chicken 'BLT'` ₹749, `Cubano` ₹749*, `Pork Rib Melt` ₹749 are stocked in Bandra.
  - [ ] **Meal Bowls (`4` items, `₹449`) & Sides (`6` items, `₹189–₹299`):** Confirm Bandra availability and prices.
  - [ ] **Desserts (`9` items, `₹169–₹799`):** Verify slice/box prices & eggless availability at Bandra (`Bombolinis`, `Bombolini Gift Pack`, `London Chocolate Cake`, cheesecakes).
  - [ ] **Coffee (`19` items, `₹169–₹399`), Matcha (`8`, `₹339–₹399`), Cold Brew (`7`, `₹299–₹349`), Tea & Kombucha (`6`, `₹169–₹249`), Coolers (`10`, `₹89–₹329`):**
    - [ ] Verify whether Oat/Almond Milk (`+₹99` noted on `Salted Caramel Foam Latte` & `Matcha Latte`) applies consistently across espresso & matcha drinks.
    - [ ] Populate missing `notes` for row 107 (`Aerated Drinks`, `₹99`) with exact dine-in drink list/portion size.
  - [ ] **Bakery (`13` items, `₹99–₹1,999`):** Verify retail bread packs & whole cakes are stocked walk-in vs pre-order at Bandra.
  - [ ] **Disambiguate 4 Slice vs. Whole-Cake Overlaps (`Desserts` vs. `Bakery`):** Confirm whether UI display titles or `notes` should stay exact or note `"Slice"` vs `"Whole Cake"` (`San Sebastian Cheesecake` ₹399 vs ₹1,999; `Salted Caramel Baked Cheesecake` ₹349 vs ₹1,399; `Basque Cheesecake` ₹349 vs ₹1,799; `Choco-Walnut Banana Cake` ₹249 vs ₹999).
  - [ ] **Normalize `dietary_tags`:** Promote explicit `Vegan`, `Gluten Free`, and `Eggless` descriptors from `notes` into structured `dietary_tags` where verified.
  - [ ] **Confirm Taxes & Service Levy:** Verify `7.5% staff welfare levy` notice applies equally to Bandra dine-in bills and set `cafe_menus.last_verified_at` + calibrated `budget_bracket` / `price_level` only after full parity audit.

---

## 3. Exact Facility & Photo Verification Checklist (Per Cafe)

Every cafe requires **all 7 `cafe_facilities` booleans** (`has_wifi`, `has_charging_points`, `work_friendly_seating`, `quiet_seating`, `outdoor_seating`, `pet_friendly`, `step_free_access`) + `seating_note`, `pet_policy_note`, `accessibility_note`, AND **Supabase `cafe-photos` Storage assets** (`1` cover photo `is_cover = true, is_approved = true` + `2–3` space/craft shots; zero Google URLs).

### 1. ARAKU Coffee Bandra (`araku-coffee-bandra`)
- **Address, Location & Walk Verification:**
  - [ ] Confirm `Plot No. 3, 57/116, Drego House, Pali Naka, Dr. Ambedkar Road, Bandra West, Mumbai - 400050` with outlet (`+91-9949211173` / `restaurant@arakuoriginals.com`).
  - [ ] Confirm Bandra remains actively featured despite omission on `arakucoffee.in/pages/locations`.
  - [ ] Measure walking distance/minutes from Bandra (`bandra`) and Khar Road (`khar-road`).
- **Menu & Pricing:**
  - [ ] Capture Bandra dine-in coffee, manual brew, food & pastry menu with exact INR prices; assign `budget_bracket` & `price_level`.
- **Facility Physical Check:**
  - [ ] Wi-Fi speed/availability (verify Swiggy free-Wi-Fi claim) & wall charging socket count.
  - [ ] Work-friendly vs dining tables & daytime noise level (`quiet_seating`).
  - [ ] Ground/outdoor terrace seating, pet policy, and step-free access to main Modbar room vs second level (`accessibility_note`).
- **Photos Required (`cafe-photos` Storage):**
  - [ ] Replace web graphic `ChatGPT_Image_Sep_5_2026...png` with owner-licensed or original VIBORA photos: (1) Drego House exterior cover, (2) Modbar & sensory brew counter, (3) main seating room.

### 2. Subko Mini at Art & Charlie (`art-and-charlie-bandra`)
- **Location, Hours & Menu:**
  - [ ] Capture exact WGS-84 entrance pin at `71A Pali Village` + confirm PIN `400050`.
  - [ ] Complete Section 1 conflict resolution checklist (`Opening Hours`).
  - [ ] Capture Subko Mini hatch menu + INR prices + assess `khar-road` secondary station relevance once pin is captured + measure walk times.
- **Facility Physical Check:**
  - [ ] Confirm whether seating exists inside New Red House courtyard/gallery for coffee guests vs takeaway-only hatch (`seating_note`).
  - [ ] Inspect Wi-Fi, charging points, quietness, outdoor tables, pet policy, and entrance stairs (`step_free_access`).
- **Photos Required (`cafe-photos` Storage):**
  - [ ] Obtain license for `art_and_charlie.png` / `a_c_banner.png` or shoot original exterior red bungalow, Subko Mini counter window, and courtyard seating.

### 3. Bombay Brioche (`bombay-brioche-bandra`)
- **Location & Menu Parity:**
  - [ ] Confirm Shop 1, Plot 375 entrance GPS matches building pin `19.0650863, 72.8311296` + verify PIN `400050`; then stage `location` + `khar-road` secondary link and measure walk times from both stations.
  - [ ] Complete Section 2 (`122`-item Bandra outlet-parity checklist) and calibrate `budget_bracket` / `price_level`.
- **Facility Physical Check:**
  - [ ] Verify Wi-Fi credentials/policy (`has_wifi`) and wall outlet access (`has_charging_points`).
  - [ ] Verify indoor seat count, outdoor street seating (if any), afternoon acoustic level, pet policy, and ground-floor entrance step height (`step_free_access`).
- **Photos Required (`cafe-photos` Storage):**
  - [ ] Confirm `pkb-catalog-s3.b-cdn.net` / `peekaboo.b-cdn.net` assets belong to Bandra (not Versova) + obtain owner permission, OR shoot original 16th Road storefront cover, pastry counter, and plated coffee/brunch photos.

### 4. Subko Mary Lodge (`subko-mary-lodge-bandra`)
- **Location, Menu & Pricing:**
  - [ ] Capture exact WGS-84 entrance pin at `21A Chapel Road` bungalow gate + confirm `Ranwar` / PIN `400050`; measure Bandra Station walk route.
  - [ ] Capture in-cafe / QR dine-in coffee, bakehouse, savoury sandwich, and cacao menus with INR prices; update `food_categories` (`cold_brew`, `desserts`, `breakfast`) & calibrate `budget_bracket` / `price_level`.
- **Facility Physical Check:**
  - [ ] Verify courtyard/garden seating vs indoor bungalow seating, peak-hour crowding, Wi-Fi reliability, charging outlets, pet-friendly outdoor policy (water bowls / restrictions), and heritage porch steps (`step_free_access`).
- **Photos Required (`cafe-photos` Storage):**
  - [ ] Obtain permission from `brand@subko.coffee` for `mlb-1-min.png` OR shoot original Chapel Road bungalow facade cover, bakehouse counter, and courtyard coffee plates.

### 5. Veronica's Bandra (`veronicas-bandra`)
- **Location, Menu Prices & Vector PDFs:**
  - [x] Entrance Plus Code verified (`19.0541125, 72.8267344`, ready via Phase 2B).
  - [ ] Measure walking distance/minutes from Bandra Station.
  - [ ] Capture Bandra dine-in INR prices across `Brekkie`, `Food`, `Bar`, and `Kids` menus, plus transcribe missing Sandwich/Small Bites names from vector-outlined PDF pages; calibrate `budget_bracket` & `price_level`.
- **Facility Physical Check:**
  - [ ] Verify ~28-seat indoor/outdoor layout, Wi-Fi, charging points, Waroda Rd outdoor sidewalk pet policy, acoustic noise level during peak service, and threshold accessibility (`step_free_access`), while preserving valet parking note in `things_to_know`.
- **Photos Required (`cafe-photos` Storage):**
  - [ ] Confirm exact Waroda Rd photos (`Veronica_s-Kashvi-Gidwani-_January-2023_-32.jpg`, `The_Big_Floyd...jpg`) belong to Ranwar Bandra (strictly excluding `VERO_LP_...` Lower Parel shots) + obtain Hunger Inc. / photographer attribution, OR shoot original Waroda Rd storefront cover and coffee/sandwich plates.
