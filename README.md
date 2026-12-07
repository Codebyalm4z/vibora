# VIBORA

**VIBORA** is a station-based cafe discovery platform starting in **Mumbai, India**.

## Milestone 0 — Engineering Foundation

This milestone establishes the clean architecture, design tokens, bundled typography, environment configuration, and platform scaffolding before building UI screens or connecting live data.

### Architecture (Feature-First Clean Architecture)

```text
lib/
  app/          # App entry, environment config, GoRouter, VIBORA theme tokens
  core/         # Constants, typed exceptions, responsive breakpoints, location, Supabase bootstrap
  features/     # Feature modules (home, explore, cafes, moods, map, saved, auth)
assets/
  fonts/        # Bundled Playfair Display & Inter font files
  images/       # Static visual assets
  data/         # Static local data assets (if needed)
config/         # Environment templates (env.example.json)
supabase/       # Database migrations (with RLS), seeds, edge functions
test/           # Unit, widget, and integration tests
```

### Product & Data Rules

- **Station-based discovery**: Explore operates on individual Mumbai railway stations (e.g., Bandra, Andheri, Dadar, Churchgate, Khar Road, Lower Parel, Powai, Fort, CSMT).
- **No railway line grouping**: Stations are never grouped into Western, Central, or Harbour line categories. `Station` is an independent database entity (`public.stations`).
- **No synthetic data**: Never generate fake distances, GPS coordinates, or cafe listings.

### Design Tokens

- **Warm Ivory**: `#FAF8F3`
- **Soft Cream**: `#F1EDE4`
- **White**: `#FFFFFF`
- **Warm Beige**: `#E8E1D6`
- **Coffee Brown**: `#795548`
- **Sage Green**: `#A8B5A0`
- **Deep Charcoal**: `#292824`
- **Typography**: Bundled `PlayfairDisplay` & `Inter` (no runtime font downloads).

### Environment & Security Setup

1. Copy `config/env.example.json` to `config/env.json` (which is gitignored).
2. Fill in your `SUPABASE_URL` and public `SUPABASE_ANON_KEY`.
3. **Never** place a Supabase `service_role` key or private secret in Flutter client files or `config/env.json`.
4. Run the app with:

```bash
flutter run --dart-define-from-file=config/env.json
```

### Verification Commands

```bash
flutter pub get
dart format .
flutter analyze
flutter test
flutter build windows
flutter build web
```
