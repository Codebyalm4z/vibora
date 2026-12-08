# VIBORA — Phase 2: Bandra Location Intelligence Research

**Research Date:** 2026-12-08  
**Scope:** Read-only location, coordinate, entrance-precision, and Bandra / Khar Road station proximity intelligence for the first 5 Bandra cafes.  
**Rules Applied:** Official sources prioritized; Plus Code OLC decoding & ArcGIS `PointAddress` evidence explicitly separated from neighbourhood/street centroids; walking distances marked strictly as **Estimates** (no fabricated measurements); no database, CSV, or Flutter files modified.

**Station Reference Coordinates (ArcGIS POI / Wikipedia cross-check):**
- **Bandra Railway Station (`bandra`):** `19.0550363, 72.8401497` *(ArcGIS POI; Wikipedia lists `19.0544, 72.8406`)*
- **Khar Road Railway Station (`khar-road`):** `19.0696450, 72.8401080` *(ArcGIS POI; Wikipedia lists `19.0686, 72.8400`)*
- *Note on estimates:* Estimated walking distance uses geodesic distance × `1.25–1.35` urban Bandra street detour factor at `4.5 km/h` (`75 m/min`). `cafe_station_links.walking_minutes_verified` and `distance_meters_verified` require on-the-ground/route audit before being treated as verified.

---

## Cafe-Wise Comparison Table

| # | Venue (`slug`) | Address Verified (Primary) | PIN | Best Available Coords (WGS-84) | Entrance Verified? | Bandra Stn Est. Walk | Khar Rd Secondary? | Location Confidence |
|---|---|---|---|---|---|---|---|---|
| 1 | **ARAKU Coffee Bandra** (`araku-coffee-bandra`) | Unverified on official site; `57/116, Drego House, Pali Naka, Dr. Ambedkar Rd` via District/Swiggy/ArcGIS (`17 m` from embed pin) | `400050` *(3rd-party / geocoder)* | `19.063621, 72.8294407` *(official site embed & Maps pin)* | Yes (Official Google Maps place pin) | ~1.84–1.99 km · ~25–27 min *(1.48 km direct)* | **Yes** (~1.63–1.76 km · ~22–24 min; 1.31 km direct) | **Medium-High** *(Pin High; Street text awaits official confirmation)* |
| 2 | **Subko Mini at Art & Charlie** (`art-and-charlie-bandra`) | `71A Pali Village, Bandra (West), Mumbai` *(official)* | `400050` *(geocoder / 3rd-party)* | **Unverified** *(ArcGIS resolved locality centroid `PALI VILLAGE, Ambedkar Rd` `19.0645141, 72.8305053` — rejected)* | No | ~1.8–2.0 km *(approx. locality)* | **Candidate** *(verify after entrance pin)* | **Low** *(No entrance coords; conflicting hours)* |
| 3 | **Veronica's Bandra** (`veronicas-bandra`) | `3R3G+JMX, Waroda Rd, Ranwar, Bandra West, Mumbai, Maharashtra 400050` *(official)* | `400050` *(official)* | `19.0541125, 72.8267344` *(decoded from official Plus Code `7JFJ3R3G+JMX`)* | Yes (~`2.8 m × 3.3 m` OLC grid cell) | ~1.77–1.91 km · ~24–25 min *(1.41 km direct)* | **No** (~2.78–3.01 km walk; 2.23 km direct) | **High** *(Official Plus Code + Maps link + full PIN address)* |
| 4 | **Bombay Brioche** (`bombay-brioche-bandra`) | `1, Simple Apartments, 16th Road, Bandra (West), Mumbai` *(official; Shop 1 / Plot 375 via 3rd-party)* | `400050` *(geocoder / 3rd-party)* | `19.0650863, 72.8311296` *(ArcGIS `PointAddress`: `Simple Apartment, 16th Rd`)* | Partial (**Building-level**, not confirmed Shop 1 front door) | ~1.83–1.98 km · ~24–26 min *(1.47 km direct)* | **Yes** (~1.34–1.45 km · ~18–19 min; 1.07 km direct — **closer than Bandra Stn**) | **Medium-High** *(Building `PointAddress` verified; needs shopfront confirmation)* |
| 5 | **Subko Mary Lodge** (`subko-mary-lodge-bandra`) | `Mary Lodge 21A, Chapel Road, Bandra (W), Mumbai` *(official; Ranwar via 3rd-party)* | `400050` *(3rd-party)* | **Unverified** *(ArcGIS returned `Chapel Road` street centerline `19.0529149, 72.8287210` — rejected)* | No | ~1.5–1.7 km · ~20–22 min *(estimated route)* | **No** (~2.76–2.99 km walk; 2.21 km direct) | **Low-Medium** *(Address solid; entrance coords missing)* |

---

## Detailed Venue Intelligence & Special-Case Findings

### 1. ARAKU Coffee Bandra (`araku-coffee-bandra`)
- **Official Venue Name:** `ARAKU Coffee, Bandra` *(page metadata: `ARAKU Coffee Bandra`)*
- **Complete Street Address:** `Plot No. 3, 57/116, Drego House, Pali Naka, Dr. Ambedkar Road, Bandra West, Mumbai, Maharashtra` — **Pending primary-source written confirmation** *(not printed in text on `arakucoffee.in`)*
- **PIN Code:** `400050` *(from District/Swiggy/EazyDiner and ArcGIS `PointAddress`, not printed on `arakucoffee.in`)*
- **Coordinates (WGS-84):** `19.063621, 72.8294407`
- **Official Website / Location Page:** `https://www.arakucoffee.in/pages/araku-coffee-bandra` *(also linked via `https://maps.app.goo.gl/3fqgwya6auHAPJLWA` on `/pages/locations`)*
- **Address Source & Evidence (Special Case Resolution):**
  - Official `arakucoffee.in/pages/araku-coffee-bandra` omits street address text (`arakuoriginals.com` also has no address text), and `/pages/locations` currently lists only Colaba under Mumbai.
  - However, the official Bandra page embeds a Google Maps place pin (`19.063621, 72.8294407`, `Get directions` link). Independent ArcGIS `PointAddress` geocoding for `Drego House, Dr Babasaheb Ambedkar Road, Bandra West, Mumbai 400050` resolves to `19.0637071, 72.8293070` (**17 m** from ARAKU's official embed pin), corroborating third-party listings (`District`, `Swiggy`, `EazyDiner`: `Plot 3, 57/116, Drego House, Pali Naka, Dr. Ambedkar Road, 400050`).
- **Actual Cafe Entrance?** **Yes** — matches the official Google Maps place pin at Drego House, Pali Naka.
- **Bandra Railway Station Proximity (Estimated):** ~`1,476 m` direct · ~`1.84–1.99 km` estimated street walk (**~25–27 min walk**, unverified field measurement; cab/auto typically 5–8 min via Pali/Ambedkar Rd).
- **Khar Road Secondary Station:** **Yes (`khar-road` recommended)** — ~`1,306 m` direct · ~`1.63–1.76 km` estimated walk (**~22–24 min walk**), actually closer geographically than Bandra Station.
- **Confidence Level:** Coordinates **High**; Street Address Text **Medium-High** (requires owner/phone confirmation `+91-9949211173` / `restaurant@arakuoriginals.com` and clarifying why `/pages/locations` omits Bandra).

---

### 2. Subko Mini at Art & Charlie (`art-and-charlie-bandra`)
- **Official Venue Name:** Gallery: `Art and Charlie`; Coffee Bar: `Subko Mini at Art and Charlie` (`Art & Charlie, Bandra (W)` on `subko.coffee/pages/locations`)
- **Complete Street Address:** `71A Pali Village, Bandra (West), Mumbai` *(Subko locations page adds building descriptor: `New Red House, inside Pali Village, Bandra West, Mumbai`; cultural guides note off Pali Mala Road, behind Joshi House)*
- **PIN Code:** `400050` *(unverified on `artandcharlie.com`; supported by local area directories)*
- **Coordinates (WGS-84):** **Unverified**
  - *Rejected centroid warning:* ArcGIS matched `"71A Pali Village"` to `PALI VILLAGE, Ambedkar Road` (`19.0645141, 72.8305053`), whereas `Pali Mala Road` runs west near `72.8228–72.829`. Per research rules, a locality centroid is NOT accepted as cafe entrance coordinates.
- **Official Website / Location Pages:** Gallery: `https://artandcharlie.com/contact/` · Coffee operator: `https://www.subko.coffee/pages/locations`
- **Address Source & Evidence:** Primary (`artandcharlie.com/contact/` and `subko.coffee/pages/locations`).
- **Special Case Resolution — Conflicting Opening Hours:**
  - **Conflict Identified:** `artandcharlie.com/contact/` lists **11:00 AM – 8:00 PM** (without listing days of the week; TimeOut/Urbanaut/BrewAtlas state the gallery is **closed Mondays & Tuesdays**, open Wed–Sun). Meanwhile, `subko.coffee/pages/locations` lists **All Days (Dine in & Takeaway): 9:30 AM – 6:30 PM**.
  - **Resolution Status:** BrewAtlas notes the walk-up Subko Mini coffee counter opens earlier (`9:30 AM`) than the main gallery (`11:00 AM`), **but Monday/Tuesday open status of the coffee counter remains conflicting** (`subko.coffee` says "All Days" vs gallery closures Mon–Tue). Keep hours **Unverified** until confirmed directly with `team@artandcharlie.com` / `@artandcharlie_` / `@subko.coffee`.
- **Actual Cafe Entrance?** **No** (not verified).
- **Bandra Railway Station Proximity (Estimated):** ~`1.4–1.6 km` straight-line to Pali Village (`~1.8–2.0 km` estimated walk, ~24–26 min; unverified without entrance pin).
- **Khar Road Secondary Station:** **Candidate (`khar-road`)** — Pali Village sits mid-way across Bandra/Pali Hill (~1.2–1.5 km direct area distance); confirm after exact entrance pin capture.
- **Confidence Level:** Address **Medium-High** (missing PIN on official site); Coordinates **Low / Unverified**; Hours **Low / Conflicting**.

---

### 3. Veronica's Bandra (`veronicas-bandra`)
- **Official Venue Name:** `Veronica's` (`Veronica's, Bandra` / `Ranwar, Bandra West`)
- **Complete Street Address:** `3R3G+JMX, Waroda Rd, Ranwar, Bandra West, Mumbai, Maharashtra 400050` *(housed in the former St. Jude's Bakery)*
- **PIN Code:** `400050` *(verified directly on official site)*
- **Coordinates (WGS-84):** `19.0541125, 72.8267344`
  - **Special Case Protection:** Explicitly **excluded** `@19.0034073,72.8251816` embedded on `/pages/contact`, which belongs to Veronica's **Lower Parel (`Kamala Mills`)** branch.
  - **Verification Evidence:** Official `/pages/contact` publishes Plus Code `3R3G+JMX` and links `https://maps.app.goo.gl/Z2y7hwyspRUHvPpP8`, which resolves to `q=3R3G+JMX+Veronica's,+Waroda+Rd,+Ranwar,+Bandra+West,+Mumbai,+Maharashtra+400050` (`ftid=0x3be7c909e9d4d267:0x1c035054ddb23d00`). Standard Open Location Code recovery + decoding of `7JFJ3R3G+JMX` yields `19.0541125, 72.8267344` (~`2.8 m × 3.3 m` precision cell), independently corroborated within ~73 m by ArcGIS `A-10 Waroda Road, Ranwar` (`19.0534561, 72.8268308`). *(Note: Third-party aggregator `findlatitudeandlongitude.com` lists `19.05276, 72.82776`, ~185 m southeast — less authoritative than Veronica's own official Plus Code.)*
- **Official Website / Location Page:** `https://veronicasbombay.com/pages/contact`
- **Actual Cafe Entrance?** **Yes** (Plus Code `3R3G+JMX` pinpoints the ~3 m venue footprint on Waroda Rd).
- **Bandra Railway Station Proximity (Estimated):** ~`1,414 m` direct · ~`1.77–1.91 km` estimated walk (or ~1.9–2.2 km via main lanes reported by transit guides; **~22–25 min walk**, unverified field timing).
- **Khar Road Secondary Station:** **No** (~`2,227 m` direct / ~2.8–3.0 km walk; clearly `bandra` only).
- **Confidence Level:** Address, PIN & Coordinates **High**.

---

### 4. Bombay Brioche (`bombay-brioche-bandra`)
- **Official Venue Name:** `Bombay Brioche` (`Bombay Brioche — Bandra` in site JSON-LD)
- **Complete Street Address:** `1, Simple Apartments, 16th Road, Bandra (West), Mumbai` *(District/Justdial specify full shop descriptor: `Shop 1, Plot 375, Ground Floor, Simple Apartments, 16th Road, Pali Hill / Pali Village, Bandra West, Mumbai - 400050`)*
- **PIN Code:** `400050` *(missing from `bombaybrioche.com`, confirmed via District/Swiggy & ArcGIS)*
- **Coordinates (WGS-84):** `19.0650863, 72.8311296` *(ArcGIS `PointAddress`, score `100`, matched to `Simple Apartment, 16th Road, Bandra West, Mumbai Suburban, Maharashtra, 400050`)*
  - **Special Case Protection:** Explicitly **rejected** `19.06, 72.836` from `bombaybrioche.com` JSON-LD (coarse 2–3 decimal point ~740 m east-southeast of 16th Road).
- **Official Website / Location Page:** `https://bombaybrioche.com/` & `https://bombaybrioche.com/menu`
- **Address Source & Evidence:** Primary official site (`1, Simple Apartments, 16th Road, Bandra (West)`) + ArcGIS building-level `PointAddress` match (`19.0650863, 72.8311296`).
- **Actual Cafe Entrance?** **Partial (Building-level)** — confirms `Simple Apartments` on 16th Road (~10–25 m building accuracy), not yet field-verified to Shop 1's exact street gate.
- **Bandra Railway Station Proximity (Estimated):** ~`1,465 m` direct · ~`1.83–1.98 km` estimated street walk (road guides list ~2.2–2.5 km vehicular route; **~24–26 min walk**).
- **Khar Road Secondary Station:** **Yes (`khar-road` strongly recommended)** — ~`1,071 m` direct · ~`1.34–1.45 km` estimated walk (**~18–19 min walk**), making Khar Road Station **~400 m closer** than Bandra Station.
- **Confidence Level:** Address & Building Coords **Medium-High** (needs shopfront entrance pin + Shop 1/Plot 375 confirmation).

---

### 5. Subko Mary Lodge (`subko-mary-lodge-bandra`)
- **Official Venue Name:** `Mary Lodge, Bandra (W)` *(Subko Specialty Coffee Roasters & Craft Bakehouse)*
- **Complete Street Address:** `Mary Lodge, 21A, Chapel Road, Ranwar, Bandra West, Mumbai` *(official site prints `Mary Lodge 21A, Chapel Road, Bandra (W), Mumbai`; `Ranwar` + `400050` + Ground Floor next to Saba Heritage Building via District/BrewAtlas/HappyCow)*
- **PIN Code:** `400050` *(unverified on `subko.coffee`, verified across multiple local sources)*
- **Coordinates (WGS-84):** **Unverified**
  - *Rejected street centerline warning:* ArcGIS resolved `21A Chapel Road` only at `StreetName` granularity (`19.0529149, 72.8287210`, Chapel Road centerline) and lacked `Saba Heritage` POI precision. Chapel Road spans several hundred meters through Ranwar's narrow lanes, so entrance pin must be captured directly.
- **Official Website / Location Page:** `https://www.subko.coffee/pages/locations` *(venue slug page `/pages/mary-loadge-bandra` currently lacks map/address text)*
- **Address Source & Evidence:** Primary (`subko.coffee/pages/locations`) + heritage landmark context (`near Saba Heritage building`, Chapel Rd ground floor entry).
- **Actual Cafe Entrance?** **No** (street-level only; exact 21A bungalow gate unverified).
- **Bandra Railway Station Proximity (Estimated):** ~`1.22 km` direct from Bandra West · ~`1.5–1.7 km` walking route (~`20–22 min` estimated walk, or 15–20 min per local guides).
- **Khar Road Secondary Station:** **No** (~`2.21 km` direct / ~2.8–3.0 km walk; clearly `bandra` only).
- **Confidence Level:** Street Address **High** (PIN `400050` via secondary confirmation); Entrance Coordinates **Low / Unverified**.

---

## Missing Information & Verification Summary

1. **Entrance coordinates still missing / unverified:**
   - `Subko Mary Lodge`: needs exact WGS-84 pin at `21A Chapel Road` bungalow gate.
   - `Subko Mini at Art & Charlie`: needs exact WGS-84 pin at `71A Pali Village` (off Pali Mala Rd, behind Joshi House).
   - `Bombay Brioche`: needs on-site check confirming Shop 1 entrance aligns with `Simple Apartments` (`19.0650863, 72.8311296`).
2. **Primary-source address / hours gaps:**
   - `ARAKU Coffee Bandra`: obtain written/phone confirmation of `Plot 3, 57/116, Drego House, Pali Naka, Dr. Ambedkar Road, 400050` and active listing status.
   - `Subko Mini at Art & Charlie`: confirm whether coffee hatch serves Mondays & Tuesdays (`subko.coffee` "All Days" vs gallery closed Mon–Tue) and capture exact hatch hours.
3. **Field walking routes:** All Bandra & Khar Road walking minutes (`walking_minutes_verified`, `distance_meters_verified`) remain unverified estimates pending route verification (`OSRM`/walk check).

---

## Which Locations Are Sufficiently Verified for a Future Controlled Database Update?

| Readiness Tier | Cafes | What Can Be Safely Updated Next (Location Fields Only) | What Must Wait |
|---|---|---|---|
| **Ready Now (High Pin Confidence)** | **1. Veronica's Bandra**<br>**2. ARAKU Coffee Bandra** | • **Veronica's Bandra:** WGS-84 location **`19.0541125, 72.8267344`** (from official Plus Code `7JFJ3R3G+JMX`).<br>• **ARAKU Coffee Bandra:** Already has **`19.063621, 72.8294407`**; eligible to add **`khar-road`** as secondary station link (`is_primary = false`) and optionally store `Drego House... 400050` only after direct phone/email confirmation (`restaurant@arakuoriginals.com`). | Exact `walking_minutes_verified` / `distance_meters_verified`; ARAKU street text confirmation before marking `is_verified = true`. |
| **Ready Pending Quick Shopfront Check (Medium-High)** | **3. Bombay Brioche** | Candidate for **`19.0650863, 72.8311296`** (`Simple Apartments, 16th Road` building match) and **`khar-road`** secondary station link once a field check confirms Shop 1 sits on that building face and confirms PIN `400050`. | Do NOT flip `is_verified = true` until shopfront pin & Bandra menu parity are checked. |
| **Not Yet Ready for Coordinate Update (Low)** | **4. Subko Mary Lodge**<br>**5. Subko Mini at Art & Charlie** | Keep `latitude = NULL` and `longitude = NULL`. Do NOT insert street/locality centroids (`19.0529149, 72.8287210` or `19.0645141, 72.8305053`). | Entrance GPS pins (`21A Chapel Rd`, `71A Pali Village`), PIN `400050` primary check, `Subko Mini` Mon–Tue hours reconciliation, and walk times. |

**Bottom Line:** Only **Veronica's Bandra** (`19.0541125, 72.8267344` via official Plus Code `7JFJ3R3G+JMX`) and **ARAKU Coffee Bandra** (`19.063621, 72.8294407` already in DB, plus `khar-road` secondary station candidate) have sufficiently verified entrance-level coordinates right now for a controlled DB update. **Bombay Brioche** has a verified building-level coordinate (`19.0650863, 72.8311296`) and clear `khar-road` relevance pending a quick shopfront confirmation, while **Subko Mary Lodge** and **Subko Mini at Art & Charlie** require on-site entrance pin capture before adding coordinates. All 5 cafes must remain `is_verified = false` and `is_published = false`.
