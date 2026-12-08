# VIBORA — Phase 3: Bandra Cafe Data Enrichment Report

**Research Date:** 2026-12-08  
**Portfolio Covered:** First 5 Bandra Cafes (`is_verified = false`, `is_published = false`, `is_active = true`)  
**Audit Standard:** Read-only primary-first research. Official cafe websites and official social channels serve as primary sources; secondary platforms (District, Swiggy, Zomato, EazyDiner, BrewAtlas, TimeOut, Urbanaut) are explicitly separated as unverified secondary context and **never** promoted into verified DB fields. No SQL, CSVs, database records, or Flutter files were modified.

---

## Executive Portfolio Summary

| # | Cafe (`slug`) | Official Menu Data | Opening Hours Status | Coords Status (Pre- / Post-Phase 2B) | Secondary Facilities Context *(Unverified in DB)* | Overall Research Confidence | Ready for Controlled DB Update? |
|---|---|---|---|---|---|---|---|
| 1 | **ARAKU Coffee Bandra** (`araku-coffee-bandra`) | No itemized online menu *(coffee styles & tasting concept only)* | **Verified** (`08:00 AM – 11:00 PM`, all days) | **Verified** (`19.063621, 72.8294407` entrance pin) | Wi-Fi reported on Swiggy; pet policy & outlets unverified | **Medium** *(pin & hours high; street text & menu missing)* | **Yes (Link Only):** Phase 2B adds `khar-road` secondary link |
| 2 | **Subko Mini at Art & Charlie** (`art-and-charlie-bandra`) | None published online | **Conflicting** *(Gallery `11 AM–8 PM`, days unverified vs Subko `9:30 AM–6:30 PM` daily)* | **Missing** *(only Pali Village centroid found — rejected)* | None verified | **Low** *(conflicting hours, missing coords & menu)* | **No** *(blocked pending hours & entrance GPS)* |
| 3 | **Bombay Brioche** (`bombay-brioche-bandra`) | **122 items with INR prices** *(shared Bandra & Versova catalog — parity unconfirmed)* | **Verified** (`8:00 AM – 12:00 AM`, daily) | **Building-level only** (`19.0650863, 72.8311296`; omitted `19.06, 72.836`) | Wi-Fi & minimal outdoor seating noted in 3rd-party guides | **Medium-High** *(hours, pricing & catalog rich; outlet parity & door pin pending)* | **Hold** *(confirm Shop 1 door pin & Bandra menu parity first)* |
| 4 | **Subko Mary Lodge** (`subko-mary-lodge-bandra`) | No itemized online dine-in menu/prices | **Verified** (`Mon–Thu 7:30 AM–10:00 PM`; `Fri–Sun 7:30 AM–9:30 PM`) | **Missing** *(only Chapel Rd centerline found — rejected)* | Courtyard/outdoor seating, pet-friendly outdoor area, Wi-Fi cited in 3rd-party guides | **Medium** *(address/hours high; coords & dine-in prices missing)* | **No** *(blocked pending 21A entrance GPS & dine-in menu)* |
| 5 | **Veronica's Bandra** (`veronicas-bandra`) | **Official Bandra PDFs (4)** with verified dish/drink names, **but 0 INR prices** | **Verified** (`Mon–Thu` & `Fri–Sun` service blocks incl. mid-day Fri–Sun closures) | **Verified** (`19.0541125, 72.8267344` via official Plus Code `7JFJ3R3G+JMX`) | Official site confirms **valet parking**; 3rd-party guides note cozy ~28 seats, sidewalk pet-friendly, Wi-Fi | **Medium-High** *(address, Plus Code, hours & dish names high; INR prices pending)* | **Yes (Coords Only):** Phase 2B sets `location` via `phase_2b_location_station_update.sql` |

---

## 1. ARAKU Coffee Bandra (`araku-coffee-bandra`)

### A. Official Menu Research
- **Official Source URL:** `https://www.arakucoffee.in/pages/araku-coffee-bandra` (checked `2026-12-08`)
- **Verified Official Offerings (No Prices):** Confirms 100% organic Araku Valley Arabica espresso, cappuccinos, and manual-brew sensory bar methods (`French Press`, `V60 pour over`, `AeroPress`, `Moka Pot`, `Chemex`), plus circular-economy traceable food and private second-level Tasting Menus. No itemized food/beverage menu or INR prices are published online for Bandra. *(Colaba/Indiranagar menus are NOT substituted.)*
- **Secondary Context (Unverified):** Swiggy/EazyDiner list Continental plates, eggs-to-order, sandwiches, desserts (e.g., brown butter chocolate cookies), and signature drinks (*Crème Brûlée Espresso*), with estimated cost for two ~₹1,800 (~₹400–₹700 typical item range).

### B. Opening Hours
- **Verified Official Hours (`arakucoffee.in/pages/araku-coffee-bandra`):** `08:00 AM – 11:00 PM, Open All Days` (no weekday/weekend split).
- **Conflicts:** Minor navigation anomaly — `arakucoffee.in/pages/locations` currently lists only Colaba under Mumbai even though `/pages/araku-coffee-bandra` remains live with active Bandra hours and map pin. Confirm Bandra listing continuity directly.

### C. Address & Location
- **Official Site Address Text:** **Unverified** (`arakucoffee.in/pages/araku-coffee-bandra` embeds Bandra map pin + contact without street text).
- **Secondary / Geocoded Address:** `Plot No. 3, 57/116, Drego House, Pali Naka, Dr. Ambedkar Road, Bandra West, Mumbai, Maharashtra 400050` (corroborated across District, Swiggy, EazyDiner, and ArcGIS `PointAddress` `19.0637071, 72.8293070`, within **17 m** of the official map pin).
- **Coordinates (Entrance Verified):** `19.063621, 72.8294407` *(official site Google Maps iframe & `Get directions` link)*.
- **Station Proximity (Estimated, unverified by field walk):**
  - Primary **Bandra (`bandra`):** ~`1,476 m` direct (~1.84–1.99 km / ~25–27 min walk estimate).
  - Secondary **Khar Road (`khar-road`):** ~`1,306 m` direct (~1.63–1.76 km / ~22–24 min walk estimate) — recommended for addition in Phase 2B.

### D. Cafe Information
- **Verified Official Details:** Specialty roastery / Modbar flagship (`independent_roastery`), sensory manual brew bar, second-level private tasting dining space. Phone: `+91-9949211173` (booking queries) / `+91-9000394000`; Email: `restaurant@arakuoriginals.com` / `customercare@arakuoriginals.com`; Instagram: `@arakucoffeein`.
- **Unverified Info (Needs Check):** `budget_bracket` & `price_level` (likely `premium` given specialty Modbar/tasting format and ~₹1,800 secondary figure — unconfirmed without menu prices); all 7 `cafe_facilities` flags (Swiggy mentions free Wi-Fi; pet-friendliness, outlets, step-free access, outdoor seating unverified); editorial copy & collections.

### E. Official Photo Sources
- Official page assets on `arakucoffee.in`: `https://www.arakucoffee.in/cdn/shop/files/ChatGPT_Image_Sep_5_2026_01_56_02_PM.png?v=1788596781&width=1254` (and brand/event thumbnails). Notice the primary visual filename indicates a generated graphic rather than authentic interior photography.
- **Requirement:** Request original Bandra storefront/Modbar photos directly from ARAKU Originals or shoot original VIBORA editorial photos; store in Supabase `cafe-photos` bucket with explicit attribution/permission. Do not use Google Places photos.

### F. Data Quality & Next Action
- **Current DB Completeness:** `36 / 100` (Identity, coords, hours, official URL, Bandra link populated; address, menu, editorial, facilities, photos missing).
- **Confidence:** **Medium**.
- **Exact Next Action:** (1) Apply Phase 2B `khar-road` secondary link (`phase_2b_location_station_update.sql`); (2) Call/email `restaurant@arakuoriginals.com` / `+91-9949211173` to confirm Drego House address text, active status, Bandra dine-in PDF menu with prices, facilities, and permission for real photos.

---

## 2. Subko Mini at Art & Charlie (`art-and-charlie-bandra`)

### A. Official Menu Research
- **Official Source URLs:** `https://artandcharlie.com/`, `https://www.subko.coffee/pages/locations` (checked `2026-12-08`).
- **Menu Findings:** Neither Art & Charlie nor Subko publishes an itemized menu, category list, or INR prices for the Subko Mini coffee hatch (`0` verified menu rows). *(Mary Lodge / general Subko menus are NOT substituted.)*

### B. Opening Hours
- **Conflicting Primary Sources (Must Resolve):**
  - `artandcharlie.com/contact/` lists **`11:00 AM – 8:00 PM`** without open/closed weekdays.
  - `subko.coffee/pages/locations` lists **`All Days (Dine in & Takeaway) – 9:30 AM – 6:30 PM`** for `Art & Charlie, Bandra (W)` / `Subko Mini`.
  - Secondary cultural guides (TimeOut, Urbanaut, BrewAtlas) report the gallery is **closed Mondays & Tuesdays** (Wed–Sun 11 AM–8 PM), while BrewAtlas explains the Subko coffee counter opens earlier at 9:30 AM. **Monday/Tuesday coffee counter service remains unresolved** (`subko.coffee` "All Days" vs gallery closure).
- **Action Taken:** `opening_hours_json` remains `NULL` in DB.

### C. Address & Location
- **Official Address:** `71A Pali Village, Bandra (West), Mumbai` (`artandcharlie.com/contact/`); Subko additionally cites `New Red House, inside Pali Village, Pali Village, Bandra West, Mumbai`. PIN `400050` appears in secondary listings only.
- **Coordinates:** **Unverified** (`NULL` in DB). ArcGIS matched `"71A Pali Village"` only to `PALI VILLAGE, Ambedkar Road` (`19.0645141, 72.8305053`), ~800 m east of `Pali Mala Road` guides ("off Pali Mala Road, behind Joshi House") — rejected as a locality centroid.
- **Station Proximity (Estimated):** ~`1.4–1.6 km` straight-line to Pali Village (~1.8–2.0 km estimated walk from Bandra Station). `khar-road` is a potential secondary candidate once entrance GPS is confirmed.

### D. Cafe Information
- **Verified Official Details:** Contemporary multidisciplinary art gallery (`artandcharlie.com/about-us/`) hosting an integrated Subko Mini specialty coffee counter (merged single venue record). Phone: `+91 99135 68686`; Emails: `team@artandcharlie.com`, `gallery@artandcharlie.com`; Official Instagram: `@artandcharlie` / `@subkocoffee`.
- **Unverified Info:** Menu items/prices, `budget_bracket`, `price_level`, all 7 `cafe_facilities` flags, seating capacity, pet policy, wheelchair access (heritage bungalow steps), and secondary Subko provenance row in `cafe_sources`.

### E. Official Photo Sources
- **Art & Charlie:** `https://artandcharlie.com/custom_images/1200x630c/usr/images/pages/hero_image/items/6a/6a2ec34e56e4436babcffb27e7f7aad7/a_c_banner.png` (plus event photos on `static-assets.artlogic.net`).
- **Subko Locations Card:** `https://www.subko.coffee/cdn/shop/files/art_and_charlie.png?v=1704996594`
- **Requirement:** Obtain explicit reuse permission or shoot original exterior/coffee-window photography for `cafe-photos` Storage; attribute clearly (`VIBORA Editorial` / owner credit).

### F. Data Quality & Next Action
- **Current DB Completeness:** `33 / 100` (Lowest of the 5; missing coords, hours, menu, facilities, full editorial copy, collections, photos).
- **Confidence:** **Low**.
- **Exact Next Action:** Contact Art & Charlie (`+91 99135 68686` / `team@artandcharlie.com`) and Subko to reconcile Mon–Tue & morning/evening hatch hours, capture entrance GPS at 71A Pali Village, collect hatch coffee menu + prices, verify facilities, and add `subko.coffee/pages/locations` to `cafe_sources`.

---

## 3. Bombay Brioche (`bombay-brioche-bandra`)

### A. Official Menu Research
- **Official Source URL:** `https://bombaybrioche.com/menu` (checked `2026-12-08`).
- **Verified Items:** **122 unique menu items** with exact INR prices (`₹89`–`₹1,999`) across **12 categories**:
  - *Brunch (14):* `₹199–₹599` (e.g., `Turkish Eggs` ₹399, `Shakshuka` ₹399, `Avocado Toast` ₹499, `Smoked Salmon Toast` ₹599)
  - *Deli Favourites (18):* `₹189–₹599` (e.g., `Butter Croissant` ₹189, `Korean Egg Sando` ₹349*, `New York Chicken Melt` ₹449*, `Lamb Croissant` ₹599)
  - *Specials (8):* `₹179–₹749` (e.g., `Bombay Vada Pao` ₹179, `Caprese Sandwich` ₹329*, `Chicken Ghee Roast` ₹429, `Cubano` ₹749*)
  - *Meal Bowls (4):* `₹449` each (`Soy-glazed Asian Bowl`, `Saffron Rice Bowl`, `Hummus Bowl`, `Citrus Salad Grilled Bowl`)
  - *Sides (6):* `₹189–₹299` (soups & truffle/peri-peri/salted fries)
  - *Desserts (9):* `₹169–₹799` (e.g., `Sea Salt Choco Chunk Cookie` ₹169, `Bombolinis` ₹299, `San Sebastian Cheesecake` ₹399*)
  - *Coffee (19):* `₹169–₹399` (`Espresso` ₹169, `Cappuccino`/`Latte`/`Flat White` ₹249, `Iced Vietnamese Latte` ₹349, `Salted Caramel Foam Latte` ₹389 + `Almond/Oat Milk +₹99` note)
  - *Matcha (8):* `₹339–₹399` (ceremonial hot/iced, `Matchagato` ₹399)
  - *Cold Brew (7):* `₹299–₹349` (`Classic` ₹299, `Tonic`/`Vietnamese`/`Nitro` ₹349)
  - *Tea & Kombucha (6):* `₹169–₹249`; *Coolers (10):* `₹89–₹329` (`Aerated Drinks` ₹99 lacks description); *Bakery (13):* `₹99–₹1,999` (loaves/buns ₹99–₹399, whole cakes ₹999–₹1,999).
- **Dietary Data:** `90` items explicitly marked `vegetarian` (`Schema.org/VegetarianDiet`); `32` unmarked (includes egg/meat/dairy items); notes indicate `Vegan`, `Gluten Free`, `Eggless`, `Contains Dairy`.
- **Outlet Parity Warning:** `bombaybrioche.com/menu` presents one shared catalog for **Bandra & Versova** with `"Menu images are for representation; actual items may vary"` and zero per-outlet filters. All 122 rows remain marked unconfirmed for Bandra specifically (`menu_last_verified_at = NULL`), plus `Aerated Drinks` needs a short description and 4 slice-vs-whole-cake overlaps across `Desserts`/`Bakery` may need UI portion clarity.

### B. Opening Hours
- **Verified Official Hours (`bombaybrioche.com/` & JSON-LD `#bandra`):** `Monday – Sunday: 8:00 AM – 12:00 AM` (no weekday/weekend split). Zero conflicting sources.

### C. Address & Location
- **Official Address:** `1, Simple Apartments, 16th Road, Bandra (West), Mumbai` (PIN `400050` + `Shop 1, Plot 375, Pali Hill / Pali Village` confirmed across District/Justdial/Swiggy).
- **Coordinates Status:** **Building-level (`PointAddress`):** `19.0650863, 72.8311296` (ArcGIS score `100` for `Simple Apartment, 16th Road`). Site JSON-LD coordinates `19.06, 72.836` are rejected (~740 m coarse error). **Awaits shopfront entrance confirmation** at Shop 1 before DB update.
- **Station Proximity (Estimated):**
  - Primary **Bandra (`bandra`):** ~`1,465 m` direct (~1.83–1.98 km / ~24–26 min walk estimate).
  - Secondary **Khar Road (`khar-road`):** ~`1,071 m` direct (~1.34–1.45 km / ~18–19 min walk estimate) — **~400 m closer than Bandra Station**.

### D. Cafe Information
- **Verified Official Details:** `all_day_cafe`; Bandra Phone: **`+91 95948 48950`** (distinct from Versova `+91 98198 12349`); Email: `xquisehospitality@gmail.com`; Instagram: `@bombaybrioche`; Reservations: `acceptsReservations: False` (walk-in); Price Range metadata: `₹₹`; Pricing note: `"Taxes & charges applicable. We levy 7.5% for staff welfare"`. *(Most café drinks ₹169–₹389 and plates ₹249–₹549 align with `under_500`, pending Bandra menu verification to guard against premature label assignment.)*
- **Secondary Context (Unverified):** Cozy indoor corner setup with minimal outdoor seating; Wi-Fi available for casual work (District/Swiggy). All 7 `cafe_facilities` flags stay `NULL` until verified.

### E. Official Photo Sources
- Official CDN assets observed on `bombaybrioche.com`:
  - `https://pkb-catalog-s3.b-cdn.net/685658b297859.jpeg` (`og:image`)
  - `https://pkb-catalog-s3.b-cdn.net/6852aed373f86.jpg`, `https://pkb-catalog-s3.b-cdn.net/68565e391081b.jpg`
  - `https://peekaboo.b-cdn.net/stores/70071/69bd7e458195a.jpg`, `https://peekaboo.b-cdn.net/stores/70071/69bd7ecca7e1f.jpg`
- **Requirement:** Confirm these depict the **Bandra** 16th Road interior (not Versova JP Road!) and obtain written owner permission before uploading to `cafe-photos` Storage.

### F. Data Quality & Next Action
- **Current DB Completeness:** `39 / 100` (Highest score due to 122 menu items; missing entrance coords, Bandra PIN, outlet menu confirmation, facilities, editorial copy, collections, photos).
- **Confidence:** **Medium-High**.
- **Exact Next Action:** Call `+91 95948 48950` / visit 16th Road to verify (a) Bandra-only availability of all 122 items + prices, (b) Shop 1 front-door GPS vs `19.0650863, 72.8311296`, (c) `khar-road` secondary link, (d) Bandra-specific interior/food photos, and (e) facilities.

---

## 4. Subko Mary Lodge (`subko-mary-lodge-bandra`)

### A. Official Menu Research
- **Official Source URLs:** `https://www.subko.coffee/pages/locations`, `https://www.subko.coffee/pages/bakehouse-1`, `https://www.subko.coffee/pages/cacao` (checked `2026-12-08`).
- **Menu Findings:** Official Subko pages highlight specialty coffee (pour-overs, espresso, cold brew concepts), 5 AM artisanal bakehouse/sourdough loaves/croissants, and craft cacao — **but publish no Bandra dine-in café menu or INR prices online** (`0` DB menu items).
- **Secondary Context (Unverified):** Aggregator listings (Swiggy/Magicpin/District) reference *SIF On The Rocks*, *Classic Croissant*, *Almond Croissant*, *Harissa Grilled Cheese*, *Shibombay Tiramisu*, and est. cost ~₹2,400 for two (`District` — vs ₹1,000–₹1,200 on Swiggy depending on order size). Excluded until verified from dine-in menu/card due to delivery markups & conflicting secondary estimates.

### B. Opening Hours
- **Verified Official Hours (`subko.coffee/pages/locations`):**
  - **Monday – Thursday:** `7:30 AM – 10:00 PM`
  - **Friday – Sunday:** `7:30 AM – 9:30 PM`
- Zero conflicting sources.

### C. Address & Location
- **Official Address:** `Mary Lodge 21A, Chapel Road, Bandra (W), Mumbai` (secondary platforms add `Ground Floor, Ranwar, Bandra West, Maharashtra 400050`, near `Saba Heritage Building`).
- **Coordinates:** **Unverified** (`NULL` in DB). ArcGIS only returned the `Chapel Road` street centerline (`19.0529149, 72.8287210`) — rejected per anti-centroid rules.
- **Station Proximity (Estimated):** ~`1.22 km` direct from Bandra Station (~1.5–1.7 km / ~20–22 min estimated walk through Ranwar lanes). `khar-road` (~2.21 km direct) is not relevant.

### D. Cafe Information
- **Verified Official Details:** `independent_roastery` (Flagship heritage Goan-Portuguese bungalow space with specialty coffee roastery, craft bakehouse, and fine cacao); Support/Brand Email: `wheresmystuff@subko.coffee`, `brand@subko.coffee`; Instagram: `@subkocoffee`; Direct venue landline unpublished on `subko.coffee`.
- **Secondary Context (Unverified):** Outdoor courtyard/bylane seating, pets allowed outdoors without dedicated pet menu, Wi-Fi available (`BrewAtlas` / `FurFam` / `Architect & Interiors India`). Needs field confirmation before populating `cafe_facilities`.

### E. Official Photo Sources
- Official location card image on Subko's Shopify CDN:
  - `https://www.subko.coffee/cdn/shop/files/mlb-1-min.png?v=1706613182` *(from `Mary Lodge, Bandra (W)` card on `subko.coffee/pages/locations`)*
- **Requirement:** Secure Subko brand permission (`brand@subko.coffee`) or capture original VIBORA photography for `cafe-photos` bucket before publishing.

### F. Data Quality & Next Action
- **Current DB Completeness:** `33 / 100`.
- **Confidence:** **Medium** (address & hours strong; coords, menu prices & facilities missing).
- **Exact Next Action:** Physical curator visit at 21A Chapel Road to capture exact bungalow entrance GPS, verify PIN `400050`, photograph physical/QR dine-in menu + INR prices, inspect courtyard/Wi-Fi/pet/step-free access facilities, and collect/shoot photos.

---

## 5. Veronica's Bandra (`veronicas-bandra`)

### A. Official Menu Research
- **Official Source URL:** `https://veronicasbombay.com/pages/cafe-menu` (checked `2026-12-08`) hosting **4 Bandra-specific official PDFs**:
  1. `Veronica_s_Bandra_Brekkie_Menu.pdf` (`12 pages`)
  2. `Veronica_s_Bandra_Food_Menu.pdf` (`12 pages`)
  3. `Veronicas_Bandra_Bar_Menu.pdf` (`5 pages`)
  4. `Veronicas_Bandra_Kids_Menu.pdf` (`1 page`)
- **Verified Official Items (Directly from Bandra PDFs — ZERO INR Prices Printed):**
  - *Brekkie:* `Kerala Egg Shakshuka`, `Choriz Chilli Fry Skillet Eggs`, `Truffle Mushroom Omelette`, `Egg White Masala Omelette`, `Sriracha Chicken & Cheese Omelette`, `Carbonara Scramble`, `Loaded Egg White Omelette`, `Feta Spinach Scramble`, `Guacamole Toast`, `Shroom Melt Toast`, `Smoked Ham & Cheese Toast`, `Curried Chicken Toast`, `Buckwheat Toast`
  - *Desserts, Coffee, Matcha, Kombucha & Cold Drinks (`Food` PDF):* `Coffee Rasgulla Tiramisu`, `Pistachio & Rose Latte`, `Iced Earl Grey Matcha`, `Iced Coconut Pandan Matcha`, `Iced Hojicha Latte`, `Iced Almond Matcha Latte`, `Veronica's Cold Coffee`, `Vietnamese Cold Coffee`, `Salted Caramel Popcorn Latte`, `70% Dark Chocolate Mocha`, `Veronica's Cold Brew`, `Sparkling Cascara Cold Brew`, `Midnight Brew 2.O`, `Bombay's Cold Chai`, `Cola Kombucha`, `Pineapple & Basil` / `Lychee Lemonade` Kombucha, `Masala Chai`, `Iced Hibiscus Tea`, `Red Wine Sangria`, `Madam Vero's Pilsner` *(note: Sandwich/Small Bites pages in Food PDF use vector-outlined fonts — visual OCR/in-cafe menu needed for complete list)*
  - *Bar PDF:* Wine selection (`The Source Sauvignon Blanc`, `The Source Cabernet Sauvignon`, `Domaine De Montrose Chardonnay`, `Pasqua Trevenezie Merlot`, `Bisol Belstar Prosecco`) & Beers
  - *Kids PDF:* `French Fries`, `Cheese Garlic Bread`, `Guac & Chips`, `Shrimp Popcorn`, `Fish & Chips`, `Vero Momos`, `Grilled Cheese Sando`, `Creamy Mushroom Sando`, `Ham & Cheese Sando`
- **Pricing Gap:** All 4 official Bandra PDFs **omit prices** (`price_matches = 0`). Secondary sources (`MenuWaale`, `Swiggy`, `Zomato`) cite sandwiches ~₹485–₹850, bakes ~₹225–₹450, coffee ~₹250–₹400, ~₹1,500–₹1,800 for two — excluded from DB until Bandra dine-in/Zomato prices are directly verified.

### B. Opening Hours
- **Verified Official Hours (`veronicasbombay.com/pages/contact`):**
  - **Mon–Thu:** `8:00 AM – 11:00 AM` (Breakfast); `11:00 AM – 12:00 PM` (Bakes & Coffee); `12:00 PM – 3:30 PM` (Lunch); `3:30 PM – 5:00 PM` (Bakes & Coffee); `5:00 PM – 11:00 PM` (Dinner – till stocks last)
  - **Fri–Sun:** `8:00 AM – 11:00 AM` (Breakfast); `11:00 AM – 12:00 PM` (**Cafe Closed**); `12:00 PM – 3:30 PM` (Lunch); `3:30 PM – 5:00 PM` (**Cafe Closed**); `5:00 PM – 11:00 PM` (Dinner – till stocks last)
- Zero conflicting sources *(critical distinction preserved from Lower Parel `8 AM–1 AM` daily)*.

### C. Address & Location
- **Official Address:** `3R3G+JMX, Waroda Rd, Ranwar, Bandra West, Mumbai, Maharashtra 400050` (former St. Jude's Bakery).
- **Verified Entrance Coordinates:** `19.0541125, 72.8267344` *(decoded from official Plus Code `7JFJ3R3G+JMX` linked on `/pages/contact`; Lower Parel embed `19.0034073, 72.8251816` properly excluded)*.
- **Station Proximity (Estimated):** ~`1,414 m` direct from Bandra Station (~1.77–1.91 km estimated street walk, transit guides list ~1.9–2.2 km / ~22–25 min walk). `khar-road` (~2.23 km direct) is not relevant.

### D. Cafe Information
- **Verified Official Details:** `all_day_cafe` (Neighbourhood cafe, sandwich shop, bakery & wine/beer bar by Hunger Inc. Hospitality / The Bombay Canteen team); Bandra Phone: **`+91 9372981697`** (`+91 7400280187` is Lower Parel); Email: `hello@veronicasbombay.com`; Instagram: `@veronicasbombay`; **Valet car parking confirmed** on `/pages/contact`.
- **Secondary Context (Unverified):** Small ~28-seat cozy heritage layout, walk-in queues common, outdoor/sidewalk area pet-friendly, Wi-Fi available. Keep all 7 `cafe_facilities` flags `NULL` until physically checked.

### E. Official Photo Sources
- Official CDN assets on `veronicasbombay.com/pages/contact` & `/`:
  - `https://veronicasbombay.com/cdn/shop/files/Veronica_s-Kashvi-Gidwani-_January-2023_-32.jpg?v=1677607082&width=1500` *(January 2023 Ranwar Bandra launch credit: Kashvi Gidwani)*
  - `https://veronicasbombay.com/cdn/shop/files/The_Big_Floyd_-_Fried_Chicken_Sandwich_at_Veronica_s.jpg?v=1780318053&width=1500`
  - `https://veronicasbombay.com/cdn/shop/files/3X5A0750_copy_1.jpg?v=1780294489&width=2667` *(Do NOT use `VERO_LP_CAFE_MOCHA.jpg` — `LP` denotes Lower Parel!)*
- **Requirement:** Confirm branch depiction (Ranwar Bandra vs Lower Parel) and obtain written permission + photographer credit (`Kashvi Gidwani` / Hunger Inc.) before uploading to `cafe-photos` Storage.

### F. Data Quality & Next Action
- **Current DB Completeness:** `35 / 100` (rising cleanly post-Phase 2B `location` update).
- **Confidence:** **Medium-High**.
- **Exact Next Action:** (1) Apply Phase 2B `location` update (`phase_2b_location_station_update.sql`); (2) Capture Bandra dine-in INR prices (and vector-font sandwich/small-bites items from Food PDF) + `budget_bracket` (`premium` / `under_500`); (3) Field-verify seating/Wi-Fi/pet-policy/step-free access and source Ranwar photos.

---

## Closing Executive Answers

1. **Which cafes have reliable menu data?**
   - **Verified items + INR prices (with parity caveat):** **Bombay Brioche** only (122 official items from `bombaybrioche.com/menu`, pending Bandra vs Versova parity confirmation).
   - **Verified items ONLY (no prices):** **Veronica's Bandra** (official Bandra PDFs confirm dishes/drinks, zero INR prices printed).
   - **No itemized online menu:** **ARAKU Coffee Bandra**, **Subko Mary Lodge**, and **Subko Mini at Art & Charlie**.
2. **Which cafes have verified opening hours?**
   - **4/5 verified:** **ARAKU Coffee Bandra**, **Bombay Brioche**, **Subko Mary Lodge**, and **Veronica's Bandra**.
   - **Unresolved/conflicting:** **Subko Mini at Art & Charlie** (Art & Charlie gallery `11 AM–8 PM`, days omitted vs Subko `9:30 AM–6:30 PM` daily + third-party Mon–Tue closure).
3. **Which cafes still need entrance coordinates?**
   - **Strictly missing entrance coordinates (2):** **Subko Mary Lodge** and **Subko Mini at Art & Charlie**.
   - **Needs shopfront confirmation over building-level point (1):** **Bombay Brioche** (`19.0650863, 72.8311296` is `Simple Apartments` building level).
   - **Have verified entrance-level coordinates (2):** **ARAKU Coffee Bandra** (`19.063621, 72.8294407`, in DB) and **Veronica's Bandra** (`19.0541125, 72.8267344`, ready via Phase 2B).
4. **Which cafes are ready for the next controlled database update?**
   - **Phase 2B (Location / Station Links only, keeping `is_verified = false`, `is_published = false`):** **Veronica's Bandra** (coords update) and **ARAKU Coffee Bandra** (`khar-road` secondary station link) via [phase_2b_location_station_update.sql](file:///c:/Dev/Vibora/data/import/phase_2b_location_station_update.sql).
   - **Ready to publish (`is_verified = true`, `is_published = true`) right now:** **None (`0 / 5`)** — all 5 still lack field-verified facilities, approved `cafe-photos`, curated editorial descriptions, `budget_bracket` calibration, walk distances, and either entrance coordinates or Bandra menu/price verification.
