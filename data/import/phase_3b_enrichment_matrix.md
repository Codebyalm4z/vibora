# VIBORA — Phase 3B: Field-by-Field Evidence Matrix

**Date:** 2026-12-08  
**Portfolio:** 5 Bandra Cafes (`is_verified = false`, `is_published = false`, `is_active = true`)  
**Evidence Tier Key:**
- **Tier A — Official Primary Source:** Directly published on the cafe's official website / official Bandra menu PDF / embedded official map pin (`veronicasbombay.com`, `arakucoffee.in`, `bombaybrioche.com`, `subko.coffee`, `artandcharlie.com`).
- **Tier B — Secondary Source Only:** Reported on Zomato, District, Swiggy, EazyDiner, Justdial, BrewAtlas, TimeOut, Urbanaut, or ArcGIS geocoding (`NOT` promoted to verified DB fields without Tier A/Tier C confirmation).
- **Tier C — Requires Physical / On-Site Confirmation:** Must be inspected in person (or via verified venue staff confirmation) before entering DB.
- **Tier D — Conflicting or Unknown:** Conflicting primary/secondary sources or zero reliable data available; **must remain `NULL` / unverified**.

---

## 1. Per-Cafe Field Evidence Matrix

### Field Slot Legend (23 Core Fields & Sub-Table Areas per Cafe = 115 Total Slots)
Every cafe is evaluated identically across `cafes` columns (`name`, `cafe_type`, `food_categories`, `verified_address`, `PIN`, `location`, `opening_hours_json`, `official_website_url`, `budget_bracket`, `price_level`, `editorial_summary`, `description`, `why_people_love_it`, `best_suited_for`, `things_to_know`), relationship tables (`primary_station_link + walk metrics`, `secondary_station_link`, `cafe_collection_links`, `cafe_sources`, `cafe_menus / cafe_menu_items`, `cafe_photos`), and `cafe_facilities` (7 boolean flags + 3 notes treated as 1 combined facility block + itemized flags in Section 2).

#### 1. ARAKU Coffee Bandra (`araku-coffee-bandra`)

| Schema Area / Column | Current DB Value | Evidence Tier | Findings & Source Evidence | DB Status |
|---|---|---|---|---|
| `cafes.name` | `ARAKU Coffee Bandra` | **A** | `arakucoffee.in/pages/araku-coffee-bandra` (`ARAKU Coffee, Bandra` / `ARAKU Coffee Bandra`) | Verified (Keep) |
| `cafes.cafe_type` | `independent_roastery` | **A** | Official page describes 100% Araku Valley Arabica roastery & Modbar flagship | Verified (Keep) |
| `cafes.food_categories` | `{coffee}` | **A** *(partial)* / **C** *(food)* | Espresso, cappuccino & manual brews (`A`); cold brew/desserts/brunch/breakfast require Bandra menu (`C`) | Keep `{coffee}` for now |
| `cafes.verified_address` | `NULL` | **B** | Omitted on `arakucoffee.in`; District/Swiggy/EazyDiner + ArcGIS (17 m match) cite `Plot 3, 57/116, Drego House, Pali Naka, Dr. Ambedkar Rd` | **Must remain `NULL`** until official confirm |
| Postal PIN (`400050`) | Not stored | **B** | Secondary listings & ArcGIS `PointAddress` indicate `400050`; absent on `arakucoffee.in` | Verify with venue |
| `cafes.location` | `(19.063621, 72.8294407)` | **A** | Embedded Google Maps iframe & link on `arakucoffee.in/pages/araku-coffee-bandra` + `maps.app.goo.gl/3fqgwya6auHAPJLWA` | Verified (Keep) |
| `cafes.opening_hours_json` | `08:00 AM - 11:00 PM, Open All Days` | **A** | `arakucoffee.in/pages/araku-coffee-bandra` (`/pages/locations` omits Bandra — note in checklist) | Verified (Keep) |
| `cafes.official_website_url` | `https://www.arakucoffee.in/pages/araku-coffee-bandra` | **A** | Live HTTP 200; phone `+91-9949211173`, `restaurant@arakuoriginals.com` | Verified (Keep) |
| `cafes.budget_bracket` / `price_level` | `NULL` / `NULL` | **B** *(~₹1,800/2)* / **C** | No official Bandra prices (`C`); Swiggy secondary cost estimate cannot set DB enum | **Must remain `NULL`** |
| `cafes.editorial_summary` | `""` | **C** | Official copy exists (`A`), editorial card summary requires curator drafting (`C`) | Hold for editorial |
| `cafes.description` / `why_people_love_it` / `best_suited_for` | `""` / `""` / `{}` | **C** | Requires on-site ambience/seating verification & editorial drafting | Keep empty |
| `cafes.things_to_know` | `{}` | **A** | Modbar espresso bar, sensory manual brew bar (`French Press`, `V60`, `AeroPress`, `Moka Pot`, `Chemex`), 2nd-level private dining (`arakucoffee.in/pages/araku-coffee-bandra`) | **Safe to enrich now** |
| `cafe_station_links` (primary + walk) | `bandra` (`is_primary=true`, walk `NULL`) | **A** *(link)* / **C** *(walk)* | Bandra link valid (`A`); walk ~1.84–1.99 km / 25–27 min is estimate (`C`) | Keep walk metrics `NULL` |
| `cafe_station_links` (secondary) | None | **A / Geodesic** | `khar-road` (`25ef6cef-e537-4fb7-96fc-4aed449b497d`) is `1,306 m` direct (closer than Bandra `1,476 m`) | **Safe via Phase 2B** |
| `cafe_collection_links` | None | **A** *(partial)* / **C** | `coffee-conversations` & `independent-homegrown` supported by official sensory-bar text (`A`); queue/morning vibe needs field check (`C`) | Hold for QA |
| `cafe_facilities` (7 booleans + 3 notes) | All `NULL` | **B** *(Wi-Fi)* / **C** *(rest)* | Swiggy claims free Wi-Fi (`B`); outlets, seating, outdoor, pets, step-free require field check (`C`) | **All 10 must remain `NULL`** |
| `cafe_sources` | 1 `official_website` row | **A** | Points to `https://www.arakucoffee.in/pages/araku-coffee-bandra` | Verified (Keep) |
| `cafe_menus` / `cafe_menu_items` | `0` rows | **D** *(unknown prices)* / **C** | Official site omits itemized Bandra menu/prices | Keep `0` rows |
| `cafe_photos` | `0` rows | **D** *(AI web asset)* / **C** | Official hero asset is `ChatGPT_Image_Sep_5_2026...png`; need real interior/exterior photos (`C`) | Keep `0` rows |

---

#### 2. Subko Mini at Art & Charlie (`art-and-charlie-bandra`)

| Schema Area / Column | Current DB Value | Evidence Tier | Findings & Source Evidence | DB Status |
|---|---|---|---|---|
| `cafes.name` | `Subko Mini at Art & Charlie` | **A** | Matches Subko's official Google link text (`Subko Mini at Art and Charlie`) inside Art & Charlie (`artandcharlie.com`) | Verified (Keep) |
| `cafes.cafe_type` | `neighbourhood_cafe` | **A** | Coffee counter operating inside contemporary art & culture house | Verified (Keep) |
| `cafes.food_categories` | `{coffee}` | **A** *(coffee)* / **C** *(bakes/etc)* | Subko Mini serves coffee hatch (`A`); full hatch categories unverified (`C`) | Keep `{coffee}` |
| `cafes.verified_address` | `71A Pali Village, Bandra (West), Mumbai` | **A** | `artandcharlie.com/contact/` (+ Subko `New Red House, inside Pali Village`) | Verified (Keep) |
| Postal PIN (`400050`) | Not stored | **B** | Directories list `400050`; omitted on `artandcharlie.com/contact/` | Confirm with venue |
| `cafes.location` | `NULL` | **D** | ArcGIS returned `Pali Village, Ambedkar Rd` locality centroid (`19.0645141, 72.8305053`), off from Pali Mala Rd — rejected | **Must remain `NULL`** |
| `cafes.opening_hours_json` | `NULL` | **D** | Conflict: `artandcharlie.com` `11 AM–8 PM` (days omitted) vs `subko.coffee` `All Days 9:30 AM–6:30 PM` vs 3rd-party Mon–Tue closed | **Must remain `NULL`** |
| `cafes.official_website_url` | `https://artandcharlie.com/` | **A** | Gallery primary site (`+91 99135 68686`, `team@artandcharlie.com`) | Verified (Keep) |
| `cafes.budget_bracket` / `price_level` | `NULL` / `NULL` | **D** | Zero pricing evidence published anywhere | **Must remain `NULL`** |
| `cafes.editorial_summary` | `"Subko Mini is a coffee counter operating inside Art & Charlie..."` | **A** | Grounded in `artandcharlie.com` + `subko.coffee/pages/locations` | Verified (Keep) |
| `cafes.description` / `why_people_love_it` / `best_suited_for` | `""` / `""` / `{}` | **C** | Needs physical visit + exhibition/coffee workflow observation | Keep empty |
| `cafes.things_to_know` | `{}` | **A** | Factual advisory: coffee hatch inside art gallery (`New Red House, Pali Village`); gallery vs hatch hours differ & Mon/Tue status needs confirmation | **Safe to enrich now** |
| `cafe_station_links` (primary + walk) | `bandra` (`is_primary=true`, walk `NULL`) | **A** *(link)* / **C** *(walk)* | Bandra link valid (`A`); walk unmeasured (`C`) | Keep walk metrics `NULL` |
| `cafe_station_links` (secondary) | None | **D** | `khar-road` plausibility depends on unverified 71A entrance GPS | **Keep absent** |
| `cafe_collection_links` | None | **C** | Wait until hatch setup, hours, and seating verified | Keep `0` rows |
| `cafe_facilities` (7 booleans + 3 notes) | All `NULL` | **D / C** | Zero verified or reliable facility specs (`hatched counter` vs gallery seating unclear) | **All 10 must remain `NULL`** |
| `cafe_sources` | 1 row (`artandcharlie.com/contact/`) | **A** | Missing second `official_website` provenance row for `https://www.subko.coffee/pages/locations` | **Safe to add 2nd row now** |
| `cafe_menus` / `cafe_menu_items` | `0` rows | **D** | Zero menu items/prices published on either official site | Keep `0` rows |
| `cafe_photos` | `0` rows | **A** *(URLs only)* / **C** | Official `subko.coffee/.../art_and_charlie.png` & `artandcharlie.com` images need reuse licensing or original shoot (`C`) | Keep `0` rows |

---

#### 3. Bombay Brioche (`bombay-brioche-bandra`)

| Schema Area / Column | Current DB Value | Evidence Tier | Findings & Source Evidence | DB Status |
|---|---|---|---|---|
| `cafes.name` | `Bombay Brioche` | **A** | `bombaybrioche.com/` (`Bombay Brioche — Bandra` in JSON-LD) | Verified (Keep) |
| `cafes.cafe_type` | `all_day_cafe` | **A** | `"All-Day Café, Bakery & Deli"` on `bombaybrioche.com` | Verified (Keep) |
| `cafes.food_categories` | `{coffee,matcha,cold_brew,desserts,brunch,breakfast}` | **A** | Exact sections on `bombaybrioche.com/menu` JSON-LD (pending Bandra parity check) | Verified (Keep) |
| `cafes.verified_address` | `1, Simple Apartments, 16th Road, Bandra (West), Mumbai` | **A** | Official site footer & `#bandra` JSON-LD (`Shop 1, Plot 375` & PIN `400050` are `B` secondary) | Verified (Keep) |
| Postal PIN (`400050`) | Not stored | **B** | District/Justdial & ArcGIS indicate `400050`; omitted on `bombaybrioche.com` | Verify with outlet |
| `cafes.location` | `NULL` | **B** *(Building)* / **C** | ArcGIS `PointAddress` `19.0650863, 72.8311296` = building (`Simple Apartments`); site JSON-LD `19.06, 72.836` is ~740 m off. Needs Shop 1 door check (`C`) | **Must remain `NULL`** until door pin check |
| `cafes.opening_hours_json` | `Monday - Sunday: 8:00 AM - 12:00 AM` | **A** | `bombaybrioche.com/` & JSON-LD `08:00–00:00` daily | Verified (Keep) |
| `cafes.official_website_url` | `https://bombaybrioche.com/` | **A** | Phone `+91 95948 48950` (Bandra), `xquisehospitality@gmail.com`, `@bombaybrioche` | Verified (Keep) |
| `cafes.budget_bracket` / `price_level` | `NULL` / `NULL` | **A** *(menu)* / **D** *(parity/rule)* | Coffee `₹169–₹389`, food `₹179–₹749`, JSON-LD `priceRange: ₹₹` (`A`), but Bandra parity unconfirmed (`D`) and `under_500` vs `premium` needs editorial rule (`C`) | **Must remain `NULL`** *(guard against Flutter `under_500` default before publish)* |
| `cafes.editorial_summary` / `description` / `why_people_love_it` / `best_suited_for` | Empty | **C** | Requires Bandra outlet visit & editorial drafting | Keep empty |
| `cafes.things_to_know` | `{}` | **A** | `acceptsReservations: False` (walk-ins), `7.5%` staff welfare levy, and unified Bandra & Versova web menu disclaimer (`bombaybrioche.com`) | **Safe to enrich now** |
| `cafe_station_links` (primary + walk) | `bandra` (`is_primary=true`, walk `NULL`) | **A** *(link)* / **C** *(walk)* | Bandra link valid (`A`); walk ~1.83–1.98 km est. (`C`) | Keep walk metrics `NULL` |
| `cafe_station_links` (secondary) | None | **B** | `khar-road` is ~1.07 km direct (~400 m closer than Bandra); confirm after Shop 1 pin check | Hold until pin check |
| `cafe_collection_links` | None | **A** *(partial)* / **C** | `matcha-moments`, `sweet-tooth-heaven`, `independent-homegrown` candidates; hold until Bandra parity + ambience verified | Keep `0` rows |
| `cafe_facilities` (7 booleans + 3 notes) | All `NULL` | **B** *(Wi-Fi/minimal outdoor)* / **C** | Secondary claims only (`District`/`Swiggy`); requires on-site audit (`C`) | **All 10 must remain `NULL`** |
| `cafe_sources` | 1 `official_website` row | **A** | `https://bombaybrioche.com/menu` | Verified (Keep) |
| `cafe_menus` / `cafe_menu_items` | `1` menu, `122` items (`last_verified_at=NULL`) | **A** *(catalogue)* / **D** *(Bandra parity)* | Unified `Bandra & Versova` JSON-LD; `Aerated Drinks` lacks notes; Bandra stock parity unverified (`D`) | Keep unverified (`NULL`) until parity audit |
| `cafe_photos` | `0` rows | **A** *(CDN URLs)* / **C** | `pkb-catalog-s3.b-cdn.net` / `peekaboo.b-cdn.net` images need branch confirmation (Bandra vs Versova) & licensing | Keep `0` rows |

---

#### 4. Subko Mary Lodge (`subko-mary-lodge-bandra`)

| Schema Area / Column | Current DB Value | Evidence Tier | Findings & Source Evidence | DB Status |
|---|---|---|---|---|
| `cafes.name` | `Subko Mary Lodge` | **A** | `subko.coffee/pages/locations` (`Mary Lodge, Bandra (W)`) | Verified (Keep) |
| `cafes.cafe_type` | `independent_roastery` | **A** | Specialty coffee roastery, craft bakehouse & fine cacao (`subko.coffee`) | Verified (Keep) |
| `cafes.food_categories` | `{coffee}` | **A** *(coffee)* / **C** *(bakes/cacao)* | `coffee` confirmed (`A`); `cold_brew`, `desserts`, `breakfast` require dine-in menu verification (`C`) | Keep `{coffee}` |
| `cafes.verified_address` | `Mary Lodge 21A, Chapel Road, Bandra (W), Mumbai` | **A** | `subko.coffee/pages/locations` (`Ranwar` + `400050` + Ground Floor via `B` secondary) | Verified (Keep) |
| Postal PIN (`400050`) | Not stored | **B** | Multiple directories (`District`, `HappyCow`, `BrewAtlas`) confirm `400050` | Confirm on site |
| `cafes.location` | `NULL` | **D** | ArcGIS returned only `Chapel Road` centerline (`19.0529149, 72.8287210`) — rejected | **Must remain `NULL`** |
| `cafes.opening_hours_json` | `Mon to Thu: 7:30 AM - 10:00 PM; Fri to Sun: 7:30 AM - 9:30 PM` | **A** | `subko.coffee/pages/locations` | Verified (Keep) |
| `cafes.official_website_url` | `https://www.subko.coffee/` | **A** | `brand@subko.coffee`, `wheresmystuff@subko.coffee`, `@subkocoffee` | Verified (Keep) |
| `cafes.budget_bracket` / `price_level` | `NULL` / `NULL` | **B / D** | Secondary estimates conflict (District `~₹2,400/2` vs Swiggy `~₹1,000–₹1,200/2`); zero official dine-in prices | **Must remain `NULL`** |
| `cafes.editorial_summary` / `description` / `why_people_love_it` / `best_suited_for` | Empty | **C** | Requires physical visit + editorial drafting | Keep empty |
| `cafes.things_to_know` | `{}` | **A** | Flagship Mary Lodge bungalow on Chapel Rd hosting Subko Specialty Coffee, Craft Bakehouse (fresh daily bakes) & Fine Cacao (`subko.coffee`) | **Safe to enrich now** |
| `cafe_station_links` (primary + walk) | `bandra` (`is_primary=true`, walk `NULL`) | **A** *(link)* / **C** *(walk)* | Bandra link valid (`A`); walk ~1.5–1.7 km est. (`C`); Khar Road not relevant | Keep walk metrics `NULL` |
| `cafe_station_links` (secondary) | None | **A** | ~2.21 km direct from Khar Road — unnecessary | Keep none |
| `cafe_collection_links` | None | **A** *(partial)* / **C** | `coffee-conversations`, `independent-homegrown`, `sweet-tooth-heaven` plausible; verify menu & crowd/vibe on site (`C`) | Keep `0` rows |
| `cafe_facilities` (7 booleans + 3 notes) | All `NULL` | **B** *(courtyard/pet/Wi-Fi)* / **C** | Secondary blogs/guides mention courtyard seating, outdoor pets allowed (no pet menu), Wi-Fi, narrow Chapel Rd approach | **All 10 must remain `NULL`** |
| `cafe_sources` | 1 `official_website` row | **A** | `https://www.subko.coffee/pages/locations` | Verified (Keep) |
| `cafe_menus` / `cafe_menu_items` | `0` rows | **B / C** | Swiggy/Magicpin include delivery markups; require dine-in menu capture (`C`) | Keep `0` rows |
| `cafe_photos` | `0` rows | **A** *(CDN URL)* / **C** | `subko.coffee/cdn/shop/files/mlb-1-min.png?v=1706613182` needs Subko reuse license or original shoot (`C`) | Keep `0` rows |

---

#### 5. Veronica's Bandra (`veronicas-bandra`)

| Schema Area / Column | Current DB Value | Evidence Tier | Findings & Source Evidence | DB Status |
|---|---|---|---|---|
| `cafes.name` | `Veronica's Bandra` | **A** | `veronicasbombay.com/pages/contact` (`Veronica's, Bandra` / `Ranwar, Bandra West`) | Verified (Keep) |
| `cafes.cafe_type` | `all_day_cafe` | **A** | Breakfast, bakes/coffee, lunch, dinner & wine/beer bar | Verified (Keep) |
| `cafes.food_categories` | `{coffee,matcha,cold_brew,desserts,breakfast}` | **A** | Confirmed directly in selectable text of Bandra Brekkie & Food PDFs (`brunch` unconfirmed label) | Verified (Keep) |
| `cafes.verified_address` | `3R3G+JMX, Waroda Rd, Ranwar, Bandra West, Mumbai, Maharashtra 400050` | **A** | Official `/pages/contact` + Plus Code + PIN `400050` | Verified (Keep) |
| Postal PIN (`400050`) | Stored inside `verified_address` | **A** | Official `/pages/contact` | Verified (Keep) |
| `cafes.location` | `NULL` | **A** | Official Plus Code `7JFJ3R3G+JMX` (`maps.app.goo.gl/Z2y7hwyspRUHvPpP8`) decodes to `19.0541125, 72.8267344` (~3 m cell; Lower Parel pin excluded) | **Safe via Phase 2B** |
| `cafes.opening_hours_json` | `Mon-Thu: ...; Fri-Sun: ... (Closed 11 AM-12 PM & 3:30-5 PM)` | **A** | `veronicasbombay.com/pages/contact` Bandra service schedule | Verified (Keep) |
| `cafes.official_website_url` | `https://veronicasbombay.com/` | **A** | Bandra Phone `+91 9372981697` (`+91 7400280187` is Lower Parel), `hello@veronicasbombay.com`, `@veronicasbombay` | Verified (Keep) |
| `cafes.budget_bracket` / `price_level` | `NULL` / `NULL` | **B** *(~₹1,500–₹1,800/2)* / **C** | Official Bandra PDFs omit INR prices; requires dine-in menu price capture (`C`) | **Must remain `NULL`** |
| `cafes.editorial_summary` / `description` / `why_people_love_it` / `best_suited_for` | Empty | **C** | Requires Bandra visit & editorial drafting | Keep empty |
| `cafes.things_to_know` | `{}` | **A** | Valet car parking available in Ranwar lanes; closed `11 AM–12 PM` & `3:30–5 PM` on Fri–Sun; evening service till stocks last (`veronicasbombay.com/pages/contact`) | **Safe to enrich now** |
| `cafe_station_links` (primary + walk) | `bandra` (`is_primary=true`, walk `NULL`) | **A** *(link)* / **C** *(walk)* | Bandra link valid (`A`); walk ~1.77–2.2 km est. (`C`); Khar Road not relevant | Keep walk metrics `NULL` |
| `cafe_station_links` (secondary) | None | **A** | ~2.23 km direct from Khar Road — unnecessary | Keep none |
| `cafe_collection_links` | None | **A** *(partial)* / **C** | `matcha-moments`, `independent-homegrown`, `sweet-tooth-heaven` grounded in official PDFs; hold until prices/seating/QA complete (`C`) | Keep `0` rows |
| `cafe_facilities` (7 booleans + 3 notes) | All `NULL` | **B** *(sidewalk pets/Wi-Fi/~28 seats)* / **C** | Secondary sources only; physical check required (`C`) *(note: valet parking belongs in `things_to_know`, no schema column in `cafe_facilities`)* | **All 10 must remain `NULL`** |
| `cafe_sources` | 1 `official_website` row | **A** | `https://veronicasbombay.com/pages/contact` | Verified (Keep) |
| `cafe_menus` / `cafe_menu_items` | `0` rows | **A** *(names)* / **D** *(0 prices + vector PDF pages)* | 4 Bandra PDFs confirm dish/drink names cleanly, but omit INR prices & use vector text on Sandwich/Small Bites pages | Hold until INR prices captured |
| `cafe_photos` | `0` rows | **A** *(CDN URLs)* / **C** | Ranwar site photos (`Veronica_s-Kashvi-Gidwani...jpg`) vs Lower Parel (`VERO_LP_...`) need branch confirmation & licensing | Keep `0` rows |

---

## 2. Schema-Exact Enum & Constraint Reference ([20261207000004](file:///c:/Dev/Vibora/supabase/migrations/20261207000004_create_discovery_collections_and_cafes.sql))

- **`cafes.budget_bracket` (`cafes_budget_check`):** `null` OR `'under_300' | 'under_500' | 'premium'`.
  - *UI Safeguard Warning:* [BudgetBracket.fromWire](file:///c:/Dev/Vibora/lib/features/cafes/domain/entities/cafe_preview.dart#L41-L43) maps `null` -> `under_500` in Flutter UI. Therefore, verify and populate `budget_bracket` accurately from dine-in INR prices **before** flipping `is_published = true` on any cafe.
- **`cafes.price_level`:** `null` OR `smallint between 1 and 4`.
- **`cafes.food_categories` (`cafes_food_categories_check`):** `<@ array['coffee', 'matcha', 'cold_brew', 'desserts', 'brunch', 'breakfast']::text[]`.
- **`discovery_collections` Evidence-Supported Candidate Slugs ([002](file:///c:/Dev/Vibora/supabase/seed/002_seed_discovery_collections.sql)):**
  - *Supported by Primary Sources (pending final editorial QA before publish):*
    - `independent-homegrown` -> All 5 venues (founder-led / non-corporate Mumbai venues)
    - `coffee-conversations` -> `araku-coffee-bandra` (Modbar + sensory pour-over bar `"to foster conversations"`), `subko-mary-lodge-bandra` (specialty roastery & pour-over bar)
    - `matcha-moments` -> `veronicas-bandra` (`Ceremonial grade matcha` in Bandra PDFs), `bombay-brioche-bandra` (8 ceremonial Matcha drinks on menu, pending Bandra parity)
    - `sweet-tooth-heaven` -> `bombay-brioche-bandra` (in-house bakery/bombolinis/cheesecakes, pending parity), `veronicas-bandra` (`Bakes & Coffee` blocks + `Desserts` PDF), `subko-mary-lodge-bandra` (5 AM Craft Bakehouse & Fine Cacao)
  - *Explicitly Prohibited Without Physical Field Verification:* `work-from-cafe`, `pet-friendly`, `outdoor-seating`, `hidden-gems`, `quiet`, `slow-morning-energy`, `date-night-worthy`, `sunset-cafes`, `solo-cafe-dates`, `pretty-little-cafes`, `friends-good-times`, `under-300`, `under-500`, `premium-experiences`, `viral-this-week`, `most-loved`.

---

## 3. Exact Field Slot Count Summary (Safe Readiness vs. Physical Verification)

Evaluated across the **5 cafes** (using database columns actually holding or missing venue facts):
- **Already Validated & Stored in DB (Keep Unchanged):** `31` populated primary-source cafe/relationship/hour/address/website/source slots *(plus `bombay-brioche` unverified `122`-row menu table awaiting parity)*.
- **Fields/Slots Ready for Safe Official-Source Database Enrichment RIGHT NOW (`8` total):**
  1. `veronicas-bandra.location` (`19.0541125, 72.8267344`, Phase 2B)
  2. `araku-coffee-bandra` -> secondary `cafe_station_links` (`khar-road`, Phase 2B)
  3. `art-and-charlie-bandra` -> secondary `cafe_sources` (`https://www.subko.coffee/pages/locations`)
  4–8. `things_to_know` (`text[]`) on **all 5 cafes** using strictly factual official advisories (valet/closures, Modbar/tasting, gallery/hatch note, walk-in/levy/catalogue parity, Mary Lodge heritage bakehouse/cacao note).
- **Fields Requiring Physical / External Confirmation Before Population (`111` itemized slots across the 5 cafes):**
  - `cafes.location` entrance pins (`3`: Bombay Brioche Shop 1 check, Subko Mary Lodge, Subko Mini at Art & Charlie)
  - `cafes.verified_address` primary check (`1`: ARAKU Drego House; plus optional PIN `400050` confirmation on 3 already-populated street addresses)
  - `cafes.opening_hours_json` conflict resolution (`1`: Subko Mini at Art & Charlie)
  - `cafes.budget_bracket` (`5`) & `cafes.price_level` (`5`)
  - `cafes.editorial_summary` (`4`), `description` (`5`), `why_people_love_it` (`5`), `best_suited_for` (`5`) (`19` editorial slots)
  - `cafe_station_links` secondary `khar-road` checks (`2`: Bombay Brioche, Subko Mini at Art & Charlie) + `walking_minutes_verified` (`5`) & `distance_meters_verified` (`5`)
  - `cafe_facilities` (`50`: 7 boolean flags × 5 + 3 seating/pet/accessibility notes × 5)
  - Relationship/media sets (`15`: `5` `cafe_collection_links` sets + `5` `cafe_menus`/`cafe_menu_items` Bandra parity/capture sets + `5` `cafe_photos` Storage gallery sets)
- **Must Remain `NULL` / Unpublished Right Now:** `is_verified = false`, `is_published = false` on all 5; `budget_bracket = NULL`, `price_level = NULL` on all 5; all `50` `cafe_facilities` cells `NULL`; `araku` `verified_address = NULL`; `art-and-charlie` `opening_hours_json = NULL` & `location = NULL`; `subko-mary-lodge` `location = NULL`; `bombay-brioche` `location = NULL` & `cafe_menus.last_verified_at = NULL`.
