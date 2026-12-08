-- Conference content: programme, FAQ, campus, medical, capacities, stars,
-- device tokens, login OTP, spouse pairing, certificates, and the chat pack.
-- Does not delete or rewrite public.registrations rows.

-- Programme. Times are UTC. The app shows Asia/Kolkata.
create table if not exists public.sessions (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(trim(title)) between 1 and 200),
  track text not null default '',
  room text not null default '',
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  day_key text not null,
  sort_order integer not null default 0,
  published boolean not null default false,
  description text not null default '',
  created_at timestamptz not null default now(),
  constraint sessions_time_order check (ends_at > starts_at)
);

alter table public.sessions enable row level security;

drop policy if exists "Authenticated reads published sessions" on public.sessions;
create policy "Authenticated reads published sessions"
on public.sessions for select
to authenticated
using (published or public.is_admin());

drop policy if exists "Admin writes sessions" on public.sessions;
create policy "Admin writes sessions"
on public.sessions for all
to authenticated
using (public.is_admin())
with check (public.is_admin());

insert into public.sessions (title, track, room, starts_at, ends_at, day_key, sort_order, published, description)
select seed.title, seed.track, seed.room, seed.starts_at, seed.ends_at, seed.day_key, seed.sort_order, true, seed.description
from (
  values
    ('Opening ceremony', 'Plenary', 'Department of Earthquake Engineering', timestamptz '2026-12-10 04:00:00+00', timestamptz '2026-12-10 05:00:00+00', '2026-12-10', 1, 'Sample Day 1 item. Replace from the website programme.'),
    ('Lunch', 'Meal', 'Symposium lunch venue', timestamptz '2026-12-10 07:30:00+00', timestamptz '2026-12-10 08:30:00+00', '2026-12-10', 2, 'Sample meal. Edit the time in the Table Editor.'),
    ('Technical sessions', 'Technical', 'Department of Earthquake Engineering', timestamptz '2026-12-11 03:30:00+00', timestamptz '2026-12-11 10:30:00+00', '2026-12-11', 1, 'Sample Day 2 item.'),
    ('Closing ceremony', 'Plenary', 'Department of Earthquake Engineering', timestamptz '2026-12-12 10:00:00+00', timestamptz '2026-12-12 11:00:00+00', '2026-12-12', 1, 'Sample Day 3 item.')
) as seed(title, track, room, starts_at, ends_at, day_key, sort_order, description)
where not exists (
  select 1 from public.sessions existing
  where existing.title = seed.title and existing.day_key = seed.day_key
);

-- Personal stars. One row per attendee and session.
create table if not exists public.session_stars (
  registration_id uuid not null references public.registrations (id) on delete cascade,
  session_id uuid not null references public.sessions (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (registration_id, session_id)
);

alter table public.session_stars enable row level security;

drop policy if exists "Attendee reads own stars" on public.session_stars;
create policy "Attendee reads own stars"
on public.session_stars for select
to authenticated
using (registration_id = public.current_registration_id());

drop policy if exists "Attendee adds own stars" on public.session_stars;
create policy "Attendee adds own stars"
on public.session_stars for insert
to authenticated
with check (registration_id = public.current_registration_id());

drop policy if exists "Attendee removes own stars" on public.session_stars;
create policy "Attendee removes own stars"
on public.session_stars for delete
to authenticated
using (registration_id = public.current_registration_id());

-- FAQ. Organisers edit rows in the Table Editor. Attendees see published only.
create table if not exists public.faq_items (
  id uuid primary key default gen_random_uuid(),
  question text not null check (char_length(trim(question)) between 1 and 300),
  answer_md text not null check (char_length(trim(answer_md)) between 1 and 4000),
  sort_order integer not null default 0,
  published boolean not null default true,
  locale text not null default 'en'
);

alter table public.faq_items enable row level security;

drop policy if exists "Authenticated reads published faq" on public.faq_items;
create policy "Authenticated reads published faq"
on public.faq_items for select
to authenticated
using (published or public.is_admin());

drop policy if exists "Admin writes faq" on public.faq_items;
create policy "Admin writes faq"
on public.faq_items for all
to authenticated
using (public.is_admin())
with check (public.is_admin());

insert into public.faq_items (question, answer_md, sort_order)
select seed.question, seed.answer_md, seed.sort_order
from (
  values
    ('Which airport should I use?', 'The nearest airport is Dehradun (Jolly Grant). Delhi is the usual international gateway. Edit this answer if the organisers name a preferred airport.', 10),
    ('How do I travel from Delhi to Roorkee?', 'Roorkee station is on the Delhi–Haridwar line. Taxis also run from Delhi, about 180 km. Confirm the current pickup note here before the symposium.', 20),
    ('Is there a campus pickup?', 'If a shuttle is arranged, this answer is where it will be described. Until then, use a taxi to the Department of Earthquake Engineering.', 30),
    ('Where is the kit desk?', 'Registration and the kit desk are at the symposium venue in the Department of Earthquake Engineering, IIT Roorkee.', 40),
    ('How do I join campus Wi-Fi?', 'Collect the guest Wi-Fi details at the kit desk. They can change without an app update.', 50),
    ('What if I need step-free access?', 'Write to the organisers through Contact before you travel, and mention mobility or other access needs.', 60),
    ('Which currency should I carry?', 'Indian rupees (INR). Card payment is common in Roorkee; keep some cash for local travel.', 70),
    ('What is the emergency number?', 'Call 112 for national emergency services. On campus, the Institute Hospital emergency line is 01332-284260 (local 202). See Medical for the current list.', 80),
    ('Where is medical help?', 'Open Medical in the app. Emergency care at the Institute Hospital is 24×7. OPD is closed on Sundays and gazetted holidays.', 90),
    ('How long is a presentation?', 'Follow the slot on Programme. If your format changes, the organisers will edit that session.', 100),
    ('What if a presenting author cannot attend?', 'Tell the organising committee through Contact as early as you can so the session can be adjusted.', 110),
    ('Where are schedule changes posted?', 'Published changes appear on the Announcements tab. Programme times come from the sessions table.', 120),
    ('Who do I contact during the symposium?', 'Use Contact in the app. That reaches the organising team tied to your registration.', 130)
) as seed(question, answer_md, sort_order)
where not exists (
  select 1 from public.faq_items existing where existing.question = seed.question
);

-- Campus places, including medical. Edit without an app release.
-- Medical numbers below are the ones published on iitr.ac.in/Hospital and
-- the institute safety page (emergency 01332-284260 / local 202, reception
-- 01332-286030) plus the national emergency number 112. Confirm before the event.
create table if not exists public.campus_places (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(trim(name)) between 1 and 160),
  category text not null default 'campus',
  description text not null default '',
  phone text,
  lat double precision,
  lng double precision,
  maps_url text not null default '',
  sort_order integer not null default 0,
  published boolean not null default true
);

alter table public.campus_places enable row level security;

drop policy if exists "Authenticated reads published places" on public.campus_places;
create policy "Authenticated reads published places"
on public.campus_places for select
to authenticated
using (published or public.is_admin());

drop policy if exists "Admin writes places" on public.campus_places;
create policy "Admin writes places"
on public.campus_places for all
to authenticated
using (public.is_admin())
with check (public.is_admin());

insert into public.campus_places (name, category, description, phone, maps_url, sort_order)
select seed.name, seed.category, seed.description, seed.phone, seed.maps_url, seed.sort_order
from (
  values
    ('Department of Earthquake Engineering', 'venue', 'Symposium venue.', null::text, 'https://www.google.com/maps/search/?api=1&query=Department+of+Earthquake+Engineering+IIT+Roorkee', 10),
    ('Registration and kit desk', 'desk', 'Collect your badge and kit here.', null::text, 'https://www.google.com/maps/search/?api=1&query=Department+of+Earthquake+Engineering+IIT+Roorkee', 20),
    ('IIT Roorkee guest house', 'stay', 'Campus guest house. Ask the desk which block you are in.', null::text, 'https://www.google.com/maps/search/?api=1&query=IIT+Roorkee+Guest+House', 30),
    ('Symposium lunch venue', 'meal', 'Edit this row when the meal hall is confirmed.', null::text, 'https://www.google.com/maps/search/?api=1&query=IIT+Roorkee', 40),
    ('Wi-Fi help desk', 'help', 'Guest network details are issued with the kit.', null::text, 'https://www.google.com/maps/search/?api=1&query=Department+of+Earthquake+Engineering+IIT+Roorkee', 50),
    ('Emergency assembly point', 'safety', 'Follow the stewards if an alarm sounds. Edit this pin when the point is marked.', null::text, 'https://www.google.com/maps/search/?api=1&query=IIT+Roorkee+main+building', 60),
    ('Institute Hospital emergency', 'medical', '24×7 emergency and ambulance. On the campus phone network dial 202. OPD is closed on Sundays and gazetted holidays.', '01332-284260', 'https://www.google.com/maps/search/?api=1&query=IIT+Roorkee+Hospital', 70),
    ('Institute Hospital reception', 'medical', 'Registration counter and reception.', '01332-286030', 'https://www.google.com/maps/search/?api=1&query=IIT+Roorkee+Hospital', 80),
    ('National emergency', 'medical', 'India emergency number, if you are off the campus network.', '112', 'https://www.google.com/maps/search/?api=1&query=IIT+Roorkee+Hospital', 90)
) as seed(name, category, description, phone, maps_url, sort_order)
where not exists (
  select 1 from public.campus_places existing where existing.name = seed.name
);

-- Extra chat notes. The bot also reads published FAQ, sessions, and places,
-- so editing those tables updates answers without an app release.
create table if not exists public.knowledge_chunks (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  body text not null,
  source text not null default 'note',
  published boolean not null default true,
  updated_at timestamptz not null default now()
);

alter table public.knowledge_chunks enable row level security;

drop policy if exists "Authenticated reads published knowledge" on public.knowledge_chunks;
create policy "Authenticated reads published knowledge"
on public.knowledge_chunks for select
to authenticated
using (published or public.is_admin());

drop policy if exists "Admin writes knowledge" on public.knowledge_chunks;
create policy "Admin writes knowledge"
on public.knowledge_chunks for all
to authenticated
using (public.is_admin())
with check (public.is_admin());

-- category_key must equal registrations.category.
-- To add a category, insert a row. Set active = false to hide it. No app release.
-- Counts include a registration when details_verified is true, or status is
-- submitted or verified. Drafts are excluded. remaining is computed on read.
-- Change capacity here and the next refresh shows the new remaining.
create table if not exists public.registration_capacities (
  category_key text primary key,
  label text not null,
  capacity integer not null default 0 check (capacity >= 0),
  sort_order integer not null default 0,
  active boolean not null default true
);

alter table public.registration_capacities enable row level security;

drop policy if exists "Authenticated reads active capacities" on public.registration_capacities;
create policy "Authenticated reads active capacities"
on public.registration_capacities for select
to authenticated
using (active or public.is_admin());

drop policy if exists "Admin writes capacities" on public.registration_capacities;
create policy "Admin writes capacities"
on public.registration_capacities for all
to authenticated
using (public.is_admin())
with check (public.is_admin());

insert into public.registration_capacities (category_key, label, capacity, sort_order)
values
  ('SAARC Delegates', 'SAARC Delegates', 80, 10),
  ('ISET Member', 'ISET Member', 200, 20),
  ('Student', 'Student', 150, 30),
  ('Foreign Delegate', 'Foreign Delegate', 80, 40),
  ('Indian Delegate', 'Indian Delegate', 200, 50)
on conflict (category_key) do nothing;

create or replace function public.registration_capacity_board()
returns table (
  category_key text,
  label text,
  capacity integer,
  sort_order integer,
  active boolean,
  registered_count integer,
  remaining integer
)
language sql
stable
security definer
set search_path = public
as $$
  select
    c.category_key,
    c.label,
    c.capacity,
    c.sort_order,
    c.active,
    coalesce(r.registered_count, 0)::integer as registered_count,
    case
      when c.capacity <= 0 then 0
      else greatest(c.capacity - coalesce(r.registered_count, 0), 0)::integer
    end as remaining
  from public.registration_capacities c
  left join (
    select category, count(*)::integer as registered_count
    from public.registrations
    where details_verified = true
       or lower(coalesce(status, '')) in ('submitted', 'verified')
    group by category
  ) r on r.category = c.category_key
  where c.active
  order by c.sort_order, c.label;
$$;

revoke all on function public.registration_capacity_board() from public;
grant execute on function public.registration_capacity_board() to authenticated;

-- Live attendance counts. The edge function also returns this shape.
create or replace function public.attendance_counts()
returns table (activity text, scan_count integer)
language sql
stable
security invoker
set search_path = public
as $$
  select activity, count(*)::integer as scan_count
  from public.attendance_scans
  where public.is_admin()
  group by activity;
$$;

revoke all on function public.attendance_counts() from public;
grant execute on function public.attendance_counts() to authenticated;

do $$
begin
  if not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'attendance_scans'
  ) then
    alter publication supabase_realtime add table public.attendance_scans;
  end if;
end $$;

-- Push tokens. The client may insert only its own user id.
create table if not exists public.device_tokens (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  token text not null,
  platform text not null,
  updated_at timestamptz not null default now(),
  unique (user_id, token)
);

alter table public.device_tokens enable row level security;

drop policy if exists "User reads own tokens" on public.device_tokens;
create policy "User reads own tokens"
on public.device_tokens for select
to authenticated
using (user_id = auth.uid());

drop policy if exists "User writes own tokens" on public.device_tokens;
create policy "User writes own tokens"
on public.device_tokens for insert
to authenticated
with check (user_id = auth.uid());

drop policy if exists "User updates own tokens" on public.device_tokens;
create policy "User updates own tokens"
on public.device_tokens for update
to authenticated
using (user_id = auth.uid())
with check (user_id = auth.uid());

-- Email OTP challenges. Service role only. The code is stored as a hash.
create table if not exists public.attendee_login_otps (
  id uuid primary key default gen_random_uuid(),
  registration_id uuid not null references public.registrations (id) on delete cascade,
  otp_hash text not null,
  expires_at timestamptz not null,
  attempts integer not null default 0,
  created_at timestamptz not null default now()
);

alter table public.attendee_login_otps enable row level security;

-- One-time spouse pairing codes. The plain code is not stored.
create table if not exists public.spouse_pairings (
  id uuid primary key default gen_random_uuid(),
  registration_id uuid not null references public.registrations (id) on delete cascade,
  code_hash text not null,
  expires_at timestamptz not null,
  used_at timestamptz,
  created_at timestamptz not null default now()
);

alter table public.spouse_pairings enable row level security;

-- Devices signed in for one registration. The cap is enforced in attendee-login.
create table if not exists public.registration_device_sessions (
  id uuid primary key default gen_random_uuid(),
  registration_id uuid not null references public.registrations (id) on delete cascade,
  auth_session_id text not null,
  created_at timestamptz not null default now(),
  revoked_at timestamptz
);

alter table public.registration_device_sessions enable row level security;

create table if not exists public.chat_usage (
  registration_id uuid primary key references public.registrations (id) on delete cascade,
  window_start timestamptz not null default now(),
  call_count integer not null default 0
);

alter table public.chat_usage enable row level security;

-- Certificate files. No client policy: only the edge function signs a URL.
insert into storage.buckets (id, name, public, file_size_limit)
values ('certificates', 'certificates', false, 10485760)
on conflict (id) do update set public = false;

create table if not exists public.author_certificates (
  id uuid primary key default gen_random_uuid(),
  registration_id uuid not null references public.registrations (id) on delete cascade,
  storage_path text not null,
  paper_id text,
  unique (registration_id, storage_path)
);

alter table public.author_certificates enable row level security;

grant select on public.sessions to authenticated;
grant select, insert, delete on public.session_stars to authenticated;
grant select on public.faq_items to authenticated;
grant select on public.campus_places to authenticated;
grant select on public.knowledge_chunks to authenticated;
grant select on public.registration_capacities to authenticated;
grant select, insert, update on public.device_tokens to authenticated;
grant select, insert, update, delete on public.sessions to authenticated;
grant select, insert, update, delete on public.faq_items to authenticated;
grant select, insert, update, delete on public.campus_places to authenticated;
grant select, insert, update, delete on public.knowledge_chunks to authenticated;
grant select, insert, update, delete on public.registration_capacities to authenticated;

-- The attendance trigger used to reject every non-admin JWT. The
-- attendance-record function inserts with the service role and sets scanned_by
-- itself. Direct organiser inserts still stamp scanned_by from the JWT.
create or replace function public.prepare_attendance_scan()
returns trigger
language plpgsql
as $$
declare
  companion text;
  bringing boolean;
  caller text := coalesce(auth.role(), '');
begin
  if caller <> 'service_role' and not public.is_admin() then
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

  if caller <> 'service_role' then
    new.scanned_by := auth.uid();
  end if;
  return new;
end;
$$;
