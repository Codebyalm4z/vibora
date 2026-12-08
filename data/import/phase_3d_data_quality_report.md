# VIBORA — Phase 3D: Post-Commit Data Quality Audit Report

**Audit Date:** 2026-12-08  
**Audited Inputs:** [phase_3c_official_enrichment.sql](file:///c:/Dev/Vibora/data/import/phase_3c_official_enrichment.sql), [phase_3c_sql_review.md](file:///c:/Dev/Vibora/data/import/phase_3c_sql_review.md), [phase_3b_enrichment_matrix.md](file:///c:/Dev/Vibora/data/import/phase_3b_enrichment_matrix.md), [bandra_phase_3_enrichment_report.md](file:///c:/Dev/Vibora/data/import/bandra_phase_3_enrichment_report.md)  
**Deliverable SQL:** [phase_3d_data_quality_audit.sql](file:///c:/Dev/Vibora/data/import/phase_3d_data_quality_audit.sql) *(strictly read-only `SELECT` queries; not executed against Supabase).*

---

## 1. Confirmed Findings (Verified Directly in Project & SQL Source Files)

### A. Portfolio Advisory Coverage (`public.cafes.things_to_know`)
- **Total strings staged across 5 Bandra cafes:** **11** unique advisory entries:
  - `veronicas-bandra`: `3` strings
  - `araku-coffee-bandra`: `2` strings
  - `art-and-charlie-bandra`: `2` strings
  - `bombay-brioche-bandra`: `3` strings
  - `subko-mary-lodge-bandra`: `1` string
- **Duplicate check:** **0 duplicates** (`unnest(...) with ordinality` + `group by elem` deduplicates intra-array and re-run inserts, and `c.things_to_know is distinct from m.merged_notes` skips redundant updates).
- **7-bit ASCII clean strings:** **8 / 11** advisory strings contain strictly ASCII characters (`ord <= 127`) and carry zero UTF-8/CP1252 encoding risk:
  - `veronicas-bandra` note #1
  - `araku-coffee-bandra` notes #1, #2 (`India''s` uses standard ASCII apostrophe)
  - `art-and-charlie-bandra` note #1
  - `bombay-brioche-bandra` notes #1, #2, #3
  - `subko-mary-lodge-bandra` note #1
- **Non-ASCII strings present in source file:** **3 / 11** advisory strings (lines `83`, `84`, and `98` of `phase_3c_official_enrichment.sql`, stored as valid UTF-8 **without** a UTF-8 BOM and **without** `SET client_encoding = 'UTF8';`) contain **6** typographic dashes (`5`× `U+2013` en-dash `–`, `1`× `U+2014` em-dash `—`).

### B. `cafe_sources` Provenance (`art-and-charlie-bandra`)
- Confirmed Phase 3C SQL inserts `https://www.subko.coffee/pages/locations` (`source_type = 'official_website'`, `google_place_id = NULL`, `attribution_required = false`) using `WHERE NOT EXISTS` so it does not duplicate the existing `https://artandcharlie.com/contact/` row (`expected total = 2 official_website rows`).

### C. Cafe Flags & Phase 2B Location/Station Integrity
- Confirmed all 5 cafes are gated with `is_active = true`, `is_published = false`, and `is_verified = false`; Phase 3C performs zero updates on `location`, `cafe_station_links`, `cafe_menus`, `cafe_facilities`, `cafe_photos`, `budget_bracket`, `price_level`, or `editorial_summary` / `description`.
- Therefore, Phase 2B data (`veronicas-bandra` at `19.0541125, 72.8267344`, `araku-coffee-bandra` at `19.063621, 72.8294407` with `bandra` primary + `khar-road` secondary links, and `NULL` coordinates for the remaining 3 venues) cannot be altered by Phase 3C.

---

## 2. Suspected Encoding Issues (Windows Client-Encoding Mojibake — Requires Live `SELECT` Verification)

> **Root Mechanism (Suspected if executed from Windows `psql` without `PGCLIENTENCODING=UTF8`):**  
> [phase_3c_official_enrichment.sql](file:///c:/Dev/Vibora/data/import/phase_3c_official_enrichment.sql) is encoded in UTF-8 without BOM and does not issue `\encoding UTF8` or `SET client_encoding = 'UTF8';`. On Windows PowerShell/cmd where PostgreSQL `psql` inherits `WIN1252` (`CP1252`) or OEM `CP437` locale encoding by default, PostgreSQL interprets the multi-byte UTF-8 en-dash (`E2 80 93`) and em-dash (`E2 80 94`) bytes as separate CP1252 characters and converts them into UTF-8 **mojibake** inside the database (`â€“`, `â€”`).  
> Because this audit is read-only without a live DB connection, live database corruption is **suspected** until verified by running Query 2 of [phase_3d_data_quality_audit.sql](file:///c:/Dev/Vibora/data/import/phase_3d_data_quality_audit.sql).

### Exact Affected Strings, Suspected Garbled Forms & Corrected Text

| Cafe Slug | Note # | Source Line | Non-ASCII Chars | Suspected Garbled Text (if CP1252 misdecoded) | Expected Clean Text (UTF-8) | Recommended ASCII-Safe Alternative |
|---|---|---|---|---|---|---|
| `veronicas-bandra` | `2` | L83 | 2× `U+2013` (`–`) | `'Closed 11:00 AMâ€“12:00 PM and 3:30 PMâ€“5:00 PM on Fridays, Saturdays, and Sundays.'` | `'Closed 11:00 AM–12:00 PM and 3:30 PM–5:00 PM on Fridays, Saturdays, and Sundays.'` | `'Closed 11:00 AM - 12:00 PM and 3:30 PM - 5:00 PM on Fridays, Saturdays, and Sundays.'` |
| `veronicas-bandra` | `3` | L84 | 1× `U+2013` (`–`) | `'Evening dinner service (5:00 PMâ€“11:00 PM) runs till stocks last.'` | `'Evening dinner service (5:00 PM–11:00 PM) runs till stocks last.'` | `'Evening dinner service (5:00 PM - 11:00 PM) runs till stocks last.'` |
| `art-and-charlie-bandra` | `2` | L98 | 2× `U+2013` (`–`), 1× `U+2014` (`—`) | `'Official gallery hours (11:00 AMâ€“8:00 PM) and Subko counter hours (9:30 AMâ€“6:30 PM daily) conflict on days/times â€” confirm Monday/Tuesday availability before visiting.'` | `'Official gallery hours (11:00 AM–8:00 PM) and Subko counter hours (9:30 AM–6:30 PM daily) conflict on days/times — confirm Monday/Tuesday availability before visiting.'` | `'Official gallery hours (11:00 AM - 8:00 PM) and Subko counter hours (9:30 AM - 6:30 PM daily) conflict on days/times - confirm Monday/Tuesday availability before visiting.'` |

*(Note: If run under OEM console encoding `CP437`/`CP850` instead of `CP1252`, `–` / `—` may appear as `ÔÇô` / `ÔÇö` or `ΓÇô` / `ΓÇö`, which Query 2 also flags via `~ '(â€|â€“|â€”|â€™|Ã|Â|ÔÇ|ΓÇ)'`.)*

---

## 3. How to Confirm Live Database State (Read-Only)

Run [phase_3d_data_quality_audit.sql](file:///c:/Dev/Vibora/data/import/phase_3d_data_quality_audit.sql) with UTF-8 client encoding enabled so display matches true stored UTF-8 bytes:

```powershell
$env:PGCLIENTENCODING = "UTF8"
psql $env:SUPABASE_DB_URL -f data/import/phase_3d_data_quality_audit.sql
```

### How to Interpret Query 2 & Query 6 Output
- **If `suspected_mojibake = false`** and `utf8_hex` shows `e28093` (`–`) / `e28094` (`—`): the database stored clean UTF-8 without corruption (no remediation needed).
- **If `suspected_mojibake = true`** (or `utf8_hex` contains `c3a2e282ace2809c` / `c3a2e282ace2809d`): Windows `psql` inserted mojibake `â€“` / `â€”` into those 3 strings on `veronicas-bandra` and `art-and-charlie-bandra`. In that case, schedule a clean **Phase 3E** targeted repair replacing only those 3 garbled strings with clean UTF-8 (`PGCLIENTENCODING=UTF8`) or 7-bit ASCII (` - `) while leaving the other `8` strings untouched.
- **Process prevention for all future SQL runs on Windows:** Always set `$env:PGCLIENTENCODING = "UTF8"` before calling `psql`, and prefer plain 7-bit ASCII hyphens (`-`) in future enrichment copy where punctuation consistency is identical.
