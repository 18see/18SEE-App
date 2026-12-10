-- Add 'pendrive' activity to attendance_scans so organisers can track
-- one-time pendrive distribution per participant QR.

alter table public.attendance_scans
  drop constraint if exists attendance_scans_activity_check;

alter table public.attendance_scans
  add constraint attendance_scans_activity_check
  check (
    activity in (
      'onsite_registration',
      'pendrive',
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
