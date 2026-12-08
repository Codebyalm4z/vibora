# VIBORA — Phase 4H: Cafe Location Verification Report

**Research Date:** 2026-12-08  
**Portfolio:** `araku-coffee-bandra`, `art-and-charlie-bandra`, `bombay-brioche-bandra`, `subko-mary-lodge-bandra`, `veronicas-bandra`  
**Scope:** Read-only primary-first location and coordinate audit. Zero SQL executed, zero DB/location writes, zero status changes, zero Flutter edits, and zero estimated/centroid coordinates used.

---

## Executive Confidence Matrix

| # | Cafe (`slug`) | Coordinate Confidence | Street Address Confidence | Reference / Current Coordinates (WGS-84) | Official Source Status (Checked `2026-12-08`) |
|---|---|---|---|---|---|
| 1 | **ARAKU Coffee Bandra** (`araku-coffee-bandra`) | **`verified`** *(Keep DB pin)* | **`unverified`** *(Official street text absent; secondary text matches within `17.0 m`)* | `19.063621, 72.8294407` | Active on both `/pages/araku-coffee-bandra` and `/pages/locations` (HTTP 200); textual street address missing on official site. |
| 2 | **Subko Mini at Art & Charlie** (`art-and-charlie-bandra`) | **`building-level only`** *(Official gallery pins found; Subko Mini entrance unverified)* | **`verified`** *(PIN `400050` secondary)* | Gallery embeds: `19.063395928065972, 72.83001053743197` (`div#map_basic`) / `19.0632134, 72.8299408` (`maps.app.goo.gl`, `21.6 m` apart); **DB remains `NULL`** | Gallery `/contact/` publishes plot/venue map pins; `subko.coffee/pages/locations` links only a Knowledge Graph search query. Entrance gate & counter pin pending field capture. |
| 3 | **Bombay Brioche** (`bombay-brioche-bandra`) | **`building-level only`** | **`verified`** *(Building `1, Simple Apartments, 16th Road`; `Shop 1` & PIN `400050` secondary)* | `19.0650863, 72.8311296` *(ArcGIS `PointAddress` building pin; **DB `location` remains `NULL`**)* | Official site states `1, Simple Apartments, 16th Road, Bandra (West)` + coarse `19.06, 72.836` JSON-LD (rejected). Exact Shop 1 door pin pending field capture. |
| 4 | **Subko Mary Lodge** (`subko-mary-lodge-bandra`) | **`unverified`** *(Pending entrance capture)* | **`verified`** *(PIN `400050` secondary)* | **None verified** *(ArcGIS Chapel Rd centerline `19.0529149, 72.8287210` rejected; **DB remains `NULL`**)* | `subko.coffee/pages/locations` publishes exact address `Mary Lodge 21A, Chapel Road, Bandra (W), Mumbai` + Knowledge Graph search link only (no coordinates). |
| 5 | **Veronica's Bandra** (`veronicas-bandra`) | **`verified`** *(Preserve existing pin)* | **`verified`** | `19.0541125, 72.8267344` *(Plus Code `7JFJ3R3G+JMX`)* | Official `/pages/contact` confirms full Waroda Rd address, PIN `400050`, and Plus Code shortlink (`Lower Parel` `19.0034073, 72.8251816` excluded). |

---

## Detailed Per-Cafe Evidence & Verification Findings

### 1. ARAKU Coffee Bandra (`araku-coffee-bandra`)

- **Existing Database Coordinates:** `19.063621, 72.8294407` (WGS-84)
- **Coordinate Confidence:** **`verified`** *(Preserve unchanged)*
- **Address Text Confidence:** **`unverified`** *(Official street lines omitted; strong Tier B secondary match)*
- **Outlet Continuity Status:** **`verified` (Active on `2026-12-08`)**
- **Official Primary Sources & Supporting Evidence:**
  - `https://www.arakucoffee.in/pages/araku-coffee-bandra` (HTTP 200): Lists `"ARAKU Coffee, Bandra"`, daily hours `08:00 AM – 11:00 PM`, contact `+91-9949211173` / `restaurant@arakuoriginals.com`, Google Maps embed, and place link `https://www.google.com/maps/place/ARAKU+Coffee/@19.063621,72.8294407,15z/data=!4m6!3m5!1s0x3be7c9ebeec6eff5:0x4c94f250e8c1044e!8m2!3d19.063621!4d72.8294407`.
  - `https://www.arakucoffee.in/pages/locations` (HTTP 200 live `2026-12-08`): Actively lists **`ARAKU Coffee, Bandra`** with `Monday - Sunday 08:00AM - 11:00PM`, interior/exterior asset `Bandra_Cafe_2048x.jpg`, and `Get Location` link `https://maps.app.goo.gl/3fqgwya6auHAPJLWA` (HTTP `302` -> `@19.063621,72.8294407`). This resolves the prior navigation uncertainty regarding `/pages/locations`.
- **Street Address Evidence Gap:**
  - Neither `/pages/araku-coffee-bandra` nor `/pages/locations` prints textual street address lines (`0` HTML matches for `Drego`, `Ambedkar`, `Pali Naka`, or `400050`).
  - Secondary directories (`District`, `Swiggy`, `EazyDiner`) report `Plot No. 3, 57/116, Drego House, Pali Naka, Dr. Ambedkar Road, Bandra West, Mumbai - 400050` (some omit `Plot No. 3`), corroborated by ArcGIS `PointAddress` at `19.0637071, 72.8293070` (`17.0 m` from the official Google Maps pin).
- **Requires Confirmation Before `verified_address` Update:**
  - Direct official confirmation from ARAKU (`+91-9949211173` / `restaurant@arakuoriginals.com` or on-site storefront signage check) confirming the exact textual address (`Drego House`, plot number format, PIN `400050`) and spot-checking whether the pin falls cleanly at the Pali Naka customer door.

---

### 2. Subko Mini at Art & Charlie (`art-and-charlie-bandra`)

- **Reported Official Addresses:**
  - `https://artandcharlie.com/contact/`: `71A Pali Village, Bandra (West), Mumbai`
  - `https://www.subko.coffee/pages/locations`: `New Red House, inside Pali Village, Pali Village, Bandra West, Mumbai`
- **Coordinate Confidence:** **`building-level only`** *(Official gallery coordinates found online; customer counter entrance still unverified — keep DB `location = NULL` until field check)*
- **Address Text Confidence:** **`verified`** *(PIN `400050` via secondary listings only)*
- **Official Primary Sources & Supporting Evidence:**
  - `https://artandcharlie.com/contact/` (HTTP 200 live `2026-12-08`) embeds map container `<div id="map_basic" class="google-map" data-latlng="19.063395928065972, 72.83001053743197" data-url="https://maps.app.goo.gl/LXHZZHw5y9ZTyfUt8" data-title="Art and Charlie">`.
  - Direct HTTP `302` resolution of `https://maps.app.goo.gl/LXHZZHw5y9ZTyfUt8` points to `https://www.google.com/maps/place/Art+and+Charlie/@19.0632134,72.8299408,17z/data=!3m1!4b1!4m6!3m5!1s0x3be7d1d7ca330821:0x9ff347634835af20!8m2!3d19.0632134!4d72.8299408` (`21.6 m` south-southwest of `data-latlng`).
  - `https://www.subko.coffee/pages/locations` links `Get Directions` only to a Google Knowledge Graph search URL (`q=Subko+Mini+at+Art+and+Charlie`) with no coordinates embedded.
  - Prior ArcGIS match (`19.0645141, 72.8305053`, `PALI VILLAGE, Ambedkar Road`, ~`155 m` NE) remains **rejected** as a locality centroid.
- **Why Classification Is `building-level only`:**
  - While `artandcharlie.com/contact/` supplies two nearby gallery-level coordinates (`19.063395928065972, 72.83001053743197` and Google Place `19.0632134, 72.8299408`, separated by `21.6 m`), they pinpoint the Art & Charlie gallery listing/compound rather than confirming the exact customer pedestrian gate / Subko Mini counter entrance inside Pali Village's narrow internal lanes.
- **Requires Physical Field Verification:**
  - Stand directly at the pedestrian entrance gate (`New Red House, 71A Pali Village`) and Subko Mini counter, capture true WGS-84 entrance coordinates, check proximity against `19.0632134, 72.8299408` / `19.06339592, 72.83001053`, and confirm PIN `400050`.

---

### 3. Bombay Brioche (`bombay-brioche-bandra`)

- **Official Building Address (`https://bombaybrioche.com/`):** `1, Simple Apartments, 16th Road, Bandra (West), Mumbai` *(Secondary directories: `Shop No. 1, Ground Floor, Simple Apartments, Plot 375, Pali Hill / Pali Village, Bandra West, Mumbai 400050`)*
- **Existing Reference Coordinates:** `19.0650863, 72.8311296` (WGS-84, ArcGIS `PointAddress` building pin for `Simple Apartments`; **not committed to DB `cafes.location`**)
- **Coordinate Confidence:** **`building-level only`** *(Not a verified shop entrance)*
- **Address Text Confidence:** **`verified`** *(Building-level; `Shop 1` / `Plot 375` / `400050` secondary)*
- **Official Primary Sources & Supporting Evidence:**
  - `https://bombaybrioche.com/` (HTTP 200 live `2026-12-08`): Displays `1, Simple Apartments, 16th Road, Bandra (West), Mumbai`, link `https://www.google.com/maps/search/?api=1&query=Bombay+Brioche%2C+16th+Road%2C+Bandra+West%2C+Mumbai` (search query only, no coordinates), and JSON-LD `#bandra` `"geo":{"latitude":19.06,"longitude":72.836}` (~740 m coarse error — **rejected**).
  - Building-level pin `19.0650863, 72.8311296` places the overall residential apartment building (`Simple Apartments`), not specifically the ground-floor **Shop 1** storefront opening onto 16th Road (or side lane).
- **Requires Physical Field Verification:**
  - Stand directly at the `Bombay Brioche` (`Shop 1`) customer door along 16th Road, capture WGS-84 coordinates, measure offset from building pin `19.0650863, 72.8311296`, and confirm signage + PIN `400050` before setting `public.cafes.location`.

---

### 4. Subko Mary Lodge (`subko-mary-lodge-bandra`)

- **Official Address (`https://www.subko.coffee/pages/locations`):** `Mary Lodge 21A, Chapel Road, Bandra (W), Mumbai` *(Secondary: `Ground Floor, Ranwar, Bandra West, Mumbai 400050`, opposite `Saba Heritage Building`)*
- **Coordinate Confidence:** **`unverified`** *(Zero official WGS-84 coordinates published — keep DB `location = NULL`)*
- **Address Text Confidence:** **`verified`** *(PIN `400050` via secondary listings)*
- **Official Primary Sources & Supporting Evidence:**
  - `https://www.subko.coffee/pages/locations` (HTTP 200 live `2026-12-08`): Confirms `Mary Lodge 21A, Chapel Road, Bandra (W), Mumbai`, hours, and `Get Directions` href pointing only to a Google Search Knowledge Graph URL (`q=Subko+Specialty+Coffee+Roasters+and+Bakehouse&stick=...`) without raw coordinates in HTML.
  - Prior ArcGIS geocode returned only `Chapel Road` street centerline (`19.0529149, 72.8287210`), **rejected** per anti-centroid rules.
- **Requires Physical Field Verification:**
  - Stand directly at the `Mary Lodge 21A, Chapel Road` bungalow customer gate, capture exact WGS-84 GPS pin, and confirm PIN `400050`.

---

### 5. Veronica's Bandra (`veronicas-bandra`)

- **Official Address (`https://veronicasbombay.com/pages/contact`):** `3R3G+JMX, Waroda Rd, Ranwar, Bandra West, Mumbai, Maharashtra 400050`
- **Existing Database Coordinates:** `19.0541125, 72.8267344` (WGS-84)
- **Coordinate Confidence:** **`verified`** *(Preserve unchanged)*
- **Address Text Confidence:** **`verified`** *(Includes PIN `400050`)*
- **Official Primary Sources & Supporting Evidence:**
  - `https://veronicasbombay.com/pages/contact` (HTTP 200 live `2026-12-08`): Publishes exact Ranwar address, Plus Code `7JFJ3R3G+JMX` (`19.0541125, 72.8267344`), and Bandra map link `https://maps.app.goo.gl/Z2y7hwyspRUHvPpP8?g_st=iw` (strictly distinct from Lower Parel pin `19.0034073, 72.8251816` also present on the page).
- **Physical Field Requirement:** None for coordinates/address (optional walk-time verification only).

---

## Launch Blocker Status (Location & Address Only)

- **Resolved / Ready:**
  - `veronicas-bandra`: Coordinates (`19.0541125, 72.8267344`) + address + PIN **verified** (`Preserve`).
  - `araku-coffee-bandra`: Coordinates (`19.063621, 72.8294407`) + active Bandra continuity on `/pages/locations` **verified**; street text (`Drego House...`) needs direct confirmation.
- **Mandatory Pre-Launch Location Blockers Remaining:**
  1. **Capture Entrance WGS-84 Pin (`3` cafes):** `subko-mary-lodge-bandra` (`unverified`), `bombay-brioche-bandra` (`building-level only` -> verify Shop 1 door), and `art-and-charlie-bandra` (`building-level only` against official gallery pins -> verify customer gate/counter).
  2. **Confirm Official Address Text (`1` cafe):** `araku-coffee-bandra` (`Drego House, Pali Naka, Dr. Ambedkar Road, Bandra West 400050`) via phone/email or exterior sign check.
