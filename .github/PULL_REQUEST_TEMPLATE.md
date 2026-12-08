## Summary

<!-- Briefly describe what changed and why. -->

## Type of Change

- [ ] Bug fix
- [ ] Feature / UI enhancement
- [ ] Database migration / SQL / Data enrichment
- [ ] Documentation / Tests

## Verification Checklist

- [ ] `flutter analyze` passes with zero issues
- [ ] `flutter test` passes (`63+` unit & widget tests)
- [ ] *(If touching import CSVs/SQL)* `python supabase/import/validate_bandra_import.py` passes
- [ ] Verified no `.env*`, `config/env.json`, `service_role` keys, or private credentials are included
- [ ] Preserved honest pending fallbacks (no invented prices, hours, or coordinates)
