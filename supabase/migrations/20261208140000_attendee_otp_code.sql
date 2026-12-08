-- Short-lived plaintext copy of the emailed sign-in code so organisers can
-- read it at the desk when the attendee cannot open email. Cleared after use.
alter table public.attendee_login_otps
  add column if not exists otp_code text;
