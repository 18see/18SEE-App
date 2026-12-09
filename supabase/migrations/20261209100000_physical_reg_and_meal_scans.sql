-- Physical registration (always open), schedule-based meal scanning (Day 1–3),
-- atomic record_attendance_scan RPC, and live registration_capacity_board connected
-- to Physical registration scans.

alter table public.attendance_scans
  drop constraint if exists attendance_scans_activity_check;

alter table public.attendance_scans
  add constraint attendance_scans_activity_check
  check (
    activity in (
      'onsite_registration',
      'day0',
      'day1',
      'day2',
      'day3',
      'day1_breakfast',
      'day1_lunch',
      'day1_dinner',
      'day2_breakfast',
      'day2_lunch',
      'day2_dinner',
      'day3_breakfast',
      'day3_lunch'
    )
  );

create or replace function public.record_attendance_scan(
  p_registration_id uuid,
  p_activity text
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_scan public.attendance_scans%rowtype;
  v_already boolean := false;
  v_counts jsonb;
begin
  if not public.is_admin() then
    raise exception 'Only an organiser can record attendance.';
  end if;

  if p_registration_id is null then
    raise exception 'Registration is required.';
  end if;

  if p_activity not in (
    'onsite_registration',
    'day1_breakfast',
    'day1_lunch',
    'day1_dinner',
    'day2_breakfast',
    'day2_lunch',
    'day2_dinner',
    'day3_breakfast',
    'day3_lunch'
  ) then
    raise exception 'Unknown scan activity.';
  end if;

  insert into public.attendance_scans (registration_id, person, activity, scanned_by)
  values (p_registration_id, 'participant', p_activity, auth.uid())
  on conflict (registration_id, person, activity) do nothing
  returning * into v_scan;

  if v_scan.id is null then
    v_already := true;
    select * into v_scan
    from public.attendance_scans
    where registration_id = p_registration_id
      and person = 'participant'
      and activity = p_activity;
  end if;

  select coalesce(jsonb_object_agg(activity, cnt), '{}'::jsonb)
  into v_counts
  from (
    select activity, count(*)::integer as cnt
    from public.attendance_scans
    group by activity
  ) t;

  return jsonb_build_object(
    'scan', jsonb_build_object(
      'id', v_scan.id,
      'registration_id', v_scan.registration_id,
      'person', v_scan.person,
      'activity', v_scan.activity,
      'scanned_at', v_scan.scanned_at,
      'scanned_by', v_scan.scanned_by
    ),
    'alreadyRecorded', v_already,
    'countsByActivity', v_counts
  );
end;
$$;

grant execute on function public.record_attendance_scan(uuid, text) to authenticated;

-- Ensure all real registration categories exist in registration_capacities as active.
insert into public.registration_capacities (category_key, label, capacity, sort_order, active)
values
  ('Student Delegate', 'Student Delegate', 0, 15, true),
  ('Accompanying Person', 'Accompanying Person', 0, 85, true)
on conflict (category_key) do update
set active = true;

-- Connect Registration status directly to Physical registration (onsite_registration) scans:
--   capacity         = total registered participants in the category (excludes unassigned Extra shells)
--   registered_count = participants in the category scanned for Physical registration (onsite_registration)
--   remaining        = pending physical check-in
create or replace function public.registration_capacity_board()
returns table(
  category_key text,
  label text,
  capacity integer,
  sort_order integer,
  active boolean,
  registered_count integer,
  remaining integer
)
language plpgsql
stable
security definer
set search_path = public
as $$
begin
  if not public.is_admin() then
    raise exception 'Registration status is for organisers';
  end if;

  return query
  with totals as (
    select
      trim(coalesce(r.category, '')) as cat,
      count(*)::integer as total_expected
    from public.registrations r
    where trim(coalesce(r.category, '')) <> ''
      and trim(coalesce(r.affiliation, '')) <> 'Extra'
    group by 1
  ),
  checked_in as (
    select
      trim(coalesce(r.category, '')) as cat,
      count(distinct s.registration_id)::integer as scanned_count
    from public.attendance_scans s
    join public.registrations r on r.id = s.registration_id
    where s.activity = 'onsite_registration'
      and trim(coalesce(r.category, '')) <> ''
    group by 1
  ),
  categories as (
    select
      c.category_key,
      c.label,
      c.sort_order,
      c.active
    from public.registration_capacities c
    where c.active
    union
    select
      t.cat as category_key,
      t.cat as label,
      200 as sort_order,
      true as active
    from totals t
    where not exists (
      select 1 from public.registration_capacities c
      where c.category_key = t.cat and c.active
    )
  )
  select
    cat.category_key,
    cat.label,
    coalesce(t.total_expected, 0)::integer as capacity,
    cat.sort_order,
    cat.active,
    coalesce(ci.scanned_count, 0)::integer as registered_count,
    greatest(coalesce(t.total_expected, 0) - coalesce(ci.scanned_count, 0), 0)::integer as remaining
  from categories cat
  left join totals t on t.cat = cat.category_key
  left join checked_in ci on ci.cat = cat.category_key
  where coalesce(t.total_expected, 0) > 0 or coalesce(ci.scanned_count, 0) > 0
  order by cat.sort_order, cat.label;
end;
$$;
