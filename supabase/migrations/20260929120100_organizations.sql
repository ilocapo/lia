-- Lia · 2/8 · Associations: organizations, members, invitation codes,
-- join requests, documents, photos, support checklist.
--
-- Associations never sign up alone. Circuit (docs/PROMPT_LIA_V1.md §2):
-- join request → call → on-site visit → admin enters the visit sheet →
-- admin publishes ("Vérifiée par Lia", valid 12 months) → invitation code →
-- the manager activates the space, or the association stays "managed by Lia".

create type public.org_status as enum ('invited', 'active', 'suspended');
create type public.org_kind as enum ('orphanage', 'day_centre', 'association', 'school', 'other');
create type public.org_member_role as enum ('manager', 'member');
create type public.join_request_status as enum ('to_call', 'visit_planned', 'accepted', 'refused');
create type public.org_document_kind as enum (
  'declaration_receipt',  -- récépissé de déclaration
  'orphanage_approval',   -- agrément pour un orphelinat
  'manager_id',           -- pièce d'identité de la responsable
  'other'
);
create type public.support_task_kind as enum (
  'documents_up_to_date',
  'mobile_money_account',
  'online_procedures',
  'app_training',
  'other'
);
create type public.task_status as enum ('todo', 'in_progress', 'done');

-- ---------------------------------------------------------------------------
-- Organizations
-- ---------------------------------------------------------------------------

create table public.organizations (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  name text not null check (char_length(name) between 2 and 120),
  short_name text not null check (char_length(short_name) between 2 and 40),
  kind public.org_kind not null default 'association',
  status public.org_status not null default 'invited',
  -- The Lia team runs the space for associations without a smartphone.
  managed_by_lia boolean not null default false,
  city text not null,
  area text,
  address text,
  latitude double precision check (latitude between -90 and 90),
  longitude double precision check (longitude between -180 and 180),
  beneficiaries_count integer check (beneficiaries_count >= 0),
  beneficiaries_label text,          -- "38 enfants de 3 à 16 ans"
  founded_year smallint check (founded_year between 1900 and 2100),
  story text,
  mission text[] not null default '{}',
  lead_name text,                     -- "Mme Sylvie Houénou, directrice"
  staff_label text,                   -- "6 éducatrices, 1 cuisinière"
  video_url text,
  whatsapp_phone text check (whatsapp_phone ~ '^\+[0-9]{6,15}$'),
  mobile_money_number text,           -- account in the association's name
  -- Visit and two-person verification.
  visit_by text,                      -- the Lia relay who visited
  visit_date date,
  verified_at date,                   -- set by an admin on publication
  verified_by uuid references auth.users (id) on delete set null,
  verification_expires_at date generated always as ((verified_at + interval '12 months')::date) stored,
  published_at timestamptz,
  published_by uuid references auth.users (id) on delete set null,
  suspended_reason text,
  is_demo boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index organizations_city_idx on public.organizations (city);
create index organizations_expiry_idx on public.organizations (verification_expires_at);

create trigger organizations_updated_at before update on public.organizations
  for each row execute function public.set_updated_at();
create trigger organizations_audit after insert or update or delete on public.organizations
  for each row execute function public.audit_admin_change();

-- Badge shown to donors.
-- 'verified': verified less than 12 months ago · 'to_renew': expired ·
-- 'pending': never verified.
create or replace function public.verification_state(o public.organizations)
returns text
language sql
stable
set search_path = ''
as $$
  select case
    when o.verified_at is null then 'pending'
    when o.verification_expires_at < current_date then 'to_renew'
    else 'verified'
  end;
$$;

-- Days before the verification expires (reminder 30 days before, in the back-office).
create or replace function public.verification_days_left(o public.organizations)
returns integer
language sql
stable
set search_path = ''
as $$
  select case when o.verification_expires_at is null then null
              else o.verification_expires_at - current_date end;
$$;

-- ---------------------------------------------------------------------------
-- Members
-- ---------------------------------------------------------------------------

create table public.org_members (
  org_id uuid not null references public.organizations (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  -- manager: everything · member: publish and reply, no access to money.
  role public.org_member_role not null default 'member',
  created_at timestamptz not null default now(),
  primary key (org_id, user_id)
);

create index org_members_user_idx on public.org_members (user_id);

create or replace function public.is_org_member(org uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.org_members
    where org_id = org and user_id = (select auth.uid())
  );
$$;

create or replace function public.is_org_manager(org uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.org_members
    where org_id = org and user_id = (select auth.uid()) and role = 'manager'
  );
$$;

-- Visible to donors and guests: published and not suspended.
create or replace function public.is_org_visible(org uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.organizations
    where id = org and published_at is not null and status <> 'suspended'
  );
$$;

-- Members keep the profile role 'org_member' in sync.
create or replace function public.sync_member_role()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    update public.profiles set role = 'org_member'
     where id = new.user_id and role = 'donor';
    return new;
  end if;
  if not exists (select 1 from public.org_members where user_id = old.user_id) then
    update public.profiles set role = 'donor'
     where id = old.user_id and role = 'org_member';
  end if;
  return old;
end;
$$;

create trigger org_members_sync_role after insert or delete on public.org_members
  for each row execute function public.sync_member_role();
create trigger org_members_audit after insert or update or delete on public.org_members
  for each row execute function public.audit_admin_change();

-- Managers and members may edit the presentation, but not the status,
-- verification or publication, which stay with the Lia team.
create or replace function public.protect_organization_columns()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if public.is_trusted_context() or public.is_admin() then
    return new;
  end if;
  if new.status is distinct from old.status
     or new.managed_by_lia is distinct from old.managed_by_lia
     or new.slug is distinct from old.slug
     or new.visit_by is distinct from old.visit_by
     or new.visit_date is distinct from old.visit_date
     or new.verified_at is distinct from old.verified_at
     or new.verified_by is distinct from old.verified_by
     or new.published_at is distinct from old.published_at
     or new.published_by is distinct from old.published_by
     or new.suspended_reason is distinct from old.suspended_reason
     or new.is_demo is distinct from old.is_demo then
    raise exception 'Only the Lia team can change verification, publication or status'
      using errcode = '42501';
  end if;
  -- The Mobile Money number is money: managers only.
  if new.mobile_money_number is distinct from old.mobile_money_number
     and not public.is_org_manager(old.id) then
    raise exception 'Only the manager can change the Mobile Money number'
      using errcode = '42501';
  end if;
  return new;
end;
$$;

create trigger organizations_protect before update on public.organizations
  for each row execute function public.protect_organization_columns();

alter table public.organizations enable row level security;
alter table public.org_members enable row level security;

create policy "organizations: public read when published" on public.organizations
  for select to anon, authenticated
  using (
    (published_at is not null and status <> 'suspended')
    or public.is_org_member(id)
    or public.is_admin()
  );

create policy "organizations: admins create" on public.organizations
  for insert to authenticated with check (public.is_admin());

create policy "organizations: members or admins update" on public.organizations
  for update to authenticated
  using (public.is_org_member(id) or public.is_admin())
  with check (public.is_org_member(id) or public.is_admin());

create policy "organizations: admins delete" on public.organizations
  for delete to authenticated using (public.is_admin());

create policy "org_members: read own team" on public.org_members
  for select to authenticated
  using (user_id = (select auth.uid()) or public.is_org_member(org_id) or public.is_admin());

create policy "org_members: managers or admins add" on public.org_members
  for insert to authenticated
  with check (public.is_org_manager(org_id) or public.is_admin());

create policy "org_members: managers or admins change" on public.org_members
  for update to authenticated
  using (public.is_org_manager(org_id) or public.is_admin())
  with check (public.is_org_manager(org_id) or public.is_admin());

create policy "org_members: managers, admins or self remove" on public.org_members
  for delete to authenticated
  using (public.is_org_manager(org_id) or public.is_admin() or user_id = (select auth.uid()));

-- ---------------------------------------------------------------------------
-- Invitation codes (6 digits, single use, tied to the manager, 14 days)
-- ---------------------------------------------------------------------------

create table public.invitation_codes (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations (id) on delete cascade,
  -- Only a hash is stored; the code is shown once to the admin.
  code_hash text not null,
  for_name text not null,
  for_phone text check (for_phone ~ '^\+[0-9]{6,15}$'),
  role public.org_member_role not null default 'manager',
  created_by uuid references auth.users (id) on delete set null,
  created_at timestamptz not null default now(),
  expires_at timestamptz not null default now() + interval '14 days',
  used_at timestamptz,
  used_by uuid references auth.users (id) on delete set null,
  revoked_at timestamptz
);

create index invitation_codes_org_idx on public.invitation_codes (org_id);

create trigger invitation_codes_audit after insert or update or delete on public.invitation_codes
  for each row execute function public.audit_admin_change();

alter table public.invitation_codes enable row level security;

create policy "invitation_codes: admins only" on public.invitation_codes
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- Failed or successful attempts, to slow down guessing.
create table public.invitation_attempts (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  succeeded boolean not null,
  created_at timestamptz not null default now()
);

create index invitation_attempts_user_idx on public.invitation_attempts (user_id, created_at desc);

alter table public.invitation_attempts enable row level security;

create policy "invitation_attempts: admins read" on public.invitation_attempts
  for select to authenticated using (public.is_admin());

-- Admin: creates a new code for an association (older unused codes are revoked).
-- Returns the clear code, to send by WhatsApp. It is never stored in clear.
create or replace function public.create_invitation_code(
  org uuid,
  manager_name text,
  manager_phone text default null,
  member_role public.org_member_role default 'manager'
)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  code text := lpad((floor(random() * 1000000))::int::text, 6, '0');
begin
  if not public.is_admin() then
    raise exception 'Only the Lia team can create invitation codes' using errcode = '42501';
  end if;
  update public.invitation_codes set revoked_at = now()
   where org_id = org and used_at is null and revoked_at is null;
  insert into public.invitation_codes (org_id, code_hash, for_name, for_phone, role, created_by)
  values (org, extensions.crypt(code, extensions.gen_salt('bf')), manager_name, manager_phone,
          member_role, (select auth.uid()));
  return code;
end;
$$;

-- The manager activates the association space with the code.
-- Returns the association id, or null when the code is wrong or expired (no
-- exception, so the failed attempt stays recorded). At most 5 failed attempts
-- per hour per user.
create or replace function public.redeem_invitation_code(code text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := (select auth.uid());
  invite public.invitation_codes;
  failures integer;
begin
  if me is null then
    raise exception 'Sign in first' using errcode = '42501';
  end if;
  select count(*) into failures from public.invitation_attempts
   where user_id = me and not succeeded and created_at > now() - interval '1 hour';
  if failures >= 5 then
    raise exception 'Too many attempts, try again in an hour' using errcode = 'P0001', hint = 'too_many_attempts';
  end if;

  select * into invite from public.invitation_codes
   where used_at is null and revoked_at is null and expires_at > now()
     and code_hash = extensions.crypt(code, code_hash)
   limit 1;

  insert into public.invitation_attempts (user_id, succeeded) values (me, invite.id is not null);
  if invite.id is null then
    return null;
  end if;

  update public.invitation_codes set used_at = now(), used_by = me where id = invite.id;
  insert into public.org_members (org_id, user_id, role) values (invite.org_id, me, invite.role)
    on conflict (org_id, user_id) do update set role = excluded.role;
  -- The association now runs its own space.
  update public.organizations
     set status = case when status = 'invited' then 'active' else status end,
         managed_by_lia = false
   where id = invite.org_id;
  insert into public.audit_log (actor_id, action, entity, entity_id, on_behalf_of_org)
  values (me, 'redeem_invitation', 'invitation_codes', invite.id::text, invite.org_id);
  return invite.org_id;
end;
$$;

-- ---------------------------------------------------------------------------
-- Join requests ("Vous êtes une association ?")
-- ---------------------------------------------------------------------------

create table public.join_requests (
  id uuid primary key default gen_random_uuid(),
  org_name text not null check (char_length(org_name) between 2 and 120),
  org_kind public.org_kind not null default 'association',
  city text not null check (char_length(city) between 2 and 80),
  manager_name text not null check (char_length(manager_name) between 2 and 80),
  whatsapp_phone text not null check (whatsapp_phone ~ '^\+[0-9]{6,15}$'),
  message text check (char_length(message) <= 2000),
  status public.join_request_status not null default 'to_call',
  internal_notes text,
  -- Null when sent without an account.
  created_by uuid references auth.users (id) on delete set null default auth.uid(),
  handled_by uuid references auth.users (id) on delete set null,
  org_id uuid references public.organizations (id) on delete set null,
  is_demo boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create trigger join_requests_updated_at before update on public.join_requests
  for each row execute function public.set_updated_at();
create trigger join_requests_audit after update or delete on public.join_requests
  for each row execute function public.audit_admin_change();

alter table public.join_requests enable row level security;

-- Anyone can send a request; only the new-request fields are accepted.
create policy "join_requests: anyone sends" on public.join_requests
  for insert to anon, authenticated
  with check (
    status = 'to_call' and internal_notes is null and handled_by is null
    and org_id is null and not is_demo
    and (created_by is null or created_by = (select auth.uid()))
  );

create policy "join_requests: admins read" on public.join_requests
  for select to authenticated using (public.is_admin());

create policy "join_requests: admins update" on public.join_requests
  for update to authenticated using (public.is_admin()) with check (public.is_admin());

create policy "join_requests: admins delete" on public.join_requests
  for delete to authenticated using (public.is_admin());

-- ---------------------------------------------------------------------------
-- Documents (private bucket `org-documents`) and photos of the place
-- ---------------------------------------------------------------------------

create table public.org_documents (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations (id) on delete cascade,
  kind public.org_document_kind not null,
  label text,
  storage_path text not null,       -- in the private bucket, read with signed URLs
  verified_at date,
  verified_by uuid references auth.users (id) on delete set null,
  uploaded_by uuid references auth.users (id) on delete set null default auth.uid(),
  is_demo boolean not null default false,
  created_at timestamptz not null default now()
);

create index org_documents_org_idx on public.org_documents (org_id);

create trigger org_documents_audit after insert or update or delete on public.org_documents
  for each row execute function public.audit_admin_change();

alter table public.org_documents enable row level security;

-- Donors see which documents Lia checked (the files stay private).
create policy "org_documents: verified ones are public" on public.org_documents
  for select to anon, authenticated
  using (
    (verified_at is not null and public.is_org_visible(org_id))
    or public.is_org_member(org_id)
    or public.is_admin()
  );

create policy "org_documents: managers or admins add" on public.org_documents
  for insert to authenticated
  with check ((public.is_org_manager(org_id) and verified_at is null) or public.is_admin());

create policy "org_documents: admins change" on public.org_documents
  for update to authenticated using (public.is_admin()) with check (public.is_admin());

create policy "org_documents: admins delete" on public.org_documents
  for delete to authenticated using (public.is_admin());

-- Photos of the place, never an identifiable child (public bucket `public-media`).
create table public.org_photos (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations (id) on delete cascade,
  storage_path text,
  -- Demo data points to an illustration of the app instead of a file.
  illustration text,
  caption text,
  sort smallint not null default 0,
  no_identifiable_child boolean not null default false check (no_identifiable_child),
  is_demo boolean not null default false,
  created_at timestamptz not null default now(),
  check (storage_path is not null or illustration is not null)
);

create index org_photos_org_idx on public.org_photos (org_id, sort);

alter table public.org_photos enable row level security;

create policy "org_photos: public read" on public.org_photos
  for select to anon, authenticated
  using (public.is_org_visible(org_id) or public.is_org_member(org_id) or public.is_admin());

create policy "org_photos: members or admins write" on public.org_photos
  for all to authenticated
  using (public.is_org_member(org_id) or public.is_admin())
  with check (public.is_org_member(org_id) or public.is_admin());

-- ---------------------------------------------------------------------------
-- Support checklist ("Accompagnement"), internal to the Lia team
-- ---------------------------------------------------------------------------

create table public.org_support_tasks (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations (id) on delete cascade,
  kind public.support_task_kind not null,
  label text,
  status public.task_status not null default 'todo',
  internal_notes text,
  updated_by uuid references auth.users (id) on delete set null default auth.uid(),
  is_demo boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index org_support_tasks_org_idx on public.org_support_tasks (org_id);

create trigger org_support_tasks_updated_at before update on public.org_support_tasks
  for each row execute function public.set_updated_at();

alter table public.org_support_tasks enable row level security;

create policy "org_support_tasks: admins only" on public.org_support_tasks
  for all to authenticated using (public.is_admin()) with check (public.is_admin());
