// Organiser scan: atomically redeem a single-use meal coupon QR.
// Accepts codes like Day1_Breakfast_001, Day2_BanquetDinner_042, etc.

import { createClient } from "https://esm.sh/@supabase/supabase-js@2.49.1";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const ACTIVITY_LABELS: Record<string, string> = {
  day1_breakfast: "Day 1 · Breakfast",
  day1_lunch: "Day 1 · Lunch",
  day1_dinner: "Day 1 · Dinner",
  day2_breakfast: "Day 2 · Breakfast",
  day2_lunch: "Day 2 · Lunch",
  day2_dinner: "Day 2 · Banquet Dinner",
  day3_breakfast: "Day 3 · Breakfast",
  day3_lunch: "Day 3 · Lunch",
};

function json(status: number, body: Record<string, unknown>) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...cors, "Content-Type": "application/json" },
  });
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json(405, { error: "This action is not available." });

  const url = Deno.env.get("SUPABASE_URL");
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
  const authorization = req.headers.get("Authorization") ?? "";
  if (!url || !serviceKey || !anonKey || !authorization) {
    return json(401, { error: "Sign in as an organiser first." });
  }

  const caller = createClient(url, anonKey, {
    global: { headers: { Authorization: authorization } },
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const { data: userData, error: userError } = await caller.auth.getUser();
  if (userError || !userData.user || userData.user.app_metadata?.role !== "admin") {
    return json(403, { error: "Only an organiser can scan meal coupons." });
  }

  let code = "";
  let activity = "";
  let action = "redeem";
  try {
    const body = await req.json();
    code = String(body?.code ?? "").trim();
    activity = String(body?.activity ?? "").trim();
    const rawAction = String(body?.action ?? "redeem").trim().toLowerCase();
    action = rawAction === "lookup" ? "lookup" : "redeem";
  } catch {
    return json(400, { error: "The coupon scan could not be read." });
  }

  if (!code) {
    return json(400, { error: "Missing coupon code." });
  }
  if (!activity || !ACTIVITY_LABELS[activity]) {
    return json(400, { error: "Select a meal (Breakfast, Lunch, Dinner, or Banquet Dinner) before scanning a coupon." });
  }

  const admin = createClient(url, serviceKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });

  // Look up case-insensitively so manual typing works smoothly.
  const { data: existing, error: lookupError } = await admin
    .from("meal_coupons")
    .select("id, code, activity, seq_number, batch_label, redeemed_at, redeemed_by, redeemed_by_name")
    .ilike("code", code)
    .maybeSingle();

  if (lookupError) {
    return json(500, { error: "Could not look up this coupon." });
  }
  if (!existing) {
    return json(404, { error: `Coupon "${code}" was not found.` });
  }

  if (existing.activity !== activity) {
    const couponMeal = ACTIVITY_LABELS[existing.activity] ?? existing.activity;
    const selectedMeal = ACTIVITY_LABELS[activity] ?? activity;
    return json(409, {
      status: "wrong_meal",
      error: `This coupon is for ${couponMeal}, not ${selectedMeal}.`,
      coupon: existing,
    });
  }

  if (existing.redeemed_at) {
    return json(200, {
      status: "already_used",
      coupon: existing,
    });
  }

  if (action === "lookup") {
    return json(200, {
      status: "valid",
      coupon: existing,
    });
  }

  // Resolve organiser display name for audit trail.
  let organiserName = userData.user.email ?? "Organiser";
  const { data: orgRow } = await admin
    .from("organisers")
    .select("full_name")
    .eq("user_id", userData.user.id)
    .maybeSingle();
  if (orgRow?.full_name) {
    organiserName = String(orgRow.full_name);
  }

  const nowIso = new Date().toISOString();
  // Atomic single-use update: only succeeds if redeemed_at is still NULL.
  const { data: updated, error: updateError } = await admin
    .from("meal_coupons")
    .update({
      redeemed_at: nowIso,
      redeemed_by: userData.user.id,
      redeemed_by_name: organiserName,
    })
    .eq("id", existing.id)
    .is("redeemed_at", null)
    .select("id, code, activity, seq_number, batch_label, redeemed_at, redeemed_by, redeemed_by_name")
    .maybeSingle();

  if (updateError) {
    return json(500, { error: "Could not redeem this coupon." });
  }

  if (!updated) {
    // Another device redeemed it concurrently; re-fetch to return who redeemed it.
    const { data: fresh } = await admin
      .from("meal_coupons")
      .select("id, code, activity, seq_number, batch_label, redeemed_at, redeemed_by, redeemed_by_name")
      .eq("id", existing.id)
      .maybeSingle();
    return json(200, {
      status: "already_used",
      coupon: fresh ?? existing,
    });
  }

  return json(200, {
    status: "redeemed",
    coupon: updated,
  });
});
