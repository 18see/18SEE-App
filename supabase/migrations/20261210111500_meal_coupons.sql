-- Single-use meal coupons for 18SEE symposium meals.
-- Format: Day1_Breakfast_001, Day1_Lunch_001, Day1_Dinner_001,
--         Day2_Breakfast_001, Day2_Lunch_001, Day2_BanquetDinner_001,
--         Day3_Breakfast_001, Day3_Lunch_001

create table if not exists public.meal_coupons (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  activity text not null check (
    activity in (
      'day1_breakfast',
      'day1_lunch',
      'day1_dinner',
      'day2_breakfast',
      'day2_lunch',
      'day2_dinner',
      'day3_breakfast',
      'day3_lunch'
    )
  ),
  seq_number integer not null check (seq_number > 0),
  batch_label text not null default '',
  created_at timestamptz not null default now(),
  redeemed_at timestamptz,
  redeemed_by uuid references auth.users(id),
  redeemed_by_name text
);

create index if not exists meal_coupons_activity_seq_idx
  on public.meal_coupons (activity, seq_number);

create index if not exists meal_coupons_batch_idx
  on public.meal_coupons (batch_label, created_at desc);

alter table public.meal_coupons enable row level security;

drop policy if exists "Admins read meal coupons" on public.meal_coupons;
create policy "Admins read meal coupons"
  on public.meal_coupons
  for select
  to authenticated
  using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');
