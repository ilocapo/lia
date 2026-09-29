-- Messages, blocks, reports, notifications, sponsorships, collections.
begin;
select plan(16);

\set colombes '\'b0000000-0000-4000-8000-000000000001\''
\set manager '\'a0000000-0000-4000-8000-000000000002\''
\set ayaba '\'a0000000-0000-4000-8000-000000000003\''
\set admin '\'a0000000-0000-4000-8000-000000000001\''
\set conv '\'70000000-0000-4000-8000-000000000001\''
\set support '\'70000000-0000-4000-8000-000000000002\''

select tests.create_user('stranger@test.lia') as stranger \gset

-- Conversations --------------------------------------------------------------------
select tests.authenticate_as(:ayaba);
select is((select count(*)::int from public.messages where conversation_id = :conv), 4,
  'the donor reads the conversation with the association');

select tests.authenticate_as(:manager);
select is((select count(*)::int from public.messages where conversation_id = :conv), 4, 'so does the association');
select is((select count(*)::int from public.messages where conversation_id = :support), 0,
  'the association does not read the donor''s conversation with Lia');
select lives_ok(
  format($$ insert into public.messages (conversation_id, body) values (%L, 'Merci !') $$, :conv),
  'the association answers'
);
select ok((select sent_as_org from public.messages where body = 'Merci !'), 'the answer is marked as sent by the association');

select tests.authenticate_as(:'stranger');
select is((select count(*)::int from public.messages), 0, 'a stranger reads no message');
select throws_ok(
  format($$ insert into public.messages (conversation_id, body) values (%L, 'spam') $$, :conv),
  '42501', null, 'a stranger cannot write in the conversation'
);

select tests.authenticate_as(:admin);
select ok((select count(*) from public.messages where conversation_id = :support) >= 1,
  'the Lia team reads the support conversation');

-- Block -------------------------------------------------------------------------------
select tests.authenticate_as(:ayaba);
insert into public.blocks (blocked_id) values (:manager);
select is((select count(*)::int from public.messages where conversation_id = :conv and sender_id = :manager), 0,
  'after blocking, the donor no longer sees that person''s messages');

select tests.authenticate_as(:manager);
select throws_ok(
  format($$ insert into public.messages (conversation_id, body) values (%L, 'encore') $$, :conv),
  '42501', null, 'and that person can no longer write to them'
);

-- Reports -------------------------------------------------------------------------------
select tests.as_anon();
select lives_ok(
  format($$ insert into public.reports (target_kind, target_id, reason) values ('organization', %L, 'Doute') $$, :colombes),
  'a visitor can report a problem'
);
select is((select count(*)::int from public.reports), 0, 'visitors cannot read reports');

-- Notifications -----------------------------------------------------------------------------
select tests.authenticate_as(:ayaba);
select is(
  tests.rows_affected($$ update public.notifications set read_at = now() where read_at is null $$),
  2, 'a donor marks their notifications as read'
);
select throws_ok(
  $$ update public.notifications set title = 'x' $$,
  '42501', null, 'but cannot rewrite them'
);

-- Sponsorship: the association sees the chosen first name, strangers do not -----------
select tests.authenticate_as(:'stranger');
select is((select count(*)::int from public.sponsored_children), 0, 'sponsored children are not public');

-- Collections are public (shared on WhatsApp).
select tests.as_anon();
select is((select raised_xof from public.collection_progress('colombes3pc')) > 0, true,
  'anyone with the link sees how much a collection raised');

select * from finish();
rollback;
