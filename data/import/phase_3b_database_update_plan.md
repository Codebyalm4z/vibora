# VIBORA — Phase 3B: Controlled Database Update Plan (Non-Executable Plan)

**Date:** 2026-12-08  
**Purpose:** Document every candidate database change across the 5 Bandra cafes with exact column targets, current vs. proposed values, official evidence URLs, confidence levels, and explicit gates separating **safe official-source updates ready now** from **blocked / NULL-held fields requiring physical confirmation**.  
**Non-Execution Notice:** Per Phase 3B rules, this document contains **planning specifications only** (no executable SQL scripts). All 5 cafes stay `is_verified = false` and `is_published = false`. Existing IDs, slugs, menu IDs, and station relationships are preserved.

---

## 1. Safe Official-Source Enrichments Ready Now (`8` Updates)

Every entry below relies strictly on Tier A official primary websites, invents zero facts, and does not touch `is_verified`, `is_published`, `budget_bracket`, `price_level`, or `cafe_facilities`.

| # | Cafe Slug | Target Table & Column | Current Value | Proposed Value | Evidence Source URL | Confidence | Physical Verification Required? |
|---|---|---|---|---|---|---|---|
| 1 | `veronicas-bandra` | `public.cafes.location` | `NULL` | `geography(Point, 4326)` at **lng `72.8267344`, lat `19.0541125`** *(already staged in Phase 2B)* | `https://veronicasbombay.com/pages/contact` (`Plus Code 3R3G+JMX` / `maps.app.goo.gl/Z2y7hwyspRUHvPpP8`) | **High** | **No** *(~3 m Plus Code entrance pin)* |
| 2 | `araku-coffee-bandra` | `public.cafe_station_links` *(new secondary row)* | None (`bandra` `is_primary=true` only) | `station_id = 25ef6cef-e537-4fb7-96fc-4aed449b497d` (`khar-road`), `is_primary = false`, `walking_minutes_verified = NULL`, `distance_meters_verified = NULL` *(already staged in Phase 2B)* | `https://www.arakucoffee.in/pages/araku-coffee-bandra` (`19.063621, 72.8294407` -> `1,306 m` geodesic from Khar Road) | **High** | **No** for link (`Yes` later for walk times) |
| 3 | `art-and-charlie-bandra` | `public.cafe_sources` *(new 2nd source row)* | 1 row (`artandcharlie.com/contact/`) | Add row: `source_type = 'official_website'`, `source_url = 'https://www.subko.coffee/pages/locations'`, `source_fields = {'name','verified_address','food_categories'}`, `google_place_id = NULL`, `attribution_required = false` | `https://www.subko.coffee/pages/locations` | **High** | **No** |
| 4 | `veronicas-bandra` | `public.cafes.things_to_know` | `{}` | `{'Valet car parking available in Ranwar lanes; pickup can take a few minutes.','Closed 11:00 AM–12:00 PM and 3:30 PM–5:00 PM on Fridays, Saturdays, and Sundays.','Evening dinner service (5:00 PM–11:00 PM) runs till stocks last.'}` | `https://veronicasbombay.com/pages/contact` | **High** | **No** |
| 5 | `araku-coffee-bandra` | `public.cafes.things_to_know` | `{}` | `{'Features India''s first Modbar espresso system and a manual-brew sensory bar (French Press, V60, AeroPress, Moka Pot, Chemex).','Second-level space hosts private tasting menus on booking query (+91-9949211173 / restaurant@arakuoriginals.com).'}` | `https://www.arakucoffee.in/pages/araku-coffee-bandra` | **High** | **No** |
| 6 | `art-and-charlie-bandra` | `public.cafes.things_to_know` | `{}` | `{'Subko Mini specialty coffee counter operates inside Art & Charlie contemporary art gallery (New Red House, Pali Village).','Official gallery hours (11:00 AM–8:00 PM) and Subko counter hours (9:30 AM–6:30 PM daily) conflict on days/times — confirm Monday/Tuesday availability before visiting.'}` | `https://artandcharlie.com/contact/` & `https://www.subko.coffee/pages/locations` | **High** | **No** *(this records the conflict transparently; resolving actual hours requires physical/venue check)* |
| 7 | `bombay-brioche-bandra` | `public.cafes.things_to_know` | `{}` | `{'Walk-in seating (reservations not accepted per official site metadata).','7.5% staff welfare levy applies in addition to applicable taxes and charges.','Online catalogue covers both Bandra and Versova outlets; Bandra-specific item availability may vary.'}` | `https://bombaybrioche.com/` & `https://bombaybrioche.com/menu` | **High** | **No** |
| 8 | `subko-mary-lodge-bandra` | `public.cafes.things_to_know` | `{}` | `{'Flagship Subko Specialty Coffee Roasters, Craft Bakehouse, and Fine Cacao venue housed at Mary Lodge, Chapel Road.'}` | `https://www.subko.coffee/pages/locations` | **High** | **No** |

---

## 2. Fields Held / Deferred Pending Physical or Direct Confirmation (`111` Slots)

The following fields **must remain `NULL` / empty / unverified** until field inspection or direct primary confirmation is recorded in [phase_3b_field_verification_checklist.md](file:///c:/Dev/Vibora/data/import/phase_3b_field_verification_checklist.md):

| Cafe Slug | Column / Table | Current Value | Blocked Proposed Change | Source / Conflict Context | Confidence | Physical Verification Required? |
|---|---|---|---|---|---|---|
| `araku-coffee-bandra` | `cafes.verified_address` | `NULL` | Candidate: `Plot No. 3, 57/116, Drego House, Pali Naka, Dr. Ambedkar Road, Bandra West, Mumbai, Maharashtra 400050` | Secondary District/Swiggy/EazyDiner + ArcGIS `19.0637071, 72.8293070` (omitted on `arakucoffee.in`) | **Medium** | **Yes** (official phone/visit confirm) |
| `bombay-brioche-bandra` | `cafes.location` | `NULL` | Candidate: `POINT(72.8311296 19.0650863)` (`Simple Apartments`, 16th Rd) | Building-level `PointAddress`; rejected coarse `19.06, 72.836` JSON-LD | **Medium-High** | **Yes** (confirm Shop 1 entrance pin) |
| `bombay-brioche-bandra` | `cafe_station_links` (`khar-road`) | None | Add secondary link to `25ef6cef-e537-4fb7-96fc-4aed449b497d` (`is_primary=false`) | ~`1,071 m` geodesic from `Simple Apartments` | **Medium-High** | **Yes** (after Shop 1 pin check) |
| `subko-mary-lodge-bandra` | `cafes.location` | `NULL` | Hold (`NULL`) | ArcGIS gave street centerline `19.0529149, 72.8287210` only | **Low** | **Yes** (GPS pin at 21A Chapel Rd) |
| `art-and-charlie-bandra` | `cafes.location` | `NULL` | Hold (`NULL`) | ArcGIS gave Pali Village centroid `19.0645141, 72.8305053` | **Low** | **Yes** (GPS pin at 71A Pali Village) |
| `art-and-charlie-bandra` | `cafe_station_links` (`khar-road`) | None | Hold pending entrance coordinates | ~1.16–1.5 km Pali Village locality | **Low** | **Yes** (after 71A pin capture) |
| `art-and-charlie-bandra` | `cafes.opening_hours_json` | `NULL` | Hold until gallery vs hatch conflict resolved | `11 AM–8 PM` (`artandcharlie.com`) vs `9:30 AM–6:30 PM` (`subko.coffee`) vs 3rd-party Mon–Tue closed | **Low** | **Yes** (venue confirmation + sign check) |
| **All 5 Cafes** | `cafes.budget_bracket` (`under_300` \| `under_500` \| `premium`) | `NULL` | Hold (`NULL`) *(must set before publishing so UI doesn't default to `Under ₹500`)* | 4 cafes lack official INR prices; Bombay Brioche needs Bandra parity | **Low–Med** | **Yes** |
| **All 5 Cafes** | `cafes.price_level` (`1–4`) | `NULL` | Hold (`NULL`) | Same as above | **Low–Med** | **Yes** |
| **4 Cafes** (`araku`, `veronicas`, `bombay-brioche`, `subko-mary-lodge`) & **All 5** (`description`, `why_people_love_it`, `best_suited_for`) | Editorial columns | `""` / `{}` (`editorial_summary` already set on `art-and-charlie`) | Draft grounded prose & audience chips after visit | No invented vibe or ambience claims | **N/A** | **Yes** (on-site observation) |
| **All 5 Cafes** | `cafe_station_links.walking_minutes_verified` & `distance_meters_verified` (`10` cells) | `NULL` | Measure walk routes from Bandra (and Khar Road for ARAKU/Bombay Brioche) | Currently only geodesic estimates (~1.22–1.48 km) | **N/A** | **Yes** (route measurement) |
| **All 5 Cafes** | `cafe_facilities` (7 booleans + 3 notes = `50` cells) | `NULL` | Inspect Wi-Fi, outlets, work seating, quietness, outdoor tables, pets, step-free access | Only unverified 3rd-party claims exist right now | **Low** | **Yes** (physical facility checklist) |
| **All 5 Cafes** | `cafe_collection_links` | `0` rows | Hold until pre-publish QA (start only with evidence-backed candidates like `independent-homegrown`, `coffee-conversations`, `matcha-moments`, `sweet-tooth-heaven`) | Never assign mood/facility collections unverified | **Medium** | **Yes** |
| `bombay-brioche-bandra` | `cafe_menus.last_verified_at` & `cafe_menu_items` (`122` rows) | `NULL` (`last_verified_at`) | Verify Bandra parity across all 122 rows, fill row 107 (`Aerated Drinks`) notes, tag `Vegan`/`Gluten Free` | Unified Bandra & Versova site catalogue | **Medium-High** | **Yes** (Bandra outlet menu check) |
| **Other 4 Cafes** (`araku`, `veronicas`, `subko-mary-lodge`, `art-and-charlie`) | `cafe_menus` & `cafe_menu_items` | `0` rows | Capture dine-in menus + exact INR prices (`Veronica's` PDFs already verify dish/drink names) | Prices & full Bandra availability missing | **Low–Med** | **Yes** (in-cafe menu capture) |
| **All 5 Cafes** | `cafe_photos` | `0` rows | Upload owner-approved or original VIBORA photos (`is_cover=true`, `is_approved=true`) to `cafe-photos` Storage | Non-Google CDN URLs identified on 4 sites; ARAKU asset is AI-generated | **Low–Med** | **Yes** (shoot / licensing) |
| **All 5 Cafes** | `cafes.is_verified` & `cafes.is_published` | `false` / `false` | **DO NOT CHANGE** until all above gates pass per venue | Strict editorial quality gate | **High** | **Yes** (final QA sign-off) |
