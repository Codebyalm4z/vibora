# VIBORA — Bandra First 5 Cafes Primary Research

**Research Date:** 2026-12-08  
**Scope:** First 5 Bandra venues documented primarily from official cafe websites before CSV/SQL import.  
**Verification Policy:** Unknown or third-party-only details are explicitly marked **Unverified** (not invented or assumed). Facilities (`has_wifi`, `has_charging_points`, `work_friendly_seating`, `quiet_seating`, `outdoor_seating`, `pet_friendly`, `step_free_access`), ratings, reviews, and walking times are omitted / flagged as unverified across all 5 cafes until field-checked.

---

## Summary Matrix

| # | Venue | Suggested `cafe_type` | Address Verified (Primary) | Hours Verified (Primary) | Official Menu Link | Prices Verified | Coords Verified | Primary Station |
|---|---|---|---|---|---|---|---|---|
| 1 | Subko Mary Lodge (`Mary Lodge, Bandra (W)`) | `independent_roastery` | Partial (no PIN on official site) | Yes | No | No | No | Bandra (`bandra`) |
| 2 | Bombay Brioche (`Bombay Brioche — Bandra`) | `all_day_cafe` | Partial (no PIN on official site) | Yes | Yes | Yes | Low precision (`19.06, 72.836`) | Bandra (`bandra`) |
| 3 | Veronica's Bandra (`Veronica's, Bandra`) | `all_day_cafe` | Yes (with Plus Code & PIN) | Yes | Yes (PDFs) | No (PDFs omit prices) | No (map embed is Lower Parel) | Bandra (`bandra`) |
| 4 | `Subko Mini at Art & Charlie` (`art-and-charlie-bandra`) | `neighbourhood_cafe` | Partial (no PIN on official site) | Conflicting (Gallery vs Subko) | No | No | No | Bandra (`bandra`) |
| 5 | ARAKU Coffee Bandra (`ARAKU Coffee, Bandra`) | `independent_roastery` | No (only map pin on official site) | Yes | No | No | Yes (`19.063621, 72.8294407`) | Bandra (`bandra`) |

---

## 1. Subko Mary Lodge

- **Official name:** `Mary Lodge, Bandra (W)` (brand: Subko Specialty Coffee Roasters, Craft Bakehouse & Fine Cacao)
- **Exact address:** `Mary Lodge 21A, Chapel Road, Bandra (W), Mumbai` *(verified on Subko Locations page; `Ranwar` sub-locality and PIN `400050` appear in third-party summaries only — unverified on primary page)*
- **Official website:** `https://www.subko.coffee/` (Locations page: `https://www.subko.coffee/pages/locations`; Bandra slug: `https://www.subko.coffee/pages/mary-loadge-bandra`)
- **Opening hours:**
  - Mon–Thu: `7:30 AM – 10:00 PM`
  - Fri–Sun: `7:30 AM – 9:30 PM`
- **Cafe type:** `independent_roastery` *(Specialty Coffee Roaster, Craft Bakehouse & Fine Cacao)*
- **Food and drink categories:** Specialty coffee (`coffee`, `cold_brew` in brand offering), craft bakes/breads (`bakery_patisserie` / `breakfast` / `desserts`), fine cacao/chocolate — per official Subko Locations & Bakehouse copy (`Specialty Coffee, Fine Cacao and Craft Bakes`).
- **Official menu link:** **Unverified / None published** as a dine-in Bandra cafe menu URL on `subko.coffee` (site only hosts general retail pages `/pages/coffee`, `/pages/cacao`, `/pages/bakehouse-1`).
- **Verified menu items and prices:** **Unverified.** In-cafe Bandra food and beverage items with dine-in INR pricing are not listed on `subko.coffee`. *(Third-party aggregator pricing exists but is excluded as non-primary and potentially marked up.)*
- **Latitude and longitude:** **Unverified** *(official location card links to a Google Search URL without embedded coordinates)*.
- **Primary nearby railway station:** Bandra (`bandra`)
- **Source URLs:**
  - `https://www.subko.coffee/`
  - `https://www.subko.coffee/pages/locations`
  - `https://www.subko.coffee/pages/mary-loadge-bandra`
  - `https://www.subko.coffee/pages/bakehouse-1`
- **Date checked:** `2026-12-08`
- **Fields still requiring verification:**
  - Verified WGS-84 latitude and longitude
  - Postal PIN code (`400050`) confirmation on primary source
  - Official dine-in cafe menu link and dine-in INR prices
  - Walking minutes & distance from Bandra station
  - All facility flags (Wi-Fi, charging points, work-friendly seating, quiet seating, outdoor seating, pet-friendly, step-free access)
  - Non-Google curated photography

---

## 2. Bombay Brioche

- **Official name:** `Bombay Brioche` *(Bandra location titled `Bombay Brioche — Bandra` in site structured data)*
- **Exact address:** `1, Simple Apartments, 16th Road, Bandra (West), Mumbai` *(verified on homepage, menu page, and Schema.org `PostalAddress`; PIN code not printed on official website)*
- **Official website:** `https://bombaybrioche.com/`
- **Opening hours:** `Monday – Sunday: 8:00 AM – 12:00 AM` *(phone listed in Schema.org for Bandra: `+91-95948-48950`)*
- **Cafe type:** `all_day_cafe` *(All-Day Café, Bakery & Deli)*
- **Food and drink categories:** Must-Tries, Brunch (`brunch`, `breakfast`), Deli Favourites, Specials, Meal Bowls, Sides/Soups, Desserts (`desserts`), Coffee (`coffee`), Matcha (`matcha`), Cold Brew (`cold_brew`), Tea & Kombucha, Coolers, In-House Bakery.
- **Official menu link:** `https://bombaybrioche.com/menu`
- **Verified menu items and prices (INR, directly from official `/menu` structured menu data):**
  - *Coffee:* `Espresso` (₹169), `Americano` (₹229), `Macchiato` (₹249), `Cortado` (₹249), `Cappuccino` (₹249), `Latte` (₹249), `Flat White` (₹249), `Mocha` (₹299)
  - *Matcha:* `Matcha Latte` (₹339), `Iced Matcha` (₹339), `Strawberry Matcha Latte` (₹369), `Vanilla Sweet Cream Matcha Latte` (₹369), `Coconut Water Matcha` (₹389), `Salted Caramel Foam Matcha Latte` (₹389), `Dirty Matcha` (₹389), `Matchagato` (₹399)
  - *Cold Brew:* `Classic Cold Brew` (₹299), `Cold Brew Tonic` (₹349), `Sparkling Vanilla Cold Brew` (₹349), `Citrus Cold Brew` (₹349), `Vietnamese Cold Brew` (₹349), `Vanilla Sweet Cream Cold Brew` (₹349), `Nitro Cold Brew` (₹349)
  - *Brunch & Deli Highlights:* `Bombay Vada Pao` (₹179), `Classic French Toast` (₹299), `Savoury French Toast` (₹299), `Caprese Sandwich` (₹329), `Korean Egg Sando` (₹349), `Turkish Eggs` (₹399), `Shakshuka` (₹399), `Breakfast BLT` (₹399), `New York Chicken Melt` (₹449), `Avocado Toast` (₹499), `Smoked Salmon Toast` (₹599), `Cubano` (₹749)
  - *Bakery & Desserts Highlights:* `Rosemary & Olive Oil Focaccia` (₹199), `Choco-Walnut Banana Cake` (₹249), `Brioche` (₹299), `Bombolinis` (₹299), `Basque Cheesecake` (₹349), `San Sebastian Cheesecake` (₹399 slice / ₹1,999 whole), `Sourdough` (₹399)
  - **Internal Research Note (Menu & Prices):** `https://bombaybrioche.com/menu` publishes a unified **Bandra & Versova** catalogue; outlet-specific Bandra availability is **unconfirmed**. Do not mark the 122 menu rows as independently verified for Bandra (`menu_last_verified_at` left blank; `source_origin = official_menu` only reflects the shared website catalogue). *(5 `Must-Tries` cross-category duplicates were deduplicated into `is_signature = true` and 1 combo-upgrade modifier removed from the 128 JSON-LD entries, leaving 122 menu items.)*
- **Latitude and longitude:** `19.06, 72.836` — **Partially verified / Low precision** *(published directly in official `Restaurant` `#bandra` JSON-LD on `bombaybrioche.com/menu`, but truncated to 2–3 decimal places; official Google Maps link on page is a text query rather than pin coordinates)*.
- **Primary nearby railway station:** Bandra (`bandra`)
- **Source URLs:**
  - `https://bombaybrioche.com/`
  - `https://bombaybrioche.com/menu`
- **Date checked:** `2026-12-08`
- **Fields still requiring verification:**
  - High-precision WGS-84 coordinates (5+ decimal places instead of `19.06, 72.836`)
  - Bandra postal PIN code & exact outlet parity of the shared Bandra/Versova menu
  - Walking minutes & distance from Bandra station
  - All facility flags (Wi-Fi, charging points, work-friendly seating, quiet seating, outdoor seating, pet-friendly, step-free access)
  - Non-Google curated photography

---

## 3. Veronica's Bandra

- **Official name:** `Veronica's` *(Bandra branch listed as `Veronica's, Bandra` / `Ranwar, Bandra West`)*
- **Exact address:** `3R3G+JMX, Waroda Rd, Ranwar, Bandra West, Mumbai, Maharashtra 400050` *(verified on official Contact page and resolved official Google Maps shortlink)*
- **Official website:** `https://veronicasbombay.com/` (Contact: `https://veronicasbombay.com/pages/contact`)
- **Opening hours:** *(verified on official website and Contact page)*
  - **Mon–Thu:**
    - `8:00 AM – 11:00 AM` (Breakfast)
    - `11:00 AM – 12:00 PM` (Bakes & Coffee)
    - `12:00 PM – 3:30 PM` (Lunch — Sandwiches, Coffee, Kombucha & Wine)
    - `3:30 PM – 5:00 PM` (Bakes & Coffee)
    - `5:00 PM – 11:00 PM` (Dinner — Sandwiches, Coffee, Kombucha & Wine, till stocks last)
  - **Fri–Sun:**
    - `8:00 AM – 11:00 AM` (Breakfast)
    - `11:00 AM – 12:00 PM` (**Cafe Closed**)
    - `12:00 PM – 3:30 PM` (Lunch — Sandwiches, Coffee, Kombucha & Wine)
    - `3:30 PM – 5:00 PM` (**Cafe Closed**)
    - `5:00 PM – 11:00 PM` (Dinner — Sandwiches, Coffee, Kombucha & Wine, till stocks last)
- **Cafe type:** `all_day_cafe` *(Neighborhood Café, Bakery, Sandwich Shop & Wine/Beer Bar)*
- **Food and drink categories:** Breakfast & Eggs (`breakfast`), Toasts & Sandwiches, Small Bites, Salads, Bakes & Desserts (`desserts`), Hot & Cold Coffee (`coffee`, `cold_brew`), Matcha (`matcha`), Kombucha, Kids Menu, Wine & Beer.
- **Official menu link:** `https://veronicasbombay.com/pages/cafe-menu`
  - Brekkie Menu PDF: `https://cdn.shopify.com/s/files/1/0715/6255/9807/files/Veronica_s_Bandra_Brekkie_Menu.pdf?v=1783402063`
  - Food & Beverages PDF: `https://cdn.shopify.com/s/files/1/0715/6255/9807/files/Veronica_s_Bandra_Food_Menu.pdf?v=1783402064`
  - Wine & Beer PDF: `https://cdn.shopify.com/s/files/1/0715/6255/9807/files/Veronicas_Bandra_Bar_Menu.pdf?v=1780477581`
  - Kids Menu PDF: `https://cdn.shopify.com/s/files/1/0715/6255/9807/files/Veronicas_Bandra_Kids_Menu.pdf?v=1780477580`
- **Verified menu items and prices:**
  - **Item prices:** **Unverified** — official Bandra menu PDFs omit prices (homepage only shows one promo/drink callout `Rs. 665` for `Sparkling Orange | Grapes | Caramel`).
  - **Verified item names directly from official Bandra PDFs:**
    - *Brekkie:* `Kerala Egg Shakshuka`, `Choriz Chilli Fry Skillet Eggs`, `Truffle Mushroom Omelette`, `Egg White Masala Omelette`, `Sriracha Chicken & Cheese Omelette`, `Carbonara Scramble`, `Loaded Egg White Omelette`, `Feta Spinach Scramble`, `Guacamole Toast`, `Shroom Melt Toast`, `Smoked Ham & Cheese Toast`, `Curried Chicken Toast`, `Buckwheat Toast`
    - *Coffee, Matcha & Cold Drinks:* `Pistachio & Rose Latte`, `Iced Earl Grey Matcha`, `Iced Coconut Pandan Matcha`, `Iced Hojicha Latte`, `Iced Almond Matcha Latte`, `Veronica's Cold Coffee`, `Vietnamese Cold Coffee`, `Salted Caramel Popcorn Latte`, `70% Dark Chocolate Mocha`, `Veronica's Cold Brew`, `Sparkling Cascara Cold Brew`, `Midnight Brew 2.O`, `Bombay's Cold Chai`, `Cola Kombucha`
    - *Desserts & Bar:* `Coffee Rasgulla Tiramisu`; wines including `The Source Sauvignon Blanc`, `The Source Cabernet Sauvignon`, `Domaine De Montrose Chardonnay`, `Pasqua Trevenezie Merlot`, `Bisol Belstar Prosecco`
    - *Kids:* `French Fries`, `Cheese Garlic Bread`, `Guac & Chips`, `Shrimp Popcorn`, `Fish & Chips`, `Vero Momos`, `Grilled Cheese Sando`, `Creamy Mushroom Sando`, `Ham & Cheese Sando`
    *(Note: Several dish pages in `Veronica_s_Bandra_Food_Menu.pdf` render sandwich/small-bite names as vector paths rather than selectable text and are excluded until verified.)*
- **Latitude and longitude:** **Unverified** *(Warning: `@19.0034073,72.8251816` embedded on `/pages/contact` corresponds to Veronica's Lower Parel outlet in Kamala Mills, NOT Bandra; Bandra's official `maps.app.goo.gl/Z2y7hwyspRUHvPpP8` shortlink resolves to a Plus Code query `3R3G+JMX` without explicit numeric lat/lng).*
- **Primary nearby railway station:** Bandra (`bandra`)
- **Source URLs:**
  - `https://veronicasbombay.com/`
  - `https://veronicasbombay.com/pages/cafe-menu`
  - `https://veronicasbombay.com/pages/contact`
  - Official Bandra menu PDFs (linked above)
- **Date checked:** `2026-12-08`
- **Fields still requiring verification:**
  - Bandra WGS-84 latitude and longitude
  - Menu item prices (INR) across Brekkie, Food, Bar, and Kids menus, plus full Sandwich/Small Bites item list from vector PDF pages
  - Walking minutes & distance from Bandra station
  - All facility flags *(official site notes valet parking only, which does not map to VIBORA's 7 boolean facility fields)*
  - Non-Google curated photography

---

## 4. Art & Charlie

- **Canonical VIBORA Display Name:** `Subko Mini at Art & Charlie` *(slug: `art-and-charlie-bandra`; editorial note explains that Subko Mini is a coffee counter operating inside Art & Charlie)*
- **Official name:** `Art and Charlie` *(gallery venue on `artandcharlie.com`; the coffee hatch on site is listed by Subko as `Art & Charlie, Bandra (W)` / `Subko Mini at Art and Charlie`)*
- **Exact address:** `71A Pali Village, Bandra (West), Mumbai` *(verified on `artandcharlie.com/contact/`; Subko Locations page describes the property as `New Red House, inside Pali Village, Pali Village, Bandra West, Mumbai`)*
- **Official website:** `https://artandcharlie.com/` (Contact: `https://artandcharlie.com/contact/`; Coffee partner locations page: `https://www.subko.coffee/pages/locations`)
- **Opening hours:**
  - **Art & Charlie Gallery (`artandcharlie.com/contact/`):** `11 AM to 8 PM` *(days of week not stated on `/contact/`; third-party summaries mention Mon–Tue closed / Wed–Sun open — **weekday schedule unverified on official site**)*
  - **Subko Mini coffee counter (`subko.coffee/pages/locations`):** `All Days (Dine in & Takeaway) - 9:30 AM - 6:30 PM`
  - *Conflict notice:* Gallery website states `11 AM to 8 PM`, while Subko states `9:30 AM – 6:30 PM` for the coffee hatch.
- **Cafe type:** `neighbourhood_cafe` *(Contemporary art gallery and cultural space hosting an integrated Subko Mini coffee hatch rather than a standalone restaurant)*
- **Food and drink categories:** Coffee / specialty beverages (`coffee` via Subko Mini per Subko partner listing); any pastry, cacao, or food categories at this specific hatch are **Unverified on primary websites**.
- **Official menu link:** **None / Unverified** (`artandcharlie.com` has no food/drink menu page — its `Menu` label is site navigation; `subko.coffee` does not publish a Subko Mini menu).
- **Verified menu items and prices:** **Unverified** *(neither official site lists drinks, bakes, or INR prices for this location)*.
- **Latitude and longitude:** **Unverified** *(neither official site embeds coordinates for 71A Pali Village)*.
- **Primary nearby railway station:** Bandra (`bandra`)
- **Source URLs:**
  - `https://artandcharlie.com/`
  - `https://artandcharlie.com/about-us/`
  - `https://artandcharlie.com/contact/`
  - `https://www.subko.coffee/pages/locations`
- **Date checked:** `2026-12-08`
- **Fields still requiring verification:**
  - Canonical venue naming decision for VIBORA (`Art & Charlie` vs `Subko Mini at Art & Charlie`)
  - Reconciled gallery hours + open/closed days of week vs coffee counter hours
  - Postal PIN code (`400050`) confirmation on primary source
  - Menu items and INR prices for the coffee hatch
  - Verified WGS-84 latitude and longitude
  - Walking minutes & distance from Bandra station
  - All facility flags & non-Google curated photography

---

## 5. ARAKU Coffee Bandra

- **Official name:** `ARAKU Coffee, Bandra` *(titled `ARAKU Coffee Bandra` in page metadata)*
- **Exact address:** **Unverified on primary website.** `https://www.arakucoffee.in/pages/araku-coffee-bandra` places the cafe in Bandra with a map pin and contact `+91-9949211173` / `restaurant@arakuoriginals.com`, but omits the street address in visible text. *(Note: Third-party listings report `57/116, Drego House, Pali Naka, Dr. Ambedkar Road, Bandra West, Mumbai - 400050`, which matches the official map pin neighbourhood, but requires primary/field confirmation.)*
- **Official website:** `https://www.arakucoffee.in/pages/araku-coffee-bandra` (Brand root: `https://www.arakucoffee.in/`)
- **Opening hours:** `08:00AM - 11:00PM, Open All Days` *(verified on `arakucoffee.in/pages/araku-coffee-bandra`)*
- **Cafe type:** `independent_roastery` *(Single-origin Araku Valley specialty coffee house featuring India's first Modbar and a manual-brew sensory bar, plus kitchen)*
- **Food and drink categories:** Specialty coffee & manual brews (`coffee` — espresso, cappuccinos, pour-overs, French Press, V60, AeroPress, Moka Pot, Chemex) and food/tasting menus (circular-economy / traceable plates and private second-level tasting menus) — per official Bandra page text.
- **Official menu link:** **Unverified / None published** on `arakucoffee.in/pages/araku-coffee-bandra`.
- **Verified menu items and prices:** **Unverified.** Official page explicitly mentions espresso, cappuccino, and manual brew styles (`French Press`, `V60 pour over`, `AeroPress`, `Moka Pot`, `Chemex`) as café offerings, without an itemized food/drink menu or INR prices.
- **Latitude and longitude:** `19.063621, 72.8294407` *(verified directly from the official Google Maps embed & `Get directions` link on `https://www.arakucoffee.in/pages/araku-coffee-bandra` and shortlink `https://maps.app.goo.gl/3fqgwya6auHAPJLWA` on `/pages/locations`)*
- **Primary nearby railway station:** Bandra (`bandra`)
- **Source URLs:**
  - `https://www.arakucoffee.in/`
  - `https://www.arakucoffee.in/pages/araku-coffee-bandra`
  - `https://www.arakucoffee.in/pages/locations`
- **Date checked:** `2026-12-08`
- **Fields still requiring verification:**
  - Street address confirmation from primary source / on-site visit (`57/116, Drego House, Pali Naka, Dr. Ambedkar Road, Bandra West, Mumbai - 400050`)
  - Clarification of current operational link visibility (`arakucoffee.in/pages/locations` currently lists only Colaba under Mumbai even though `/pages/araku-coffee-bandra` remains live)
  - Full dine-in food, dessert, and beverage menu items + INR prices
  - Walking minutes & distance from Bandra station
  - All facility flags & non-Google curated photography
