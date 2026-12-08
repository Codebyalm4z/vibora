# VIBORA — Phase 4F.1: Final Editorial Accuracy Refinement

**Date:** 2026-12-08  
**Supersedes Editorial Drafts In:** [phase_4f_cafe_editorial_drafts.md](file:///c:/Dev/Vibora/data/import/phase_4f_cafe_editorial_drafts.md)  
**Portfolio:** `araku-coffee-bandra`, `art-and-charlie-bandra`, `veronicas-bandra`, `bombay-brioche-bandra`, `subko-mary-lodge-bandra`  
**Audit Standard:** Strictly verified Tier A primary-source statements from [bandra_phase_3_enrichment_report.md](file:///c:/Dev/Vibora/data/import/bandra_phase_3_enrichment_report.md), [phase_3b_enrichment_matrix.md](file:///c:/Dev/Vibora/data/import/phase_3b_enrichment_matrix.md), [bandra_cafes_import.csv](file:///c:/Dev/Vibora/data/import/bandra_cafes_import.csv), and [phase_3c_official_enrichment.sql](file:///c:/Dev/Vibora/data/import/phase_3c_official_enrichment.sql). Zero SQL executed; zero DB/Flutter edits; zero cafes published.

---

## 1. Phase 4F Sentence-by-Sentence Audit Log *(Flagged & Corrected Claims)*

| Cafe | Flagged Phase 4F Text / Claim | Audit Finding (Primary-Source Check) | Phase 4F.1 Resolution |
|---|---|---|---|
| **ARAKU Coffee Bandra** | `"independent specialty coffee roastery"`, `"in Bandra West"`, `"single-origin"`, `"dining room"`, `"anchors Bandra's specialty coffee circuit"` | `"independent"` is DB enum taxonomy (`independent_roastery`) rather than official site wording; `"single-origin"` and `"dining room"` paraphrase rather than cite exact Tier A copy (`"100% organic Araku Valley Arabica"`, `"second-level space"`); `"Bandra West"` comes from unconfirmed secondary address text; `"anchors Bandra's specialty coffee circuit"` is promotional phrasing. | Replaced with conservative factual positioning (`"specialty coffee roastery and cafe in Bandra"`), exact Tier A phrasing (`100% organic Araku Valley Arabica`, `second-level space`, `circular-economy traceable food`), and removed promotional language. |
| **Subko Mini at Art & Charlie** | `"active exhibition space"`, `"hatch"`, `"Monday–Tuesday availability"` inside `description` | Gallery schedule vs. Subko counter hours is a Tier A primary conflict (`11:00 AM–8:00 PM` vs. `9:30 AM–6:30 PM daily`), whereas specific `Mon–Tue` gallery closure reports come from secondary guides (`TimeOut`, `Urbanaut`, `BrewAtlas`). | Reworded `description` strictly around Tier A official phrasing (`coffee counter`, `Art & Charlie`, `New Red House, 71A Pali Village`, `dine-in and takeaway`, official hours conflict). Preserved existing `editorial_summary` & Phase 3C `things_to_know` verbatim. |
| **Veronica's Bandra** | `"house cold brews"`, `"craft kombuchas"`, `"historic Ranwar"` | Bandra PDFs list specific drink names (`Veronica's Cold Brew`, `Sparkling Cascara Cold Brew`, `Cola Kombucha`, `Pineapple & Basil` / `Lychee Lemonade` Kombucha) without the modifiers `"house"` or `"craft"`. | Replaced with exact PDF drink category descriptions and added explicit online-PDF zero-price disclosure. |
| **Bombay Brioche** | `"Located at 1, Simple Apartments on 16th Road... serving Bandra West"` + unflagged `Shop 1` conflation / shared menu implication in `editorial_summary` | `1, Simple Apartments, 16th Road` is an official building-level address (`building-level` ArcGIS pin only), whereas `Shop 1, Plot 375` comes from secondary listings and shopfront GPS is unverified; shared `Bandra & Versova` online items were listed in `editorial_summary` without noting unconfirmed Bandra parity. | Explicitly distinguished the official `Simple Apartments` building-level address from unverified shopfront entrance (`Shop 1` cited in secondary listings) and stated Bandra menu parity uncertainty directly in both `editorial_summary` and `description`. |
| **Subko Mary Lodge** | `"Mornings begin at 7:30 AM with fresh daily bakehouse batches served alongside espresso drinks, cold brews, and pour-over coffees"` | Guaranteed daily live `7:30 AM` availability of fresh bakehouse batches and `cold brews` specifically at Mary Lodge combines brand-level `bakehouse-1` text with unverified dine-in stock (no itemized dine-in cafe menu exists online). | Removed daily bake-batch availability guarantees; limited description strictly to verified venue programmes (`specialty coffee roastery, craft bakehouse, and fine cacao`), official hours, and explicitly unverified online dine-in menu/pricing. |

---

## 2. Final Refined Editorial Drafts (Per Cafe)

### 1. ARAKU Coffee Bandra (`araku-coffee-bandra`)

- **Existing DB State:** `editorial_summary = ""`, `description = ""`, `things_to_know` populated via Phase 3C.

#### `editorial_summary` *(Refined Launch Draft)*
> A specialty coffee roastery and cafe in Bandra serving 100% organic Araku Valley Arabica through Modbar espresso and manual-brew methods.

#### `description` *(Refined Launch Draft — 4 sentences)*
> ARAKU Coffee Bandra centres on 100% organic Araku Valley Arabica brewed on an espresso Modbar and a sensory manual-brew bar. Official offerings cover espresso, cappuccinos, and manual brewing methods including French Press, V60 pour-over, AeroPress, Moka Pot, and Chemex. Alongside coffee, the venue serves circular-economy traceable food and uses a second-level space for private tasting menus by booking enquiry. It operates daily from 8:00 AM to 11:00 PM, though official street-address text and itemized dine-in prices are not published online.

#### `things_to_know` *(Preserved Existing Verified Content — Verbatim)*
- `Features India's first Modbar espresso system and a manual-brew sensory bar (French Press, V60, AeroPress, Moka Pot, Chemex).`
- `Second-level space hosts private tasting menus on booking query (+91-9949211173 / restaurant@arakuoriginals.com).`

#### Sentence Support Check
1. `editorial_summary`: Supported (`arakucoffee.in/pages/araku-coffee-bandra` — Bandra cafe, roastery, 100% organic Araku Valley Arabica, Modbar espresso, manual-brew bar).
2. `description` S1–S4: Every term directly verified on `arakucoffee.in/pages/araku-coffee-bandra`; S4 explicitly states address-text and pricing gaps.

#### Requires Verification *(Kept Pending — Not Assumed in Copy)*
- **Address & Outlet Continuity (Mandatory Pre-Launch):** Confirm `Plot No. 3, 57/116, Drego House, Pali Naka, Dr. Ambedkar Road, Bandra West, Mumbai 400050` and active Bandra status directly with ARAKU (`+91-9949211173` / `restaurant@arakuoriginals.com`), resolving omission on `arakucoffee.in/pages/locations`.
- **Cover Photo (Mandatory Pre-Launch):** Obtain or shoot authentic Bandra storefront/Modbar photography (replace `ChatGPT_Image...png`).
- **Field / Post-Launch:** Bandra dine-in food/beverage menu + INR prices (`food_categories`, `budget_bracket`), Wi-Fi / charging points / work-friendly / quiet / outdoor / pet / step-free access (`cafe_facilities`), and verified Bandra + Khar Road station walk times.

---

### 2. Subko Mini at Art & Charlie (`art-and-charlie-bandra`)

- **Existing DB State:** `editorial_summary` populated in [bandra_cafes_import.csv](file:///c:/Dev/Vibora/data/import/bandra_cafes_import.csv); `description = ""`; `things_to_know` populated via Phase 3C.

#### `editorial_summary` *(Preserved Existing Verified Content — Verbatim)*
> Subko Mini is a coffee counter operating inside Art & Charlie, a contemporary art gallery in Pali Village, Bandra.

#### `description` *(Refined Launch Draft — 4 sentences)*
> Subko Mini operates inside Art & Charlie, a contemporary multidisciplinary art gallery located at New Red House, 71A Pali Village in Bandra West. Subko's locations directory lists the Pali Village counter for both dine-in and takeaway coffee service. No itemized coffee menu, INR pricing, or verified seating details are published on either official website. Because official opening hours differ between Art & Charlie (11:00 AM–8:00 PM) and Subko (9:30 AM–6:30 PM daily), exact days and hours remain under verification.

#### `things_to_know` *(Preserved Existing Verified Content — Verbatim)*
- `Subko Mini specialty coffee counter operates inside Art & Charlie contemporary art gallery (New Red House, Pali Village).`
- `Official gallery hours (11:00 AM–8:00 PM) and Subko counter hours (9:30 AM–6:30 PM daily) conflict on days/times — confirm Monday/Tuesday availability before visiting.`

#### Sentence Support Check
1. `editorial_summary`: Existing DB string preserved verbatim.
2. `description` S1–S4: Supported (`artandcharlie.com/about-us/`, `artandcharlie.com/contact/`, `subko.coffee/pages/locations`). Secondary Mon–Tue closure note excluded from `description` (retained inside existing Phase 3C `things_to_know` entry until resolved).

#### Requires Verification *(Kept Pending — Not Assumed in Copy)*
- **Entrance GPS & Hours (Mandatory Pre-Launch):** Capture exact WGS-84 entrance pin at `71A Pali Village`, and reconcile Art & Charlie (`11:00 AM–8:00 PM`, secondary Mon–Tue closure reports) vs. Subko Mini (`9:30 AM–6:30 PM` daily) hours (`opening_hours_json`). *(Update `things_to_know` item 2 only after hours are officially confirmed.)*
- **Cover Photo (Mandatory Pre-Launch):** Obtain reuse license for official Art & Charlie / Subko imagery or shoot original exterior + counter cover photography.
- **Field / Post-Launch:** Itemized coffee counter menu & INR prices, PIN `400050`, seating availability + all 7 `cafe_facilities` flags, `khar-road` relevance, and verified Bandra walk distance.

---

### 3. Veronica's Bandra (`veronicas-bandra`)

- **Existing DB State:** `editorial_summary = ""`, `description = ""`, `things_to_know` populated via Phase 3C.

#### `editorial_summary` *(Refined Launch Draft)*
> An all-day neighbourhood cafe, sandwich shop, bakery, and wine-and-beer bar by Hunger Inc. Hospitality on Waroda Road in Ranwar, Bandra West. Its official Bandra menus cover breakfast dishes, sandwiches, bakes, desserts, specialty coffee, ceremonial-grade matcha, kombuchas, and bar pours across scheduled dayparts.

#### `description` *(Refined Launch Draft — 4 sentences)*
> Set on Waroda Road in Ranwar, Bandra West, Veronica's occupies the former St. Jude's Bakery site as an all-day cafe, sandwich shop, bakery, and bar from Hunger Inc. Hospitality. Across four official Bandra PDF menus—Brekkie, Food, Bar, and Kids—offerings include breakfast eggs and toasts, sandwiches, bakes, desserts such as Coffee Rasgulla Tiramisu, coffee, cold brews, matcha drinks, kombuchas, beers, and wines. Service runs in scheduled blocks from 8:00 AM to 11:00 PM, spanning breakfast, bakes and coffee, lunch, and dinner till stocks last. Valet car parking is available in Ranwar lanes, Friday-to-Sunday service closes from 11:00 AM–12:00 PM and 3:30 PM–5:00 PM, and dine-in INR prices are not published in the online PDFs.

#### `things_to_know` *(Preserved Existing Verified Content — Verbatim)*
- `Valet car parking available in Ranwar lanes; pickup can take a few minutes.`
- `Closed 11:00 AM–12:00 PM and 3:30 PM–5:00 PM on Fridays, Saturdays, and Sundays.`
- `Evening dinner service (5:00 PM–11:00 PM) runs till stocks last.`

#### Sentence Support Check
1. `editorial_summary` & `description` S1–S4: Supported directly (`veronicasbombay.com/pages/contact`, `/pages/cafe-menu`, and 4 Bandra PDFs).

#### Requires Verification *(Kept Pending — Not Assumed in Copy)*
- **Cover Photo (Mandatory Pre-Launch):** Confirm Ranwar Bandra depiction & written permission/credit for official site imagery (`Veronica_s-Kashvi-Gidwani...jpg` / `The_Big_Floyd...jpg`, strictly excluding `VERO_LP_...` Lower Parel shots) or shoot original Waroda Road cover photography.
- **Field / Post-Launch:** Bandra dine-in INR prices across all 4 Bandra PDFs + missing Sandwich/Small Bites names from vector-outlined PDF pages (`budget_bracket`), indoor/outdoor seat count (`~28` seats secondary claim), Wi-Fi / outlets / sidewalk pet policy / step-free access (`cafe_facilities`), and Bandra Station walk time.

---

### 4. Bombay Brioche (`bombay-brioche-bandra`)

- **Existing DB State:** `editorial_summary = ""`, `description = ""`, `things_to_know` populated via Phase 3C; menu deactivated (`cafe_menus.is_active = false`, `122` items preserved) via Phase 4D.

#### `editorial_summary` *(Refined Launch Draft)*
> A walk-in all-day cafe, bakery, and deli whose official Bandra address is 1, Simple Apartments on 16th Road in Bandra West, open daily from 8:00 AM to 12:00 AM. While its combined Bandra-and-Versova online menu lists brunch, sandwiches, bakes, coffee, and matcha, Bandra-specific item parity and exact shopfront entrance coordinates remain under verification.

#### `description` *(Refined Launch Draft — 4 sentences)*
> Bombay Brioche lists its Bandra West outlet at the Simple Apartments building on 16th Road (`1, Simple Apartments, 16th Road, Bandra (West)`), while the specific ground-level entrance referenced as Shop 1 in third-party directories and exact entrance coordinates remain unverified on-site. Operating hours on the official site run Monday through Sunday from 8:00 AM to 12:00 AM, with seating listed as walk-in only and no advance reservations accepted. Its official online catalogue includes brunch plates, deli sandwiches, meal bowls, bakes, desserts, coffee, cold brew, and matcha, though it combines Bandra and Versova offerings without outlet-specific filters. Because the website notes that actual items may vary, Bandra dine-in availability is still awaiting verification alongside applicable taxes and a 7.5% staff welfare levy.

#### `things_to_know` *(Preserved Existing Verified Content — Verbatim)*
- `Walk-in seating (reservations not accepted per official site metadata).`
- `7.5% staff welfare levy applies in addition to applicable taxes and charges.`
- `Online catalogue covers both Bandra and Versova outlets; Bandra-specific item availability may vary.`

#### Sentence Support Check
1. `editorial_summary` & `description` S1–S4: Supported (`bombaybrioche.com/`, `bombaybrioche.com/menu`, JSON-LD `#bandra`), clearly separating official building-level address (`1, Simple Apartments, 16th Road`) from unverified Shop 1 door coordinates (`Phase 3` ArcGIS `19.0650863, 72.8311296` is building-level only) and marking Bandra menu parity unconfirmed.

#### Requires Verification *(Kept Pending — Not Assumed in Copy)*
- **Entrance GPS (Mandatory Pre-Launch):** Field-verify Shop 1, Plot 375 door coordinates against building-level pin `19.0650863, 72.8311296` before setting `public.cafes.location`.
- **Cover Photo (Mandatory Pre-Launch):** Confirm whether CDN photography depicts Bandra 16th Road (not Versova) + obtain permission, or shoot original Bandra storefront/interior photos.
- **Field / Post-Launch:** Full Bandra parity audit across all `122` items (plus row 107 `Aerated Drinks` note, oat/almond `+₹99`, slice vs. whole-cake clarity, `dietary_tags` -> Phase 4D Option B re-activation), `budget_bracket` calibration, PIN `400050`, Wi-Fi / outlets / seating / outdoor / pets / step-free access (`cafe_facilities`), and Bandra + `khar-road` walk times.

---

### 5. Subko Mary Lodge (`subko-mary-lodge-bandra`)

- **Existing DB State:** `editorial_summary = ""`, `description = ""`, `things_to_know` populated via Phase 3C.

#### `editorial_summary` *(Refined Launch Draft)*
> A flagship Subko venue at Mary Lodge, 21A Chapel Road in Bandra West, housing the brand's specialty coffee roastery, craft bakehouse, and fine cacao offerings. Open daily from 7:30 AM, its itemized Bandra dine-in menu, INR prices, and exact entrance coordinates await verification.

#### `description` *(Refined Launch Draft — 4 sentences)*
> Located at Mary Lodge, 21A Chapel Road in Bandra West, this flagship Subko venue houses the brand's specialty coffee roastery, craft bakehouse, and fine cacao programmes. Official Bandra operating hours run from 7:30 AM to 10:00 PM Monday through Thursday and 7:30 AM to 9:30 PM Friday through Sunday. While Subko's brand pages describe espresso, pour-overs, artisanal baked goods, and craft cacao, no itemized dine-in cafe menu or pricing is published online specifically for Mary Lodge. Exact entrance coordinates at 21A Chapel Road and on-site seating or facility details also await physical field verification.

#### `things_to_know` *(Preserved Existing Verified Content — Verbatim)*
- `Flagship Subko Specialty Coffee Roasters, Craft Bakehouse, and Fine Cacao venue housed at Mary Lodge, Chapel Road.`

#### Sentence Support Check
1. `editorial_summary` & `description` S1–S4: Supported (`subko.coffee/pages/locations`, `/pages/bakehouse-1`, `/pages/cacao`). Unsupported live bake-batch availability guarantees and unverified drink-stock assumptions removed.

#### Requires Verification *(Kept Pending — Not Assumed in Copy)*
- **Entrance GPS (Mandatory Pre-Launch):** Capture exact WGS-84 entrance pin at `Mary Lodge 21A, Chapel Road` (street centerline rejected).
- **Cover Photo (Mandatory Pre-Launch):** Obtain written Subko permission for `mlb-1-min.png` (`brand@subko.coffee`) or shoot original Chapel Road bungalow photography.
- **Field / Post-Launch:** Dine-in coffee, bakehouse, savoury, and cacao menus + INR prices (`food_categories` expansion, `budget_bracket`), PIN `400050`, courtyard vs. indoor seating / Wi-Fi / outlets / outdoor pet policy / heritage entrance steps (`cafe_facilities`), and Bandra Station walk time.
