-- Once details_verified is set (including Extra badge claims), non-staff
-- callers cannot change profile fields via direct REST.

create or replace function public.prepare_registration_row()
returns trigger
language plpgsql
as $$
declare
  caller_role text := coalesce(auth.role(), '');
  jwt_role text := coalesce(auth.jwt() -> 'app_metadata' ->> 'role', '');
  is_staff boolean := caller_role = 'service_role' or jwt_role = 'admin';
  is_attendee boolean := false;
begin
  if tg_op = 'INSERT' then
    if new.participant_code is null or caller_role = 'anon' then
      new.participant_code := public.generate_participant_code();
    end if;
    if caller_role = 'anon' or not is_staff then
      new.details_verified := false;
      new.verified_at := null;
      new.mail_sent := false;
      new.mail_sent_at := null;
      new.photo_path := null;
      new.spouse_photo_path := null;
      new.auth_user_id := null;
    end if;
    return new;
  end if;

  if is_staff then
    return new;
  end if;

  -- The public form still updates a draft with the anon key. Only the
  -- identity, verification, and photo columns are reserved.
  new.id := old.id;
  new.created_at := old.created_at;
  new.participant_code := old.participant_code;
  new.details_verified := old.details_verified;
  new.verified_at := old.verified_at;
  new.mail_sent := old.mail_sent;
  new.mail_sent_at := old.mail_sent_at;
  new.auth_user_id := old.auth_user_id;

  -- Claimed / verified rows are write-once for non-staff.
  if old.details_verified then
    new.status := old.status;
    new.full_name := old.full_name;
    new.badge_name := old.badge_name;
    new.email := old.email;
    new.mobile := old.mobile;
    new.designation := old.designation;
    new.affiliation := old.affiliation;
    new.department := old.department;
    new.country := old.country;
    new.category := old.category;
    new.iset_membership_number := old.iset_membership_number;
    new.student_id_path := old.student_id_path;
    new.registering_for_paper := old.registering_for_paper;
    new.paper_id := old.paper_id;
    new.paper_title := old.paper_title;
    new.corresponding_author := old.corresponding_author;
    new.bringing_companion := old.bringing_companion;
    new.companion_name := old.companion_name;
    new.companion_remarks := old.companion_remarks;
    new.billing_name := old.billing_name;
    new.billing_address := old.billing_address;
    new.gstin := old.gstin;
    new.food_preference := old.food_preference;
    new.consent := old.consent;
    new.fee_base := old.fee_base;
    new.fee_companion := old.fee_companion;
    new.fee_gst := old.fee_gst;
    new.fee_total := old.fee_total;
    new.fee_currency := old.fee_currency;
    new.receipt_path := old.receipt_path;
    new.photo_path := old.photo_path;
    new.spouse_photo_path := old.spouse_photo_path;
    return new;
  end if;

  is_attendee := jwt_role = 'attendee'
    and (
      auth.uid() = new.auth_user_id
      or auth.uid() = old.auth_user_id
      or new.id = public.current_registration_id()
    );

  if not is_attendee then
    new.photo_path := old.photo_path;
    new.spouse_photo_path := old.spouse_photo_path;
    return new;
  end if;

  new.status := old.status;
  new.full_name := old.full_name;
  new.badge_name := old.badge_name;
  new.email := old.email;
  new.mobile := old.mobile;
  new.designation := old.designation;
  new.affiliation := old.affiliation;
  new.department := old.department;
  new.country := old.country;
  new.category := old.category;
  new.iset_membership_number := old.iset_membership_number;
  new.student_id_path := old.student_id_path;
  new.registering_for_paper := old.registering_for_paper;
  new.paper_id := old.paper_id;
  new.paper_title := old.paper_title;
  new.corresponding_author := old.corresponding_author;
  new.bringing_companion := old.bringing_companion;
  new.companion_name := old.companion_name;
  new.companion_remarks := old.companion_remarks;
  new.billing_name := old.billing_name;
  new.billing_address := old.billing_address;
  new.gstin := old.gstin;
  new.food_preference := old.food_preference;
  new.consent := old.consent;
  new.fee_base := old.fee_base;
  new.fee_companion := old.fee_companion;
  new.fee_gst := old.fee_gst;
  new.fee_total := old.fee_total;
  new.fee_currency := old.fee_currency;
  new.receipt_path := old.receipt_path;

  if not coalesce(old.bringing_companion, false) or coalesce(trim(old.companion_name), '') = '' then
    new.spouse_photo_path := old.spouse_photo_path;
  end if;

  return new;
end;
$$;
