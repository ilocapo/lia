-- Lia · 8/8 · Demo data cleanup.
--
-- Demo rows (supabase/seed.sql) all have `is_demo = true`. Before going to
-- production, run once as an admin (or from the SQL editor):
--   select public.delete_demo_data();

create or replace function public.delete_demo_data()
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  result jsonb := '{}'::jsonb;
  t text;
  n bigint;
begin
  if not public.is_admin() and coalesce((select auth.role()), '') <> 'service_role'
     and session_user not in ('postgres', 'supabase_admin') then
    raise exception 'Only the Lia team can delete demo data' using errcode = '42501';
  end if;
  -- Children first; organizations last (cascades clean what is left).
  for t in select unnest(array[
    'messages', 'conversations', 'notifications', 'reports',
    'receipts', 'voluntary_contributions', 'payments', 'donations', 'payouts',
    'sponsorship_installments', 'sponsorships', 'sponsored_children',
    'collections', 'mission_applications', 'missions',
    'event_budget_lines', 'events', 'posts',
    'departure_registrations', 'offers', 'org_proofs',
    'need_items', 'needs', 'relay_slots', 'relay_points', 'drop_off_points', 'departures',
    'org_documents', 'org_photos', 'org_support_tasks', 'join_requests', 'organizations'
  ]) loop
    execute format('delete from public.%I where is_demo', t);
    get diagnostics n = row_count;
    result := result || jsonb_build_object(t, n);
  end loop;
  -- Demo accounts.
  delete from auth.users where id in (select id from public.profiles where is_demo);
  get diagnostics n = row_count;
  return result || jsonb_build_object('users', n);
end;
$$;

revoke execute on function public.delete_demo_data() from public, anon;
grant execute on function public.delete_demo_data() to authenticated;
