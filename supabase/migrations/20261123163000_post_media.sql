-- Photos on announcements and team messages. Adds columns and a private
-- bucket only. Does not delete rows or change registrations.

alter table public.announcements
  add column if not exists image_paths text[] not null default '{}';

alter table public.team_messages
  add column if not exists image_path text,
  add column if not exists response_image_path text;

do $$
declare
  constraint_name text;
begin
  for constraint_name in
    select con.conname
    from pg_constraint con
    join pg_class rel on rel.oid = con.conrelid
    join pg_namespace nsp on nsp.oid = rel.relnamespace
    where nsp.nspname = 'public'
      and rel.relname = 'announcements'
      and con.contype = 'c'
      and pg_get_constraintdef(con.oid) ilike '%trim(body)%'
  loop
    execute format('alter table public.announcements drop constraint %I', constraint_name);
  end loop;

  for constraint_name in
    select con.conname
    from pg_constraint con
    join pg_class rel on rel.oid = con.conrelid
    join pg_namespace nsp on nsp.oid = rel.relnamespace
    where nsp.nspname = 'public'
      and rel.relname = 'team_messages'
      and con.contype = 'c'
      and pg_get_constraintdef(con.oid) ilike '%trim(body)%'
  loop
    execute format('alter table public.team_messages drop constraint %I', constraint_name);
  end loop;
end $$;

alter table public.announcements
  drop constraint if exists announcements_body_length;

alter table public.announcements
  add constraint announcements_body_length
  check (char_length(trim(body)) <= 4000);

alter table public.announcements
  drop constraint if exists announcements_has_content;

alter table public.announcements
  add constraint announcements_has_content
  check (char_length(trim(body)) >= 1 or cardinality(image_paths) >= 1);

alter table public.announcements
  drop constraint if exists announcements_image_count;

alter table public.announcements
  add constraint announcements_image_count
  check (cardinality(image_paths) <= 4);

alter table public.team_messages
  drop constraint if exists team_messages_body_length;

alter table public.team_messages
  add constraint team_messages_body_length
  check (char_length(trim(body)) <= 1000);

alter table public.team_messages
  drop constraint if exists team_messages_has_content;

alter table public.team_messages
  add constraint team_messages_has_content
  check (char_length(trim(body)) >= 1 or image_path is not null);

create or replace function public.prepare_announcement_media()
returns trigger
language plpgsql
as $$
declare
  path text;
begin
  if new.image_paths is null then
    new.image_paths := '{}';
  end if;

  foreach path in array new.image_paths loop
    if path is null or path not like 'announcements/' || new.id::text || '/%' then
      raise exception 'Photo path is not valid';
    end if;
  end loop;

  return new;
end;
$$;

drop trigger if exists announcements_prepare_media on public.announcements;
create trigger announcements_prepare_media
before insert or update on public.announcements
for each row execute function public.prepare_announcement_media();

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
    end if;
    return new;
  end if;

  if tg_op = 'INSERT' then
    new.registration_id := public.current_registration_id();
    new.response := null;
    new.response_image_path := null;
    new.responded_at := null;
    new.responded_by := null;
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
  return new;
end;
$$;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'post-media',
  'post-media',
  false,
  2097152,
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update
set public = false,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Read post media" on storage.objects;
create policy "Read post media"
on storage.objects for select
to authenticated
using (
  bucket_id = 'post-media'
  and (
    public.is_admin()
    or (
      (storage.foldername(name))[1] = 'messages'
      and (storage.foldername(name))[2] = public.current_registration_id()::text
    )
    or (
      (storage.foldername(name))[1] = 'announcements'
      and exists (
        select 1
        from public.announcements as announcement
        where announcement.id::text = (storage.foldername(name))[2]
          and announcement.published
      )
    )
  )
);

drop policy if exists "Attendee uploads own message photo" on storage.objects;
create policy "Attendee uploads own message photo"
on storage.objects for insert
to authenticated
with check (
  bucket_id = 'post-media'
  and (storage.foldername(name))[1] = 'messages'
  and (storage.foldername(name))[2] = public.current_registration_id()::text
);

drop policy if exists "Admin uploads post media" on storage.objects;
create policy "Admin uploads post media"
on storage.objects for insert
to authenticated
with check (bucket_id = 'post-media' and public.is_admin());

drop policy if exists "Admin updates post media" on storage.objects;
create policy "Admin updates post media"
on storage.objects for update
to authenticated
using (bucket_id = 'post-media' and public.is_admin())
with check (bucket_id = 'post-media' and public.is_admin());

drop policy if exists "Admin deletes post media" on storage.objects;
create policy "Admin deletes post media"
on storage.objects for delete
to authenticated
using (bucket_id = 'post-media' and public.is_admin());
