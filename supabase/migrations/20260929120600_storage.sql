-- Lia · 7/8 · File storage.
--
-- Path convention: the first folder is the owner, so policies can check it.
--   public-media/orgs/<org_id>/…        photos of the place, news, events
--   org-documents/<org_id>/…            declaration, approval, manager ID (private)
--   proofs/<org_id>/…                   invoices and handover photos (private)
--   payment-proofs/<user_id>/…          manual Mobile Money screenshots (private)
--   message-photos/<conversation_id>/…  photos sent in a conversation (private)
--   receipts/<user_id>/…                receipt PDFs (private, written by the server)
-- Private files are read through signed URLs only.
-- Images are compressed on the phone (< 300 KB); limits here are a safety net.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('public-media', 'public-media', true, 2097152, array['image/webp', 'image/jpeg', 'image/png']),
  ('org-documents', 'org-documents', false, 5242880, array['image/webp', 'image/jpeg', 'image/png', 'application/pdf']),
  ('proofs', 'proofs', false, 2097152, array['image/webp', 'image/jpeg', 'image/png', 'application/pdf']),
  ('payment-proofs', 'payment-proofs', false, 2097152, array['image/webp', 'image/jpeg', 'image/png']),
  ('message-photos', 'message-photos', false, 2097152, array['image/webp', 'image/jpeg', 'image/png']),
  ('receipts', 'receipts', false, 1048576, array['application/pdf'])
on conflict (id) do nothing;

-- First folder of an object path, as uuid (null when it is not one).
create or replace function public.storage_owner(name text, depth int default 1)
returns uuid
language plpgsql
immutable
set search_path = ''
as $$
begin
  return (storage.foldername(name))[depth]::uuid;
exception when others then
  return null;
end;
$$;

-- public-media: anyone reads (public bucket); associations write in their folder.
create policy "public-media: association or team write" on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'public-media' and (storage.foldername(name))[1] = 'orgs'
    and (public.is_org_member(public.storage_owner(name, 2)) or public.is_admin())
  );
create policy "public-media: association or team change" on storage.objects
  for update to authenticated
  using (
    bucket_id = 'public-media' and (storage.foldername(name))[1] = 'orgs'
    and (public.is_org_member(public.storage_owner(name, 2)) or public.is_admin())
  );
create policy "public-media: association or team delete" on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'public-media' and (storage.foldername(name))[1] = 'orgs'
    and (public.is_org_member(public.storage_owner(name, 2)) or public.is_admin())
  );

-- org-documents: the association's managers and the team only.
create policy "org-documents: manager or team read" on storage.objects
  for select to authenticated
  using (bucket_id = 'org-documents'
         and (public.is_org_manager(public.storage_owner(name)) or public.is_admin()));
create policy "org-documents: manager or team upload" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'org-documents'
              and (public.is_org_manager(public.storage_owner(name)) or public.is_admin()));
create policy "org-documents: team delete" on storage.objects
  for delete to authenticated
  using (bucket_id = 'org-documents' and public.is_admin());

-- proofs: the association writes; the related donor reads through org_proofs
-- (signed URL created by the server), the team reads everything.
create policy "proofs: association or team read" on storage.objects
  for select to authenticated
  using (bucket_id = 'proofs'
         and (public.is_org_member(public.storage_owner(name)) or public.is_admin()));
create policy "proofs: association or team upload" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'proofs'
              and (public.is_org_member(public.storage_owner(name)) or public.is_admin()));

-- payment-proofs: the donor's own folder, and the team.
create policy "payment-proofs: own or team read" on storage.objects
  for select to authenticated
  using (bucket_id = 'payment-proofs'
         and (public.storage_owner(name) = (select auth.uid()) or public.is_admin()));
create policy "payment-proofs: own upload" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'payment-proofs' and public.storage_owner(name) = (select auth.uid()));

-- message-photos: participants of the conversation.
create policy "message-photos: participants read" on storage.objects
  for select to authenticated
  using (bucket_id = 'message-photos'
         and public.is_conversation_participant(public.storage_owner(name)));
create policy "message-photos: participants upload" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'message-photos'
              and public.is_conversation_participant(public.storage_owner(name)));

-- receipts: the donor reads their own; only the server writes.
create policy "receipts: own or team read" on storage.objects
  for select to authenticated
  using (bucket_id = 'receipts'
         and (public.storage_owner(name) = (select auth.uid()) or public.is_admin()));
