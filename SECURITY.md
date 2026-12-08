# Security Policy

## Reporting a Vulnerability

If you discover a security issue in VIBORA (including RLS gaps, exposed credentials, authentication bypasses, or storage misconfigurations), **please do not open a public GitHub issue**.

Instead, report it privately via GitHub Security Advisories (`Security -> Advisories -> Report a vulnerability`) or by contacting the maintainer (`Codebyalm4z`) directly with:
- A concise description of the issue and affected component/file.
- Steps to reproduce without accessing third-party user data.
- Suggested remediation if available.

---

## Credential & Data Boundaries

VIBORA enforces strict client/server separation:

1. **Client Configuration (`config/env.json`):**
   - Only `SUPABASE_URL` and the public `SUPABASE_ANON_KEY` belong in Flutter client configuration (`lib/app/config/app_env.dart`).
   - **Never** bundle, commit, or pass `service_role` keys, PostgreSQL connection strings, database passwords, or signing keystores into repository files.
2. **Database & Storage Enforcement:**
   - All `14` application tables enforce Row-Level Security (`supabase/migrations/20261207000005_enable_rls_policies.sql`).
   - Profile role escalation (`protect_profile_role()`), review immutability (`protect_review_immutability()`), and curated/community photo approval (`enforce_cafe_photo_moderation()`) are enforced by database triggers (`20261207000007_security_and_integrity_patch.sql`).
   - Internal venue source identifiers (`cafe_sources.google_place_id`) are isolated to admins and never granted to `anon` or standard `authenticated` roles.
