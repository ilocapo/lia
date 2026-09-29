-- Test helpers, created once per `supabase test db` run (files run in
-- alphabetical order). They live in the `tests` schema, local only.
create extension if not exists pgtap with schema extensions;

create schema if not exists tests;
grant usage on schema tests to anon, authenticated;

-- Creates a confirmed user (the profile is created by the sign-up trigger).
create or replace function tests.create_user(email text, first_name text default 'Test')
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := gen_random_uuid();
begin
  insert into auth.users (instance_id, id, aud, role, email, email_confirmed_at,
                          raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
  values ('00000000-0000-0000-0000-000000000000', uid, 'authenticated', 'authenticated', email, now(),
          '{"provider": "email"}', jsonb_build_object('first_name', first_name), now(), now());
  return uid;
end;
$$;

-- Acts as a signed-in user for the rest of the transaction.
create or replace function tests.authenticate_as(uid uuid)
returns void
language plpgsql
as $$
begin
  perform set_config('role', 'authenticated', true);
  perform set_config('request.jwt.claims',
    json_build_object('sub', uid, 'role', 'authenticated')::text, true);
end;
$$;

-- Acts as a visitor without an account.
create or replace function tests.as_anon()
returns void
language plpgsql
as $$
begin
  perform set_config('role', 'anon', true);
  perform set_config('request.jwt.claims', '{"role": "anon"}', true);
end;
$$;

-- Back to the test runner (superuser).
create or replace function tests.as_postgres()
returns void
language plpgsql
as $$
begin
  reset role;
  perform set_config('request.jwt.claims', '', true);
end;
$$;

-- Runs a statement as the current role and returns the number of rows it changed
-- (RLS silently skips rows the user may not touch).
create or replace function tests.rows_affected(query text)
returns integer
language plpgsql
as $$
declare
  n integer;
begin
  execute query;
  get diagnostics n = row_count;
  return n;
end;
$$;

grant execute on all functions in schema tests to anon, authenticated;

begin;
select plan(1);
select has_function('tests', 'authenticate_as', array['uuid'], 'test helpers are installed');
select * from finish();
rollback;
