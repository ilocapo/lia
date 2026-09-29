-- Lia · 6/8 · Messaging (Realtime), reports and blocks (Apple 1.2, Google UGC),
-- in-app notifications, push tokens, consented analytics.

create type public.conversation_kind as enum ('donor_org', 'lia_support');
create type public.report_target as enum ('message', 'post', 'event', 'need', 'organization', 'user', 'collection');
create type public.report_status as enum ('open', 'reviewed', 'action_taken', 'dismissed');
create type public.push_platform as enum ('ios', 'android', 'web');

-- ---------------------------------------------------------------------------
-- Conversations and messages
-- ---------------------------------------------------------------------------

create table public.conversations (
  id uuid primary key default gen_random_uuid(),
  kind public.conversation_kind not null,
  donor_id uuid not null references auth.users (id) on delete cascade,
  -- Null for the permanent conversation with the Lia team.
  org_id uuid references public.organizations (id) on delete cascade,
  last_message_at timestamptz,
  is_demo boolean not null default false,
  created_at timestamptz not null default now(),
  check ((kind = 'donor_org') = (org_id is not null))
);

create unique index conversations_unique_idx
  on public.conversations (donor_id, coalesce(org_id, '00000000-0000-0000-0000-000000000000'::uuid));

create table public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations (id) on delete cascade,
  sender_id uuid references auth.users (id) on delete set null default auth.uid(),
  -- Sent on behalf of the association (any member) or the Lia team.
  sent_as_org boolean not null default false,
  sent_as_lia boolean not null default false,
  body text check (char_length(body) <= 4000),
  photo_path text,               -- private bucket `message-photos`
  -- Id generated on the phone: the message shows at once, then is deduplicated.
  client_id uuid unique,
  hidden_at timestamptz,         -- hidden by moderation
  is_demo boolean not null default false,
  created_at timestamptz not null default now(),
  check (body is not null or photo_path is not null)
);

create index messages_conversation_idx on public.messages (conversation_id, created_at);

create table public.conversation_reads (
  conversation_id uuid not null references public.conversations (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade default auth.uid(),
  last_read_at timestamptz not null default now(),
  primary key (conversation_id, user_id)
);

create table public.blocks (
  blocker_id uuid not null references auth.users (id) on delete cascade default auth.uid(),
  blocked_id uuid not null references auth.users (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (blocker_id, blocked_id),
  check (blocker_id <> blocked_id)
);

create or replace function public.is_conversation_participant(conversation uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.conversations c
    where c.id = conversation
      and (
        c.donor_id = (select auth.uid())
        or (c.kind = 'donor_org' and public.is_org_member(c.org_id))
        or (c.kind = 'lia_support' and public.is_admin())
      )
  );
$$;

create or replace function public.has_blocked(other uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (select 1 from public.blocks where blocker_id = (select auth.uid()) and blocked_id = other);
$$;

-- Fills the "sent as" flags, refuses messages to someone who blocked you,
-- and bumps the conversation.
create or replace function public.before_message_insert()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  conv public.conversations;
begin
  select * into conv from public.conversations where id = new.conversation_id;
  -- Users always send as themselves; the server (seed, WhatsApp bot) may set the sender.
  if (select auth.uid()) is not null then
    new.sender_id := (select auth.uid());
  end if;
  new.sent_as_org := conv.kind = 'donor_org' and new.sender_id <> conv.donor_id
                     and exists (select 1 from public.org_members m
                                 where m.org_id = conv.org_id and m.user_id = new.sender_id);
  new.sent_as_lia := conv.kind = 'lia_support' and new.sender_id <> conv.donor_id;
  new.hidden_at := null;
  -- The donor blocked the sender: the message is refused.
  if new.sender_id <> conv.donor_id
     and exists (select 1 from public.blocks where blocker_id = conv.donor_id and blocked_id = new.sender_id) then
    raise exception 'You cannot write to this person' using errcode = '42501';
  end if;
  return new;
end;
$$;

create trigger messages_before_insert before insert on public.messages
  for each row execute function public.before_message_insert();

create or replace function public.after_message_insert()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.conversations set last_message_at = new.created_at where id = new.conversation_id;
  return new;
end;
$$;

create trigger messages_after_insert after insert on public.messages
  for each row execute function public.after_message_insert();

alter table public.conversations enable row level security;
alter table public.messages enable row level security;
alter table public.conversation_reads enable row level security;
alter table public.blocks enable row level security;

create policy "conversations: participants read" on public.conversations
  for select to authenticated using (public.is_conversation_participant(id));

create policy "conversations: donors start one" on public.conversations
  for insert to authenticated
  with check (
    donor_id = (select auth.uid()) and not is_demo
    and (org_id is null or public.is_org_visible(org_id))
  );

create policy "messages: participants read, blocked senders hidden" on public.messages
  for select to authenticated
  using (
    public.is_conversation_participant(conversation_id)
    and (hidden_at is null or public.is_admin())
    and (sender_id is null or not public.has_blocked(sender_id))
  );

create policy "messages: participants write" on public.messages
  for insert to authenticated
  with check (public.is_conversation_participant(conversation_id) and not is_demo);

create policy "messages: team moderates" on public.messages
  for update to authenticated using (public.is_admin()) with check (public.is_admin());

create policy "conversation_reads: own" on public.conversation_reads
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()) and public.is_conversation_participant(conversation_id));

create policy "blocks: own read" on public.blocks
  for select to authenticated using (blocker_id = (select auth.uid()) or public.is_admin());
create policy "blocks: block" on public.blocks
  for insert to authenticated with check (blocker_id = (select auth.uid()));
create policy "blocks: unblock" on public.blocks
  for delete to authenticated using (blocker_id = (select auth.uid()) or public.is_admin());

-- Live messages.
alter publication supabase_realtime add table public.messages;

-- ---------------------------------------------------------------------------
-- Reports
-- ---------------------------------------------------------------------------

create table public.reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid references auth.users (id) on delete set null default auth.uid(),
  target_kind public.report_target not null,
  target_id uuid not null,
  reason text not null check (char_length(reason) between 2 and 200),
  details text check (char_length(details) <= 2000),
  status public.report_status not null default 'open',
  resolution_note text,
  handled_by uuid references auth.users (id) on delete set null,
  handled_at timestamptz,
  is_demo boolean not null default false,
  created_at timestamptz not null default now()
);

create index reports_open_idx on public.reports (created_at) where status = 'open';

create trigger reports_audit after update or delete on public.reports
  for each row execute function public.audit_admin_change();

alter table public.reports enable row level security;

-- Guests can report too (the trust page has a "signaler un problème" button).
create policy "reports: anyone reports" on public.reports
  for insert to anon, authenticated
  with check (
    status = 'open' and handled_by is null and not is_demo
    and (reporter_id is null or reporter_id = (select auth.uid()))
  );
create policy "reports: own or team read" on public.reports
  for select to authenticated using (reporter_id = (select auth.uid()) or public.is_admin());
create policy "reports: team handles" on public.reports
  for update to authenticated using (public.is_admin()) with check (public.is_admin());

-- ---------------------------------------------------------------------------
-- Notifications (list in the app; push sent by an Edge Function)
-- ---------------------------------------------------------------------------

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  kind text not null,             -- 'offer_accepted', 'new_need', 'monthly_reminder'…
  title text not null,
  body text,
  -- App route to open ("each notification leads to the exact step").
  route text,
  data jsonb not null default '{}',
  read_at timestamptz,
  -- At most one push a day, never between 21:00 and 08:00 local time.
  push_sent_at timestamptz,
  is_demo boolean not null default false,
  created_at timestamptz not null default now()
);

create index notifications_user_idx on public.notifications (user_id, created_at desc);

create table public.push_tokens (
  token text primary key,
  user_id uuid not null references auth.users (id) on delete cascade default auth.uid(),
  platform public.push_platform not null,
  -- IANA time zone of the phone, for quiet hours.
  time_zone text not null default 'Africa/Porto-Novo',
  updated_at timestamptz not null default now()
);

create index push_tokens_user_idx on public.push_tokens (user_id);

alter table public.notifications enable row level security;
alter table public.push_tokens enable row level security;

create policy "notifications: own read" on public.notifications
  for select to authenticated using (user_id = (select auth.uid()));
-- Only `read_at` is meant to change from the app.
create policy "notifications: mark as read" on public.notifications
  for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));
create policy "notifications: team sends" on public.notifications
  for insert to authenticated with check (public.is_admin());

create or replace function public.protect_notification()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if public.is_trusted_context() or public.is_admin() then
    return new;
  end if;
  if (to_jsonb(new) - 'read_at') <> (to_jsonb(old) - 'read_at') then
    raise exception 'Only read_at can change' using errcode = '42501';
  end if;
  return new;
end;
$$;

create trigger notifications_protect before update on public.notifications
  for each row execute function public.protect_notification();

create policy "push_tokens: own" on public.push_tokens
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

-- ---------------------------------------------------------------------------
-- Audience measurement: only with explicit consent (box unticked by default).
-- Anonymous events, no user id.
-- ---------------------------------------------------------------------------

create table public.analytics_events (
  id bigint generated always as identity primary key,
  name text not null check (name ~ '^[a-z0-9_]{2,60}$'),
  props jsonb not null default '{}' check (pg_column_size(props) < 2048),
  app_version text,
  platform public.push_platform,
  created_at timestamptz not null default now()
);

alter table public.analytics_events enable row level security;

create policy "analytics_events: send when consented" on public.analytics_events
  for insert to anon, authenticated with check (true);
create policy "analytics_events: team reads" on public.analytics_events
  for select to authenticated using (public.is_admin());
