-- Lia · 5/8 · Other ways to help: monthly sponsorships, collections,
-- skills volunteering, news, events, follows.

create type public.sponsorship_kind as enum ('child_schooling', 'monthly_parcel', 'org_support');
create type public.sponsorship_status as enum ('active', 'paused', 'stopped');
create type public.installment_status as enum ('due', 'reminded', 'paid', 'skipped');
create type public.collection_status as enum ('open', 'completed', 'closed');
create type public.mission_status as enum ('open', 'filled', 'closed');
create type public.application_status as enum ('proposed', 'accepted', 'declined', 'done', 'withdrawn');
create type public.publication_status as enum ('draft', 'published', 'hidden');
create type public.participation_kind as enum ('attend', 'sponsor');

-- ---------------------------------------------------------------------------
-- Monthly sponsorships
-- ---------------------------------------------------------------------------

-- Child protection: never a photo, never a full name. The first name is
-- chosen with the child.
create table public.sponsored_children (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations (id) on delete cascade,
  chosen_first_name text not null check (char_length(chosen_first_name) between 2 and 30),
  grade text,                  -- "CM1"
  progress_note text,          -- updated each term by the association
  progress_updated_at timestamptz,
  active boolean not null default true,
  is_demo boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.sponsorships (
  id uuid primary key default gen_random_uuid(),
  donor_id uuid references auth.users (id) on delete set null default auth.uid(),
  org_id uuid not null references public.organizations (id) on delete restrict,
  kind public.sponsorship_kind not null,
  child_id uuid references public.sponsored_children (id) on delete set null,
  amount bigint not null check (amount > 0),
  currency public.currency_code not null,
  day_of_month smallint not null default 5 check (day_of_month between 1 and 28),
  status public.sponsorship_status not null default 'active',
  paused_until date,
  stopped_at timestamptz,
  is_demo boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (kind = 'child_schooling' or child_id is null)
);

create index sponsorships_donor_idx on public.sponsorships (donor_id);
create index sponsorships_org_idx on public.sponsorships (org_id);

create trigger sponsorships_updated_at before update on public.sponsorships
  for each row execute function public.set_updated_at();

-- Mobile Money has no direct debit: each month a reminder with a one-tap link.
create table public.sponsorship_installments (
  id uuid primary key default gen_random_uuid(),
  sponsorship_id uuid not null references public.sponsorships (id) on delete cascade,
  due_date date not null,
  status public.installment_status not null default 'due',
  donation_id uuid references public.donations (id) on delete set null,
  reminded_at timestamptz,
  is_demo boolean not null default false,
  unique (sponsorship_id, due_date)
);

alter table public.donations
  add constraint donations_sponsorship_fk foreign key (sponsorship_id)
  references public.sponsorships (id) on delete set null;

create or replace function public.is_child_sponsor(child uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.sponsorships
    where child_id = child and donor_id = (select auth.uid()) and status <> 'stopped'
  );
$$;

-- Donors pause, change the amount or stop; the rest is fixed.
create or replace function public.protect_sponsorship()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if public.is_trusted_context() or public.is_admin() then
    return new;
  end if;
  if new.donor_id is distinct from old.donor_id or new.org_id <> old.org_id
     or new.kind <> old.kind or new.child_id is distinct from old.child_id
     or new.currency <> old.currency then
    raise exception 'Only the amount, the day and the status can change' using errcode = '42501';
  end if;
  if old.status = 'stopped' and new.status <> 'stopped' then
    raise exception 'A stopped sponsorship cannot restart; create a new one' using errcode = '42501';
  end if;
  if new.status = 'stopped' and old.status <> 'stopped' then
    new.stopped_at := now();
  end if;
  return new;
end;
$$;

create trigger sponsorships_protect before update on public.sponsorships
  for each row execute function public.protect_sponsorship();

alter table public.sponsored_children enable row level security;
alter table public.sponsorships enable row level security;
alter table public.sponsorship_installments enable row level security;

create policy "sponsored_children: association, sponsor or team read" on public.sponsored_children
  for select to authenticated
  using (public.is_org_member(org_id) or public.is_admin() or public.is_child_sponsor(id));

create policy "sponsored_children: association or team write" on public.sponsored_children
  for all to authenticated
  using (public.is_org_member(org_id) or public.is_admin())
  with check (public.is_org_member(org_id) or public.is_admin());

create policy "sponsorships: donor, manager or team read" on public.sponsorships
  for select to authenticated
  using (donor_id = (select auth.uid()) or public.is_org_manager(org_id) or public.is_admin());

create policy "sponsorships: donors start one" on public.sponsorships
  for insert to authenticated
  with check (
    donor_id = (select auth.uid()) and status = 'active' and not is_demo
    and public.is_org_visible(org_id)
    and (child_id is null or exists (
      select 1 from public.sponsored_children c where c.id = child_id and c.org_id = sponsorships.org_id))
  );

create policy "sponsorships: donor or team update" on public.sponsorships
  for update to authenticated
  using (donor_id = (select auth.uid()) or public.is_admin())
  with check (donor_id = (select auth.uid()) or public.is_admin());

create policy "sponsorship_installments: donor or team read" on public.sponsorship_installments
  for select to authenticated
  using (
    public.is_admin()
    or exists (select 1 from public.sponsorships s where s.id = sponsorship_id and s.donor_id = (select auth.uid()))
  );
-- Installments are created by the monthly job (service role).

-- ---------------------------------------------------------------------------
-- Collections ("Aider à plusieurs")
-- ---------------------------------------------------------------------------

create table public.collections (
  id uuid primary key default gen_random_uuid(),
  -- Short code for the share link /c/<code>.
  code text not null unique default lower(substr(replace(gen_random_uuid()::text, '-', ''), 1, 8))
    check (code ~ '^[a-z0-9]{6,12}$'),
  organizer_id uuid references auth.users (id) on delete set null default auth.uid(),
  org_id uuid not null references public.organizations (id) on delete restrict,
  need_id uuid references public.needs (id) on delete set null,
  title text not null check (char_length(title) between 3 and 80),
  message text check (char_length(message) <= 1000),
  goal_amount bigint not null check (goal_amount > 0),
  currency public.currency_code not null,
  status public.collection_status not null default 'open',
  ends_on date,
  is_demo boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create trigger collections_updated_at before update on public.collections
  for each row execute function public.set_updated_at();

alter table public.donations
  add constraint donations_collection_fk foreign key (collection_id)
  references public.collections (id) on delete set null;

alter table public.collections enable row level security;

-- Collections are shared on WhatsApp: readable by anyone with the link.
create policy "collections: public read" on public.collections
  for select to anon, authenticated
  using (public.is_org_visible(org_id) or organizer_id = (select auth.uid()) or public.is_admin());

create policy "collections: donors start one" on public.collections
  for insert to authenticated
  with check (
    organizer_id = (select auth.uid()) and status = 'open' and not is_demo
    and public.is_org_visible(org_id)
  );

create policy "collections: organizer or team update" on public.collections
  for update to authenticated
  using (organizer_id = (select auth.uid()) or public.is_admin())
  with check (organizer_id = (select auth.uid()) or public.is_admin());

-- Public page of a collection: total and participants (names follow each
-- donor's privacy choice; the money always goes to the association).
create or replace function public.collection_progress(collection_code text)
returns table (raised_xof bigint, participants bigint)
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(sum(d.amount_xof), 0)::bigint, count(distinct coalesce(d.donor_id::text, d.id::text))
  from public.collections c
  left join public.donations d on d.collection_id = c.id and d.status = 'succeeded'
  where c.code = collection_code and public.is_org_visible(c.org_id);
$$;

create or replace function public.collection_participants(collection_code text)
returns table (display_name text, amount bigint, currency public.currency_code, paid_at timestamptz)
language sql
stable
security definer
set search_path = ''
as $$
  select case when d.show_name then public.display_name(d.donor_id) else 'Anonyme' end,
         d.amount, d.currency, d.paid_at
  from public.collections c
  join public.donations d on d.collection_id = c.id and d.status = 'succeeded'
  where c.code = collection_code and public.is_org_visible(c.org_id)
  order by d.paid_at;
$$;

-- ---------------------------------------------------------------------------
-- Skills volunteering
-- ---------------------------------------------------------------------------

create table public.skills (
  id text primary key check (id ~ '^[a-z_]+$'),
  label_fr text not null,
  label_en text not null,
  sort smallint not null default 0
);

create table public.volunteer_profiles (
  user_id uuid primary key references auth.users (id) on delete cascade,
  skills text[] not null default '{}',
  hours_per_month smallint check (hours_per_month between 1 and 200),
  remote boolean not null default true,
  on_site boolean not null default false,
  country_code char(2),
  updated_at timestamptz not null default now()
);

create table public.missions (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations (id) on delete cascade,
  need_id uuid references public.needs (id) on delete set null,
  skill_id text not null references public.skills (id),
  title text not null check (char_length(title) between 3 and 80),
  description text,
  remote boolean not null default true,
  hours_per_week numeric(4, 1),
  spots smallint not null default 1 check (spots > 0),
  status public.mission_status not null default 'open',
  is_demo boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create trigger missions_updated_at before update on public.missions
  for each row execute function public.set_updated_at();

create table public.mission_applications (
  id uuid primary key default gen_random_uuid(),
  mission_id uuid not null references public.missions (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade default auth.uid(),
  message text check (char_length(message) <= 1000),
  status public.application_status not null default 'proposed',
  is_demo boolean not null default false,
  created_at timestamptz not null default now(),
  unique (mission_id, user_id)
);

create or replace function public.mission_org(mission uuid)
returns uuid
language sql
stable
security definer
set search_path = ''
as $$
  select org_id from public.missions where id = mission;
$$;

alter table public.skills enable row level security;
alter table public.volunteer_profiles enable row level security;
alter table public.missions enable row level security;
alter table public.mission_applications enable row level security;

create policy "skills: public read" on public.skills
  for select to anon, authenticated using (true);
create policy "skills: team writes" on public.skills
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

create policy "volunteer_profiles: own" on public.volunteer_profiles
  for all to authenticated
  using (user_id = (select auth.uid()) or public.is_admin())
  with check (user_id = (select auth.uid()));

create policy "missions: public read" on public.missions
  for select to anon, authenticated
  using (public.is_org_visible(org_id) or public.is_org_member(org_id) or public.is_admin());

create policy "missions: association or team write" on public.missions
  for all to authenticated
  using (public.is_org_member(org_id) or public.is_admin())
  with check (public.is_org_member(org_id) or public.is_admin());

create policy "mission_applications: applicant, association or team read" on public.mission_applications
  for select to authenticated
  using (
    user_id = (select auth.uid())
    or public.is_org_member(public.mission_org(mission_id))
    or public.is_admin()
  );

create policy "mission_applications: volunteers apply" on public.mission_applications
  for insert to authenticated
  with check (
    user_id = (select auth.uid()) and status = 'proposed' and not is_demo
    and exists (select 1 from public.missions m where m.id = mission_id and m.status = 'open'
                and public.is_org_visible(m.org_id))
  );

create policy "mission_applications: applicant withdraws, association answers" on public.mission_applications
  for update to authenticated
  using (
    user_id = (select auth.uid())
    or public.is_org_member(public.mission_org(mission_id))
    or public.is_admin()
  )
  with check (
    (user_id = (select auth.uid()) and status in ('proposed', 'withdrawn'))
    or public.is_org_member(public.mission_org(mission_id))
    or public.is_admin()
  );

-- ---------------------------------------------------------------------------
-- News and events
-- ---------------------------------------------------------------------------

create table public.posts (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations (id) on delete cascade,
  body text not null check (char_length(body) between 1 and 2000),
  photo_paths text[] not null default '{}',      -- bucket `public-media`
  illustrations text[] not null default '{}',    -- demo data
  status public.publication_status not null default 'published',
  published_at timestamptz not null default now(),
  published_by_lia boolean not null default false,
  created_by uuid references auth.users (id) on delete set null default auth.uid(),
  is_demo boolean not null default false,
  created_at timestamptz not null default now()
);

create index posts_feed_idx on public.posts (published_at desc) where status = 'published';

create table public.post_thanks (
  post_id uuid not null references public.posts (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade default auth.uid(),
  created_at timestamptz not null default now(),
  primary key (post_id, user_id)
);

create table public.events (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations (id) on delete cascade,
  title text not null check (char_length(title) between 3 and 100),
  description text,
  starts_at timestamptz not null,
  ends_at timestamptz,
  place text,
  online boolean not null default false,
  illustration text,
  photo_path text,
  goal_amount bigint check (goal_amount > 0),
  currency public.currency_code not null default 'XOF',
  volunteers_wanted text,       -- "2 bénévoles qui savent coudre"
  spots_left smallint,
  status public.publication_status not null default 'published',
  published_by_lia boolean not null default false,
  created_by uuid references auth.users (id) on delete set null default auth.uid(),
  is_demo boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (ends_at is null or ends_at >= starts_at)
);

create index events_date_idx on public.events (starts_at) where status = 'published';

create trigger events_updated_at before update on public.events
  for each row execute function public.set_updated_at();

create table public.event_budget_lines (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references public.events (id) on delete cascade,
  label text not null,
  amount bigint not null check (amount > 0),
  sort smallint not null default 0,
  is_demo boolean not null default false
);

create table public.event_participations (
  event_id uuid not null references public.events (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade default auth.uid(),
  kind public.participation_kind not null default 'attend',
  created_at timestamptz not null default now(),
  primary key (event_id, user_id, kind)
);

alter table public.donations
  add constraint donations_event_fk foreign key (event_id)
  references public.events (id) on delete set null;

create or replace function public.event_org(event uuid)
returns uuid
language sql
stable
security definer
set search_path = ''
as $$
  select org_id from public.events where id = event;
$$;

create or replace function public.is_event_visible(event uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (select 1 from public.events e where e.id = event and e.status = 'published'
                 and public.is_org_visible(e.org_id));
$$;

-- Amount raised for an event (succeeded donations).
create or replace function public.event_raised(event uuid)
returns bigint
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(sum(amount), 0)::bigint from public.donations
  where event_id = event and status = 'succeeded';
$$;

create or replace function public.post_thanks_count(post uuid)
returns bigint
language sql
stable
security definer
set search_path = ''
as $$
  select count(*) from public.post_thanks where post_id = post;
$$;

alter table public.posts enable row level security;
alter table public.post_thanks enable row level security;
alter table public.events enable row level security;
alter table public.event_budget_lines enable row level security;
alter table public.event_participations enable row level security;

create policy "posts: public read" on public.posts
  for select to anon, authenticated
  using (
    (status = 'published' and public.is_org_visible(org_id))
    or public.is_org_member(org_id) or public.is_admin()
  );

create policy "posts: association or team write" on public.posts
  for all to authenticated
  using (public.is_org_member(org_id) or public.is_admin())
  with check ((public.is_org_member(org_id) and not published_by_lia) or public.is_admin());

create policy "post_thanks: own read" on public.post_thanks
  for select to authenticated using (user_id = (select auth.uid()));
create policy "post_thanks: say thanks" on public.post_thanks
  for insert to authenticated with check (user_id = (select auth.uid()));
create policy "post_thanks: take it back" on public.post_thanks
  for delete to authenticated using (user_id = (select auth.uid()));

create policy "events: public read" on public.events
  for select to anon, authenticated
  using (
    (status = 'published' and public.is_org_visible(org_id))
    or public.is_org_member(org_id) or public.is_admin()
  );

create policy "events: association or team write" on public.events
  for all to authenticated
  using (public.is_org_member(org_id) or public.is_admin())
  with check ((public.is_org_member(org_id) and not published_by_lia) or public.is_admin());

create policy "event_budget_lines: public read" on public.event_budget_lines
  for select to anon, authenticated
  using (
    public.is_event_visible(event_id)
    or public.is_org_member(public.event_org(event_id)) or public.is_admin()
  );

create policy "event_budget_lines: association or team write" on public.event_budget_lines
  for all to authenticated
  using (public.is_org_member(public.event_org(event_id)) or public.is_admin())
  with check (public.is_org_member(public.event_org(event_id)) or public.is_admin());

create policy "event_participations: own, association or team read" on public.event_participations
  for select to authenticated
  using (
    user_id = (select auth.uid())
    or public.is_org_member(public.event_org(event_id)) or public.is_admin()
  );
create policy "event_participations: join" on public.event_participations
  for insert to authenticated
  with check (user_id = (select auth.uid()) and public.is_event_visible(event_id));
create policy "event_participations: leave" on public.event_participations
  for delete to authenticated using (user_id = (select auth.uid()));

-- ---------------------------------------------------------------------------
-- Follow an association (to hear about its new needs)
-- ---------------------------------------------------------------------------

create table public.follows (
  user_id uuid not null references auth.users (id) on delete cascade default auth.uid(),
  org_id uuid not null references public.organizations (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, org_id)
);

create index follows_org_idx on public.follows (org_id);

alter table public.follows enable row level security;

create policy "follows: own" on public.follows
  for select to authenticated using (user_id = (select auth.uid()) or public.is_admin());
create policy "follows: follow" on public.follows
  for insert to authenticated
  with check (user_id = (select auth.uid()) and public.is_org_visible(org_id));
create policy "follows: unfollow" on public.follows
  for delete to authenticated using (user_id = (select auth.uid()));

create or replace function public.followers_count(org uuid)
returns bigint
language sql
stable
security definer
set search_path = ''
as $$
  select count(*) from public.follows where org_id = org;
$$;
