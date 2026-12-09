-- Open/Resolved status on team_messages + multi-admin threaded replies in team_message_replies.

alter table public.team_messages
  add column if not exists status text not null default 'open' check (status in ('open', 'resolved')),
  add column if not exists resolved_at timestamptz,
  add column if not exists resolved_by uuid,
  add column if not exists resolved_by_name text;

create or replace function public.organiser_display_name(p_user_id uuid)
returns text
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(
    nullif(trim((select full_name from public.organiser_profiles where user_id = p_user_id limit 1)), ''),
    nullif(trim((select email from public.organiser_profiles where user_id = p_user_id limit 1)), ''),
    '18SEE Team'
  );
$$;

create or replace function public.prepare_team_message()
returns trigger
language plpgsql
as $$
begin
  if public.is_admin() then
    if tg_op = 'UPDATE' then
      new.registration_id := old.registration_id;
      new.category := old.category;
      new.body := old.body;
      new.image_path := old.image_path;
      new.created_at := old.created_at;
      if new.response_image_path is not null
        and new.response_image_path not like 'messages/' || new.registration_id::text || '/%' then
        raise exception 'Photo path is not valid';
      end if;

      if new.status is distinct from old.status then
        if new.status = 'resolved' then
          new.resolved_at := now();
          new.resolved_by := auth.uid();
          new.resolved_by_name := public.organiser_display_name(auth.uid());
        else
          new.resolved_at := null;
          new.resolved_by := null;
          new.resolved_by_name := null;
        end if;
      end if;
    end if;
    return new;
  end if;

  if tg_op = 'INSERT' then
    new.registration_id := public.current_registration_id();
    new.response := null;
    new.response_image_path := null;
    new.responded_at := null;
    new.responded_by := null;
    new.status := 'open';
    new.resolved_at := null;
    new.resolved_by := null;
    new.resolved_by_name := null;
    if new.image_path is not null
      and new.image_path not like 'messages/' || coalesce(new.registration_id::text, '') || '/%' then
      raise exception 'Photo path is not valid';
    end if;
    return new;
  end if;

  new.registration_id := old.registration_id;
  new.category := old.category;
  new.body := old.body;
  new.image_path := old.image_path;
  new.response := old.response;
  new.response_image_path := old.response_image_path;
  new.responded_at := old.responded_at;
  new.responded_by := old.responded_by;
  new.status := old.status;
  new.resolved_at := old.resolved_at;
  new.resolved_by := old.resolved_by;
  new.resolved_by_name := old.resolved_by_name;
  return new;
end;
$$;

create table if not exists public.team_message_replies (
  id uuid primary key default gen_random_uuid(),
  message_id uuid not null references public.team_messages (id) on delete cascade,
  registration_id uuid not null references public.registrations (id),
  author_id uuid not null default auth.uid(),
  author_name text not null default '18SEE Team',
  body text not null default '' check (char_length(body) <= 4000),
  image_path text,
  created_at timestamptz not null default now(),
  constraint team_message_replies_has_content check (char_length(trim(body)) > 0 or image_path is not null)
);

create index if not exists team_message_replies_message_id_idx
  on public.team_message_replies (message_id, created_at asc);

create or replace function public.prepare_team_message_reply()
returns trigger
language plpgsql
as $$
declare
  v_reg_id uuid;
begin
  select registration_id into v_reg_id
  from public.team_messages
  where id = new.message_id;

  if v_reg_id is null then
    raise exception 'Parent message not found.';
  end if;

  new.registration_id := v_reg_id;
  new.body := trim(coalesce(new.body, ''));
  new.image_path := nullif(trim(coalesce(new.image_path, '')), '');

  if new.image_path is not null
    and new.image_path not like 'messages/' || v_reg_id::text || '/%' then
    raise exception 'Photo path is not valid';
  end if;

  if auth.uid() is not null then
    new.author_id := auth.uid();
    new.author_name := public.organiser_display_name(auth.uid());
  end if;

  return new;
end;
$$;

drop trigger if exists team_message_replies_prepare on public.team_message_replies;
create trigger team_message_replies_prepare
before insert on public.team_message_replies
for each row execute function public.prepare_team_message_reply();

alter table public.team_message_replies enable row level security;

drop policy if exists "Read team message replies" on public.team_message_replies;
create policy "Read team message replies"
on public.team_message_replies for select
to authenticated
using (registration_id = public.current_registration_id() or public.is_admin());

drop policy if exists "Admin inserts team message replies" on public.team_message_replies;
create policy "Admin inserts team message replies"
on public.team_message_replies for insert
to authenticated
with check (public.is_admin());

drop policy if exists "Admin deletes team message replies" on public.team_message_replies;
create policy "Admin deletes team message replies"
on public.team_message_replies for delete
to authenticated
using (public.is_admin());

grant select, insert, delete on public.team_message_replies to authenticated;

-- Backfill any existing single replies from team_messages into team_message_replies (idempotent).
insert into public.team_message_replies (
  message_id,
  registration_id,
  author_id,
  author_name,
  body,
  image_path,
  created_at
)
select
  m.id,
  m.registration_id,
  coalesce(m.responded_by, '00000000-0000-0000-0000-000000000000'::uuid),
  case
    when m.responded_by is not null then public.organiser_display_name(m.responded_by)
    else '18SEE Team'
  end,
  coalesce(trim(m.response), ''),
  nullif(trim(coalesce(m.response_image_path, '')), ''),
  coalesce(m.responded_at, m.created_at)
from public.team_messages as m
where (nullif(trim(coalesce(m.response, '')), '') is not null or nullif(trim(coalesce(m.response_image_path, '')), '') is not null)
  and not exists (
    select 1 from public.team_message_replies as r where r.message_id = m.id
  );
