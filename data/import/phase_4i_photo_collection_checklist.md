# VIBORA — Phase 4I: Photo Collection & Licensing Checklist

**Target Bucket:** Supabase Storage `cafe-photos` (`public.cafe_photos`)  
**Scope:** Minimum **`1` approved cover photo** (`is_cover = true`, `is_approved = true`) per cafe (`5` mandatory for launch) + **`2–3` supporting gallery shots** (`15–20` total target assets).

---

## 1. Strict Asset & Licensing Rules

1. **Zero Unauthorized Third-Party Images:**
   - **NEVER** download or hotlink Google Maps / Google Places photos, Zomato, Swiggy, District, EazyDiner, Justdial, or blog screenshots.
   - **NEVER** use AI-generated artwork or mismatched-branch CDN images.
2. **Permitted Sourcing Paths Only:**
   - **Path A (`source_type = 'vibora_curated'`):** Original photographs captured in person by the VIBORA field verifier on-site, with informal/verbal doorway permission when shooting inside the cafe, attributed cleanly (e.g., `VIBORA Editorial / <Photographer Name>`).
   - **Path B (`source_type = 'owner_verified'`):** High-resolution assets provided or explicitly cleared in writing (email/WhatsApp/DM screenshot archived) by the cafe owner/hospitality team, recording exact photographer/brand credit (`attribution_text`, `attribution_url`).
3. **Required Metadata Per Photo (`public.cafe_photos`):**
   - `cafe_id` (`slug` map), `source_type` (`vibora_curated` | `owner_verified`), `storage_path` (e.g. `bandra/<slug>/01-cover.jpg`), `caption`, `attribution_text`, `attribution_url` (source/credit URL if owner-provided, else `NULL`), `display_order` (`1` for cover, `2–4` for gallery), `is_cover` (`true` on exact `1` shot per cafe), `is_approved` (`true` only after licensing & branch review pass), plus offline record of `photographer`, `capture_date`, and `permission_status`.

---

## 2. Standard 4-Shot Capture Target Per Cafe

| Order | Shot Role | `is_cover` | Composition Notes (No Faces / Clean Natural Light) |
|---|---|---|---|
| **01** | **Exterior / Storefront Cover** | `true` | Landscape `16:9` or `4:3` shot showing cafe facade, entrance threshold, and legible venue name signage; avoids heavy parked cars blocking entrance. |
| **02** | **Interior Seating & Architecture** | `false` | Wide shot capturing table spacing, natural light, bar counter placement, and overall room scale. |
| **03** | **Coffee / Food Craft Close-Up** | `false` | Ordered coffee, pour-over, matcha, or bake/plate on cafe tableware (`never` delivery packaging). |
| **04** | **Ambience / Courtyard or Detail Shot** | `false` | Courtyard table, Modbar setup, artwork corner, or doorway greenery conveying neighbourhood character. |

---

## 3. Cafe-by-Cafe Photo Checklist & Explicit Exclusions

| Cafe (`slug`) | Approved Web Fallback Candidate (Needs Written Permission + Bandra Check) | Strictly Banned Assets (Do NOT Upload) | On-Site Original Shot List (`vibora_curated`) |
|---|---|---|---|
| **ARAKU Coffee Bandra** (`araku-coffee-bandra`) | Check written permission from `restaurant@arakuoriginals.com` for `Bandra_Cafe_2048x.jpg` (`/pages/locations`). | **`ChatGPT_Image_Sep_5_2026_01_56_02_PM.png`** (AI-generated web graphic); any Colaba/Indiranagar/Paris shots; Google Places images. | **01 Cover:** Pali Naka / Drego House storefront<br>**02:** Modbar & manual sensory brew bar<br>**03:** Araku pour-over / espresso + plate<br>**04:** Main seating room |
| **Subko Mini at Art & Charlie** (`art-and-charlie-bandra`) | `artandcharlie.com` `a_c_banner.png` or `subko.coffee` `art_and_charlie.png` **only** with written `team@artandcharlie.com` / `brand@subko.coffee` release. | Event-specific exhibition posters with third-party copyright; Mary Lodge or Byculla Subko photos; Google Places images. | **01 Cover:** `71A` red bungalow exterior (`New Red House`)<br>**02:** Subko Mini coffee counter window<br>**03:** Espresso / iced coffee cup at gallery gate/courtyard<br>**04:** Courtyard / porch context |
| **Veronica's Bandra** (`veronicas-bandra`) | Ranwar site images (`Veronica_s-Kashvi-Gidwani-_January-2023_-32.jpg`, `The_Big_Floyd...jpg`) **only** after `hello@veronicasbombay.com` confirms Ranwar depiction + photographer credit (`Kashvi Gidwani`). | **`VERO_LP_CAFE_MOCHA.jpg`** and any Lower Parel (`LP`) asset; Google Places images. | **01 Cover:** Waroda Rd storefront corner<br>**02:** Interior counter & tables<br>**03:** Coffee / matcha + sandwich/bake<br>**04:** Ranwar street-facing ambience |
| **Bombay Brioche** (`bombay-brioche-bandra`) | `pkb-catalog-s3.b-cdn.net` / `peekaboo.b-cdn.net` CDN photos **only** after `xquisehospitality@gmail.com` confirms 16th Road Bandra (not Versova) + grants license. | Any photo depicting **Versova (JP Road)** interior/exterior; aggregator food-delivery thumbnails. | **01 Cover:** `Shop 1, Simple Apartments` 16th Rd facade<br>**02:** Pastry counter & indoor seating<br>**03:** Matcha / coffee & brioche/brunch plate<br>**04:** Sidewalk / window seating view |
| **Subko Mary Lodge** (`subko-mary-lodge-bandra`) | `subko.coffee` `mlb-1-min.png` **only** with written permission from `brand@subko.coffee`. | Generic Byculla/Bengaluru/Art & Charlie Subko photos; Google Maps photos. | **01 Cover:** `Mary Lodge 21A` Chapel Rd facade<br>**02:** Heritage interior / roastery & bakehouse counter<br>**03:** Coffee + bakehouse item<br>**04:** Courtyard seating ambience |

---

## 4. Field Photo Permission & Attribution Log

| `cafe_slug` | Filename / Proposed `storage_path` | Shot Type (`Cover` / `Interior` / `Food` / `Ambience`) | `source_type` | Photographer Name | Permission Status (`Granted Written` / `Original VIBORA` / `Pending`) | Venue Approver Name & Contact | Date | `attribution_text` |
|---|---|---|---|---|---|---|---|---|
| `veronicas-bandra` | `bandra/veronicas-bandra/01-cover.jpg` | | | | | | | |
| `subko-mary-lodge-bandra` | `bandra/subko-mary-lodge-bandra/01-cover.jpg` | | | | | | | |
| `art-and-charlie-bandra` | `bandra/art-and-charlie-bandra/01-cover.jpg` | | | | | | | |
| `araku-coffee-bandra` | `bandra/araku-coffee-bandra/01-cover.jpg` | | | | | | | |
| `bombay-brioche-bandra` | `bandra/bombay-brioche-bandra/01-cover.jpg` | | | | | | | |
