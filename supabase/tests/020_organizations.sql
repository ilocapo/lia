-- Associations: visibility, who edits what, invitation codes, join requests.
-- Uses the demo data (supabase/seed.sql).
begin;
select plan(24);

\set colombes '\'b0000000-0000-4000-8000-000000000001\''
\set famille '\'b0000000-0000-4000-8000-000000000002\''
\set mains '\'b0000000-0000-4000-8000-000000000003\''
\set joseph '\'b0000000-0000-4000-8000-000000000004\''
\set admin '\'a0000000-0000-4000-8000-000000000001\''
\set manager '\'a0000000-0000-4000-8000-000000000002\''

select tests.create_user('donor@test.lia') as donor \gset
select tests.create_user('member@test.lia') as member \gset
insert into public.org_members (org_id, user_id, role) values (:colombes, :'member', 'member');

-- Visitors ---------------------------------------------------------------
select tests.as_anon();
select is((select count(*)::int from public.organizations), 4, 'visitors see the 4 published associations');
select is((select count(*)::int from public.organizations where id = :joseph), 0,
  'an association waiting for its visit is not visible');
select is((select count(*)::int from public.org_documents where org_id = :colombes), 3,
  'visitors see which documents Lia verified');
select is((select count(*)::int from public.org_support_tasks), 0, 'visitors never see the support checklist');
select is((select count(*)::int from public.invitation_codes), 0, 'visitors never see invitation codes');

select lives_ok(
  $$ insert into public.join_requests (org_name, city, manager_name, whatsapp_phone)
     values ('Centre Test', 'Bohicon', 'Mme Test', '+2290190000000') $$,
  'a visitor can send a join request'
);
select throws_ok(
  $$ insert into public.join_requests (org_name, city, manager_name, whatsapp_phone, status)
     values ('Centre Test', 'Bohicon', 'Mme Test', '+2290190000000', 'accepted') $$,
  '42501', null, 'a visitor cannot choose the status of a request'
);
select is((select count(*)::int from public.join_requests), 0, 'visitors cannot read join requests');

-- Donors -----------------------------------------------------------------
select tests.authenticate_as(:'donor');
select throws_ok(
  $$ insert into public.organizations (slug, name, short_name, city) values ('fake', 'Fake', 'Fake', 'Cotonou') $$,
  '42501', null, 'a donor cannot create an association'
);
select is(
  tests.rows_affected($$ update public.organizations set story = 'hacked' $$),
  0, 'a donor cannot edit any association'
);

-- Association manager -------------------------------------------------------
select tests.authenticate_as(:manager);
select is(
  tests.rows_affected(format('update public.organizations set story = %L where id = %L', 'Notre histoire', :colombes)),
  1, 'the manager edits the presentation of their association'
);
select is(
  tests.rows_affected(format('update public.organizations set story = %L where id = %L', 'hacked', :famille)),
  0, 'the manager cannot edit another association'
);
select throws_ok(
  format('update public.organizations set verified_at = current_date where id = %L', :colombes),
  '42501', null, 'the manager cannot change the verification'
);
select throws_ok(
  format('update public.organizations set status = %L where id = %L', 'suspended', :colombes),
  '42501', null, 'the manager cannot change the status'
);
select is((select count(*)::int from public.org_support_tasks), 0, 'the support checklist stays internal to Lia');
select is((select count(*)::int from public.organizations where id = :joseph), 0,
  'other unpublished associations stay hidden from managers');

-- Simple member: no access to money.
select tests.authenticate_as(:'member');
select throws_ok(
  format('update public.organizations set mobile_money_number = %L where id = %L', '+22901000000', :colombes),
  '42501', null, 'a simple member cannot change the Mobile Money number'
);

-- Invitation codes ------------------------------------------------------------
select tests.authenticate_as(:'donor');
select throws_ok($$ select public.create_invitation_code('b0000000-0000-4000-8000-000000000003', 'X') $$,
  '42501', null, 'a donor cannot create an invitation code');
select is(public.redeem_invitation_code('000000'), null, 'a wrong code is refused');
select is(public.redeem_invitation_code('246810'), :mains::uuid, 'the right code activates the association space');
select ok(public.is_org_manager(:mains), 'the person who used the code becomes manager');
select is((select role::text from public.profiles where id = (select auth.uid())), 'org_member',
  'their profile role follows');

select tests.as_postgres();
select is((select status::text || '/' || managed_by_lia from public.organizations where id = :mains), 'active/false',
  'the association is now active and no longer managed by Lia');

-- Too many wrong attempts.
select tests.authenticate_as(:'member');
select tests.rows_affected($$ do $x$ begin
  for i in 1..5 loop
    perform public.redeem_invitation_code('111111');
  end loop;
end $x$ $$);
select throws_like($$ select public.redeem_invitation_code('246810') $$,
  '%Too many attempts%', 'after 5 wrong codes in an hour, the next try is blocked');

select * from finish();
rollback;
