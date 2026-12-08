# VIBORA

[![License: MIT](https://img.shields.io/badge/License-MIT-702638.svg)](LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-3.50+-02569B.svg?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-%5E3.14.2-0175C2.svg?logo=dart&logoColor=white)](https://dart.dev)
[![Supabase](https://img.shields.io/badge/Supabase-PostGIS%20%26%20RLS-3ECF8E.svg?logo=supabase&logoColor=white)](supabase/README.md)

> **Discover Mumbai's hidden cafes, explore neighbourhoods, menus, and cafe experiences.**

**VIBORA** is a Flutter and Supabase cafe discovery platform built for the **Mumbai Metropolitan Region (MMR)** (`Mumbai`, `Thane`, `Navi Mumbai`, `Palghar`, `Raigad`). Instead of generic directory lists, VIBORA connects independent roasteries, neighbourhood cafes, bakeries, and all-day venues to Mumbai's railway stations, curated neighbourhood dossiers, honest venue metadata, and PostGIS nearby discovery.

---

## Key Capabilities

- **Station-Led Discovery:** Explore **43 MMR railway stations** and **16 curated neighbourhood dossiers** (`public.stations`, `public.neighbourhoods`), with multi-station links per venue (`public.cafe_station_links`).
- **Editorial Magazine & Collections:** Browse **20 curated discovery collections**, featured spots, natural-language search (`SearchIntentParser`), and station-specific feeds.
- **PostGIS Nearby Discovery (`find_nearby_cafes`):** Radius-based discovery in `NearbyDiscoveryScreen` powered by PostGIS `geography(Point, 4326)` (`ST_DWithin` / `ST_Distance`), distance/rating sorting, optional station/collection/budget filters, approved cover-photo hydration, and graceful manual station fallback when GPS permission is denied.
- **Honest Verification & Fallbacks (Zero Fabricated Data):**
  - Unverified or null `budget_bracket` values render honest `"Pricing pending"` / `"Pricing pending verification"` states and stay excluded from budget filters rather than assuming prices.
  - Unverified menus stay deactivated (`cafe_menus.is_active = false`) behind honest pending notices rather than showing unconfirmed items under verified highlights.
  - Only `is_approved = true` photographs on published cafes (`cafe_photos`, sorted by `is_cover` then `display_order`) are surfaced via public `cafe-photos` Storage URLs; missing or pending galleries degrade cleanly to architectural editorial plates (`EditorialPhotoFrame`).
  - Zero permanent Google Places photo or review warehousing (`public_cafe_attributions` isolates internal provenance metadata).
- **Accounts & Cloud Bookmarks:** Supabase authentication (email signup, login, password reset, profile updates) with automatic guest-to-user bookmark migration into `public.saved_cafes`.

---

## Tech Stack

| Layer | Technology |
|---|---|
| **Mobile / Web / Desktop App** | Flutter, Dart (`^3.14.2`), `flutter_riverpod`, `go_router`, `cached_network_image`, `geolocator` |
| **Design & Typography** | Bundled fonts (`DMSerifDisplay`, `CormorantGaramond`, `PlusJakartaSans`, `PlayfairDisplay`, `Inter`) |
| **Backend & Geospatial DB** | Supabase PostgreSQL, PostGIS, `pg_trgm`, `pgcrypto`, Row-Level Security (RLS) across `14` tables |
| **Media Storage** | Supabase Storage (`cafe-photos` bucket) with trigger- and RLS-enforced photo moderation |
| **Data & QA Tooling** | SQL/CSV import & parity scripts ([supabase/import/](supabase/import/)), Python static validators, Flutter unit & widget test suite |

---

## Repository Structure

```text
.
├── assets/
│   └── fonts/                  # Bundled typography assets (offline-ready)
├── config/
│   └── env.example.json        # Public client env template (copy locally to config/env.json)
├── data/
│   └── import/                 # Bandra portfolio CSVs, verification checklists, & guarded SQL scripts
├── lib/
│   ├── app/                    # App bootstrap, AppEnv config, GoRouter routes, theme tokens
│   ├── core/                   # Reusable cards, editorial frames, error mapping, location, demo mode
│   └── features/
│       ├── auth/               # Login, signup, password recovery, profile
│       ├── cafes/              # Cafe domain entities, Supabase repository, cafe details UI
│       ├── community/          # Reviews & community contribution models
│       ├── explore/            # Explore, Search, Collections, Station & Neighbourhood screens
│       ├── home/               # Magazine home screen
│       ├── map/                # PostGIS Nearby Discovery provider & UI
│       ├── moods/              # Mood-led browsing
│       └── saved/              # Bookmarks & guest-to-cloud sync
├── supabase/
│   ├── migrations/             # Ordered schema, RLS, PostGIS RPC, security patch & grant migrations
│   ├── seed/                   # Stations (43), discovery collections (20), & neighbourhood dossiers (16)
│   └── import/                 # Idempotent import SQL + CSV integrity validator
└── test/
    ├── unit/                   # Repository, mapper, auth/sync, env, error-redaction tests
    └── widget/                 # App, discovery, filter, details, and error recovery widget tests
```

---

## Getting Started (Local Development)

### 1. Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) compatible with Dart `^3.14.2`
- *(Optional for live backend mode)* A [Supabase](https://supabase.com/) project with the migrations in [supabase/migrations/](supabase/migrations/) applied

### 2. Clone & Install Dependencies

```bash
git clone https://github.com/Codebyalm4z/vibora.git
cd vibora
flutter pub get
```

### 3. Configure Environment Variables (Optional)

VIBORA supports two modes out of the box:
- **Demo Preview Mode:** Run `flutter run` with placeholder/unset credentials to explore safely with local demo fixtures (`isDemoPreview = true`).
- **Live Supabase Mode:**
  1. Copy the template config file:
     ```bash
     cp config/env.example.json config/env.json
     ```
  2. Add your `SUPABASE_URL` and **public** `SUPABASE_ANON_KEY` inside `config/env.json` *(gitignored)*.
  3. Launch with compile-time defines:
     ```bash
     flutter run --dart-define-from-file=config/env.json
     ```

> **Security Note:** Never put a Supabase `service_role` key, database password, or private API secret into `config/env.json` or any Flutter source file.

---

## Database Setup & Data Pipeline

All database SQL, RLS policies, PostGIS functions, and seed scripts live under [supabase/](supabase/):

- See [supabase/README.md](supabase/README.md) for full schema relationships, RLS summary, migration order (`20261207000001` through `20261208000008`), seed files (`001`–`003`), and post-apply smoke tests.
- See [data/import/README.md](data/import/README.md) for guarded data enrichment, location verification, photo storage policy setup, and CSV validation scripts (`python supabase/import/validate_bandra_import.py`).

---

## Verification & Tests

Run static analysis and the full unit + widget test suite (`63` tests):

```bash
flutter analyze
flutter test
```

Format and build checks:

```bash
dart format .
flutter build web
flutter build windows
```

---

## Contributing, Security & License

- **Contributing:** Read [CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request.
- **Security:** See [SECURITY.md](SECURITY.md) for responsible disclosure and credential boundaries.
- **License:** Distributed under the **MIT License** — see [LICENSE](LICENSE) for full text.
