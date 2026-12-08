-- VIBORA — Phase 4K: Live Supabase Photo Storage & Cafe Photos Audit
--
-- Purpose (READ-ONLY inspection of the live Supabase database):
--   1. Inspect Supabase Storage bucket `cafe-photos` (existence, public flag,
--      file size limit, allowed MIME types) plus full bucket inventory.
--   2. Inspect live `pg_policies` on `storage.objects` across SELECT, INSERT,
--      UPDATE, DELETE, and ALL commands with exact allowed roles & expressions.
--   3. Inspect `public.cafe_photos` columns, types, constraints, indexes,
--      grants, RLS policies, and trigger/function definitions (including moderation).
--   4. Audit existing `public.cafe_photos` data (global + 5 Bandra cafes,
--      approved/unapproved/cover counts, duplicate storage_path, multi-cover checks).
--   5. Confirm all 5 target Bandra cafes remain active, unpublished, and unverified.
--
-- Safety guarantee:
--   - Contains ONLY read-only SELECT queries (no writes, no DDL, no SET ROLE).
--   - Safe to execute against live Supabase via PostgreSQL 19 `psql`.

-- ============================================================================
-- 1. SUPABASE STORAGE BUCKET INSPECTION (`storage.buckets`)
-- ============================================================================

-- Query 1A: Exact status of the `cafe-photos` bucket (returns summary flags
-- even if `cafe-photos` does not exist yet).
select
  exists (
    select 1
    from storage.buckets b
    where b.id = 'cafe-photos' or b.name = 'cafe-photos'
  ) as cafe_photos_bucket_exists,
  b.id,
  b.name,
  b.public as is_public,
  b.file_size_limit as file_size_limit_bytes,
  round((b.file_size_limit / 1048576.0)::numeric, 2) as file_size_limit_mib,
  b.allowed_mime_types,
  b.created_at,
  b.updated_at
from (select 1) as probe
left join storage.buckets b
  on b.id = 'cafe-photos' or b.name = 'cafe-photos';

-- Query 1B: Full live bucket inventory in `storage.buckets` (verifies naming
-- alongside `avatars` or any alternate photo buckets).
select
  b.id,
  b.name,
  b.public as is_public,
  b.file_size_limit as file_size_limit_bytes,
  b.allowed_mime_types,
  b.created_at
from storage.buckets b
order by b.id;

-- ============================================================================
-- 2. SUPABASE STORAGE POLICIES (`storage.objects`)
-- ============================================================================

-- Query 2A: RLS enabled check on `storage.objects` and `storage.buckets`.
select
  t.schemaname,
  t.tablename,
  t.rowsecurity as rls_enabled
from pg_tables t
where t.schemaname = 'storage'
  and t.tablename in ('buckets', 'objects')
order by t.tablename;

-- Query 2B: All `pg_policies` entries on `storage.objects` reporting command,
-- allowed roles, USING qualifier, and WITH CHECK expression.
select
  p.policyname,
  p.permissive,
  p.cmd as command,
  p.roles,
  (
    coalesce(p.policyname, '') || ' ' ||
    coalesce(p.qual, '') || ' ' ||
    coalesce(p.with_check, '')
  ) ~* 'cafe[-_]?photos' as references_cafe_photos,
  p.qual as using_expression,
  p.with_check as with_check_expression
from pg_policies p
where p.schemaname = 'storage'
  and p.tablename = 'objects'
order by
  (
    (
      coalesce(p.policyname, '') || ' ' ||
      coalesce(p.qual, '') || ' ' ||
      coalesce(p.with_check, '')
    ) ~* 'cafe[-_]?photos'
  ) desc,
  p.cmd,
  p.policyname;

-- Query 2C: Operation-level permission summary across `storage.objects` policies
-- referencing `cafe-photos` (`SELECT`, `INSERT`, `UPDATE`, `DELETE`, `ALL`).
with ops(command) as (
  values ('SELECT'), ('INSERT'), ('UPDATE'), ('DELETE'), ('ALL')
),
cafe_policies as (
  select
    p.cmd,
    p.roles,
    p.policyname
  from pg_policies p
  where p.schemaname = 'storage'
    and p.tablename = 'objects'
    and (
      coalesce(p.policyname, '') || ' ' ||
      coalesce(p.qual, '') || ' ' ||
      coalesce(p.with_check, '')
    ) ~* 'cafe[-_]?photos'
)
select
  o.command,
  count(cp.policyname) as policy_count,
  coalesce(
    array_agg(distinct r::text) filter (where r is not null),
    '{}'::text[]
  ) as permitted_roles,
  coalesce(
    array_agg(cp.policyname order by cp.policyname) filter (where cp.policyname is not null),
    '{}'::text[]
  ) as matching_policies
from ops o
left join cafe_policies cp on cp.cmd = o.command
left join lateral unnest(cp.roles) as r on true
group by o.command
order by array_position(array['SELECT', 'INSERT', 'UPDATE', 'DELETE', 'ALL'], o.command);

-- ============================================================================
-- 3. `public.cafe_photos` SCHEMA, CONSTRAINTS, INDEXES, GRANTS & TRIGGERS
-- ============================================================================

-- Query 3A: Exact live column definitions and defaults on `public.cafe_photos`.
select
  c.ordinal_position,
  c.column_name,
  c.data_type,
  c.udt_name,
  c.is_nullable,
  c.column_default
from information_schema.columns c
where c.table_schema = 'public'
  and c.table_name = 'cafe_photos'
order by c.ordinal_position;

-- Query 3B: Primary key, foreign keys, UNIQUE, and CHECK constraints on `public.cafe_photos`.
select
  con.conname as constraint_name,
  con.contype as constraint_type_code,
  case con.contype
    when 'p' then 'PRIMARY KEY'
    when 'f' then 'FOREIGN KEY'
    when 'u' then 'UNIQUE'
    when 'c' then 'CHECK'
    else con.contype::text
  end as constraint_kind,
  pg_get_constraintdef(con.oid) as definition
from pg_constraint con
where con.conrelid = 'public.cafe_photos'::regclass
order by con.contype, con.conname;

-- Query 3C: Indexes on `public.cafe_photos`.
select
  i.indexname,
  i.indexdef
from pg_indexes i
where i.schemaname = 'public'
  and i.tablename = 'cafe_photos'
order by i.indexname;

-- Query 3D: Live table privileges (`anon` / `authenticated`) and RLS policies on `public.cafe_photos`.
select
  g.grantee,
  g.privilege_type,
  g.is_grantable
from information_schema.role_table_grants g
where g.table_schema = 'public'
  and g.table_name = 'cafe_photos'
order by g.grantee, g.privilege_type;

select
  p.policyname,
  p.permissive,
  p.cmd as command,
  p.roles,
  p.qual as using_expression,
  p.with_check as with_check_expression
from pg_policies p
where p.schemaname = 'public'
  and p.tablename = 'cafe_photos'
order by p.cmd, p.policyname;

-- Query 3E: Triggers and exact trigger function definitions on `public.cafe_photos`
-- (verifies `trg_cafe_photos_moderation` -> `enforce_cafe_photo_moderation()`).
select
  t.tgname as trigger_name,
  case t.tgenabled
    when 'O' then 'ENABLED'
    when 'D' then 'DISABLED'
    when 'R' then 'REPLICA'
    when 'A' then 'ALWAYS'
    else t.tgenabled::text
  end as trigger_state,
  n.nspname || '.' || proc.proname as function_name,
  pg_get_triggerdef(t.oid) as trigger_definition,
  pg_get_functiondef(proc.oid) as function_definition
from pg_trigger t
join pg_proc proc on proc.oid = t.tgfoid
join pg_namespace n on n.oid = proc.pronamespace
where t.tgrelid = 'public.cafe_photos'::regclass
  and not t.tgisinternal
order by t.tgname;

-- ============================================================================
-- 4. EXISTING `public.cafe_photos` DATA AUDIT (GLOBAL & FIVE BANDRA CAFES)
-- ============================================================================

-- Query 4A: Portfolio-wide `public.cafe_photos` row summary.
select
  count(*) as total_cafe_photos_rows,
  count(*) filter (where cp.is_approved = true) as approved_rows,
  count(*) filter (where cp.is_approved = false) as unapproved_rows,
  count(*) filter (where cp.is_cover = true) as cover_rows,
  count(*) filter (where cp.is_cover = true and cp.is_approved = true) as approved_cover_rows,
  count(*) filter (where cp.source_type = 'vibora_curated') as vibora_curated_rows,
  count(*) filter (where cp.source_type = 'owner_verified') as owner_verified_rows,
  count(*) filter (where cp.source_type = 'community_upload') as community_upload_rows
from public.cafe_photos cp;

-- Query 4B: Photo counts per Bandra target cafe (`0`-row cafes still appear).
select
  c.slug as cafe_slug,
  count(cp.id) as total_photos,
  count(cp.id) filter (where cp.is_approved = true) as approved_photos,
  count(cp.id) filter (where cp.is_approved = false) as unapproved_photos,
  count(cp.id) filter (where cp.is_cover = true) as cover_photos,
  count(cp.id) filter (where cp.is_cover = true and cp.is_approved = true) as approved_cover_photos
from public.cafes c
left join public.cafe_photos cp on cp.cafe_id = c.id
where c.slug in (
  'araku-coffee-bandra',
  'art-and-charlie-bandra',
  'bombay-brioche-bandra',
  'subko-mary-lodge-bandra',
  'veronicas-bandra'
)
group by c.id, c.slug
order by c.slug;

-- Query 4C: Itemized existing photo rows for the 5 Bandra cafes (0 rows if empty).
select
  c.slug as cafe_slug,
  cp.id as photo_id,
  cp.source_type,
  cp.storage_path,
  cp.is_cover,
  cp.is_approved,
  cp.display_order,
  cp.attribution_text,
  cp.attribution_url,
  cp.created_at
from public.cafe_photos cp
join public.cafes c on c.id = cp.cafe_id
where c.slug in (
  'araku-coffee-bandra',
  'art-and-charlie-bandra',
  'bombay-brioche-bandra',
  'subko-mary-lodge-bandra',
  'veronicas-bandra'
)
order by c.slug, cp.is_cover desc, cp.display_order, cp.created_at;

-- Query 4D: Duplicate `storage_path` check across `public.cafe_photos`
-- (Expected: 0 rows).
select
  cp.cafe_id,
  lower(trim(cp.storage_path)) as normalized_storage_path,
  count(*) as duplicate_count
from public.cafe_photos cp
group by cp.cafe_id, lower(trim(cp.storage_path))
having count(*) > 1
order by duplicate_count desc, normalized_storage_path;

-- Query 4E: Prohibited external Google photo URLs or multiple cover flags per cafe
-- (Expected: 0 rows).
select
  c.slug as cafe_slug,
  count(*) filter (where cp.is_cover = true) as cover_count,
  count(*) filter (
    where cp.storage_path ~* '(googleusercontent\.com|maps\.googleapis\.com|places\.googleapis\.com|ggpht\.com)'
  ) as prohibited_google_url_count
from public.cafe_photos cp
join public.cafes c on c.id = cp.cafe_id
group by c.id, c.slug
having count(*) filter (where cp.is_cover = true) > 1
    or count(*) filter (
      where cp.storage_path ~* '(googleusercontent\.com|maps\.googleapis\.com|places\.googleapis\.com|ggpht\.com)'
    ) > 0;

-- ============================================================================
-- 5. FIVE BANDRA CAFES STATUS CHECK & LIVE AUDIT GATE SUMMARY
-- ============================================================================

-- Query 5A: Confirm all 5 Bandra cafes remain active, unpublished, unverified.
select
  c.slug,
  c.name,
  c.is_active,
  c.is_published,
  c.is_verified,
  (c.location is not null) as has_location,
  char_length(c.editorial_summary) as summary_chars,
  char_length(c.description) as description_chars,
  cardinality(c.things_to_know) as things_to_know_count,
  c.updated_at
from public.cafes c
where c.slug in (
  'araku-coffee-bandra',
  'art-and-charlie-bandra',
  'bombay-brioche-bandra',
  'subko-mary-lodge-bandra',
  'veronicas-bandra'
)
order by c.slug;

-- Query 5B: Single-row audit readiness summary.
with target_cafes as (
  select c.*
  from public.cafes c
  where c.slug in (
    'araku-coffee-bandra',
    'art-and-charlie-bandra',
    'bombay-brioche-bandra',
    'subko-mary-lodge-bandra',
    'veronicas-bandra'
  )
)
select
  exists (
    select 1 from storage.buckets b
    where b.id = 'cafe-photos' or b.name = 'cafe-photos'
  ) as bucket_cafe_photos_exists,
  coalesce((
    select b.public from storage.buckets b
    where b.id = 'cafe-photos' or b.name = 'cafe-photos'
    limit 1
  ), false) as bucket_cafe_photos_is_public,
  (
    select count(*)
    from pg_policies p
    where p.schemaname = 'storage'
      and p.tablename = 'objects'
      and (
        coalesce(p.policyname, '') || ' ' ||
        coalesce(p.qual, '') || ' ' ||
        coalesce(p.with_check, '')
      ) ~* 'cafe[-_]?photos'
  ) as cafe_photos_storage_policy_count,
  exists (
    select 1
    from pg_trigger t
    where t.tgrelid = 'public.cafe_photos'::regclass
      and t.tgname = 'trg_cafe_photos_moderation'
      and t.tgenabled <> 'D'
  ) as moderation_trigger_enabled,
  (select count(*) from public.cafe_photos) as total_cafe_photos_rows,
  (
    select count(*)
    from public.cafe_photos cp
    join target_cafes tc on tc.id = cp.cafe_id
  ) as bandra_target_photo_rows,
  (
    select count(*)
    from target_cafes
    where is_active = true and is_published = false and is_verified = false
  ) = 5 as all_five_bandra_active_unpublished_unverified;
