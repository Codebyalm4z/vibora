# VIBORA — Phase 3: Bandra Data Enrichment & Verification Checklist

**Created:** 2026-12-08  
**Portfolio:** First 5 Bandra Cafes (`is_verified = false`, `is_published = false` until every P0–P2 item per cafe passes QA)  
**Primary Rule:** Never mark any field verified from secondary directories alone, never invent prices/coordinates/facilities, and never use Google Places photo URLs.

---

## Global Pre-Publication Gate (Required for All 5 Cafes)

- [ ] Execute controlled Phase 2B update ([phase_2b_location_station_update.sql](file:///c:/Dev/Vibora/data/import/phase_2b_location_station_update.sql)) via `psql` (`postgres` role) to set Veronica's coordinates and ARAKU's `khar-road` secondary link.
- [ ] Verify exact `budget_bracket` (`under_300` | `under_500` | `premium`) and `price_level` (`1–4`) from Bandra dine-in menus *(prevents Flutter's `NULL -> Under ₹500` fallback before publishing)*.
- [ ] Complete on-site physical audit of all 7 `cafe_facilities` booleans (`has_wifi`, `has_charging_points`, `work_friendly_seating`, `quiet_seating`, `outdoor_seating`, `pet_friendly`, `step_free_access`) plus `seating_note`, `pet_policy_note`, and `accessibility_note`.
- [ ] Measure or verify walking routes (`walking_minutes_verified`, `distance_meters_verified`) from Bandra Station (and Khar Road Station where applicable).
- [ ] Capture or license at least 1 cover + 2–3 interior/coffee plates per cafe into Supabase Storage bucket `cafe-photos` (`is_approved = true`), using `SET LOCAL request.jwt.claim.role = 'service_role'` for photo SQL imports.
- [ ] Draft factual, source-grounded `editorial_summary`, `description`, `why_people_love_it`, `best_suited_for`, `things_to_know`, and verified `cafe_collection_links` slugs.

---

## 1. ARAKU Coffee Bandra (`araku-coffee-bandra`)

- **Contacts:** `+91-9949211173` (booking) · `+91-9000394000` · `restaurant@arakuoriginals.com` · `@arakucoffeein`
- **Coordinates & Station Links:**
  - [x] Official entrance pin verified (`19.063621, 72.8294407`).
  - [ ] Confirm secondary `khar-road` link added via Phase 2B.
  - [ ] Obtain primary-source confirmation (call/email) for full street address `Plot No. 3, 57/116, Drego House, Pali Naka, Dr. Ambedkar Road, Bandra West, Mumbai - 400050` and clarify omission on `arakucoffee.in/pages/locations`.
  - [ ] Verify walking distance & time from Bandra Station (~1.84–1.99 km est.) and Khar Road Station (~1.63–1.76 km est.).
- **Hours, Menu & Pricing:**
  - [x] Official opening hours verified (`08:00 AM – 11:00 PM`, open all days).
  - [ ] Collect Bandra dine-in beverage, manual-brew, food, and tasting menu PDF/photos with exact INR prices (do NOT use Colaba/Indiranagar pricing).
  - [ ] Confirm non-coffee `food_categories` (`cold_brew`, `desserts`, `brunch`, `breakfast`) from Bandra menu.
  - [ ] Calibrate `budget_bracket` and `price_level`.
- **Facilities, Editorial & Photos:**
  - [ ] Field-verify Wi-Fi, charging outlets, Modbar/upper-level seating (`seating_note`), outdoor seating, pet policy, and step-free access.
  - [ ] Replace placeholder/generated web image (`ChatGPT_Image_Sep_5_2026...png`) with owner-approved or original VIBORA Modbar/interior photos in `cafe-photos`.
  - [ ] Write editorial copy & assign verified `discovery_collections`.

---

## 2. Subko Mini at Art & Charlie (`art-and-charlie-bandra`)

- **Contacts:** `+91 99135 68686` · `team@artandcharlie.com` / `gallery@artandcharlie.com` · `@artandcharlie` & `@subkocoffee`
- **Address, Coordinates & Station Links:**
  - [x] Street address verified on official site (`71A Pali Village, Bandra (West), Mumbai`; Subko: `New Red House, inside Pali Village`).
  - [ ] Confirm PIN code `400050` directly with venue.
  - [ ] Capture true entrance WGS-84 GPS pin at 71A Pali Village (do NOT use `19.0645141, 72.8305053` Pali Village centroid).
  - [ ] Measure walking distance from Bandra Station and check whether Khar Road Station should be added as secondary link.
- **Hours (Conflict Resolution Required), Menu & Provenance:**
  - [ ] Confirm whether Art & Charlie gallery is closed Mon–Tue (`artandcharlie.com` lists `11 AM – 8 PM` without days).
  - [ ] Confirm Subko Mini coffee hatch hours (`subko.coffee` lists `All Days 9:30 AM – 6:30 PM`; resolve Mon–Tue conflict with gallery schedule).
  - [ ] Capture full Subko Mini beverage/bake menu & INR prices at 71A Pali Village.
  - [ ] Add `https://www.subko.coffee/pages/locations` as a secondary `official_website` row in `cafe_sources`.
- **Facilities, Editorial & Photos:**
  - [ ] Field-verify seating type (walk-up hatch vs gallery courtyard), Wi-Fi, charging outlets, pet policy, and heritage step access.
  - [ ] Secure reuse permission for official gallery/Subko images or shoot original hatch/exterior photos in `cafe-photos`.
  - [ ] Expand editorial copy explaining gallery + coffee bar setup & assign verified collections.

---

## 3. Bombay Brioche (`bombay-brioche-bandra`)

- **Contacts:** `+91 95948 48950` (Bandra) · `xquisehospitality@gmail.com` · `@bombaybrioche`
- **Address, Coordinates & Station Links:**
  - [x] Official street address verified (`1, Simple Apartments, 16th Road, Bandra (West), Mumbai`); walk-in policy (`acceptsReservations: False`) and `7.5% staff welfare levy` verified.
  - [x] Official opening hours verified (`Monday – Sunday: 8:00 AM – 12:00 AM`).
  - [ ] Field-verify Shop 1 entrance GPS against building-level `Simple Apartments` point (`19.0650863, 72.8311296`) and confirm PIN `400050` with outlet.
  - [ ] Add `khar-road` secondary station link (~1.07 km direct — closer than Bandra Station) once location pin is confirmed, and measure walk times for both stations.
- **Menu Parity & Pricing Calibration (`122` Imported Rows):**
  - [ ] Confirm outlet-specific availability of all 122 unified `bombaybrioche.com/menu` items specifically for the **16th Road Bandra** branch (excluding any Versova-only items).
  - [ ] Set `cafe_menus.last_verified_at` and update `source_attribution` once Bandra parity is verified.
  - [ ] Enrich row 107 `Aerated Drinks` (`₹99`) `notes`, structure `Vegan`/`Gluten Free`/`Eggless` in `dietary_tags`, and clarify slice-vs-whole-cake labels if needed for UI.
  - [ ] Calibrate `budget_bracket` and `price_level`.
- **Facilities, Editorial & Photos:**
  - [ ] Field-verify Wi-Fi, charging points, indoor/outdoor seating capacity, pet policy, and step-free access.
  - [ ] Confirm which CDN images on `bombaybrioche.com` depict **Bandra** (vs Versova JP Road) and secure owner permission or shoot original Bandra photos in `cafe-photos`.
  - [ ] Write editorial copy & assign verified collections.

---

## 4. Subko Mary Lodge (`subko-mary-lodge-bandra`)

- **Contacts:** `brand@subko.coffee` · `wheresmystuff@subko.coffee` · `@subkocoffee` *(venue phone unpublished)*
- **Address, Coordinates & Station Links:**
  - [x] Official address (`Mary Lodge 21A, Chapel Road, Bandra (W), Mumbai`) and opening hours (`Mon–Thu 7:30 AM – 10:00 PM`, `Fri–Sun 7:30 AM – 9:30 PM`) verified.
  - [ ] Confirm Ranwar & PIN `400050` directly and capture exact WGS-84 entrance pin at 21A Chapel Road (do NOT use `19.0529149, 72.8287210` Chapel Rd centerline).
  - [ ] Measure walking minutes/meters from Bandra Station (`bandra` only; Khar Road not applicable).
- **Menu, Categories & Pricing:**
  - [ ] Visit 21A Chapel Road to capture dine-in/QR specialty coffee, craft bakehouse, savoury food, and cacao menus with exact INR prices (do NOT copy Swiggy delivery markups).
  - [ ] Verify non-coffee `food_categories` (`cold_brew`, `desserts`, `breakfast`, `brunch`).
  - [ ] Calibrate `budget_bracket` and `price_level`.
- **Facilities, Editorial & Photos:**
  - [ ] Field-verify courtyard/outdoor seating, pet-friendly outdoor policy, Wi-Fi, charging points, quiet vs busy hours, and ground-floor step access.
  - [ ] Request permission from `brand@subko.coffee` for `mlb-1-min.png` or shoot original VIBORA exterior/interior photos in `cafe-photos`.
  - [ ] Write editorial copy & assign verified collections.

---

## 5. Veronica's Bandra (`veronicas-bandra`)

- **Contacts:** `+91 9372981697` (Bandra) · `hello@veronicasbombay.com` · `@veronicasbombay`
- **Address, Coordinates & Station Links:**
  - [x] Official full address (`3R3G+JMX, Waroda Rd, Ranwar, Bandra West, Mumbai, Maharashtra 400050`), entrance Plus Code (`7JFJ3R3G+JMX` -> `19.0541125, 72.8267344`), and valet car parking service verified.
  - [x] Official service-block hours verified (`Mon–Thu` continuous blocks `8 AM – 11 PM`; `Fri–Sun` closed `11 AM – 12 PM` and `3:30 PM – 5 PM`).
  - [ ] Apply Phase 2B SQL update setting `location` to `19.0541125, 72.8267344`.
  - [ ] Measure walking minutes/meters from Bandra Station (`bandra` only; Khar Road not applicable).
- **Menu Prices & Vector PDF Extraction:**
  - [ ] Obtain dine-in INR prices for `Veronica_s_Bandra_Brekkie_Menu.pdf`, `Veronica_s_Bandra_Food_Menu.pdf`, `Veronicas_Bandra_Bar_Menu.pdf`, and `Veronicas_Bandra_Kids_Menu.pdf` (official PDFs omit prices).
  - [ ] Transcribe Sandwiches, Salads, and Small Bites item names from vector-outlined pages (pages 2–6 & 8) of `Veronica_s_Bandra_Food_Menu.pdf` via on-site/printed menu check.
  - [ ] Verify whether `brunch` should be added to `food_categories`, and calibrate `budget_bracket` + `price_level`.
- **Facilities, Editorial & Photos:**
  - [ ] Field-verify seating capacity, Wi-Fi availability, charging outlets, pet policy on Waroda Rd sidewalk seating, and heritage threshold step access.
  - [ ] Verify that selected official site photos depict **Ranwar Bandra** (never `VERO_LP_CAFE_MOCHA.jpg` Lower Parel) and secure Hunger Inc. / photographer (`Kashvi Gidwani`) credit or shoot original photos in `cafe-photos`.
  - [ ] Write editorial copy & assign verified collections.
