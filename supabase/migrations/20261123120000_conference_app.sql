-- 18SEE conference app tables, beside the existing public registration form.
-- Anon insert/update/select on registrations stays so the website can keep saving drafts.
-- Authenticated access is limited to the signed-in attendee or an organiser.

alter table public.registrations
  add column if not exists photo_path text,
  add column if not exists spouse_photo_path text,
  add column if not exists auth_user_id uuid;

create unique index if not exists registrations_auth_user_id_unique
  on public.registrations (auth_user_id)
  where auth_user_id is not null;

create or replace function public.is_admin()
returns boolean
language sql
stable
as $$
  select coalesce(auth.jwt() -> 'app_metadata' ->> 'role', '') = 'admin';
$$;

create or replace function public.can_manage_admins()
returns boolean
language sql
stable
as $$
  select public.is_admin()
    and coalesce((auth.jwt() -> 'app_metadata' ->> 'can_manage_admins')::boolean, false);
$$;

create or replace function public.current_registration_id()
returns uuid
language sql
stable
as $$
  select nullif(auth.jwt() -> 'app_metadata' ->> 'registration_id', '')::uuid;
$$;

create or replace function public.prepare_registration_row()
returns trigger
language plpgsql
as $$
declare
  caller_role text := coalesce(auth.role(), '');
  jwt_role text := coalesce(auth.jwt() -> 'app_metadata' ->> 'role', '');
  is_staff boolean := caller_role = 'service_role' or jwt_role = 'admin';
  is_attendee boolean := false;
begin
  if tg_op = 'INSERT' then
    if new.participant_code is null or caller_role = 'anon' then
      new.participant_code := public.generate_participant_code();
    end if;
    if caller_role = 'anon' or not is_staff then
      new.details_verified := false;
      new.verified_at := null;
      new.mail_sent := false;
      new.mail_sent_at := null;
      new.photo_path := null;
      new.spouse_photo_path := null;
      new.auth_user_id := null;
    end if;
    return new;
  end if;

  if is_staff then
    return new;
  end if;

  -- The public form still updates a draft with the anon key. Only the
  -- identity, verification, and photo columns are reserved.
  new.id := old.id;
  new.created_at := old.created_at;
  new.participant_code := old.participant_code;
  new.details_verified := old.details_verified;
  new.verified_at := old.verified_at;
  new.mail_sent := old.mail_sent;
  new.mail_sent_at := old.mail_sent_at;
  new.auth_user_id := old.auth_user_id;

  is_attendee := jwt_role = 'attendee'
    and (
      auth.uid() = new.auth_user_id
      or auth.uid() = old.auth_user_id
      or new.id = public.current_registration_id()
    );

  if not is_attendee then
    new.photo_path := old.photo_path;
    new.spouse_photo_path := old.spouse_photo_path;
    return new;
  end if;

  new.status := old.status;
  new.full_name := old.full_name;
  new.badge_name := old.badge_name;
  new.email := old.email;
  new.mobile := old.mobile;
  new.designation := old.designation;
  new.affiliation := old.affiliation;
  new.department := old.department;
  new.country := old.country;
  new.category := old.category;
  new.iset_membership_number := old.iset_membership_number;
  new.student_id_path := old.student_id_path;
  new.registering_for_paper := old.registering_for_paper;
  new.paper_id := old.paper_id;
  new.paper_title := old.paper_title;
  new.corresponding_author := old.corresponding_author;
  new.bringing_companion := old.bringing_companion;
  new.companion_name := old.companion_name;
  new.companion_remarks := old.companion_remarks;
  new.billing_name := old.billing_name;
  new.billing_address := old.billing_address;
  new.gstin := old.gstin;
  new.food_preference := old.food_preference;
  new.consent := old.consent;
  new.fee_base := old.fee_base;
  new.fee_companion := old.fee_companion;
  new.fee_gst := old.fee_gst;
  new.fee_total := old.fee_total;
  new.fee_currency := old.fee_currency;
  new.receipt_path := old.receipt_path;

  if not coalesce(old.bringing_companion, false) or coalesce(trim(old.companion_name), '') = '' then
    new.spouse_photo_path := old.spouse_photo_path;
  end if;

  return new;
end;
$$;

drop policy if exists "Anyone can update registrations" on public.registrations;
create policy "Anon can update registrations"
on public.registrations for update
to anon
using (true)
with check (true);

drop policy if exists "Anyone can select own registration by id" on public.registrations;
create policy "Anon can select registrations"
on public.registrations for select
to anon
using (true);

drop policy if exists "Attendee reads own registration" on public.registrations;
create policy "Attendee reads own registration"
on public.registrations for select
to authenticated
using (auth_user_id = auth.uid() or id = public.current_registration_id());

drop policy if exists "Admin reads registrations" on public.registrations;
create policy "Admin reads registrations"
on public.registrations for select
to authenticated
using (public.is_admin());

drop policy if exists "Attendee updates own photos" on public.registrations;
create policy "Attendee updates own photos"
on public.registrations for update
to authenticated
using (auth_user_id = auth.uid() or id = public.current_registration_id())
with check (auth_user_id = auth.uid() or id = public.current_registration_id());

create table if not exists public.announcements (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  title text not null check (char_length(trim(title)) between 1 and 140),
  body text not null check (char_length(trim(body)) between 1 and 4000),
  published boolean not null default true,
  author_id uuid not null
);

drop trigger if exists announcements_updated_at on public.announcements;
create trigger announcements_updated_at
before update on public.announcements
for each row execute function public.set_registrations_updated_at();

alter table public.announcements enable row level security;

drop policy if exists "Authenticated reads published announcements" on public.announcements;
create policy "Authenticated reads published announcements"
on public.announcements for select
to authenticated
using (published or public.is_admin());

drop policy if exists "Admin writes announcements" on public.announcements;
create policy "Admin writes announcements"
on public.announcements for insert
to authenticated
with check (public.is_admin() and author_id = auth.uid());

drop policy if exists "Admin updates announcements" on public.announcements;
create policy "Admin updates announcements"
on public.announcements for update
to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists "Admin deletes announcements" on public.announcements;
create policy "Admin deletes announcements"
on public.announcements for delete
to authenticated
using (public.is_admin());

create table if not exists public.team_messages (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  registration_id uuid not null references public.registrations (id),
  category text not null check (category in ('registration', 'travel', 'accommodation', 'food', 'general')),
  body text not null check (char_length(trim(body)) between 1 and 1000),
  response text,
  responded_at timestamptz,
  responded_by uuid
);

create or replace function public.prepare_team_message()
returns trigger
language plpgsql
as $$
begin
  if public.is_admin() then
    return new;
  end if;

  if tg_op = 'INSERT' then
    new.registration_id := public.current_registration_id();
    new.response := null;
    new.responded_at := null;
    new.responded_by := null;
    return new;
  end if;

  new.registration_id := old.registration_id;
  new.category := old.category;
  new.body := old.body;
  new.response := old.response;
  new.responded_at := old.responded_at;
  new.responded_by := old.responded_by;
  return new;
end;
$$;

drop trigger if exists team_messages_prepare on public.team_messages;
create trigger team_messages_prepare
before insert or update on public.team_messages
for each row execute function public.prepare_team_message();

alter table public.team_messages enable row level security;

drop policy if exists "Attendee reads own messages" on public.team_messages;
create policy "Attendee reads own messages"
on public.team_messages for select
to authenticated
using (registration_id = public.current_registration_id() or public.is_admin());

drop policy if exists "Attendee sends a message" on public.team_messages;
create policy "Attendee sends a message"
on public.team_messages for insert
to authenticated
with check (registration_id = public.current_registration_id());

drop policy if exists "Admin replies to messages" on public.team_messages;
create policy "Admin replies to messages"
on public.team_messages for update
to authenticated
using (public.is_admin())
with check (public.is_admin());

create table if not exists public.attendance_scans (
  id uuid primary key default gen_random_uuid(),
  registration_id uuid not null references public.registrations (id),
  person text not null check (person in ('participant', 'spouse')),
  activity text not null check (activity in ('onsite_registration', 'day1', 'day2', 'day3')),
  scanned_at timestamptz not null default now(),
  scanned_by uuid not null,
  unique (registration_id, person, activity)
);

create index if not exists attendance_scans_activity_idx
  on public.attendance_scans (activity, scanned_at);

create or replace function public.prepare_attendance_scan()
returns trigger
language plpgsql
as $$
declare
  companion text;
  bringing boolean;
begin
  if not public.is_admin() then
    raise exception 'Only an organiser can record attendance';
  end if;

  if new.person = 'spouse' then
    select bringing_companion, companion_name
      into bringing, companion
      from public.registrations
      where id = new.registration_id;
    if not coalesce(bringing, false) or coalesce(trim(companion), '') = '' then
      raise exception 'This registration has no spouse';
    end if;
  end if;

  new.scanned_by := auth.uid();
  return new;
end;
$$;

drop trigger if exists attendance_scans_prepare on public.attendance_scans;
create trigger attendance_scans_prepare
before insert on public.attendance_scans
for each row execute function public.prepare_attendance_scan();

alter table public.attendance_scans enable row level security;

drop policy if exists "Admin reads attendance" on public.attendance_scans;
create policy "Admin reads attendance"
on public.attendance_scans for select
to authenticated
using (public.is_admin());

drop policy if exists "Admin records attendance" on public.attendance_scans;
create policy "Admin records attendance"
on public.attendance_scans for insert
to authenticated
with check (public.is_admin() and scanned_by = auth.uid());

create table if not exists public.app_settings (
  key text primary key,
  value jsonb not null,
  updated_at timestamptz not null default now()
);

insert into public.app_settings (key, value)
values ('attendance_preview', 'false'::jsonb)
on conflict (key) do nothing;

alter table public.app_settings enable row level security;

drop policy if exists "Admin reads settings" on public.app_settings;
create policy "Admin reads settings"
on public.app_settings for select
to authenticated
using (public.is_admin());

drop policy if exists "Managing admin updates settings" on public.app_settings;
create policy "Managing admin updates settings"
on public.app_settings for update
to authenticated
using (public.can_manage_admins())
with check (public.can_manage_admins());

create table if not exists public.organiser_profiles (
  user_id uuid primary key,
  email text not null,
  full_name text not null,
  can_manage_admins boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.organiser_profiles enable row level security;

drop policy if exists "Admin reads organisers" on public.organiser_profiles;
create policy "Admin reads organisers"
on public.organiser_profiles for select
to authenticated
using (public.is_admin());

create table if not exists public.login_attempts (
  id bigint generated always as identity primary key,
  attempted_at timestamptz not null default now(),
  ip text,
  code text,
  succeeded boolean not null default false
);

create index if not exists login_attempts_recent_idx
  on public.login_attempts (attempted_at desc);

alter table public.login_attempts enable row level security;

insert into storage.buckets (id, name, public)
values ('attendee-photos', 'attendee-photos', false)
on conflict (id) do nothing;

drop policy if exists "Attendee writes own photos" on storage.objects;
create policy "Attendee writes own photos"
on storage.objects for insert
to authenticated
with check (
  bucket_id = 'attendee-photos'
  and (storage.foldername(name))[1] = public.current_registration_id()::text
);

drop policy if exists "Attendee updates own photos" on storage.objects;
create policy "Attendee updates own photos"
on storage.objects for update
to authenticated
using (
  bucket_id = 'attendee-photos'
  and (storage.foldername(name))[1] = public.current_registration_id()::text
)
with check (
  bucket_id = 'attendee-photos'
  and (storage.foldername(name))[1] = public.current_registration_id()::text
);

drop policy if exists "Attendees and admins read photos" on storage.objects;
create policy "Attendees and admins read photos"
on storage.objects for select
to authenticated
using (
  bucket_id = 'attendee-photos'
  and (
    public.is_admin()
    or (storage.foldername(name))[1] = public.current_registration_id()::text
  )
);

grant select, update on public.registrations to authenticated;
grant select, insert, update, delete on public.announcements to authenticated;
grant select, insert, update on public.team_messages to authenticated;
grant select, insert on public.attendance_scans to authenticated;
grant select, update on public.app_settings to authenticated;
grant select on public.organiser_profiles to authenticated;

do $$
begin
  if not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'announcements'
  ) then
    alter publication supabase_realtime add table public.announcements;
  end if;
end $$;
