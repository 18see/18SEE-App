-- Organiser scan lookup RPC: accepts both bare 4-digit card QRs (XXXX)
-- and full Account / confirmation QRs (18SEE-XXXX), and matches any real
-- participant (rejecting only unassigned Extra badge shells).

create or replace function public.lookup_registration_scan(p_raw text)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_norm text := upper(trim(coalesce(p_raw, '')));
  v_code text;
  v_match text[];
  v_row public.registrations%rowtype;
begin
  if not public.is_admin() then
    raise exception 'Only an organiser can look up a registration.';
  end if;

  if v_norm = '' then
    raise exception 'That QR code is not an 18SEE registration number.';
  end if;

  if v_norm ~ '18SEE-\d{4}#SPOUSE' or v_norm ~ '#SPOUSE' then
    raise exception 'Use the accompanying person’s own 18SEE registration QR, not a #spouse badge.';
  end if;

  if v_norm ~ '^18SEE-\d{4}$' then
    v_code := v_norm;
  elsif v_norm ~ '^\d{4}$' then
    v_code := '18SEE-' || v_norm;
  else
    v_match := regexp_match(v_norm, '18SEE-(\d{4})');
    if v_match is not null then
      v_code := '18SEE-' || v_match[1];
    else
      v_match := regexp_match(v_norm, '(?:^|[^0-9])(\d{4})(?:[^0-9]|$)');
      if v_match is not null then
        v_code := '18SEE-' || v_match[1];
      end if;
    end if;
  end if;

  if v_code is null then
    raise exception 'That QR code is not an 18SEE registration number.';
  end if;

  select *
  into v_row
  from public.registrations
  where participant_code = v_code
  limit 1;

  if v_row.id is null then
    raise exception 'That registration number was not recognised.';
  end if;

  if trim(coalesce(v_row.affiliation, '')) = 'Extra' and coalesce(v_row.details_verified, false) = false then
    raise exception 'This Extra badge has not been assigned yet.';
  end if;

  return jsonb_build_object(
    'code', v_row.participant_code,
    'registration', jsonb_build_object(
      'id', v_row.id,
      'participant_code', v_row.participant_code,
      'full_name', v_row.full_name,
      'badge_name', v_row.badge_name,
      'email', v_row.email,
      'mobile', v_row.mobile,
      'designation', v_row.designation,
      'affiliation', v_row.affiliation,
      'department', v_row.department,
      'country', v_row.country,
      'category', v_row.category,
      'food_preference', v_row.food_preference,
      'registering_for_paper', v_row.registering_for_paper,
      'paper_id', v_row.paper_id,
      'paper_title', v_row.paper_title,
      'photo_path', v_row.photo_path,
      'details_verified', v_row.details_verified
    )
  );
end;
$$;

grant execute on function public.lookup_registration_scan(text) to authenticated;
