-- Public participant detail submissions for on-site Extra badges,
-- plus admin RPC to assign an available Extra badge ID to a pending request.

create table if not exists public.extra_badge_requests (
  id uuid primary key default gen_random_uuid(),
  full_name text not null,
  badge_name text not null,
  email text not null,
  mobile text not null,
  designation text not null,
  department text not null,
  affiliation text not null,
  country text not null default 'India',
  food_preference text not null,
  consent boolean not null default false,
  status text not null default 'pending' check (status in ('pending', 'assigned')),
  assigned_registration_id uuid references public.registrations (id) on delete set null,
  assigned_participant_code text,
  assigned_at timestamptz,
  assigned_by uuid,
  created_at timestamptz not null default now()
);

alter table public.extra_badge_requests enable row level security;

drop policy if exists "Admin reads extra badge requests" on public.extra_badge_requests;
create policy "Admin reads extra badge requests"
on public.extra_badge_requests for select
to authenticated
using (public.is_admin());

drop policy if exists "Admin updates extra badge requests" on public.extra_badge_requests;
create policy "Admin updates extra badge requests"
on public.extra_badge_requests for update
to authenticated
using (public.is_admin())
with check (public.is_admin());

grant select, update on public.extra_badge_requests to authenticated;

-- Public submission RPC (no badge code required; desk assigns an Extra ID later).
create or replace function public.submit_extra_badge_request(
  p_full_name text,
  p_badge_name text,
  p_email text,
  p_mobile text,
  p_designation text,
  p_department text,
  p_affiliation text,
  p_country text,
  p_food_preference text,
  p_consent boolean default false
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_full_name text := trim(coalesce(p_full_name, ''));
  v_badge_name text := trim(coalesce(p_badge_name, ''));
  v_email text := lower(trim(coalesce(p_email, '')));
  v_mobile text := trim(coalesce(p_mobile, ''));
  v_designation text := trim(coalesce(p_designation, ''));
  v_department text := trim(coalesce(p_department, ''));
  v_affiliation text := trim(coalesce(p_affiliation, ''));
  v_country text := trim(coalesce(p_country, ''));
  v_food text := trim(coalesce(p_food_preference, ''));
  v_id uuid;
begin
  if v_full_name = '' then raise exception 'Enter your full name.'; end if;
  if v_badge_name = '' then raise exception 'Enter the name for the badge.'; end if;
  if v_email = '' or position('@' in v_email) = 0 then raise exception 'Enter a valid email address.'; end if;
  if v_mobile = '' then raise exception 'Enter a mobile number.'; end if;
  if v_designation = '' then raise exception 'Enter your designation.'; end if;
  if v_department = '' then raise exception 'Enter your department.'; end if;
  if v_affiliation = '' or lower(v_affiliation) = 'extra' then raise exception 'Enter your real institution.'; end if;
  if v_country = '' then raise exception 'Enter your country.'; end if;
  if v_food = '' or v_food = 'Other' then raise exception 'Enter a food preference.'; end if;
  if coalesce(p_consent, false) is not true then raise exception 'Please confirm the consent checkbox.'; end if;

  insert into public.extra_badge_requests (
    full_name, badge_name, email, mobile, designation, department,
    affiliation, country, food_preference, consent, status
  )
  values (
    v_full_name, v_badge_name, v_email, v_mobile, v_designation, v_department,
    v_affiliation, v_country, v_food, true, 'pending'
  )
  returning id into v_id;

  return jsonb_build_object(
    'ok', true,
    'id', v_id,
    'full_name', v_full_name
  );
end;
$$;

grant execute on function public.submit_extra_badge_request(
  text, text, text, text, text, text, text, text, text, boolean
) to anon, authenticated;

-- Admin RPC: assign an available Extra registration row to a pending request.
create or replace function public.assign_extra_badge(
  p_request_id uuid,
  p_registration_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_req public.extra_badge_requests%rowtype;
  v_reg public.registrations%rowtype;
begin
  if not public.is_admin() then
    raise exception 'Only organisers can assign extra badges.';
  end if;

  select * into v_req
  from public.extra_badge_requests
  where id = p_request_id
  for update;

  if not found then
    raise exception 'Request not found.';
  end if;
  if v_req.status <> 'pending' then
    raise exception 'This request has already been assigned (%).', coalesce(v_req.assigned_participant_code, '');
  end if;

  select * into v_reg
  from public.registrations
  where id = p_registration_id
  for update;

  if not found then
    raise exception 'Extra badge registration not found.';
  end if;

  if trim(coalesce(v_reg.affiliation, '')) <> 'Extra'
     or trim(coalesce(v_reg.email, '')) <> ''
     or coalesce(v_reg.details_verified, false) = true then
    raise exception 'Badge % is no longer available.', v_reg.participant_code;
  end if;

  update public.registrations
  set
    full_name = v_req.full_name,
    badge_name = v_req.badge_name,
    email = v_req.email,
    mobile = v_req.mobile,
    designation = v_req.designation,
    department = v_req.department,
    affiliation = v_req.affiliation,
    country = v_req.country,
    food_preference = v_req.food_preference,
    details_verified = true
  where id = v_reg.id;

  update public.extra_badge_requests
  set
    status = 'assigned',
    assigned_registration_id = v_reg.id,
    assigned_participant_code = v_reg.participant_code,
    assigned_at = now(),
    assigned_by = auth.uid()
  where id = v_req.id;

  return jsonb_build_object(
    'ok', true,
    'participant_code', v_reg.participant_code,
    'full_name', v_req.full_name,
    'category', coalesce(v_reg.category, '')
  );
end;
$$;

grant execute on function public.assign_extra_badge(uuid, uuid) to authenticated;
