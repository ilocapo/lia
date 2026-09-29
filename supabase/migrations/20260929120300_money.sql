-- Lia · 4/8 · Money: donations, voluntary contribution to Lia, payments and
-- webhooks, receipts, payouts to associations, association proofs.
--
-- Rules
-- * Lia takes 0 % on donations: the whole donation goes to the association.
-- * The voluntary contribution to Lia is a separate amount, stored in its own
--   table, never pre-selected, shown separately on the receipt.
-- * A payment is confirmed only by the server (signed webhook, or an admin
--   validating a manual Mobile Money payment), never by the phone.

create type public.payment_provider as enum ('manual', 'fedapay', 'kkiapay', 'helloasso');
create type public.donation_status as enum (
  'pending',              -- created, waiting for the payment
  'awaiting_validation',  -- manual: the donor sent a proof, the team checks it
  'succeeded',
  'failed',
  'refunded',
  'cancelled'
);
create type public.payment_status as enum ('created', 'submitted', 'succeeded', 'failed', 'refunded');
create type public.proof_kind as enum ('invoice', 'handover_photo');

create sequence public.donation_reference_seq;

create table public.donations (
  id uuid primary key default gen_random_uuid(),
  donor_id uuid references auth.users (id) on delete set null default auth.uid(),
  org_id uuid not null references public.organizations (id) on delete restrict,
  -- What the donation is for (all optional).
  need_id uuid references public.needs (id) on delete set null,
  collection_id uuid,     -- FK added with collections
  event_id uuid,          -- FK added with events
  sponsorship_id uuid,    -- FK added with sponsorships
  amount bigint not null check (amount > 0),
  currency public.currency_code not null,
  amount_xof bigint generated always as (public.to_xof(amount, currency)) stored,
  provider public.payment_provider not null default 'manual',
  status public.donation_status not null default 'pending',
  -- Unique reference given to the donor (manual payments quote it).
  reference text not null unique default (
    'LIA-D' || lpad(nextval('public.donation_reference_seq')::text, 6, '0')
  ),
  -- Shown on a collection page: name following the donor's choice, or hidden.
  show_name boolean not null default true,
  message text check (char_length(message) <= 500),
  paid_at timestamptz,
  payout_id uuid,         -- FK added with payouts
  is_demo boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index donations_donor_idx on public.donations (donor_id, created_at desc);
create index donations_org_idx on public.donations (org_id, status);
create index donations_paid_idx on public.donations (paid_at) where status = 'succeeded';

create trigger donations_updated_at before update on public.donations
  for each row execute function public.set_updated_at();
create trigger donations_audit after insert or update or delete on public.donations
  for each row execute function public.audit_admin_change();

create table public.voluntary_contributions (
  id uuid primary key default gen_random_uuid(),
  donation_id uuid not null unique references public.donations (id) on delete cascade,
  donor_id uuid references auth.users (id) on delete set null default auth.uid(),
  amount bigint not null check (amount > 0),
  currency public.currency_code not null,
  amount_xof bigint generated always as (public.to_xof(amount, currency)) stored,
  is_demo boolean not null default false,
  created_at timestamptz not null default now()
);

-- One row per payment attempt with a provider.
create table public.payments (
  id uuid primary key default gen_random_uuid(),
  donation_id uuid not null references public.donations (id) on delete cascade,
  provider public.payment_provider not null,
  status public.payment_status not null default 'created',
  -- Donation + voluntary contribution, charged together.
  amount bigint not null check (amount > 0),
  currency public.currency_code not null,
  provider_reference text,
  -- Manual Mobile Money: what the donor sends back.
  transaction_number text,
  proof_path text,          -- screenshot in the private bucket `payment-proofs`
  validated_by uuid references auth.users (id) on delete set null,
  validated_at timestamptz,
  failure_reason text,
  raw jsonb,
  is_demo boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (provider, provider_reference)
);

create index payments_donation_idx on public.payments (donation_id);
create index payments_to_validate_idx on public.payments (created_at) where status = 'submitted';

create trigger payments_updated_at before update on public.payments
  for each row execute function public.set_updated_at();
create trigger payments_audit after update or delete on public.payments
  for each row execute function public.audit_admin_change();

-- Raw webhooks, stored before processing (idempotent on the provider event id).
create table public.payment_webhook_events (
  id bigint generated always as identity primary key,
  provider public.payment_provider not null,
  event_id text not null,
  event_type text,
  signature_valid boolean not null,
  payload jsonb not null,
  received_at timestamptz not null default now(),
  processed_at timestamptz,
  error text,
  unique (provider, event_id)
);

create table public.payouts (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations (id) on delete restrict,
  amount bigint not null check (amount > 0),
  currency public.currency_code not null default 'XOF',
  method text not null default 'mobile_money',
  reference text,
  note text,
  paid_at timestamptz not null default now(),
  created_by uuid references auth.users (id) on delete set null default auth.uid(),
  is_demo boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.donations
  add constraint donations_payout_fk foreign key (payout_id) references public.payouts (id) on delete set null;

create trigger payouts_audit after insert or update or delete on public.payouts
  for each row execute function public.audit_admin_change();

create sequence public.receipt_number_seq;

create table public.receipts (
  id uuid primary key default gen_random_uuid(),
  number text not null unique default (
    'R' || to_char(now(), 'YYYY') || '-' || lpad(nextval('public.receipt_number_seq')::text, 6, '0')
  ),
  donation_id uuid not null unique references public.donations (id) on delete restrict,
  donor_id uuid references auth.users (id) on delete set null,
  donation_amount bigint not null,
  contribution_amount bigint not null default 0,
  currency public.currency_code not null,
  pdf_path text,            -- private bucket `receipts`
  issued_at timestamptz not null default now(),
  is_demo boolean not null default false
);

create index receipts_donor_idx on public.receipts (donor_id, issued_at desc);

-- Invoices and handover photos sent by the association.
create table public.org_proofs (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations (id) on delete cascade,
  kind public.proof_kind not null,
  donation_id uuid references public.donations (id) on delete set null,
  offer_id uuid references public.offers (id) on delete set null,
  photo_paths text[] not null default '{}',  -- private bucket `proofs`
  amount bigint,
  currency public.currency_code,
  note text,
  -- Lia rule: never an identifiable child's face.
  no_child_face_confirmed boolean not null check (no_child_face_confirmed),
  created_by uuid references auth.users (id) on delete set null default auth.uid(),
  is_demo boolean not null default false,
  created_at timestamptz not null default now()
);

create index org_proofs_org_idx on public.org_proofs (org_id, created_at desc);

-- ---------------------------------------------------------------------------
-- Status changes
-- ---------------------------------------------------------------------------

-- Donors can only cancel their own pending donation; money fields never
-- change after creation, except by the team or the server.
create or replace function public.protect_donation()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if public.is_trusted_context() or public.is_admin() then
    if new.status = 'succeeded' and old.status <> 'succeeded' then
      new.paid_at := coalesce(new.paid_at, now());
    end if;
    return new;
  end if;
  if new.amount <> old.amount or new.currency <> old.currency or new.org_id <> old.org_id
     or new.provider <> old.provider or new.reference <> old.reference
     or new.payout_id is distinct from old.payout_id or new.paid_at is distinct from old.paid_at
     or new.donor_id is distinct from old.donor_id then
    raise exception 'Donation amounts cannot be changed' using errcode = '42501';
  end if;
  if new.status <> old.status
     and not (old.status in ('pending', 'awaiting_validation') and new.status = 'cancelled')
     and not (old.status = 'pending' and new.status = 'awaiting_validation') then
    raise exception 'Only the server can confirm a payment' using errcode = '42501';
  end if;
  return new;
end;
$$;

create trigger donations_protect before update on public.donations
  for each row execute function public.protect_donation();

-- Manual payment proof sent by the donor → donation waits for validation.
create or replace function public.protect_payment()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if public.is_trusted_context() or public.is_admin() then
    return new;
  end if;
  if tg_op = 'INSERT' then
    if new.provider <> 'manual' or new.status not in ('created', 'submitted')
       or new.validated_by is not null or new.validated_at is not null then
      raise exception 'Only manual payments can be declared from the app' using errcode = '42501';
    end if;
    return new;
  end if;
  if old.status not in ('created', 'submitted') or new.status not in ('created', 'submitted')
     or new.amount <> old.amount or new.currency <> old.currency
     or new.validated_by is distinct from old.validated_by
     or new.validated_at is distinct from old.validated_at then
    raise exception 'Only the Lia team can validate a payment' using errcode = '42501';
  end if;
  return new;
end;
$$;

create trigger payments_protect before insert or update on public.payments
  for each row execute function public.protect_payment();

create or replace function public.sync_donation_from_payment()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.status = 'submitted' then
    update public.donations set status = 'awaiting_validation'
     where id = new.donation_id and status = 'pending';
  elsif new.status = 'succeeded' then
    update public.donations set status = 'succeeded', paid_at = coalesce(paid_at, now())
     where id = new.donation_id and status in ('pending', 'awaiting_validation');
  elsif new.status = 'failed' then
    update public.donations set status = 'failed'
     where id = new.donation_id and status in ('pending', 'awaiting_validation');
  elsif new.status = 'refunded' then
    update public.donations set status = 'refunded' where id = new.donation_id;
  end if;
  return new;
end;
$$;

create trigger payments_sync_donation after insert or update of status on public.payments
  for each row execute function public.sync_donation_from_payment();

-- A receipt is issued as soon as a donation succeeds.
create or replace function public.issue_receipt()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.status = 'succeeded' and old.status <> 'succeeded' then
    insert into public.receipts (donation_id, donor_id, donation_amount, contribution_amount, currency, is_demo)
    values (
      new.id, new.donor_id, new.amount,
      coalesce((select amount from public.voluntary_contributions where donation_id = new.id), 0),
      new.currency, new.is_demo
    )
    on conflict (donation_id) do nothing;
  end if;
  return new;
end;
$$;

create trigger donations_issue_receipt after update of status on public.donations
  for each row execute function public.issue_receipt();

-- Admin: validates (or rejects) a manual Mobile Money payment.
create or replace function public.validate_manual_payment(payment uuid, accepted boolean, reason text default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not public.is_admin() then
    raise exception 'Only the Lia team can validate payments' using errcode = '42501';
  end if;
  update public.payments
     set status = case when accepted then 'succeeded'::public.payment_status else 'failed' end,
         validated_by = (select auth.uid()),
         validated_at = now(),
         failure_reason = case when accepted then null else reason end
   where id = payment and provider = 'manual' and status in ('created', 'submitted');
  if not found then
    raise exception 'Payment not found or already processed' using errcode = 'P0002';
  end if;
end;
$$;

-- ---------------------------------------------------------------------------
-- Row level security
-- ---------------------------------------------------------------------------

alter table public.donations enable row level security;
alter table public.voluntary_contributions enable row level security;
alter table public.payments enable row level security;
alter table public.payment_webhook_events enable row level security;
alter table public.payouts enable row level security;
alter table public.receipts enable row level security;
alter table public.org_proofs enable row level security;

-- Money is for managers only, not for simple members.
create policy "donations: donor, association manager or team read" on public.donations
  for select to authenticated
  using (donor_id = (select auth.uid()) or public.is_org_manager(org_id) or public.is_admin());

create policy "donations: donors create pending donations" on public.donations
  for insert to authenticated
  with check (
    donor_id = (select auth.uid())
    and status = 'pending'
    and paid_at is null and payout_id is null and not is_demo
    and public.is_org_visible(org_id)
  );

create policy "donations: donor or team update" on public.donations
  for update to authenticated
  using (donor_id = (select auth.uid()) or public.is_admin())
  with check (donor_id = (select auth.uid()) or public.is_admin());

-- The contribution to Lia is never shown to the association.
create policy "voluntary_contributions: donor or team read" on public.voluntary_contributions
  for select to authenticated
  using (donor_id = (select auth.uid()) or public.is_admin());

create policy "voluntary_contributions: donor adds to own pending donation" on public.voluntary_contributions
  for insert to authenticated
  with check (
    donor_id = (select auth.uid()) and not is_demo
    and exists (
      select 1 from public.donations d
      where d.id = donation_id and d.donor_id = (select auth.uid())
        and d.status = 'pending' and d.currency = voluntary_contributions.currency
    )
  );

create policy "payments: donor or team read" on public.payments
  for select to authenticated
  using (
    public.is_admin()
    or exists (select 1 from public.donations d where d.id = donation_id and d.donor_id = (select auth.uid()))
  );

create policy "payments: donor declares a manual payment" on public.payments
  for insert to authenticated
  with check (
    exists (
      select 1 from public.donations d
      where d.id = donation_id and d.donor_id = (select auth.uid())
        and d.status = 'pending' and d.provider = 'manual'
    )
  );

create policy "payments: donor completes, team validates" on public.payments
  for update to authenticated
  using (
    public.is_admin()
    or exists (select 1 from public.donations d where d.id = donation_id and d.donor_id = (select auth.uid()))
  )
  with check (
    public.is_admin()
    or exists (select 1 from public.donations d where d.id = donation_id and d.donor_id = (select auth.uid()))
  );

create policy "payment_webhook_events: team read" on public.payment_webhook_events
  for select to authenticated using (public.is_admin());

create policy "payouts: manager or team read" on public.payouts
  for select to authenticated using (public.is_org_manager(org_id) or public.is_admin());
create policy "payouts: team writes" on public.payouts
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

create policy "receipts: own or team read" on public.receipts
  for select to authenticated using (donor_id = (select auth.uid()) or public.is_admin());

create policy "org_proofs: association, related donor or team read" on public.org_proofs
  for select to authenticated
  using (
    public.is_org_member(org_id)
    or public.is_admin()
    or exists (select 1 from public.donations d where d.id = donation_id and d.donor_id = (select auth.uid()))
    or exists (select 1 from public.offers o where o.id = offer_id and o.donor_id = (select auth.uid()))
  );

create policy "org_proofs: association or team add" on public.org_proofs
  for insert to authenticated
  with check ((public.is_org_member(org_id) and not is_demo) or public.is_admin());

create policy "org_proofs: team changes" on public.org_proofs
  for update to authenticated using (public.is_admin()) with check (public.is_admin());
