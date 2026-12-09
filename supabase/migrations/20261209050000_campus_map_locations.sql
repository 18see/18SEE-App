-- Replace Campus map locations with the confirmed venue/gate list.
-- Medical rows (category = 'medical') are left unchanged for Info → Medical.

delete from public.campus_places
where category is distinct from 'medical';

insert into public.campus_places (name, category, description, phone, maps_url, sort_order, published)
values
  (
    'Earthquake department building',
    'venue',
    '',
    null,
    'https://www.google.com/maps/search/?api=1&query=Department+of+Earthquake+Engineering+IIT+Roorkee',
    10,
    true
  ),
  (
    'Mac Auditorium',
    'venue',
    '',
    null,
    'https://www.google.com/maps/search/?api=1&query=Mac+Auditorium+IIT+Roorkee',
    20,
    true
  ),
  (
    'Jaikrishna hall',
    'venue',
    '',
    null,
    'https://www.google.com/maps/search/?api=1&query=Jaikrishna+Hall+IIT+Roorkee',
    30,
    true
  ),
  (
    'CBRI Auditorium',
    'venue',
    '',
    null,
    'https://www.google.com/maps/search/?api=1&query=CBRI+Auditorium+Roorkee',
    40,
    true
  ),
  (
    'James Thomason Building',
    'venue',
    '',
    null,
    'https://www.google.com/maps/search/?api=1&query=James+Thomason+Building+IIT+Roorkee',
    50,
    true
  ),
  (
    'IIT R Hospital',
    'venue',
    '',
    null,
    'https://www.google.com/maps/search/?api=1&query=IIT+Roorkee+Hospital',
    60,
    true
  ),
  (
    'Main Gate',
    'gate',
    '',
    null,
    'https://www.google.com/maps/search/?api=1&query=IIT+Roorkee+Main+Gate',
    70,
    true
  ),
  (
    'Gate No. 5',
    'gate',
    '',
    null,
    'https://www.google.com/maps/search/?api=1&query=IIT+Roorkee+Gate+No.+5',
    80,
    true
  );
