# VIBORA — Phase 4I: Per-Cafe Field Verification Record Template

Duplicate one filled sheet per cafe visit. **Do not** run ad-hoc SQL directly from this template — stage verified updates into a guarded Phase 5 SQL transaction after team review.

---

## 1. Visit Metadata

- **Cafe Name:** `______________________________`
- **Cafe Slug:** `______________________________`
- **Visit Date & Local Time (IST):** `YYYY-MM-DD HH:MM` (`____________________`)
- **Verifier Name:** `______________________________`
- **Current DB Safety Check:** Remains `is_active = true`, `is_verified = false`, `is_published = false` (`[ ] Confirmed`)

---

## 2. Address, PIN & Landmark Verification

- **Verified Doorway / Building Signage Text Observed:**  
  `____________________________________________________________________`
- **Printed Receipt / GST Legal Address Observed (if available):**  
  `____________________________________________________________________`
- **Postal PIN Confirmed (`400050`?):** `[ ] Yes (400050)` · `[ ] Different: ______` · `[ ] Unconfirmed`
- **Cross-Street / Nearby Landmark Observed:** `________________________________`
- **Address Confirmation Evidence Source:** `[ ] Storefront Plaque` · `[ ] Printed Receipt` · `[ ] Venue Manager` (`Name/Role: ________________`)

---

## 3. WGS-84 Customer-Entrance GPS Readings

- **Exact Physical Standing Point:** `____________________________________________`
- **Existing / Reference Pin (if any):** `__________________, __________________` (`Status: verified / building-level only / unverified`)

| Attempt | Latitude (WGS-84) | Longitude (WGS-84) | Accuracy (`m`) | Wait Time (`s`) | Notes (Canopy / Street Width) |
|---|---|---|---|---|---|
| **Reading 1** | | | | | |
| **Reading 2** | | | | | |
| **Reading 3** | | | | | |
| **Extra Reading (if needed)** | | | | | |

- **Final Computed Entrance Coordinate (`latitude, longitude`):** `__________________ , __________________`
- **Offset from Reference Pin (metres / direction, if applicable):** `___________ m` (`_____________`)
- **Map Alignment Cross-Check Pass?** `[ ] Yes (door side matches lane)` · `[ ] No -> Keep Unverified`
- **Assigned Coordinate Status:** `[ ] verified` · `[ ] building-level only` · `[ ] unverified (keep NULL)`
- **Doorway Reference Photo Filename:** `______________________________`

---

## 4. Opening Hours Verification (`opening_hours_json`)

- **Posted Door Placard Hours (Photo Filename: `____________________`):**  
  - Monday: `____________` · Tuesday: `____________` · Wednesday: `____________`
  - Thursday: `____________` · Friday: `____________` · Saturday: `____________` · Sunday: `____________`
- **Staff Confirmation (`Name/Role: ____________________`):**
  - Open on Public Holidays / Mon–Tue? `____________________________________`
  - Kitchen / Espresso Last-Order Cutoff: `__________________________________`
  - Split Blocks / Mid-Day Closures? `_____________________________________`
  - **(Art & Charlie only)** Gallery Hours vs. Subko Mini Counter Hours Match? `[ ] Same` · `[ ] Differ (explain): ________________________`

---

## 5. Seating, Facilities & Accessibility (`public.cafe_facilities`)

*(Mark `true`, `false`, or `NULL` if unconfirmed; never guess.)*

| Schema Column | Observed Value (`true` / `false` / `NULL`) | Exact Evidence / Field Observation |
|---|---|---|
| `has_wifi` | | *(Guest login available? Time cap?)* |
| `has_charging_points` | | *(Wall / under-bench outlets? How many?)* |
| `work_friendly_seating` | | *(Table height / laptop policy / peak restrictions?)* |
| `quiet_seating` | | *(Indoor acoustics / music volume at visit time?)* |
| `outdoor_seating` | | *(Courtyard / veranda / sidewalk tables count?)* |
| `pet_friendly` | | *(Indoors vs. outdoors only / water bowls?)* |
| `step_free_access` | | *(Flush threshold vs. steps count / ramp?)* |

- **`seating_note` (observed seat count / indoor vs. outdoor layout):**  
  `____________________________________________________________________`
- **`pet_policy_note` (observed rule):**  
  `____________________________________________________________________`
- **`accessibility_note` (step height / porch stairs / upstairs-only rooms):**  
  `____________________________________________________________________`

---

## 6. Menu, INR Pricing & Budget Calibration

- **Menu Format Observed:** `[ ] Printed Dine-In` · `[ ] QR Code` · `[ ] Wall Board` · `[ ] Not Available`
- **Menu Photo Filenames / QR URL:** `________________________________________`
- **Confirmed Available Categories (`food_categories`):**  
  `[ ] coffee` · `[ ] matcha` · `[ ] cold_brew` · `[ ] desserts` · `[ ] brunch` · `[ ] breakfast`
- **Sample Observed INR Prices (`menu_items`):**
  - Espresso / Black Coffee: `₹______` · Cappuccino / Flat White: `₹______` · Cold Brew / Iced Latte: `₹______`
  - Signature Pastry / Sandwich / Main Plate: `________________________________ = ₹______`
- **Service Charge / Welfare Levy / Milk Add-On Confirmed:** `____________________`
- **Calibrated `budget_bracket` (`under_300` / `under_500` / `premium`):** `______________` (`Rationale: ________________________`)
- **Calibrated `price_level` (`1–4`):** `____`
- **Bombay Brioche Only — Bandra 16th Rd Parity Notes (`122` items checked?):**  
  - `[ ] Full printed Bandra menu photographed` · Discrepancies vs. online catalogue: `________________________________________________`
- **Veronica's Only — Vector PDF Sandwich/Small Bites + INR Prices Captured?** `[ ] Yes` · `[ ] Pending`

---

## 7. Station Walking Verification (`cafe_station_links`)

- **Primary `bandra` Station:** Walked Route Measured? `[ ] Yes` -> `________ min` (`________ m`) · `[ ] Deferred Post-Launch`
- **Secondary `khar-road` Station (ARAKU / Bombay Brioche / Art & Charlie):** Recommended? `[ ] Yes` (`________ min` / `________ m`) · `[ ] Not Needed` · `[ ] Deferred`

---

## 8. Photo Collection & Licensing (`public.cafe_photos`)

| # | Local Filename / Proposed `storage_path` | Shot Type (`Cover` / `Interior` / `Food` / `Ambience`) | `is_cover` | `source_type` (`vibora_curated` / `owner_verified`) | Photographer | Permission Status & Evidence | Date | `attribution_text` |
|---|---|---|---|---|---|---|---|---|
| 1 | `bandra/<slug>/01-cover.jpg` | `Cover` | `true` | | | | | |
| 2 | `bandra/<slug>/02-interior.jpg` | `Interior` | `false` | | | | | |
| 3 | `bandra/<slug>/03-food.jpg` | `Food` | `false` | | | | | |
| 4 | `bandra/<slug>/04-ambience.jpg` | `Ambience` | `false` | | | | | |

---

## 9. Editorial & Discovery Field Notes

- **Any Updates Needed for `things_to_know`?** `_________________________________`
- **Observed Atmosphere / Highlights (`why_people_love_it` candidate facts only):**  
  `____________________________________________________________________`
- **Observed Best-Suited Moments (`best_suited_for` candidate tags):** `________________________`
- **Final Field Sign-Off:** `[ ] Ready for Mandatory Launch Update` · `[ ] Missing Mandatory Blocker (list): ________________________`
