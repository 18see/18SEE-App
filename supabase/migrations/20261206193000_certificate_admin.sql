-- Organisers attach a presenting-author PDF. Attendees never read this
-- table or bucket; certificate-download signs a short link after the
-- campus IP check. The live ranges stay in the IITR_CIDRS secret.
-- IIT Roorkee publishes 103.37.200.0/23 (AS131226).

grant select, insert, update, delete on public.author_certificates to authenticated;

drop policy if exists "Admins manage author certificates" on public.author_certificates;
create policy "Admins manage author certificates"
on public.author_certificates for all
to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists "Admins read certificate files" on storage.objects;
create policy "Admins read certificate files"
on storage.objects for select
to authenticated
using (bucket_id = 'certificates' and public.is_admin());

drop policy if exists "Admins add certificate files" on storage.objects;
create policy "Admins add certificate files"
on storage.objects for insert
to authenticated
with check (bucket_id = 'certificates' and public.is_admin());

drop policy if exists "Admins replace certificate files" on storage.objects;
create policy "Admins replace certificate files"
on storage.objects for update
to authenticated
using (bucket_id = 'certificates' and public.is_admin())
with check (bucket_id = 'certificates' and public.is_admin());
