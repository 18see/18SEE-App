-- Full website programme into sessions, plus a short-lived notification test.
-- Reminder fires 30 minutes before starts_at.

delete from public.sessions;

insert into public.sessions (title, track, room, starts_at, ends_at, day_key, sort_order, published, description)
values
('Pre-Symposium Workshop: Advances in Geotechnical Earthquake Engineering (A Commemorative Workshop in Honour of Prof. Shamsher Prakash)', 'Workshop', 'IIT Roorkee', timestamptz '2026-12-09 04:00:00+00', timestamptz '2026-12-09 09:30:00+00', '2026-12-09', 10, true, 'From website technical program (preSymposiumSchedule).'),
('Registration Desk', 'Ceremony', '', timestamptz '2026-12-09 09:30:00+00', timestamptz '2026-12-09 13:30:00+00', '2026-12-09', 20, true, 'From website technical program (preSymposiumSchedule).'),
('Welcome Reception for Guests', 'Ceremony', '', timestamptz '2026-12-09 12:00:00+00', timestamptz '2026-12-09 17:30:00+00', '2026-12-09', 30, true, 'From website technical program (preSymposiumSchedule).'),
('Registration + Breakfast', 'Meal', '', timestamptz '2026-12-10 02:00:00+00', timestamptz '2026-12-10 03:30:00+00', '2026-12-10', 10, true, 'From website technical program (day1Schedule).'),
('Inauguration', 'Ceremony', 'MAC Auditorium', timestamptz '2026-12-10 04:00:00+00', timestamptz '2026-12-10 05:30:00+00', '2026-12-10', 20, true, 'From website technical program (day1Schedule).'),
('High Tea', 'Break', '', timestamptz '2026-12-10 05:30:00+00', timestamptz '2026-12-10 06:00:00+00', '2026-12-10', 30, true, 'From website technical program (day1Schedule).'),
('Plenary Session - I (PL: 1-3 & CP: 1-2)', 'Plenary', 'CBRI Auditorium', timestamptz '2026-12-10 06:00:00+00', timestamptz '2026-12-10 08:00:00+00', '2026-12-10', 40, true, 'From website technical program (day1Schedule).'),
('Lunch', 'Meal', '', timestamptz '2026-12-10 08:00:00+00', timestamptz '2026-12-10 09:00:00+00', '2026-12-10', 50, true, 'From website technical program (day1Schedule).'),
('Technical Session - I (TS: 1-7)', 'Technical', '', timestamptz '2026-12-10 09:00:00+00', timestamptz '2026-12-10 10:00:00+00', '2026-12-10', 60, true, 'From website technical program (day1Schedule).'),
('Technical Session - II (TS: 8-14)', 'Technical', '', timestamptz '2026-12-10 10:00:00+00', timestamptz '2026-12-10 11:00:00+00', '2026-12-10', 70, true, 'From website technical program (day1Schedule).'),
('Session Tea', 'Break', '', timestamptz '2026-12-10 11:00:00+00', timestamptz '2026-12-10 11:30:00+00', '2026-12-10', 80, true, 'From website technical program (day1Schedule).'),
('Keynote Session - I (KL: 1-4)', 'Keynote', 'Conference Room & CBRI Auditorium', timestamptz '2026-12-10 11:30:00+00', timestamptz '2026-12-10 12:30:00+00', '2026-12-10', 90, true, 'From website technical program (day1Schedule).'),
('Cultural Program', 'Ceremony', '', timestamptz '2026-12-10 12:30:00+00', timestamptz '2026-12-10 14:30:00+00', '2026-12-10', 100, true, 'From website technical program (day1Schedule).'),
('Dinner', 'Meal', '', timestamptz '2026-12-10 14:30:00+00', timestamptz '2026-12-10 16:30:00+00', '2026-12-10', 110, true, 'From website technical program (day1Schedule).'),
('Registration + Breakfast', 'Meal', '', timestamptz '2026-12-11 02:30:00+00', timestamptz '2026-12-11 03:30:00+00', '2026-12-11', 10, true, 'From website technical program (day2Schedule).'),
('Plenary Session - II (PL: 4-6 & CP: 3-4)', 'Plenary', 'CBRI Auditorium', timestamptz '2026-12-11 03:30:00+00', timestamptz '2026-12-11 05:30:00+00', '2026-12-11', 20, true, 'From website technical program (day2Schedule).'),
('Session Tea', 'Break', '', timestamptz '2026-12-11 05:30:00+00', timestamptz '2026-12-11 06:00:00+00', '2026-12-11', 30, true, 'From website technical program (day2Schedule).'),
('Keynote Session - II (KL: 5-6)', 'Keynote', 'Conference Room & LR1', timestamptz '2026-12-11 06:00:00+00', timestamptz '2026-12-11 06:30:00+00', '2026-12-11', 40, true, 'From website technical program (day2Schedule).'),
('Technical Session - III (TS: 15-21 & PP-1)', 'Technical', '', timestamptz '2026-12-11 06:30:00+00', timestamptz '2026-12-11 07:30:00+00', '2026-12-11', 50, true, 'From website technical program (day2Schedule).'),
('Lunch', 'Meal', '', timestamptz '2026-12-11 07:30:00+00', timestamptz '2026-12-11 08:30:00+00', '2026-12-11', 60, true, 'From website technical program (day2Schedule).'),
('Plenary Session - III (PL: 7-9)', 'Plenary', 'CBRI Auditorium', timestamptz '2026-12-11 08:30:00+00', timestamptz '2026-12-11 10:00:00+00', '2026-12-11', 70, true, 'From website technical program (day2Schedule).'),
('Session Tea', 'Break', '', timestamptz '2026-12-11 10:00:00+00', timestamptz '2026-12-11 10:15:00+00', '2026-12-11', 80, true, 'From website technical program (day2Schedule).'),
('ISET Annual Lecture, Award Ceremony, and Other ISET Activities', 'Ceremony', '', timestamptz '2026-12-11 10:15:00+00', timestamptz '2026-12-11 12:30:00+00', '2026-12-11', 90, true, 'From website technical program (day2Schedule).'),
('Banquet Dinner', 'Meal', '', timestamptz '2026-12-11 14:30:00+00', timestamptz '2026-12-11 16:30:00+00', '2026-12-11', 100, true, 'From website technical program (day2Schedule).'),
('Registration + Breakfast', 'Meal', '', timestamptz '2026-12-12 02:30:00+00', timestamptz '2026-12-12 03:30:00+00', '2026-12-12', 10, true, 'From website technical program (day3Schedule).'),
('Plenary Session - IV (PL: 10-12 & CP: 5-6)', 'Plenary', 'CBRI Auditorium', timestamptz '2026-12-12 03:30:00+00', timestamptz '2026-12-12 05:30:00+00', '2026-12-12', 20, true, 'From website technical program (day3Schedule).'),
('Session Tea', 'Break', '', timestamptz '2026-12-12 05:30:00+00', timestamptz '2026-12-12 06:00:00+00', '2026-12-12', 30, true, 'From website technical program (day3Schedule).'),
('Keynote Session - III (KL: 7-8)', 'Keynote', 'Conference Room & LR1', timestamptz '2026-12-12 06:00:00+00', timestamptz '2026-12-12 06:30:00+00', '2026-12-12', 40, true, 'From website technical program (day3Schedule).'),
('Technical Session - IV (TS: 22-28)', 'Technical', '', timestamptz '2026-12-12 06:30:00+00', timestamptz '2026-12-12 07:30:00+00', '2026-12-12', 50, true, 'From website technical program (day3Schedule).'),
('Lunch', 'Meal', '', timestamptz '2026-12-12 07:30:00+00', timestamptz '2026-12-12 08:30:00+00', '2026-12-12', 60, true, 'From website technical program (day3Schedule).'),
('Keynote Session - IV (KL: 9-10)', 'Keynote', 'Conference Room & LR1', timestamptz '2026-12-12 08:30:00+00', timestamptz '2026-12-12 09:00:00+00', '2026-12-12', 70, true, 'From website technical program (day3Schedule).'),
('Technical Session - V (TS: 29-35)', 'Technical', '', timestamptz '2026-12-12 09:00:00+00', timestamptz '2026-12-12 10:00:00+00', '2026-12-12', 80, true, 'From website technical program (day3Schedule).'),
('Session Tea', 'Break', '', timestamptz '2026-12-12 10:00:00+00', timestamptz '2026-12-12 10:15:00+00', '2026-12-12', 90, true, 'From website technical program (day3Schedule).'),
('Panel Discussions', 'Ceremony', '', timestamptz '2026-12-12 10:15:00+00', timestamptz '2026-12-12 11:00:00+00', '2026-12-12', 100, true, 'From website technical program (day3Schedule).'),
('Valedictory Function', 'Ceremony', '', timestamptz '2026-12-12 11:00:00+00', timestamptz '2026-12-12 11:30:00+00', '2026-12-12', 110, true, 'From website technical program (day3Schedule).'),
('Valedictory Tea', 'Break', '', timestamptz '2026-12-12 12:00:00+00', timestamptz '2026-12-12 12:30:00+00', '2026-12-12', 120, true, 'From website technical program (day3Schedule).')
;
