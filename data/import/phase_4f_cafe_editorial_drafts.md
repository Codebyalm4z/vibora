# VIBORA — Phase 4F: Launch-Ready Cafe Editorial Content Drafts

**Date:** 2026-12-08  
**Portfolio:** `araku-coffee-bandra`, `art-and-charlie-bandra`, `veronicas-bandra`, `bombay-brioche-bandra`, `subko-mary-lodge-bandra`  
**Evidence Standard:** Drafted strictly from verified Tier A primary sources documented in [bandra_phase_3_enrichment_report.md](file:///c:/Dev/Vibora/data/import/bandra_phase_3_enrichment_report.md), [phase_3b_enrichment_matrix.md](file:///c:/Dev/Vibora/data/import/phase_3b_enrichment_matrix.md), and [phase_3c_official_enrichment.sql](file:///c:/Dev/Vibora/data/import/phase_3c_official_enrichment.sql). Existing verified `editorial_summary` and `things_to_know` strings are preserved verbatim; unverified facilities, prices, ambience claims, and conflicted details are **excluded** from copy and listed explicitly under each cafe's verification tracker.

---

## 1. ARAKU Coffee Bandra (`araku-coffee-bandra`)

- **Existing DB Editorial State:** `editorial_summary = ""`, `description = ""`, `things_to_know` populated via Phase 3C.

### `editorial_summary` *(Launch Draft)*
> An independent specialty coffee roastery in Bandra West serving 100% organic Araku Valley Arabica via Modbar espresso and manual pour-over brewing.

### `description` *(Launch Draft — 4 sentences)*
> ARAKU Coffee Bandra centres on single-origin, organic Arabica grown in the Araku Valley and brewed across an espresso Modbar and a dedicated sensory manual-brew bar. Guests can order espresso-based classics or manual filter preparations including V60 pour-over, Chemex, AeroPress, French Press, and Moka Pot. Alongside coffee, the cafe pairs traceable food plates with a second-level dining room reserved for private tasting menus on booking enquiry. Open daily from 8:00 AM to 11:00 PM, it anchors Bandra's specialty coffee circuit as an all-day stop for brewed coffee and curated tastings.

### `things_to_know` *(Preserved Existing Verified Content)*
- *(Preserved)* `Features India's first Modbar espresso system and a manual-brew sensory bar (French Press, V60, AeroPress, Moka Pot, Chemex).`
- *(Preserved)* `Second-level space hosts private tasting menus on booking query (+91-9949211173 / restaurant@arakuoriginals.com).`

### Requires Verification *(Not Assumed in Copy)*
- **Address & Outlet Continuity (Mandatory Pre-Launch):** Confirm `Plot No. 3, 57/116, Drego House, Pali Naka, Dr. Ambedkar Road, Bandra West, Mumbai 400050` and active outlet status directly with ARAKU (`+91-9949211173` / `restaurant@arakuoriginals.com`), resolving omission on `arakucoffee.in/pages/locations`.
- **Cover Photo (Mandatory Pre-Launch):** Capture or obtain original Drego House / Modbar photography (replace `ChatGPT_Image...png`).
- **Field / Post-Launch:** Bandra dine-in food/beverage menu + INR prices (`food_categories`, `budget_bracket`), free Wi-Fi / charging points / work-friendly / quiet / outdoor / pet / step-free access (`cafe_facilities`), and Bandra + Khar Road station walk times.

---

## 2. Subko Mini at Art & Charlie (`art-and-charlie-bandra`)

- **Existing DB Editorial State:** `editorial_summary` already verified & populated in [bandra_cafes_import.csv](file:///c:/Dev/Vibora/data/import/bandra_cafes_import.csv); `description = ""`; `things_to_know` populated via Phase 3C.

### `editorial_summary` *(Preserved Existing Verified Content — Do Not Overwrite)*
> Subko Mini is a coffee counter operating inside Art & Charlie, a contemporary art gallery in Pali Village, Bandra.

### `description` *(Launch Draft — 4 sentences)*
> Housed at New Red House (`71A Pali Village`) in Bandra West, Subko Mini is an integrated specialty coffee counter operating inside Art & Charlie, a contemporary multidisciplinary art gallery and cultural venue. Listed by Subko for dine-in and takeaway service, it brings a focused coffee stop into an active exhibition space rather than a traditional standalone cafe. An itemized hatch menu, prices, and seating setup are not yet published online. Because gallery and coffee-counter hours conflict across official sources, visitors should confirm Monday–Tuesday availability and opening times before visiting.

### `things_to_know` *(Preserved Existing Verified Content)*
- *(Preserved)* `Subko Mini specialty coffee counter operates inside Art & Charlie contemporary art gallery (New Red House, Pali Village).`
- *(Preserved)* `Official gallery hours (11:00 AM–8:00 PM) and Subko counter hours (9:30 AM–6:30 PM daily) conflict on days/times — confirm Monday/Tuesday availability before visiting.`

### Requires Verification *(Not Assumed in Copy)*
- **Entrance GPS & Hours (Mandatory Pre-Launch):** Capture WGS-84 entrance pin at `71A Pali Village`, and reconcile Art & Charlie (`11:00 AM–8:00 PM`, third-party Mon–Tue closure) vs. Subko Mini (`9:30 AM–6:30 PM` daily) hours (`opening_hours_json`). *(Once reconciled, update the second `things_to_know` bullet cleanly with the confirmed schedule.)*
- **Cover Photo (Mandatory Pre-Launch):** Obtain license for official Art & Charlie / Subko photography or shoot original bungalow + coffee hatch photos.
- **Field / Post-Launch:** Itemized hatch menu & INR prices, PIN `400050`, gallery courtyard seating vs. takeaway-only status + all 7 `cafe_facilities` flags, `khar-road` assessment, and Bandra walk distance.

---

## 3. Veronica's Bandra (`veronicas-bandra`)

- **Existing DB Editorial State:** `editorial_summary = ""`, `description = ""`, `things_to_know` populated via Phase 3C.

### `editorial_summary` *(Launch Draft)*
> An all-day cafe, bakery, and wine-and-beer bar by Hunger Inc. Hospitality on Waroda Road in Ranwar, Bandra West. It pairs breakfast plates, sandwiches, and bakes with specialty coffee, ceremonial-grade matcha, kombuchas, and wines across structured dayparts.

### `description` *(Launch Draft — 4 sentences)*
> Set on Waroda Road in Bandra's Ranwar village, Veronica's occupies the former St. Jude's Bakery site as an all-day neighbourhood cafe and bar from Hunger Inc. Hospitality. Its official Bandra menus span breakfast eggs and toasts, bakes, desserts such as Coffee Rasgulla Tiramisu, and beverages ranging from house cold brews and Coconut Pandan Matcha to craft kombuchas, beers, and wines. Service follows distinct blocks across the day, moving from morning breakfast and bakes into lunch, afternoon coffee, and dinner from 5:00 PM until stocks last. Valet car parking is available in Ranwar lanes, while Friday-to-Sunday guests should plan around two scheduled mid-day closures between service blocks.

### `things_to_know` *(Preserved Existing Verified Content)*
- *(Preserved)* `Valet car parking available in Ranwar lanes; pickup can take a few minutes.`
- *(Preserved)* `Closed 11:00 AM–12:00 PM and 3:30 PM–5:00 PM on Fridays, Saturdays, and Sundays.`
- *(Preserved)* `Evening dinner service (5:00 PM–11:00 PM) runs till stocks last.`

### Requires Verification *(Not Assumed in Copy)*
- **Cover Photo (Mandatory Pre-Launch):** Confirm Ranwar Bandra depiction & written permission/credit for official site imagery (`Veronica_s-Kashvi-Gidwani...jpg` / `The_Big_Floyd...jpg`, strictly excluding `VERO_LP_...` Lower Parel shots) or shoot original Waroda Road storefront/food cover photos.
- **Field / Post-Launch:** Bandra dine-in INR prices across all 4 Bandra PDFs + full sandwich/small-bites list from vector-outlined PDF pages (`budget_bracket`), indoor/outdoor seating capacity (`~28` seats secondary claim), Wi-Fi / charging / sidewalk pet policy / step-free access (`cafe_facilities`), and Bandra Station walk time.

---

## 4. Bombay Brioche (`bombay-brioche-bandra`)

- **Existing DB Editorial State:** `editorial_summary = ""`, `description = ""`, `things_to_know` populated via Phase 3C; menu safely deactivated (`cafe_menus.is_active = false`, `122` items preserved) via Phase 4D.

### `editorial_summary` *(Launch Draft)*
> A walk-in all-day cafe, bakery, and deli on 16th Road in Bandra West open daily from 8:00 AM until midnight. Its kitchen and espresso bar bring together viennoiserie, deli melts, brunch plates, desserts, matcha, and specialty coffee.

### `description` *(Launch Draft — 4 sentences)*
> Located at 1, Simple Apartments on 16th Road, Bombay Brioche operates as a walk-in all-day cafe, bakery, and deli serving Bandra West from 8:00 AM to midnight daily. Across its Mumbai catalogue, offerings pair brunch plates, croissants, deli sandwiches, and meal bowls with cheesecakes, bombolinis, cold brews, and ceremonial matcha drinks. Because the brand publishes one combined online menu for both its Bandra and Versova outlets and notes that items vary, exact Bandra dine-in availability is still undergoing verification. Seating is walk-in only without advance reservations, and a 7.5% staff welfare levy applies alongside standard taxes.

### `things_to_know` *(Preserved Existing Verified Content)*
- *(Preserved)* `Walk-in seating (reservations not accepted per official site metadata).`
- *(Preserved)* `7.5% staff welfare levy applies in addition to applicable taxes and charges.`
- *(Preserved)* `Online catalogue covers both Bandra and Versova outlets; Bandra-specific item availability may vary.`

### Requires Verification *(Not Assumed in Copy)*
- **Entrance GPS (Mandatory Pre-Launch):** Confirm Shop 1, Plot 375 door pin matches `19.0650863, 72.8311296` (`Simple Apartments`).
- **Cover Photo (Mandatory Pre-Launch):** Confirm whether existing CDN photography belongs to Bandra 16th Road (not Versova) + obtain owner license, or shoot original Bandra storefront/interior photos.
- **Field / Post-Launch:** Parity audit across all `122` menu items at the 16th Road outlet (plus row 107 `Aerated Drinks` note, oat/almond milk `+₹99`, slice vs. whole-cake clarity, `dietary_tags` normalization -> Phase 4D Option B re-activation), `budget_bracket` calibration, PIN `400050`, Wi-Fi / charging / indoor-outdoor seating / pets / step-free access (`cafe_facilities`), and Bandra + `khar-road` walk times.

---

## 5. Subko Mary Lodge (`subko-mary-lodge-bandra`)

- **Existing DB Editorial State:** `editorial_summary = ""`, `description = ""`, `things_to_know` populated via Phase 3C.

### `editorial_summary` *(Launch Draft)*
> Subko's flagship specialty coffee roastery, craft bakehouse, and cacao house set inside Mary Lodge on Chapel Road in Bandra West. Open from 7:30 AM daily, it brings together house-roasted coffee, artisanal bakes, and craft chocolate under one roof.

### `description` *(Launch Draft — 4 sentences)*
> Housed inside Mary Lodge at 21A Chapel Road in Bandra West, this flagship Subko venue combines a specialty coffee roastery with a craft bakehouse and fine cacao programme. Mornings begin at 7:30 AM with fresh daily bakehouse batches served alongside espresso drinks, cold brews, and pour-over coffees from Subko's roastery. Visitors can drop in across all days, with operating hours extending until 10:00 PM from Monday to Thursday and 9:30 PM from Friday through Sunday. Official dine-in cafe menus, pricing, and detailed courtyard seating and facility specs are awaiting physical field verification.

### `things_to_know` *(Preserved + Optional Factual Candidate)*
- *(Preserved)* `Flagship Subko Specialty Coffee Roasters, Craft Bakehouse, and Fine Cacao venue housed at Mary Lodge, Chapel Road.`
- *(Optional Verified Candidate)* `Official dine-in cafe menus and item prices are not published online and are checked on-site.`

### Requires Verification *(Not Assumed in Copy)*
- **Entrance GPS (Mandatory Pre-Launch):** Capture exact WGS-84 entrance pin at `Mary Lodge 21A, Chapel Road` (excluding street centerline coordinates).
- **Cover Photo (Mandatory Pre-Launch):** Obtain written Subko permission for `mlb-1-min.png` (`brand@subko.coffee`) or shoot original Chapel Road bungalow facade photography.
- **Field / Post-Launch:** Dine-in coffee, bakehouse, savoury, and cacao menus + INR prices (`food_categories` expansion, `budget_bracket`), PIN `400050`, courtyard vs. indoor seating / Wi-Fi / outlets / outdoor pet policy / heritage entrance steps (`cafe_facilities`), and Bandra Station walk time.

---

## Editorial Review Summary (Launch Readiness Check)

| Cafe (`slug`) | `editorial_summary` Status | `description` Status | `things_to_know` Status | Verified Against Phase 3 Primary Sources? |
|---|---|---|---|---|
| **ARAKU Coffee Bandra** (`araku-coffee-bandra`) | Launch draft ready | Launch draft ready (4 sentences) | Preserved (2 items) | Yes |
| **Subko Mini at Art & Charlie** (`art-and-charlie-bandra`) | Preserved existing verified string | Launch draft ready (4 sentences) | Preserved (2 items; update item 2 once hours resolved) | Yes |
| **Veronica's Bandra** (`veronicas-bandra`) | Launch draft ready | Launch draft ready (4 sentences) | Preserved (3 items) | Yes |
| **Bombay Brioche** (`bombay-brioche-bandra`) | Launch draft ready | Launch draft ready (4 sentences) | Preserved (3 items) | Yes |
| **Subko Mary Lodge** (`subko-mary-lodge-bandra`) | Launch draft ready | Launch draft ready (4 sentences) | Preserved (1 item) + 1 optional factual candidate | Yes |

*(Reminder: Keep `why_people_love_it` and `best_suited_for` empty until physical ambience/seating verification is completed during the Bandra field walk.)*
