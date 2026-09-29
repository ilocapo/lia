begin;
select plan(11);

-- Every table of the public schema has row level security.
select is(
  (select count(*)::int from pg_tables where schemaname = 'public' and not rowsecurity),
  0,
  'RLS is enabled on every public table'
);

select tests.create_user('a@test.lia', 'Awa') as a \gset
select tests.create_user('b@test.lia', 'Bio') as b \gset

select tests.authenticate_as(:'a');

select is((select count(*)::int from public.profiles), 1, 'a donor sees only their own profile');
select is((select first_name from public.profiles), 'Awa', 'the profile was created at sign-up');

select lives_ok(
  $$ update public.profiles set first_name = 'Awa2', city = 'Lyon' where id = (select auth.uid()) $$,
  'a donor updates their own profile'
);

select throws_ok(
  $$ update public.profiles set role = 'admin' where id = (select auth.uid()) $$,
  '42501', null, 'a donor cannot make themselves admin'
);

select throws_ok(
  $$ update public.profiles set deleted_at = now() where id = (select auth.uid()) $$,
  '42501', null, 'a donor cannot change the deletion state directly'
);

select is(
  tests.rows_affected(format('update public.profiles set first_name = %L where id = %L', 'Hack', :'b')),
  0, 'a donor cannot change someone else''s profile'
);

select isnt(public.request_account_deletion(), null, 'a donor can request the deletion of their account');

select lives_ok(
  $$ update public.profiles set consent_analytics = true where id = (select auth.uid()) $$,
  'a donor can give a consent'
);
select isnt((select consents_updated_at from public.profiles), null, 'the consent date is recorded');

select tests.as_anon();
select is((select count(*)::int from public.profiles), 0, 'a visitor sees no profile');

select * from finish();
rollback;
