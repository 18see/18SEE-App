-- Organiser access is an allowlist of registration codes. The sign-in
-- function reads it with the service role. Admins can see the rows;
-- only a managing organiser can change them.

create table if not exists public.app_organisers (
  participant_code text primary key,
  email text not null,
  can_manage_admins boolean not null default false,
  created_at timestamptz not null default now(),
  constraint app_organisers_code check (participant_code ~ '^18SEE-[0-9]{4}$'),
  constraint app_organisers_email check (position('@' in email) > 1)
);

alter table public.app_organisers enable row level security;

drop policy if exists "Admins read organiser allowlist" on public.app_organisers;
create policy "Admins read organiser allowlist"
on public.app_organisers for select
to authenticated
using (public.is_admin());

drop policy if exists "Managing admins insert organiser allowlist" on public.app_organisers;
create policy "Managing admins insert organiser allowlist"
on public.app_organisers for insert
to authenticated
with check (public.can_manage_admins());

drop policy if exists "Managing admins update organiser allowlist" on public.app_organisers;
create policy "Managing admins update organiser allowlist"
on public.app_organisers for update
to authenticated
using (public.can_manage_admins())
with check (public.can_manage_admins());

drop policy if exists "Managing admins delete organiser allowlist" on public.app_organisers;
create policy "Managing admins delete organiser allowlist"
on public.app_organisers for delete
to authenticated
using (public.can_manage_admins());

grant select, insert, update, delete on public.app_organisers to authenticated;

insert into public.app_organisers (participant_code, email, can_manage_admins)
values ('18SEE-3987', 'darshanthakare05@gmail.com', true)
on conflict (participant_code) do update
set email = excluded.email,
    can_manage_admins = excluded.can_manage_admins;

-- Give this one registration an address only when it has none, so the
-- first organiser OTP has somewhere to go. Other rows are left alone.
update public.registrations
set email = 'darshanthakare05@gmail.com'
where participant_code = '18SEE-3987'
  and coalesce(btrim(email), '') = '';

drop policy if exists "Organisers set sign-in email" on public.registrations;
create policy "Organisers set sign-in email"
on public.registrations for update
to authenticated
using (public.is_admin())
with check (public.is_admin());
