# VIBORA — Phase 4H: Field GPS & Door-Check Checklist

**Purpose:** Capture exact, repeatable **WGS-84** customer-entrance coordinates and confirm street address details before updating `public.cafes.location` / `verified_address` and publishing the five Bandra cafes.  
**Rule:** Stand on the **public pavement/threshold directly at each cafe's customer entrance** (never from across the street, inside a vehicle, or at road intersections). Record coordinates to `>= 6–7` decimal places (`latitude, longitude`), log accuracy (`<= 5–10 m`), take a timestamped exterior doorway photo showing signage/number, and **never** alter database rows directly from field notes before schema review.

---

## Suggested One-Loop Bandra Walk Order

1. `Veronica's Bandra` *(Reference Baseline Check Only — optional)* -> `Waroda Rd, Ranwar`
2. **`Subko Mary Lodge`** *(Mandatory Entrance Pin)* -> `21A Chapel Rd`
3. **`Subko Mini at Art & Charlie`** *(Mandatory Entrance Gate & Counter Pin)* -> `71A Pali Village`
4. **`ARAKU Coffee Bandra`** *(Mandatory Address Plaque / Door Verification)* -> `Pali Naka, Dr. Ambedkar Rd`
5. **`Bombay Brioche`** *(Mandatory Shop 1 Door Pin vs Building Pin)* -> `1, Simple Apartments, 16th Rd`

---

## Per-Cafe Field Protocol

### 1. Subko Mary Lodge (`subko-mary-lodge-bandra`) — **[MANDATORY ENTRANCE GPS]**
- **Current Status:** Coordinates `unverified` (`NULL` in DB); official address `Mary Lodge 21A, Chapel Road, Bandra (W), Mumbai`.
- **Field Steps:**
  - [ ] Navigate to `Mary Lodge, 21A Chapel Road` (opposite `Saba Heritage Building`).
  - [ ] Stand at the **customer pedestrian entrance gate** (on Chapel Road).
  - [ ] Wait 20–30 seconds for GPS settle (`accuracy <= 8 m`; note Ranwar lane tree/building canopy interference if accuracy > 10 m and average 2–3 readings).
  - [ ] Record raw **WGS-84 Latitude / Longitude**: `Lat: __________ , Lon: __________` (`Acc: ___ m`).
  - [ ] Confirm building/door signage number (`21A`), `Ranwar`, and postal PIN `400050`.
  - [ ] Capture doorway exterior photo for cover-photo / verification log.

---

### 2. Subko Mini at Art & Charlie (`art-and-charlie-bandra`) — **[MANDATORY ENTRANCE GATE & COUNTER GPS]**
- **Current Status:** Coordinates `building-level only` (`artandcharlie.com/contact/` embeds `19.063395928065972, 72.83001053743197` and Google Place pin `19.0632134, 72.8299408`, `21.6 m` apart); DB `location` remains `NULL`.
- **Field Steps:**
  - [ ] Navigate inside Pali Village off Pali Mala Road to `New Red House, 71A Pali Village`.
  - [ ] Stand directly at the **pedestrian entrance gate** visitors use to reach the **Subko Mini coffee counter**.
  - [ ] Capture WGS-84 pin after settling (`accuracy <= 8 m`): `Lat: __________ , Lon: __________` (`Acc: ___ m`).
  - [ ] Note whether Subko Mini counter window sits at the street-facing gate/porch or deeper inside the courtyard, and log comparison against `19.0632134, 72.8299408` and `19.063395928065972, 72.83001053743197`.
  - [ ] Confirm `71A Pali Village` house plaque and PIN `400050` on-site *(and photograph gate hours placard per Phase 4E)*.

---

### 3. ARAKU Coffee Bandra (`araku-coffee-bandra`) — **[ADDRESS TEXT CHECK + PIN SPOT-CHECK]**
- **Current Status:** Coordinates **`verified`** (`19.063621, 72.8294407`); official street address text (`verified_address`) **`unverified`** (`Drego House, Pali Naka, Dr. Ambedkar Road, Bandra West 400050` comes from secondary sources).
- **Field / Direct Official Steps:**
  - [ ] Confirm exact textual address (`Plot No. 3, 57/116` vs `57/116`, `Drego House`, `Pali Naka`, `Dr. Ambedkar Road`, `400050`) from storefront plaque, official printed receipt, or direct reply from `restaurant@arakuoriginals.com` / `+91-9949211173`.
  - [ ] Spot-check front customer doorway GPS against existing pin `19.063621, 72.8294407`: `Spot Lat: __________ , Lon: __________` (flag only if offset > `15 m`).
  - [ ] Verify main entrance orientation onto Dr. Ambedkar Road / Pali Naka junction.

---

### 4. Bombay Brioche (`bombay-brioche-bandra`) — **[MANDATORY SHOP 1 DOOR GPS vs BUILDING PIN]**
- **Current Status:** Coordinates **`building-level only`** (`19.0650863, 72.8311296` is `Simple Apartments` building pin; DB `location` remains `NULL`). Official address: `1, Simple Apartments, 16th Road, Bandra (West)`.
- **Field Steps:**
  - [ ] Locate `Simple Apartments` on 16th Road (`Plot 375` corner/frontage) and stand directly outside the **`Bombay Brioche` (`Shop 1`) customer door**.
  - [ ] Capture raw **WGS-84 Latitude / Longitude** after GPS settle (`accuracy <= 8 m`): `Lat: __________ , Lon: __________` (`Acc: ___ m`).
  - [ ] Measure visual/distance offset from building-level pin `19.0650863, 72.8311296` (note which street facade — 16th Road frontage vs side lane — the customer door opens onto).
  - [ ] Confirm `Shop 1` signage / printed receipt address and postal PIN `400050`.

---

### 5. Veronica's Bandra (`veronicas-bandra`) — **[NO GPS CAPTURE NEEDED — PRESERVE]**
- **Current Status:** Coordinates **`verified`** (`19.0541125, 72.8267344`, official Plus Code `7JFJ3R3G+JMX`); address + PIN `400050` **`verified`**.
- **Field Rule:** **Preserve `19.0541125, 72.8267344` unchanged.** No GPS update needed *(optionally confirm Waroda Rd door alignment if walking past during Ranwar loop)*.

---

## Hand-Off Check Before Writing Phase 5 SQL

- [ ] Every pending coordinate (`Subko Mary Lodge`, `Art & Charlie`, `Bombay Brioche Shop 1`) recorded in **WGS-84 (`latitude, longitude`, latitude ~`19.05–19.06`, longitude ~`72.82–72.83`)**, ordered `ST_MakePoint(longitude, latitude)` for PostGIS import.
- [ ] All readings confirmed at **customer entrance threshold** (never building roof center, parking lot, or road centerline).
- [ ] `ARAKU Coffee Bandra` full textual address confirmed via primary signage, receipt, or official ARAKU reply.
- [ ] Pass verified field readings into a guarded SQL migration transaction (keeping `veronicas-bandra` and `araku-coffee-bandra` verified pins preserved unless a documented entrance offset > `15 m` is found).
