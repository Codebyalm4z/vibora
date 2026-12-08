# VIBORA — Phase 4I: WGS-84 Customer-Entrance GPS Capture Instructions

**Standard:** **WGS-84** decimal degrees (`EPSG:4326`), `>= 6–7` decimal places (`19.0xxxxx, 72.8xxxxx`).  
**PostGIS Reminder:** PostgreSQL stores `ST_MakePoint(longitude, latitude)` (`lon` first, `lat` second), whereas mobile GPS displays **`latitude, longitude`**. Always label both clearly on field sheets.

---

## 1. Where to Stand (Entrance Threshold Rule)

1. Stand on the **public sidewalk, lane threshold, or external pedestrian gate directly outside the cafe's primary customer entrance** (within `1–2 m` of the door/gate threshold).
2. **NEVER capture from:**
   - Inside deep multi-storey concrete rooms (multi-path drift).
   - Across the street, inside a moving rickshaw/cab, or at the nearest main-road junction.
   - Neighbourhood centroids (e.g. Pali Village road junction `19.0645141, 72.8305053`), road centerlines (`19.0529149, 72.8287210`), or whole apartment building centers when a specific ground-floor shop door exists.

---

## 2. Multi-Reading Capture Protocol (`>= 3` Readings Per Entrance)

1. Enable **High-Accuracy Location / GNSS** on smartphone (clear sky view above doorstep where possible; step out `1–2 m` from overhanging awnings while staying directly in front of the door).
2. Wait **`20–30 seconds`** for the horizontal GPS error radius (`+/- m`) to settle before recording **Reading 1**.
3. Walk `8–10 m` down the lane, return to the **exact same doorway**, wait `20 seconds`, and record **Reading 2**.
4. Wait another `20–30 seconds` (or step out and back) to capture **Reading 3**.
5. For every reading log: `Latitude`, `Longitude`, and **`Accuracy (m)`**.
6. Compute the **median / mean** only of readings meeting `accuracy <= 10 m`:
   - If the `3` readings cluster within `<= 10 m` spread and accuracy is `<= 8–10 m`, mark coordinate candidate **Field Verified**.
   - If narrow heritage lanes (`Ranwar`, `Chapel Road`, `Pali Village`) cause accuracy `> 15 m` or spread `> 20 m`, capture **Reading 4–5** or flag as **`unverified`** for follow-up — **do not invent or force a coordinate**.
7. Cross-check the averaged point visually on satellite/street tiles: confirm the pin sits directly on the doorway side of the street/lane (e.g. not across Waroda/Chapel/16th Road or inside an adjacent plot).
8. Take **1 timestamped doorway reference photo** showing signage/door number (`21A`, `71A`, `Shop 1`) from the exact capture spot.

---

## 3. Per-Cafe Coordinate Rules & Thresholds

| Cafe (`slug`) | Current Status | Existing / Reference Pin (WGS-84) | Field Capture Action |
|---|---|---|---|
| **Veronica's Bandra** (`veronicas-bandra`) | **`verified`** *(In DB)* | `19.0541125, 72.8267344` (`Plus Code 7JFJ3R3G+JMX`) | **Preserve unchanged.** Optional spot-check only; do not propose edit unless verified offset `> 15 m`. |
| **ARAKU Coffee Bandra** (`araku-coffee-bandra`) | **`verified`** *(In DB)* | `19.063621, 72.8294407` (`arakucoffee.in` official pin) | **Preserve unless offset `> 15 m`.** Capture 1 doorstep spot-check reading + verify Pali Naka entrance orientation & street plaque. |
| **Bombay Brioche** (`bombay-brioche-bandra`) | **`building-level only`** *(DB `location = NULL`)* | `19.0650863, 72.8311296` (`Simple Apartments` ArcGIS pin; JSON-LD `19.06, 72.836` rejected) | **MANDATORY `>= 3` readings** directly outside **`Shop 1` customer door**. Record exact offset/direction from building pin `19.0650863, 72.8311296`. |
| **Subko Mary Lodge** (`subko-mary-lodge-bandra`) | **`unverified`** *(DB `location = NULL`)* | *None* (`Chapel Rd` centerline rejected) | **MANDATORY `>= 3` readings** directly outside **`Mary Lodge 21A` customer pedestrian gate** on Chapel Road. |
| **Subko Mini at Art & Charlie** (`art-and-charlie-bandra`) | **`building-level only`** *(DB `location = NULL`)* | `19.063395928065972, 72.83001053743197` (`div#map_basic`) & `19.0632134, 72.8299408` (Place pin, `21.6 m` apart) | **MANDATORY `>= 3` readings** at **`New Red House (71A Pali Village)` pedestrian entrance gate** used by Subko Mini customers; document whether hatch is at gate or courtyard interior. |

---

## 4. When to Keep Coordinates Marked `unverified`

Keep `location = NULL` (status `unverified`) if **any** of the following occur:
- Reported GPS horizontal accuracy cannot stabilize below `15 m`.
- Readings disagree by `> 20 m` across repeat triggers and satellite imagery cannot resolve the exact door.
- Entrance gate is inaccessible, under renovation, or unclear which street door serves cafe customers.
