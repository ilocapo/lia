-- Lia · 3/8 · Needs and object donations: categories, needs and items,
-- relay points and slots, parcel departures, offers and their tracking.

create type public.need_status as enum ('draft', 'open', 'paused', 'closed');
-- Object needs are covered by offers; skill needs by volunteers.
create type public.need_kind as enum ('object', 'skill');
create type public.delivery_mode as enum (
  'relay',           -- Lia relay point in Cotonou
  'in_person',       -- handed over at the association
  'coach',           -- parcel on a coach Lomé → Cotonou
  'grouped_parcel',  -- dated grouped parcel (air or sea) from abroad
  'suitcase',        -- solidarity suitcase carried by a traveller
  'trip'             -- handed over by the donor during their stay
);
create type public.departure_mode as enum ('grouped_parcel', 'sea_container', 'suitcase', 'coach');
create type public.departure_status as enum ('open', 'full', 'departed', 'arrived', 'cancelled');
create type public.offer_status as enum (
  'proposed', 'accepted', 'refused', 'dropped_off', 'departed', 'arrived',
  'delivered', 'thanked', 'cancelled'
);

-- ---------------------------------------------------------------------------
-- Categories
-- ---------------------------------------------------------------------------

create table public.categories (
  id text primary key check (id ~ '^[a-z_]+$'),
  label_fr text not null,
  label_en text not null,
  illustration text not null,
  sort smallint not null default 0
);

alter table public.categories enable row level security;

create policy "categories: public read" on public.categories
  for select to anon, authenticated using (true);
create policy "categories: admins write" on public.categories
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- ---------------------------------------------------------------------------
-- Needs and items
-- ---------------------------------------------------------------------------

create table public.needs (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations (id) on delete cascade,
  kind public.need_kind not null default 'object',
  category_id text not null references public.categories (id),
  title text not null check (char_length(title) between 2 and 80),
  note text check (char_length(note) <= 1000),
  illustration text,
  urgent boolean not null default false,
  status public.need_status not null default 'open',
  -- Associations can ask until this date (relay slots stop there).
  deadline date,
  -- "Publié par l'équipe Lia pour …" (managed associations).
  published_by_lia boolean not null default false,
  created_by uuid references auth.users (id) on delete set null default auth.uid(),
  closed_at timestamptz,
  is_demo boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index needs_org_idx on public.needs (org_id, status);
create index needs_category_idx on public.needs (category_id) where status = 'open';

create trigger needs_updated_at before update on public.needs
  for each row execute function public.set_updated_at();
create trigger needs_audit after insert or update or delete on public.needs
  for each row execute function public.audit_admin_change();

create table public.need_items (
  id uuid primary key default gen_random_uuid(),
  need_id uuid not null references public.needs (id) on delete cascade,
  label text not null check (char_length(label) between 1 and 80),
  unit_plural text not null,        -- "cahiers"
  unit_singular text not null,      -- "cahier"
  quantity_wanted integer not null check (quantity_wanted > 0),
  quantity_received integer not null default 0 check (quantity_received >= 0),
  weight_kg numeric(6, 2) not null default 0 check (weight_kg >= 0),  -- per unit
  sort smallint not null default 0,
  is_demo boolean not null default false
);

create index need_items_need_idx on public.need_items (need_id, sort);

-- Org of a need, for policies.
create or replace function public.need_org(need uuid)
returns uuid
language sql
stable
security definer
set search_path = ''
as $$
  select org_id from public.needs where id = need;
$$;

create or replace function public.is_need_visible(need uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.needs n
    where n.id = need and n.status <> 'draft' and public.is_org_visible(n.org_id)
  );
$$;

-- A need closes by itself once every item is fully received.
create or replace function public.close_complete_need()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.needs n set status = 'closed', closed_at = now()
   where n.id = new.need_id and n.status = 'open'
     and not exists (
       select 1 from public.need_items i
       where i.need_id = n.id and i.quantity_received < i.quantity_wanted
     );
  return new;
end;
$$;

create trigger need_items_close_complete after update of quantity_received on public.need_items
  for each row execute function public.close_complete_need();

alter table public.needs enable row level security;
alter table public.need_items enable row level security;

create policy "needs: public read" on public.needs
  for select to anon, authenticated
  using (
    (status <> 'draft' and public.is_org_visible(org_id))
    or public.is_org_member(org_id)
    or public.is_admin()
  );

create policy "needs: members or admins create" on public.needs
  for insert to authenticated
  with check (
    (public.is_org_member(org_id) and not published_by_lia and not is_demo)
    or public.is_admin()
  );

create policy "needs: members or admins update" on public.needs
  for update to authenticated
  using (public.is_org_member(org_id) or public.is_admin())
  with check (public.is_org_member(org_id) or public.is_admin());

create policy "needs: members or admins delete" on public.needs
  for delete to authenticated
  using (public.is_org_member(org_id) or public.is_admin());

create policy "need_items: public read" on public.need_items
  for select to anon, authenticated
  using (
    public.is_need_visible(need_id)
    or public.is_org_member(public.need_org(need_id))
    or public.is_admin()
  );

create policy "need_items: members or admins write" on public.need_items
  for all to authenticated
  using (public.is_org_member(public.need_org(need_id)) or public.is_admin())
  with check (public.is_org_member(public.need_org(need_id)) or public.is_admin());

-- ---------------------------------------------------------------------------
-- Relay points (Cotonou) and time slots
-- ---------------------------------------------------------------------------

create table public.relay_points (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  city text not null,
  area text,
  address text,
  latitude double precision,
  longitude double precision,
  hours_label text,                  -- "Du lundi au samedi, de 9 h à 18 h"
  -- ISO weekdays when open (1 = Monday … 7 = Sunday).
  open_weekdays smallint[] not null default '{1,2,3,4,5,6}',
  opens_at time not null default '09:00',
  closes_at time not null default '18:00',
  -- Weekday of the delivery round to the associations.
  delivery_weekday smallint check (delivery_weekday between 1 and 7),
  active boolean not null default true,
  is_demo boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.relay_slots (
  id uuid primary key default gen_random_uuid(),
  relay_point_id uuid not null references public.relay_points (id) on delete cascade,
  starts_at timestamptz not null,
  ends_at timestamptz not null check (ends_at > starts_at),
  capacity smallint not null default 10 check (capacity > 0),
  is_demo boolean not null default false,
  unique (relay_point_id, starts_at)
);

-- ---------------------------------------------------------------------------
-- Drop-off points abroad and dated departures
-- ---------------------------------------------------------------------------

create table public.drop_off_points (
  id uuid primary key default gen_random_uuid(),
  mode public.departure_mode not null,
  city text not null,                 -- "Paris 18e"
  name text not null,                 -- "Afro Market"
  address text,
  hours_label text,
  country_code char(2) not null default 'FR',
  active boolean not null default true,
  is_demo boolean not null default false
);

create table public.departures (
  id uuid primary key default gen_random_uuid(),
  mode public.departure_mode not null,
  title text not null,                -- "Colis groupé · octobre"
  deposit_deadline date not null,     -- last day to drop off
  departure_date date not null,
  arrival_label text,                 -- "vers le 21 octobre"
  arrival_date date,
  -- Informative cost, paid at the drop-off point (never in the app).
  price_per_kg bigint,
  flat_price bigint,
  currency public.currency_code not null default 'EUR',
  capacity_kg numeric(7, 1),
  booked_kg numeric(7, 1) not null default 0,
  availability_label text,            -- "180 kg encore disponibles"
  -- Suitcase: the traveller.
  traveller_name text,
  route_label text,                   -- "Paris CDG → Cotonou"
  meeting_label text,                 -- "Remise à Paris 11e ou à Montreuil"
  status public.departure_status not null default 'open',
  is_demo boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (departure_date >= deposit_deadline)
);

create index departures_date_idx on public.departures (departure_date) where status = 'open';

create trigger departures_updated_at before update on public.departures
  for each row execute function public.set_updated_at();

do $$
declare t text;
begin
  foreach t in array array['relay_points', 'relay_slots', 'drop_off_points', 'departures'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('create policy "%s: public read" on public.%I for select to anon, authenticated using (true)', t, t);
    execute format('create policy "%s: admins write" on public.%I for all to authenticated using (public.is_admin()) with check (public.is_admin())', t, t);
    execute format('create trigger %I after insert or update or delete on public.%I for each row execute function public.audit_admin_change()', t || '_audit', t);
  end loop;
end;
$$;

-- ---------------------------------------------------------------------------
-- Offers (object donations) and their tracking
-- ---------------------------------------------------------------------------

create sequence public.offer_tracking_seq;

create table public.offers (
  id uuid primary key default gen_random_uuid(),
  -- Set null when the donor's account is purged; the offer stays for the association.
  donor_id uuid references auth.users (id) on delete set null default auth.uid(),
  org_id uuid not null references public.organizations (id) on delete cascade,
  need_id uuid references public.needs (id) on delete set null,
  mode public.delivery_mode not null,
  status public.offer_status not null default 'proposed',
  message text check (char_length(message) <= 1000),
  refusal_reason text,
  -- Relay point in Cotonou.
  relay_slot_id uuid references public.relay_slots (id) on delete set null,
  -- Abroad.
  departure_id uuid references public.departures (id) on delete set null,
  drop_off_point_id uuid references public.drop_off_points (id) on delete set null,
  -- Donor's own trip, or a new date proposed by the association.
  trip_from date,
  trip_to date,
  proposed_date date,
  estimated_weight_kg numeric(6, 2),
  -- Written on the parcel: LIA-2609-417.
  tracking_code text not null unique default (
    'LIA-' || to_char(now(), 'DDMM') || '-' || lpad((nextval('public.offer_tracking_seq') % 1000)::text, 3, '0')
  ),
  thank_you_photo_path text,
  is_demo boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index offers_donor_idx on public.offers (donor_id, created_at desc);
create index offers_org_idx on public.offers (org_id, status);

create trigger offers_updated_at before update on public.offers
  for each row execute function public.set_updated_at();
create trigger offers_audit after insert or update or delete on public.offers
  for each row execute function public.audit_admin_change();

create table public.offer_items (
  offer_id uuid not null references public.offers (id) on delete cascade,
  need_item_id uuid not null references public.need_items (id) on delete cascade,
  quantity integer not null check (quantity > 0),
  primary key (offer_id, need_item_id)
);

-- Timeline shown on the tracking screen (one row per status change).
create table public.offer_events (
  id bigint generated always as identity primary key,
  offer_id uuid not null references public.offers (id) on delete cascade,
  status public.offer_status not null,
  note text,
  actor_id uuid references auth.users (id) on delete set null,
  created_at timestamptz not null default now()
);

create index offer_events_offer_idx on public.offer_events (offer_id, created_at);

create or replace function public.offer_org(offer uuid)
returns uuid
language sql
stable
security definer
set search_path = ''
as $$
  select org_id from public.offers where id = offer;
$$;

create or replace function public.is_offer_donor(offer uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (select 1 from public.offers where id = offer and donor_id = (select auth.uid()));
$$;

-- Who may move an offer to which status.
--   donor:       proposed → cancelled, accepted → cancelled
--   association: proposed → accepted | refused, accepted → dropped_off …
--                delivered → thanked (needs the thank-you photo)
--   Lia team:    anything (relay point, parcels in transit)
create or replace function public.check_offer_transition()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  me uuid := (select auth.uid());
  is_team boolean := public.is_trusted_context() or public.is_admin();
  is_member boolean := public.is_org_member(old.org_id);
begin
  if new.status = old.status then
    -- Content can only change while the offer is being decided.
    if not is_team and old.status not in ('proposed', 'accepted') then
      raise exception 'This offer can no longer be changed' using errcode = '42501';
    end if;
    return new;
  end if;
  if new.org_id <> old.org_id or new.donor_id is distinct from old.donor_id then
    raise exception 'Offer owner cannot change' using errcode = '42501';
  end if;
  if is_team then
    return new;
  end if;
  if old.donor_id = me and new.status = 'cancelled' and old.status in ('proposed', 'accepted') then
    return new;
  end if;
  if is_member and (
       (old.status = 'proposed' and new.status in ('accepted', 'refused'))
    or (old.status = 'accepted' and new.status in ('dropped_off', 'delivered'))
    or (old.status in ('dropped_off', 'arrived') and new.status = 'delivered')
    or (old.status = 'delivered' and new.status = 'thanked' and new.thank_you_photo_path is not null)
  ) then
    if new.status = 'refused' and coalesce(new.refusal_reason, '') = '' then
      raise exception 'A refusal needs a reason' using errcode = '23514';
    end if;
    return new;
  end if;
  raise exception 'Status change % → % not allowed', old.status, new.status using errcode = '42501';
end;
$$;

create trigger offers_check_transition before update on public.offers
  for each row execute function public.check_offer_transition();

-- Records each status change, and counts delivered items in the need.
create or replace function public.track_offer_status()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' or new.status <> old.status then
    insert into public.offer_events (offer_id, status, actor_id, note)
    values (new.id, new.status, (select auth.uid()),
            case when new.status = 'refused' then new.refusal_reason end);
  end if;
  if tg_op = 'UPDATE' and new.status = 'delivered' and old.status <> 'delivered' then
    update public.need_items ni
       set quantity_received = least(ni.quantity_wanted, ni.quantity_received + oi.quantity)
      from public.offer_items oi
     where oi.offer_id = new.id and oi.need_item_id = ni.id;
  end if;
  return new;
end;
$$;

create trigger offers_track_status after insert or update of status on public.offers
  for each row execute function public.track_offer_status();

alter table public.offers enable row level security;
alter table public.offer_items enable row level security;
alter table public.offer_events enable row level security;

create policy "offers: donor, association or team read" on public.offers
  for select to authenticated
  using (donor_id = (select auth.uid()) or public.is_org_member(org_id) or public.is_admin());

create policy "offers: donors propose to visible associations" on public.offers
  for insert to authenticated
  with check (
    donor_id = (select auth.uid())
    and status = 'proposed'
    and not is_demo
    and public.is_org_visible(org_id)
    and (need_id is null or public.need_org(need_id) = org_id)
  );

create policy "offers: donor, association or team update" on public.offers
  for update to authenticated
  using (donor_id = (select auth.uid()) or public.is_org_member(org_id) or public.is_admin())
  with check (donor_id = (select auth.uid()) or public.is_org_member(org_id) or public.is_admin());

create policy "offer_items: follow the offer" on public.offer_items
  for select to authenticated
  using (
    public.is_offer_donor(offer_id)
    or public.is_org_member(public.offer_org(offer_id))
    or public.is_admin()
  );

create policy "offer_items: donor adds while proposed" on public.offer_items
  for insert to authenticated
  with check (
    public.is_offer_donor(offer_id)
    and exists (
      select 1 from public.offers o join public.need_items ni on ni.id = need_item_id
      where o.id = offer_id and o.status = 'proposed' and ni.need_id = o.need_id
    )
  );

create policy "offer_items: donor changes while proposed" on public.offer_items
  for delete to authenticated
  using (
    public.is_offer_donor(offer_id)
    and exists (select 1 from public.offers o where o.id = offer_id and o.status = 'proposed')
  );

create policy "offer_events: follow the offer" on public.offer_events
  for select to authenticated
  using (
    public.is_offer_donor(offer_id)
    or public.is_org_member(public.offer_org(offer_id))
    or public.is_admin()
  );
-- offer_events are written by triggers only.

-- ---------------------------------------------------------------------------
-- Registrations to a dated departure
-- ---------------------------------------------------------------------------

create table public.departure_registrations (
  id uuid primary key default gen_random_uuid(),
  departure_id uuid not null references public.departures (id) on delete cascade,
  donor_id uuid references auth.users (id) on delete set null default auth.uid(),
  offer_id uuid references public.offers (id) on delete set null,
  drop_off_point_id uuid references public.drop_off_points (id) on delete set null,
  weight_kg numeric(6, 2) not null default 0 check (weight_kg >= 0),
  cancelled_at timestamptz,
  is_demo boolean not null default false,
  created_at timestamptz not null default now()
);

create index departure_registrations_departure_idx on public.departure_registrations (departure_id);
create index departure_registrations_donor_idx on public.departure_registrations (donor_id);

alter table public.departure_registrations enable row level security;

create policy "departure_registrations: own or team read" on public.departure_registrations
  for select to authenticated
  using (donor_id = (select auth.uid()) or public.is_admin());

create policy "departure_registrations: donors register to open departures" on public.departure_registrations
  for insert to authenticated
  with check (
    donor_id = (select auth.uid()) and not is_demo
    and exists (select 1 from public.departures d where d.id = departure_id and d.status = 'open')
  );

create policy "departure_registrations: own or team update" on public.departure_registrations
  for update to authenticated
  using (donor_id = (select auth.uid()) or public.is_admin())
  with check (donor_id = (select auth.uid()) or public.is_admin());

-- Keeps the booked weight of the departure up to date.
create or replace function public.update_departure_booking()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  dep uuid := coalesce(new.departure_id, old.departure_id);
begin
  update public.departures d
     set booked_kg = coalesce((
       select sum(weight_kg) from public.departure_registrations
       where departure_id = dep and cancelled_at is null), 0)
   where d.id = dep;
  return null;
end;
$$;

create trigger departure_registrations_booking after insert or update or delete on public.departure_registrations
  for each row execute function public.update_departure_booking();
