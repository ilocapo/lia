-- Money: donors only see their own donations, payments are confirmed by the
-- server or the team, the contribution to Lia stays private.
begin;
select plan(17);

\set colombes '\'b0000000-0000-4000-8000-000000000001\''
\set admin '\'a0000000-0000-4000-8000-000000000001\''
\set manager '\'a0000000-0000-4000-8000-000000000002\''

select tests.create_user('payer@test.lia') as payer \gset
select tests.create_user('other@test.lia') as other \gset
select tests.create_user('member2@test.lia') as member \gset
insert into public.org_members (org_id, user_id, role) values (:colombes, :'member', 'member');

-- A donor gives 10 000 F CFA by Mobile Money (manual) ----------------------------------
select tests.authenticate_as(:'payer');
select lives_ok(
  format($$ insert into public.donations (id, org_id, amount, currency) values
    ('98000000-0000-4000-8000-000000000001', %L, 10000, 'XOF') $$, :colombes),
  'a donor creates a pending donation'
);
select lives_ok(
  $$ insert into public.voluntary_contributions (donation_id, amount, currency)
     values ('98000000-0000-4000-8000-000000000001', 500, 'XOF') $$,
  'with an optional contribution to Lia'
);
select throws_ok(
  format($$ insert into public.donations (org_id, amount, currency, status) values (%L, 10000, 'XOF', 'succeeded') $$,
         :colombes),
  '42501', null, 'a donor cannot create a paid donation'
);
select throws_ok(
  $$ update public.donations set status = 'succeeded' where id = '98000000-0000-4000-8000-000000000001' $$,
  '42501', null, 'a donor cannot confirm their own payment'
);
select throws_ok(
  $$ update public.donations set amount = 1 where id = '98000000-0000-4000-8000-000000000001' $$,
  '42501', null, 'nor change the amount'
);
select lives_ok(
  $$ insert into public.payments (donation_id, provider, status, amount, currency, transaction_number)
     values ('98000000-0000-4000-8000-000000000001', 'manual', 'submitted', 10500, 'XOF', '123456') $$,
  'the donor sends the Mobile Money transaction number'
);
select is((select status::text from public.donations where id = '98000000-0000-4000-8000-000000000001'),
  'awaiting_validation', 'the donation now waits for the team');
select throws_ok(
  $$ update public.payments set status = 'succeeded' where donation_id = '98000000-0000-4000-8000-000000000001' $$,
  '42501', null, 'the donor cannot validate the payment'
);

-- Privacy ----------------------------------------------------------------------------
select tests.authenticate_as(:'other');
select is((select count(*)::int from public.donations), 0, 'another donor sees none of these donations');
select is((select count(*)::int from public.payments), 0, 'nor the payments');

select tests.authenticate_as(:'member');
select is((select count(*)::int from public.donations), 0, 'a simple member of the association does not see money');

select tests.authenticate_as(:manager);
select ok((select count(*) from public.donations where id = '98000000-0000-4000-8000-000000000001') = 1,
  'the manager sees the donations to their association');
select is((select count(*)::int from public.voluntary_contributions), 0,
  'the association never sees the contribution to Lia');
select is((select count(*)::int from public.donations where org_id <> :colombes), 0,
  'nor the donations to other associations');

-- The team validates ----------------------------------------------------------------------
select tests.authenticate_as(:admin);
select lives_ok(
  $$ select public.validate_manual_payment(
       (select id from public.payments where donation_id = '98000000-0000-4000-8000-000000000001'), true) $$,
  'an admin validates the manual payment'
);

select tests.authenticate_as(:'payer');
select is((select status::text from public.donations where id = '98000000-0000-4000-8000-000000000001'),
  'succeeded', 'the donation is confirmed');
select is(
  (select donation_amount || '+' || contribution_amount from public.receipts
   where donation_id = '98000000-0000-4000-8000-000000000001'),
  '10000+500', 'the receipt shows the donation and the contribution separately'
);

select * from finish();
rollback;
