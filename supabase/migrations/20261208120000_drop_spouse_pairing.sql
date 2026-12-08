-- Accompanying people use their own 18SEE registration numbers.
-- Drop device pairing and stop accepting new spouse attendance marks.

drop table if exists public.spouse_pairings;

-- Existing spouse rows stay for history; new inserts must be participant only.
alter table public.attendance_scans
  drop constraint if exists attendance_scans_person_check;

alter table public.attendance_scans
  add constraint attendance_scans_person_check
  check (person = 'participant');

create or replace function public.prepare_attendance_scan()
returns trigger
language plpgsql
as $$
declare
  caller text := coalesce(auth.role(), '');
begin
  if caller <> 'service_role' and not public.is_admin() then
    raise exception 'Only an organiser can record attendance';
  end if;

  if new.person <> 'participant' then
    raise exception 'Attendance is recorded per registration number';
  end if;

  if caller <> 'service_role' then
    new.scanned_by := auth.uid();
  end if;
  return new;
end;
$$;
