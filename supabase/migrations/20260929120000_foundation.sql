-- Lia · 1/8 · Foundation: enums, helpers, profiles, audit log.
--
-- Conventions
-- * Money: `bigint` in the smallest unit really used (whole francs for XOF,
--   cents for EUR) with a `currency` column ('XOF' | 'EUR').
-- * Every table has RLS enabled. Policies use `(select auth.uid())` so the
--   value is computed once per statement.
-- * `is_demo` marks demo rows (seed) so they can be wiped before production:
--   see `public.delete_demo_data()` in the last migration.

create extension if not exists pgcrypto with schema extensions;

-- ---------------------------------------------------------------------------
-- Enums
-- ---------------------------------------------------------------------------

-- Add future staff roles (e.g. 'relay') with `alter type app_role add value`.
create type public.app_role as enum ('donor', 'org_member', 'admin');
create type public.text_size_level as enum ('normal', 'large', 'extra_large');
create type public.app_language as enum ('fr', 'en');
-- How the donor's name is shown to associations and on collection pages.
create type public.public_name_mode as enum ('first_name_initial', 'first_name', 'anonymous');
create type public.currency_code as enum ('XOF', 'EUR');

-- ---------------------------------------------------------------------------
-- Generic helpers
-- ---------------------------------------------------------------------------

create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

-- Fixed parity 1 EUR = 655.957 XOF. Converts an amount in minor units to XOF.
create or replace function public.to_xof(amount bigint, currency public.currency_code)
returns bigint
language sql
immutable
set search_path = ''
as $$
  select case currency
    when 'XOF' then amount
    else round(amount::numeric / 100 * 655.957)::bigint
  end;
$$;

-- ---------------------------------------------------------------------------
-- Profiles
-- ---------------------------------------------------------------------------

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  role public.app_role not null default 'donor',
  first_name text check (char_length(first_name) <= 60),
  -- Only the initial of the last name is kept ("Ayaba K.").
  last_initial text check (char_length(last_initial) = 1),
  city text check (char_length(city) <= 80),
  country_code char(2) not null default 'BJ' check (country_code ~ '^[A-Z]{2}$'),
  language public.app_language not null default 'fr',
  text_size public.text_size_level not null default 'normal',
  -- Optional, never verified (used for WhatsApp links).
  phone text check (phone ~ '^\+[0-9]{6,15}$'),
  public_name public.public_name_mode not null default 'first_name_initial',
  adult_confirmed_at timestamptz,
  -- Consents: all off by default (GDPR).
  consent_news_email boolean not null default false,
  consent_analytics boolean not null default false,
  consents_updated_at timestamptz,
  -- Notification preferences chosen in Settings.
  notify_push boolean not null default true,
  notify_email boolean not null default true,
  notify_whatsapp boolean not null default true,
  -- Account deletion (Apple 5.1.1(v)): purged 30 days after the request.
  deletion_requested_at timestamptz,
  deleted_at timestamptz,
  is_demo boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

comment on table public.profiles is 'One row per user. Created automatically on sign-up.';

create trigger profiles_updated_at before update on public.profiles
  for each row execute function public.set_updated_at();

-- True when the statement does not come straight from the app: server code
-- (service role), migrations and seed (postgres), or a SECURITY DEFINER
-- function of this schema (which runs as its owner). Column-protection
-- triggers are SECURITY INVOKER and let trusted contexts through.
create or replace function public.is_trusted_context()
returns boolean
language sql
stable
set search_path = ''
as $$
  select current_user not in ('authenticated', 'anon')
      or coalesce((select auth.role()), '') = 'service_role';
$$;

-- Role checks. SECURITY DEFINER so they can be used inside RLS policies
-- without recursion; STABLE so Postgres caches them within a statement.
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.profiles
    where id = (select auth.uid()) and role = 'admin' and deleted_at is null
  );
$$;

-- Creates the profile when someone signs up (any provider).
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, first_name, language, country_code)
  values (
    new.id,
    nullif(new.raw_user_meta_data ->> 'first_name', ''),
    coalesce((new.raw_user_meta_data ->> 'language')::public.app_language, 'fr'),
    coalesce(nullif(new.raw_user_meta_data ->> 'country_code', ''), 'BJ')
  );
  return new;
end;
$$;

create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- Users edit their own profile but never their role or deletion state.
create or replace function public.protect_profile_columns()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if public.is_trusted_context() or public.is_admin() then
    return new;
  end if;
  if new.role is distinct from old.role
     or new.deleted_at is distinct from old.deleted_at
     or new.deletion_requested_at is distinct from old.deletion_requested_at
     or new.is_demo is distinct from old.is_demo then
    raise exception 'These profile fields cannot be changed directly'
      using errcode = '42501';
  end if;
  if new.consent_news_email is distinct from old.consent_news_email
     or new.consent_analytics is distinct from old.consent_analytics then
    new.consents_updated_at := now();
  end if;
  return new;
end;
$$;

create trigger profiles_protect before update on public.profiles
  for each row execute function public.protect_profile_columns();

alter table public.profiles enable row level security;

create policy "profiles: read own" on public.profiles
  for select to authenticated
  using (id = (select auth.uid()) or public.is_admin());

create policy "profiles: update own" on public.profiles
  for update to authenticated
  using (id = (select auth.uid()) or public.is_admin())
  with check (id = (select auth.uid()) or public.is_admin());

-- Name shown to others, following the user's privacy choice.
-- "Ayaba K." / "Ayaba" / "Anonyme".
create or replace function public.display_name(user_id uuid)
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select case
    when p.id is null or p.deleted_at is not null or p.public_name = 'anonymous'
      or p.first_name is null then 'Anonyme'
    when p.public_name = 'first_name' then p.first_name
    else p.first_name || coalesce(' ' || upper(p.last_initial) || '.', '')
  end
  from (select user_id as uid) x
  left join public.profiles p on p.id = x.uid;
$$;

-- Account deletion requested from the app (or the web form, once signed in).
create or replace function public.request_account_deletion()
returns timestamptz
language plpgsql
security definer
set search_path = ''
as $$
declare
  requested timestamptz;
begin
  update public.profiles
     set deletion_requested_at = coalesce(deletion_requested_at, now())
   where id = (select auth.uid())
  returning deletion_requested_at into requested;
  return requested;
end;
$$;

create or replace function public.cancel_account_deletion()
returns void
language sql
security definer
set search_path = ''
as $$
  update public.profiles set deletion_requested_at = null
   where id = (select auth.uid()) and deleted_at is null;
$$;

-- ---------------------------------------------------------------------------
-- Audit log (every admin action, and every action done "for" an association)
-- ---------------------------------------------------------------------------

create table public.audit_log (
  id bigint generated always as identity primary key,
  actor_id uuid references auth.users (id) on delete set null,
  actor_is_admin boolean not null default false,
  action text not null,
  entity text not null,
  entity_id text,
  -- Set when the Lia team acts for a "managed" association.
  on_behalf_of_org uuid,
  details jsonb not null default '{}',
  created_at timestamptz not null default now()
);

create index audit_log_entity_idx on public.audit_log (entity, entity_id);
create index audit_log_created_idx on public.audit_log (created_at desc);

alter table public.audit_log enable row level security;

create policy "audit_log: admins read" on public.audit_log
  for select to authenticated using (public.is_admin());

-- Attached to admin-managed tables: logs every change made by an admin.
-- Tables with an `org_id` column record it as `on_behalf_of_org`.
create or replace function public.audit_admin_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  row_data jsonb := to_jsonb(coalesce(new, old));
begin
  if not public.is_admin() then
    return coalesce(new, old);
  end if;
  insert into public.audit_log (actor_id, actor_is_admin, action, entity, entity_id, on_behalf_of_org, details)
  values (
    (select auth.uid()),
    true,
    lower(tg_op),
    tg_table_name,
    row_data ->> 'id',
    case when tg_table_name = 'organizations' then (row_data ->> 'id')::uuid
         else (row_data ->> 'org_id')::uuid end,
    case tg_op
      when 'UPDATE' then jsonb_build_object('before', to_jsonb(old), 'after', to_jsonb(new))
      else row_data
    end
  );
  return coalesce(new, old);
end;
$$;

create trigger profiles_audit after update or delete on public.profiles
  for each row execute function public.audit_admin_change();
