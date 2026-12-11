-- Add 'certificate' activity to attendance_scans and public.record_attendance_scan
-- so organisers can track one-time certificate distribution per participant QR.

alter table public.attendance_scans
  drop constraint if exists attendance_scans_activity_check;

alter table public.attendance_scans
  add constraint attendance_scans_activity_check
  check (
    activity in (
      'onsite_registration',
      'pendrive',
      'certificate',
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
    'pendrive',
    'certificate',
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
