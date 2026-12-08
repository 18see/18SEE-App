-- Registration status is an organiser screen. Attendees no longer read
-- capacities or execute the board. Does not change registration rows.

drop policy if exists "Authenticated reads active capacities" on public.registration_capacities;
drop policy if exists "Organisers read capacities" on public.registration_capacities;
create policy "Organisers read capacities"
on public.registration_capacities for select
to authenticated
using (public.is_admin());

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
end;
$$;

revoke all on function public.registration_capacity_board() from public;
grant execute on function public.registration_capacity_board() to authenticated;

-- The first seed used placeholder names. Keep those rows, but hide them.
-- Real category_key values must match public.registrations.category.
-- Capacity stays 0 until an organiser sets it in the Table Editor.
update public.registration_capacities
set active = false
where category_key in ('ISET Member', 'Student', 'Foreign Delegate', 'Indian Delegate');

insert into public.registration_capacities (category_key, label, capacity, sort_order)
values
  ('Full-time Students / Full-time Research Scholars', 'Full-time Students / Full-time Research Scholars', 0, 10),
  ('SAARC Delegates', 'SAARC Delegates', 0, 20),
  ('ISET Life Members/Fellows', 'ISET Life Members/Fellows', 0, 30),
  ('Delegate', 'Delegate', 0, 40),
  ('Invited Delegate', 'Invited Delegate', 0, 50),
  ('Speaker', 'Speaker', 0, 60),
  ('Distinguished Guest', 'Distinguished Guest', 0, 70),
  ('Spouse', 'Spouse', 0, 80),
  ('Volunteer', 'Volunteer', 0, 90),
  ('Staff', 'Staff', 0, 100),
  ('Sponsor', 'Sponsor', 0, 110),
  ('Organiser', 'Organiser', 0, 120)
on conflict (category_key) do update
set label = excluded.label,
    capacity = excluded.capacity,
    active = true,
    sort_order = excluded.sort_order;
