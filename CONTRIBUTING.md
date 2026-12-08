# Contributing to VIBORA

Thank you for helping improve **VIBORA** — Mumbai's station-led cafe discovery platform.

## Ground Rules & Data Integrity

1. **Zero Fabricated Venue Data:** Never invent GPS coordinates, menu prices, opening hours, budgets, or facilities. Unknown values stay `NULL` and display honest `"pending verification"` UI states.
2. **Station-Based Model:** Mumbai stations (`public.stations`) remain independent entities — do not reintroduce railway-line UI groupings.
3. **Photo & Source Compliance:**
   - Never store permanent Google Places photos or reviews.
   - Curated cafe images must live in `cafe-photos` Supabase Storage (`vibora_curated` or written `owner_verified` permission) and remain `is_approved = false` until reviewed.
4. **Never Commit Secrets:** Keep real `config/env.json`, `.env*`, `supabase/.temp/`, and keystores strictly untracked.

---

## Development Setup

```bash
git clone https://github.com/Codebyalm4z/vibora.git
cd vibora
flutter pub get
```

Run in Demo Preview mode or copy `config/env.example.json` to `config/env.json` with your `SUPABASE_URL` and public `SUPABASE_ANON_KEY`:

```bash
flutter run --dart-define-from-file=config/env.json
```

---

## Pre-PR Verification Checklist

Run these checks locally before opening a pull request:

```bash
flutter analyze
flutter test
python supabase/import/validate_bandra_import.py
```

When modifying SQL migrations or import scripts:
- Keep updates transactional (`BEGIN; ... COMMIT;`) with explicit precondition and postcondition guards.
- Verify RLS boundaries (`anon`, `authenticated`, `public.is_admin()`) remain intact.
