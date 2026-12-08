-- VIBORA — Phase 4L: Idempotent Storage Policies for `cafe-photos`
--
-- Scope (strictly `storage.objects` policies for bucket_id = 'cafe-photos'):
--   1. Public SELECT restricted strictly to `bucket_id = 'cafe-photos'`.
--   2. INSERT, UPDATE, and DELETE restricted strictly to `authenticated` admins
--      (`public.is_admin()`). `service_role` bypasses RLS server-side automatically.
--   3. Normal authenticated users and `anon` cannot upload, overwrite, or delete.
--   4. Safely rerunnable: drops/creates ONLY the 4 named `cafe-photos` policies;
--      never modifies unrelated buckets/policies, `public.cafe_photos`, or `public.cafes`.
--
-- Prerequisite:
--   Create bucket `cafe-photos` first (Public = true, 5 MiB limit = 5242880 bytes,
--   MIME = image/jpeg, image/png, image/webp) via Supabase Dashboard -> Storage.
--   Note: Execute via Supabase SQL Editor (or storage-owner role) if external `psql`
--   reports `must be owner of table objects`.

begin;

set local search_path = public, storage, extensions;

-- ----------------------------------------------------------------------------
-- 1. PRECONDITION GUARDS (Fail fast before altering any policy)
-- ----------------------------------------------------------------------------

create temp table temp_pre_phase4l_counts on commit drop as
select count(*)::bigint as initial_photo_count
from public.cafe_photos;

do $$
declare
  v_bucket_public boolean;
  v_bucket_limit bigint;
  v_bucket_mimes text[];
  v_rls_enabled boolean;
  v_unrelated_write_count integer;
  v_unrelated_write_names text;
begin
  -- Confirm public.is_admin() exists.
  if to_regprocedure('public.is_admin()') is null then
    raise exception 'Precondition failed: required helper function public.is_admin() does not exist.';
  end if;

  -- Confirm storage.objects already has RLS enabled (managed by Supabase Storage).
  select t.rowsecurity
    into v_rls_enabled
  from pg_tables t
  where t.schemaname = 'storage'
    and t.tablename = 'objects';

  if v_rls_enabled is distinct from true then
    raise exception 'Precondition failed: RLS is not enabled on storage.objects.';
  end if;

  -- Confirm `cafe-photos` bucket exists with exact security/size/MIME configuration.
  select b.public, b.file_size_limit, b.allowed_mime_types
    into v_bucket_public, v_bucket_limit, v_bucket_mimes
  from storage.buckets b
  where b.id = 'cafe-photos';

  if not found then
    raise exception 'Precondition failed: storage bucket cafe-photos does not exist yet. Create it in Dashboard first.';
  end if;

  if v_bucket_public is distinct from true then
    raise exception 'Precondition failed: bucket cafe-photos must have public = true.';
  end if;

  if v_bucket_limit is distinct from 5242880 then
    raise exception
      'Precondition failed: bucket cafe-photos file_size_limit expected 5242880 bytes (5 MiB), found %.',
      v_bucket_limit;
  end if;

  if v_bucket_mimes is null or not (
    v_bucket_mimes @> array['image/jpeg', 'image/png', 'image/webp']::text[]
    and v_bucket_mimes <@ array['image/jpeg', 'image/png', 'image/webp']::text[]
  ) then
    raise exception
      'Precondition failed: bucket cafe-photos allowed_mime_types mismatch (%). Expected exactly image/jpeg, image/png, image/webp.',
      v_bucket_mimes;
  end if;

  -- Fail-closed guard: permissive RLS policies combine using OR, so any other
  -- INSERT/UPDATE/DELETE/ALL policy on storage.objects could widen write access.
  select
    count(*),
    string_agg(p.policyname || ' [' || p.cmd || ']', ', ' order by p.policyname)
    into v_unrelated_write_count, v_unrelated_write_names
  from pg_policies p
  where p.schemaname = 'storage'
    and p.tablename = 'objects'
    and p.cmd in ('INSERT', 'UPDATE', 'DELETE', 'ALL')
    and p.policyname not in (
      'Public read access for cafe-photos',
      'Admins upload cafe-photos',
      'Admins update cafe-photos',
      'Admins delete cafe-photos'
    );

  if v_unrelated_write_count > 0 then
    raise exception
      'Precondition failed: found % unrelated write policy/policies on storage.objects (%). Review bucket scoping before applying Phase 4L policies.',
      v_unrelated_write_count,
      v_unrelated_write_names;
  end if;
end;
$$;

-- ----------------------------------------------------------------------------
-- 2. IDEMPOTENT STORAGE OBJECT POLICIES (`bucket_id = 'cafe-photos'`)
-- ----------------------------------------------------------------------------

-- 2A. Public SELECT restricted strictly to `cafe-photos`.
drop policy if exists "Public read access for cafe-photos" on storage.objects;
create policy "Public read access for cafe-photos"
  on storage.objects for select
  to public
  using (bucket_id = 'cafe-photos');

-- 2B. Admin-only INSERT restricted strictly to `cafe-photos`.
drop policy if exists "Admins upload cafe-photos" on storage.objects;
create policy "Admins upload cafe-photos"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'cafe-photos'
    and public.is_admin()
  );

-- 2C. Admin-only UPDATE restricted strictly to `cafe-photos`.
drop policy if exists "Admins update cafe-photos" on storage.objects;
create policy "Admins update cafe-photos"
  on storage.objects for update
  to authenticated
  using (
    bucket_id = 'cafe-photos'
    and public.is_admin()
  )
  with check (
    bucket_id = 'cafe-photos'
    and public.is_admin()
  );

-- 2D. Admin-only DELETE restricted strictly to `cafe-photos`.
drop policy if exists "Admins delete cafe-photos" on storage.objects;
create policy "Admins delete cafe-photos"
  on storage.objects for delete
  to authenticated
  using (
    bucket_id = 'cafe-photos'
    and public.is_admin()
  );

-- ----------------------------------------------------------------------------
-- 3. IN-TRANSACTION POSTCONDITION GUARDS (Abort & rollback on any drift)
-- ----------------------------------------------------------------------------

do $$
declare
  v_policy_count integer;
  v_bandra_flag_count integer;
  v_initial_photo_rows bigint;
  v_final_photo_rows bigint;
begin
  -- Verify all 4 policies exist for storage.objects and reference cafe-photos.
  select count(*)
    into v_policy_count
  from pg_policies p
  where p.schemaname = 'storage'
    and p.tablename = 'objects'
    and p.policyname in (
      'Public read access for cafe-photos',
      'Admins upload cafe-photos',
      'Admins update cafe-photos',
      'Admins delete cafe-photos'
    )
    and (
      coalesce(p.qual, '') || ' ' || coalesce(p.with_check, '')
    ) like '%cafe-photos%';

  if v_policy_count <> 4 then
    raise exception
      'Postcondition failed: expected all 4 cafe-photos policies on storage.objects; found %.',
      v_policy_count;
  end if;

  -- Verify public.cafe_photos row count did not change during this transaction.
  select initial_photo_count
    into v_initial_photo_rows
  from temp_pre_phase4l_counts;

  select count(*)
    into v_final_photo_rows
  from public.cafe_photos;

  if v_final_photo_rows is distinct from v_initial_photo_rows then
    raise exception
      'Postcondition failed: public.cafe_photos row count changed during transaction (initial=%, final=%).',
      v_initial_photo_rows,
      v_final_photo_rows;
  end if;

  -- Confirm all 5 Bandra cafes remain active, unpublished, and unverified.
  select count(*)
    into v_bandra_flag_count
  from public.cafes c
  where c.slug in (
    'araku-coffee-bandra',
    'art-and-charlie-bandra',
    'bombay-brioche-bandra',
    'subko-mary-lodge-bandra',
    'veronicas-bandra'
  )
    and c.is_active = true
    and c.is_published = false
    and c.is_verified = false;

  if v_bandra_flag_count <> 5 then
    raise exception 'Postcondition failed: Bandra cafes status flags unexpectedly changed.';
  end if;
end;
$$;

commit;

-- ----------------------------------------------------------------------------
-- 4. READ-ONLY POST-COMMIT VERIFICATION QUERY
-- ----------------------------------------------------------------------------

select
  p.policyname,
  p.permissive,
  p.cmd as command,
  p.roles,
  p.qual as using_expression,
  p.with_check as with_check_expression
from pg_policies p
where p.schemaname = 'storage'
  and p.tablename = 'objects'
  and p.policyname in (
    'Public read access for cafe-photos',
    'Admins upload cafe-photos',
    'Admins update cafe-photos',
    'Admins delete cafe-photos'
  )
order by p.cmd, p.policyname;
