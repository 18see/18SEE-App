-- Programme at a Glance v993 (7 Dec Final).
-- Replace-all sessions from Excel Program at Glance sheet.

delete from public.sessions;

insert into public.sessions (title, track, room, starts_at, ends_at, day_key, sort_order, published, description)
values
('Pre-Symposium Workshop: Advances in Geotechnical Earthquake Engineering — A Commemorative Workshop in Honour of Prof. Shamsher Prakash', 'Workshop', 'Conference Room, Dept. of Earthquake Engg., IIT Roorkee', timestamptz '2026-12-09 04:00:00+00', timestamptz '2026-12-09 06:00:00+00', '2026-12-09', 10, true, 'From Program at a Glance v993 (7 Dec).'),
('Registration', 'Ceremony', '', timestamptz '2026-12-09 09:30:00+00', timestamptz '2026-12-09 13:30:00+00', '2026-12-09', 20, true, 'From Program at a Glance v993 (7 Dec).'),
('Welcome Reception', 'Ceremony', '', timestamptz '2026-12-09 12:00:00+00', timestamptz '2026-12-09 13:00:00+00', '2026-12-09', 30, true, 'From Program at a Glance v993 (7 Dec).'),
('Registration + Breakfast', 'Meal', '', timestamptz '2026-12-10 02:00:00+00', timestamptz '2026-12-10 03:30:00+00', '2026-12-10', 10, true, 'From Program at a Glance v993 (7 Dec).'),
('Inauguration', 'Ceremony', 'MAC Auditorium', timestamptz '2026-12-10 04:00:00+00', timestamptz '2026-12-10 05:30:00+00', '2026-12-10', 20, true, 'From Program at a Glance v993 (7 Dec).'),
('Inauguration of the Exhibition, High Tea', 'Break', '', timestamptz '2026-12-10 05:30:00+00', timestamptz '2026-12-10 06:00:00+00', '2026-12-10', 30, true, 'From Program at a Glance v993 (7 Dec).'),
('Plenary Session - I (PL: 1-3 & CP: 1-2)', 'Plenary', 'CBRI Auditorium', timestamptz '2026-12-10 06:15:00+00', timestamptz '2026-12-10 08:15:00+00', '2026-12-10', 40, true, 'From Program at a Glance v993 (7 Dec).'),
('Lunch', 'Meal', '', timestamptz '2026-12-10 08:15:00+00', timestamptz '2026-12-10 09:15:00+00', '2026-12-10', 50, true, 'From Program at a Glance v993 (7 Dec).'),
('Technical Sessions - I (TS: 1-7)', 'Technical', '', timestamptz '2026-12-10 09:15:00+00', timestamptz '2026-12-10 10:15:00+00', '2026-12-10', 60, true, 'From Program at a Glance v993 (7 Dec).'),
('Technical Sessions - II (TS: 8-14)', 'Technical', '', timestamptz '2026-12-10 10:15:00+00', timestamptz '2026-12-10 11:15:00+00', '2026-12-10', 70, true, 'From Program at a Glance v993 (7 Dec).'),
('Session Tea', 'Break', '', timestamptz '2026-12-10 11:15:00+00', timestamptz '2026-12-10 11:30:00+00', '2026-12-10', 80, true, 'From Program at a Glance v993 (7 Dec).'),
('Keynote Sessions - I (KL: 1-4)', 'Keynote', 'Conference Room & Jaikrishna Hall', timestamptz '2026-12-10 11:30:00+00', timestamptz '2026-12-10 12:30:00+00', '2026-12-10', 90, true, 'From Program at a Glance v993 (7 Dec).'),
('Treasure Hunt', 'Ceremony', '', timestamptz '2026-12-10 12:30:00+00', timestamptz '2026-12-10 13:00:00+00', '2026-12-10', 100, true, 'From Program at a Glance v993 (7 Dec).'),
('Cultural Program', 'Ceremony', 'MAC Auditorium', timestamptz '2026-12-10 13:00:00+00', timestamptz '2026-12-10 14:30:00+00', '2026-12-10', 110, true, 'From Program at a Glance v993 (7 Dec).'),
('Dinner', 'Meal', '', timestamptz '2026-12-10 14:30:00+00', timestamptz '2026-12-10 16:30:00+00', '2026-12-10', 120, true, 'From Program at a Glance v993 (7 Dec).'),
('Registration + Breakfast', 'Meal', '', timestamptz '2026-12-11 02:30:00+00', timestamptz '2026-12-11 03:15:00+00', '2026-12-11', 10, true, 'From Program at a Glance v993 (7 Dec).'),
('Plenary Session - II (PL: 4-5 & CP: 3-4)', 'Plenary', 'CBRI Auditorium', timestamptz '2026-12-11 03:30:00+00', timestamptz '2026-12-11 05:00:00+00', '2026-12-11', 20, true, 'From Program at a Glance v993 (7 Dec).'),
('Lab Visits', 'Technical', '', timestamptz '2026-12-11 05:00:00+00', timestamptz '2026-12-11 05:45:00+00', '2026-12-11', 30, true, 'From Program at a Glance v993 (7 Dec).'),
('Session Tea', 'Break', '', timestamptz '2026-12-11 05:45:00+00', timestamptz '2026-12-11 06:00:00+00', '2026-12-11', 40, true, 'From Program at a Glance v993 (7 Dec).'),
('Keynote Sessions - II (KL: 5-6, PL6)', 'Keynote', 'Conference Room & Jaikrishna Hall; PL6 in Committee Room', timestamptz '2026-12-11 06:00:00+00', timestamptz '2026-12-11 06:30:00+00', '2026-12-11', 50, true, 'PL6@Committee Room'),
('Technical Sessions - III (TS: 15-21 & PP-1)', 'Technical', '', timestamptz '2026-12-11 06:30:00+00', timestamptz '2026-12-11 07:30:00+00', '2026-12-11', 60, true, 'From Program at a Glance v993 (7 Dec).'),
('Lunch', 'Meal', '', timestamptz '2026-12-11 07:30:00+00', timestamptz '2026-12-11 08:30:00+00', '2026-12-11', 70, true, 'From Program at a Glance v993 (7 Dec).'),
('Plenary Session - III (PL: 7-9)', 'Plenary', 'CBRI Auditorium', timestamptz '2026-12-11 08:30:00+00', timestamptz '2026-12-11 10:00:00+00', '2026-12-11', 80, true, 'From Program at a Glance v993 (7 Dec).'),
('Session Tea', 'Break', '', timestamptz '2026-12-11 10:00:00+00', timestamptz '2026-12-11 10:15:00+00', '2026-12-11', 90, true, 'From Program at a Glance v993 (7 Dec).'),
('ISET Annual Lecture, Award Ceremony, and Other ISET Activities', 'Ceremony', 'CBRI Auditorium', timestamptz '2026-12-11 10:15:00+00', timestamptz '2026-12-11 12:15:00+00', '2026-12-11', 100, true, 'From Program at a Glance v993 (7 Dec).'),
('High Tea and ISET AGM', 'Ceremony', '', timestamptz '2026-12-11 12:15:00+00', timestamptz '2026-12-11 13:30:00+00', '2026-12-11', 110, true, 'From Program at a Glance v993 (7 Dec).'),
('Banquet Dinner', 'Meal', '', timestamptz '2026-12-11 14:30:00+00', timestamptz '2026-12-11 16:30:00+00', '2026-12-11', 120, true, 'From Program at a Glance v993 (7 Dec).'),
('Registration + Breakfast', 'Meal', '', timestamptz '2026-12-12 02:30:00+00', timestamptz '2026-12-12 03:15:00+00', '2026-12-12', 10, true, 'From Program at a Glance v993 (7 Dec).'),
('Plenary Session - IV (PL: 10-12 & CP: 5-7)', 'Plenary', 'CBRI Auditorium', timestamptz '2026-12-12 03:30:00+00', timestamptz '2026-12-12 05:40:00+00', '2026-12-12', 20, true, 'From Program at a Glance v993 (7 Dec).'),
('Session Tea', 'Break', '', timestamptz '2026-12-12 05:40:00+00', timestamptz '2026-12-12 06:00:00+00', '2026-12-12', 30, true, 'From Program at a Glance v993 (7 Dec).'),
('Keynote Sessions - III (KL: 7-8)', 'Keynote', 'Conference Room & Jaikrishna Hall', timestamptz '2026-12-12 06:00:00+00', timestamptz '2026-12-12 06:30:00+00', '2026-12-12', 40, true, 'From Program at a Glance v993 (7 Dec).'),
('Technical Sessions - IV (TS: 22-28)', 'Technical', '', timestamptz '2026-12-12 06:30:00+00', timestamptz '2026-12-12 07:30:00+00', '2026-12-12', 50, true, 'From Program at a Glance v993 (7 Dec).'),
('Lunch', 'Meal', '', timestamptz '2026-12-12 07:30:00+00', timestamptz '2026-12-12 08:30:00+00', '2026-12-12', 60, true, 'From Program at a Glance v993 (7 Dec).'),
('Keynote Sessions - IV (KL: 9-10)', 'Keynote', 'Conference Room & Jaikrishna Hall', timestamptz '2026-12-12 08:30:00+00', timestamptz '2026-12-12 09:00:00+00', '2026-12-12', 70, true, 'From Program at a Glance v993 (7 Dec).'),
('Technical Sessions - V (TS: 29-35)', 'Technical', '', timestamptz '2026-12-12 09:00:00+00', timestamptz '2026-12-12 10:00:00+00', '2026-12-12', 80, true, 'From Program at a Glance v993 (7 Dec).'),
('Session Tea', 'Break', '', timestamptz '2026-12-12 10:00:00+00', timestamptz '2026-12-12 10:15:00+00', '2026-12-12', 90, true, 'From Program at a Glance v993 (7 Dec).'),
('Panel Discussions', 'Ceremony', '', timestamptz '2026-12-12 10:15:00+00', timestamptz '2026-12-12 11:00:00+00', '2026-12-12', 100, true, 'From Program at a Glance v993 (7 Dec).'),
('Valedictory Function', 'Ceremony', 'CBRI Auditorium', timestamptz '2026-12-12 11:00:00+00', timestamptz '2026-12-12 11:30:00+00', '2026-12-12', 110, true, 'From Program at a Glance v993 (7 Dec).'),
('Valedictory Tea', 'Break', '', timestamptz '2026-12-12 11:30:00+00', timestamptz '2026-12-12 12:00:00+00', '2026-12-12', 120, true, 'From Program at a Glance v993 (7 Dec).')
;

