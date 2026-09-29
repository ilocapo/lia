-- Needs and object offers: associations only touch their own, donors only
-- see their own offers, status changes follow the rules.
begin;
select plan(19);

\set colombes '\'b0000000-0000-4000-8000-000000000001\''
\set famille '\'b0000000-0000-4000-8000-000000000002\''
\set manager '\'a0000000-0000-4000-8000-000000000002\''
\set cahiers '\'c0000000-0000-4000-8000-000000000001\''
\set cahiers_item '\'d0000000-0000-4000-8000-000000000001\''
\set cartables '\'c0000000-0000-4000-8000-000000000004\''

select tests.create_user('d1@test.lia') as d1 \gset
select tests.create_user('d2@test.lia') as d2 \gset

-- Visitors -------------------------------------------------------------------
select tests.as_anon();
select is((select count(*)::int from public.needs), 7, 'visitors see the needs of published associations only');
select is((select count(*)::int from public.offers), 0, 'visitors see no offer');

-- Association manager: own needs only ---------------------------------------
select tests.authenticate_as(:manager);
select lives_ok(
  format($$ insert into public.needs (org_id, category_id, title) values (%L, 'scolaire', 'Crayons') $$, :colombes),
  'the manager publishes a need for their association'
);
select throws_ok(
  format($$ insert into public.needs (org_id, category_id, title) values (%L, 'scolaire', 'Crayons') $$, :famille),
  '42501', null, 'the manager cannot publish for another association'
);
select is(
  tests.rows_affected(format('update public.needs set title = %L where id = %L', 'hacked', :cartables)),
  0, 'the manager cannot edit another association''s need'
);
select is(
  tests.rows_affected(format('update public.need_items set quantity_wanted = 1 where need_id = %L', :cartables)),
  0, 'nor its items'
);

-- Donor 1 offers notebooks ---------------------------------------------------------
select tests.authenticate_as(:'d1');
select lives_ok(
  format($$ insert into public.offers (id, org_id, need_id, mode) values ('99000000-0000-4000-8000-000000000001', %L, %L, 'relay') $$,
         :colombes, :cahiers),
  'a donor proposes an object'
);
select lives_ok(
  format($$ insert into public.offer_items values ('99000000-0000-4000-8000-000000000001', %L, 5) $$, :cahiers_item),
  'with the quantity of each item'
);
select throws_ok(
  format($$ insert into public.offers (org_id, need_id, mode, status) values (%L, %L, 'relay', 'accepted') $$,
         :colombes, :cahiers),
  '42501', null, 'a donor cannot create an already accepted offer'
);
select throws_ok(
  $$ update public.offers set status = 'delivered' where id = '99000000-0000-4000-8000-000000000001' $$,
  '42501', null, 'a donor cannot mark their offer as delivered'
);

select tests.authenticate_as(:'d2');
select is((select count(*)::int from public.offers), 0, 'another donor does not see it');
select is(
  tests.rows_affected($$ update public.offers set message = 'x' where id = '99000000-0000-4000-8000-000000000001' $$),
  0, 'nor can change it'
);

-- The association answers ---------------------------------------------------------------
select tests.authenticate_as(:manager);
select ok((select count(*) from public.offers where id = '99000000-0000-4000-8000-000000000001') = 1,
  'the association sees the offer');
select throws_ok(
  $$ update public.offers set status = 'refused' where id = '99000000-0000-4000-8000-000000000001' $$,
  '23514', null, 'a refusal needs a reason'
);
select lives_ok(
  $$ update public.offers set status = 'accepted' where id = '99000000-0000-4000-8000-000000000001' $$,
  'the association accepts'
);
select lives_ok(
  $$ update public.offers set status = 'delivered' where id = '99000000-0000-4000-8000-000000000001' $$,
  'then confirms the delivery'
);
select is((select quantity_received from public.need_items where id = :cahiers_item), 31,
  'the delivered quantity is added to the need (26 + 5)');

select tests.authenticate_as(:'d1');
select is(
  (select array_agg(status::text order by id) from public.offer_events
   where offer_id = '99000000-0000-4000-8000-000000000001'),
  array['proposed', 'accepted', 'delivered'],
  'the donor follows each step on the tracking screen'
);

-- Other associations do not see it.
select tests.as_postgres();
select tests.create_user('famille@test.lia') as fm \gset
insert into public.org_members (org_id, user_id, role) values (:famille, :'fm', 'manager');
select tests.authenticate_as(:'fm');
select is((select count(*)::int from public.offers where org_id = :colombes), 0,
  'another association does not see these offers');

select * from finish();
rollback;
