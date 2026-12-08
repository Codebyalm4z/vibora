# VIBORA — Phase 4I: Field Visit Master Checklist (Five Bandra Cafes)

**Date Prepared:** 2026-12-08  
**Portfolio Covered:** `veronicas-bandra`, `subko-mary-lodge-bandra`, `art-and-charlie-bandra`, `araku-coffee-bandra`, `bombay-brioche-bandra`  
**Related Protocols:** [phase_4i_gps_capture_instructions.md](file:///c:/Dev/Vibora/data/import/phase_4i_gps_capture_instructions.md) · [phase_4i_photo_collection_checklist.md](file:///c:/Dev/Vibora/data/import/phase_4i_photo_collection_checklist.md) · [phase_4i_cafe_verification_record_template.md](file:///c:/Dev/Vibora/data/import/phase_4i_cafe_verification_record_template.md)  
**Golden Rule:** Record only what you directly observe or receive in writing from venue staff/management. Keep DB records unpublished/unverified until reviewed.

---

## Pre-Visit Kit & Suggested Loop Order

- **Field Kit:** Smartphone with WGS-84 GPS logging (`accuracy <= 8 m`), camera/phone clean lens, 5 printed/digital copies of [phase_4i_cafe_verification_record_template.md](file:///c:/Dev/Vibora/data/import/phase_4i_cafe_verification_record_template.md), VIBORA intro & photo-permission note, power bank.
- **Recommended Bandra Walking Loop (South -> North):**
  1. `Veronica's Bandra` *(Waroda Rd, Ranwar — baseline check + photos/facilities/prices)*
  2. `Subko Mary Lodge` *(21A Chapel Rd — **mandatory GPS** + photos/facilities/menu)*
  3. `Subko Mini at Art & Charlie` *(71A Pali Village — **mandatory GPS + hours placard** + photos/facilities/menu)*
  4. `ARAKU Coffee Bandra` *(Pali Naka, Dr. Ambedkar Rd — **mandatory address confirmation + original cover photos** + facilities/menu)*
  5. `Bombay Brioche` *(16th Rd — **mandatory Shop 1 door GPS** + photos/facilities/122-item parity)*

---

## Cafe-by-Cafe Complete Field Verification Checklist

### 1. Veronica's Bandra (`veronicas-bandra`)

1. **Exact Address & Landmark to Locate:**
   - `3R3G+JMX, Waroda Rd, Ranwar, Bandra West, Mumbai, Maharashtra 400050` (former St. Jude's Bakery corner in Ranwar village).
2. **Current Coordinate Status:**
   - **`verified`** (`19.0541125, 72.8267344`, decoded from official Plus Code `7JFJ3R3G+JMX`). Preserve existing DB pin.
3. **Exact Physical Point for GPS Check:**
   - Optional visual/GPS spot-check on pavement directly outside Waroda Road customer door only to confirm zero > `15 m` drift (do **not** overwrite existing verified coordinates unless discrepancy > `15 m` is proved).
4. **Address / PIN Confirmation Requirements:**
   - Already verified on `veronicasbombay.com/pages/contact` (`Waroda Rd, Ranwar, Bandra West, Mumbai, Maharashtra 400050`). Confirm Ranwar signage matches on-site.
5. **Opening-Hours Confirmation Questions:**
   - Verify Mon–Thu vs. Fri–Sun dayparts with host/door placard: specifically confirm `Fri–Sun` mid-day closures (`11:00 AM–12:00 PM` and `3:30 PM–5:00 PM`) and evening `till stocks last` cutoff around `11:00 PM`.
6. **Seating, Facilities & Accessibility to Verify (`cafe_facilities`):**
   - `has_wifi` (available to guests? limit?), `has_charging_points` (tables/walls), `work_friendly_seating` (laptop policy during meal rush?), `quiet_seating`, `outdoor_seating`, `pet_friendly` (verify sidewalk pet seating vs. indoor ban -> `pet_policy_note`), `step_free_access` (threshold step height / ramp -> `accessibility_note`), plus `seating_note` (verify `~28` seat scale & queue wait norms). Preserve official valet parking note in `things_to_know`.
7. **Menu & Price Verification Requirements:**
   - Photograph/record **INR dine-in prices** across `Brekkie`, `Food`, `Bar`, and `Kids` physical/QR menus (currently `0` prices in online PDFs), plus transcribe complete **Sandwich & Small Bites** names from vector-outlined PDF pages. Calibrate `budget_bracket` (`under_300` / `under_500` / `premium`) and `price_level`.
8. **Photo Capture Requirements:**
   - `1` approved cover photo + `2–3` gallery shots (`Ranwar` exterior doorway, interior coffee counter/dining tables, sandwich/bake + iced coffee/matcha serve) **OR** obtain Hunger Inc. written permission + photographer credit (`Kashvi Gidwani`) for verified Ranwar site photos. Exclude any `VERO_LP_...` Lower Parel assets.
   - *(Optional walk metric):* Record walk time & street route distance from Bandra Station.

---

### 2. Subko Mary Lodge (`subko-mary-lodge-bandra`)

1. **Exact Address & Landmark to Locate:**
   - `Mary Lodge 21A, Chapel Road, Ranwar, Bandra (W), Mumbai` (ground floor heritage bungalow directly opposite `Saba Heritage Building`).
2. **Current Coordinate Status:**
   - **`unverified`** (`NULL` in DB; prior Chapel Road centerline `19.0529149, 72.8287210` rejected).
3. **Exact Physical Point for GPS Capture (**Mandatory**):**
   - Public pavement directly outside the **`Mary Lodge 21A` customer pedestrian gate on Chapel Road** (NOT center of inner courtyard, NOT Chapel Road mid-lane). Take `>= 3` readings and log GPS accuracy.
4. **Address / PIN Confirmation Requirements:**
   - Confirm door plaque reads `Mary Lodge 21A`, `Chapel Road`, verify `Ranwar`, and confirm postal PIN `400050` on printed bill / staff check.
5. **Opening-Hours Confirmation Questions:**
   - Confirm with barista/staff: `Mon–Thu 7:30 AM – 10:00 PM` and `Fri–Sun 7:30 AM – 9:30 PM`, plus whether craft bakehouse / cacao bar items share identical counter closing times.
6. **Seating, Facilities & Accessibility to Verify (`cafe_facilities`):**
   - `has_wifi`, `has_charging_points`, `work_friendly_seating`, `quiet_seating`, `outdoor_seating` (courtyard / alley tables), `pet_friendly` (verify courtyard-only pet rules / water bowls -> `pet_policy_note`), `step_free_access` (gate step / porch stairs into heritage bungalow -> `accessibility_note`), plus `seating_note`.
7. **Menu & Price Verification Requirements:**
   - Capture full physical/QR dine-in menu & exact **INR prices** for espresso, pour-overs, cold brew (`cold_brew`), bakehouse viennoiserie/sourdough (`breakfast`, `desserts`), savoury plates, and craft cacao. Confirm calibrated `budget_bracket` / `price_level` (resolving secondary District vs. Swiggy discrepancy).
8. **Photo Capture Requirements:**
   - `1` approved cover photo (`21A Chapel Road` bungalow gate/facade) + `2–3` extra shots (courtyard seating, espresso/bakehouse display, plated coffee + pastry), **or** written `brand@subko.coffee` license for `mlb-1-min.png` alongside original shots.
   - *(Optional walk metric):* Measure walking minutes & distance from Bandra Station through Ranwar lanes.

---

### 3. Subko Mini at Art & Charlie (`art-and-charlie-bandra`)

1. **Exact Address & Landmark to Locate:**
   - `71A Pali Village, Bandra (West), Mumbai` (`New Red House` heritage red bungalow inside Pali Village off Pali Mala Road, near `Joshi House`).
2. **Current Coordinate Status:**
   - **`building-level only`** (`NULL` in DB; `artandcharlie.com/contact/` embeds `19.063395928065972, 72.83001053743197` and Google Place pin `19.0632134, 72.8299408`, `21.6 m` apart).
3. **Exact Physical Point for GPS Capture (**Mandatory**):**
   - Public lane threshold directly at the **pedestrian entrance gate to `New Red House (71A Pali Village)` used by coffee guests reaching the Subko Mini counter**. Log note if counter sits inside courtyard vs. street-facing hatch window and compare offset from both gallery pins.
4. **Address / PIN Confirmation Requirements:**
   - Confirm `71A Pali Village` house marker / `New Red House` signage and postal PIN `400050` with staff or printed receipt.
5. **Opening-Hours Confirmation Questions (**Mandatory Conflict Resolution**):**
   - Ask both Art & Charlie reception and Subko Mini barista:
     1. Are gallery exhibition halls closed on **Mondays & Tuesdays** (`Wed–Sun 11:00 AM – 8:00 PM`)?
     2. Does the **Subko Mini coffee counter open on Mondays & Tuesdays** (supporting `subko.coffee`'s `"All Days: 9:30 AM – 6:30 PM"`), or close with the gallery?
     3. What are exact weekday vs. weekend coffee counter hours? Photograph front-gate placard.
6. **Seating, Facilities & Accessibility to Verify (`cafe_facilities`):**
   - Confirm dine-in courtyard/porch seating vs. takeaway-only counter (`seating_note`), `has_wifi`, `has_charging_points`, `work_friendly_seating`, `quiet_seating`, `outdoor_seating`, `pet_friendly` (gallery vs. courtyard pet rules -> `pet_policy_note`), and gate/porch steps (`step_free_access`, `accessibility_note`).
7. **Menu & Price Verification Requirements:**
   - Photograph/record complete Subko Mini coffee/beverage & snack/bake menu board with exact **INR prices** (confirm whether `cold_brew`, `matcha`, `desserts`, or `breakfast` apply) and calibrate `budget_bracket` / `price_level`.
8. **Photo Capture Requirements:**
   - `1` approved cover photo (`71A` red bungalow exterior / Subko Mini window) + `2–3` shots (counter hatch, courtyard coffee setup, espresso cup), **or** written permission from `team@artandcharlie.com` / `brand@subko.coffee` for official web images alongside original captures.
   - *(Optional walk metric):* Measure Bandra Station walk time & assess `khar-road` walk proximity once entrance pin is captured.

---

### 4. ARAKU Coffee Bandra (`araku-coffee-bandra`)

1. **Exact Address & Landmark to Locate:**
   - Pali Naka, Dr. Ambedkar Road junction (secondary sources identify **`Plot No. 3, 57/116, Drego House, Pali Naka, Dr. Ambedkar Road, Bandra West, Mumbai 400050`**).
2. **Current Coordinate Status:**
   - **`verified`** (`19.063621, 72.8294407` from official `/pages/araku-coffee-bandra` & `/pages/locations` map pin). Keep existing DB pin unless doorstep spot-check detects > `15 m` offset.
3. **Exact Physical Point for GPS Spot-Check:**
   - Customer entrance doorway facing Dr. Ambedkar Road / Pali Naka (compare spot fix against `19.063621, 72.8294407`).
4. **Address / PIN Confirmation Requirements (**Mandatory**):**
   - **Must verify exact official street address text (`verified_address`):** Inspect storefront building plaque (`Drego House`), printed GST receipt (`Plot No. 3, 57/116` vs `57/116`), `Pali Naka`, `Dr. Ambedkar Road`, and `400050`, OR get direct written confirmation from `+91-9949211173` / `restaurant@arakuoriginals.com`.
5. **Opening-Hours Confirmation Questions:**
   - Confirm active daily schedule matches `08:00 AM – 11:00 PM` (including Modbar/kitchen opening and last order time, plus second-level tasting booking workflow).
6. **Seating, Facilities & Accessibility to Verify (`cafe_facilities`):**
   - Verify Swiggy `"free Wi-Fi"` claim (`has_wifi`), wall outlet count (`has_charging_points`), `work_friendly_seating`, `quiet_seating`, `outdoor_seating` (terrace/veranda?), `pet_friendly` (`pet_policy_note`), and **ground-floor step-free entrance vs. stairs to second-level tasting room** (`step_free_access`, `accessibility_note`), plus `seating_note`.
7. **Menu & Price Verification Requirements:**
   - Photograph/collect full Bandra dine-in menu & **INR prices** covering espresso, manual brews (`V60`, `Chemex`, `AeroPress`, `French Press`, `Moka Pot`), cold brews, desserts, and kitchen plates; confirm `food_categories` and calibrated `budget_bracket` / `price_level`.
8. **Photo Capture Requirements (**Mandatory Real Photography**):**
   - **Reject `ChatGPT_Image...png` web asset.** Capture `1` real exterior/Modbar cover photo + `2–3` extra shots (manual sensory brew bar, main seating space, pour-over/food plate), or secure explicit written permission for `Bandra_Cafe_2048x.jpg` / original photography from ARAKU Originals.
   - *(Optional walk metric):* Measure actual walking distance & minutes to both `Bandra` and `Khar Road` stations.

---

### 5. Bombay Brioche (`bombay-brioche-bandra`)

1. **Exact Address & Landmark to Locate:**
   - `1, Simple Apartments, 16th Road, Bandra (West), Mumbai` (ground floor corner storefront — reported as `Shop No. 1, Plot 375` in secondary directories).
2. **Current Coordinate Status:**
   - **`building-level only`** (`NULL` in DB; `19.0650863, 72.8311296` is ArcGIS building pin for `Simple Apartments`; site JSON-LD `19.06, 72.836` is ~`740 m` off and rejected).
3. **Exact Physical Point for GPS Capture (**Mandatory**):**
   - Public pavement directly outside the **`Bombay Brioche` (`Shop 1`) customer entrance door** at `Simple Apartments`, measuring offset from building pin `19.0650863, 72.8311296` and noting which street facade (16th Road vs. cross lane) the entrance opens onto.
4. **Address / PIN Confirmation Requirements:**
   - Confirm `Shop No. 1` / `Plot 375` / `Simple Apartments` on storefront plaque or printed GST bill and confirm postal PIN `400050`.
5. **Opening-Hours Confirmation Questions:**
   - Confirm `Monday – Sunday: 8:00 AM – 12:00 AM` daily schedule, kitchen last-order cutoff, and `walk-in only` policy.
6. **Seating, Facilities & Accessibility to Verify (`cafe_facilities`):**
   - Verify District/Swiggy Wi-Fi & minimal outdoor seating claims (`has_wifi`, `outdoor_seating`), check `has_charging_points`, indoor seat count & laptop suitability (`work_friendly_seating`, `seating_note`), afternoon noise (`quiet_seating`), `pet_friendly` (`pet_policy_note`), and entrance step height (`step_free_access`, `accessibility_note`).
7. **Menu & Price Verification Requirements (Post-Phase 4D Deactivation Parity Audit):**
   - Menu `'Main Menu'` is safely `is_active = false` (`122` items preserved). Inspect the printed/QR **Bandra 16th Road** dine-in menu against the 122 online items (per [phase_3b_field_verification_checklist.md](file:///c:/Dev/Vibora/data/import/phase_3b_field_verification_checklist.md) Section 2): verify items missing vs. Versova, verify `+₹99` oat/almond milk surcharge, clarify row 107 `Aerated Drinks` (`₹99`) & 4 slice/whole-cake overlaps, confirm `7.5% staff welfare levy`, and calibrate `budget_bracket` / `price_level`.
8. **Photo Capture Requirements:**
   - `1` approved cover photo of the **Bandra 16th Road storefront** (`Simple Apartments`) + `2–3` extra shots (indoor corner/pastry counter, coffee/matcha, brunch/brioche plate), **or** written permission from `+91 95948 48950` / `xquisehospitality@gmail.com` confirming exact CDN assets show Bandra rather than Versova.
   - *(Optional walk metric):* Measure walking distance & minutes to `Bandra` and `Khar Road` stations (`khar-road` is ~`400 m` closer direct).
