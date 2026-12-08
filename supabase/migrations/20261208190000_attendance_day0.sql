-- Day 0 attendance (9 December 2026).
alter table public.attendance_scans
  drop constraint if exists attendance_scans_activity_check;

alter table public.attendance_scans
  add constraint attendance_scans_activity_check
  check (activity in ('onsite_registration', 'day0', 'day1', 'day2', 'day3'));
