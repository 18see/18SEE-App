// Records one attendance scan for an organiser and returns live counts.
// Duplicate person+activity is "already recorded", not an error.
// Keep the status rules aligned with lib/domain/attendance_record.dart.

import { createClient } from "https://esm.sh/@supabase/supabase-js@2.49.1";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function json(status: number, body: Record<string, unknown>) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...cors, "Content-Type": "application/json" },
  });
}

const columns = "id, registration_id, person, activity, scanned_at, scanned_by";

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
    return json(403, { error: "Only an organiser can record attendance." });
  }

  let registrationId = "";
  let person = "";
  let activity = "";
  try {
    const body = await req.json();
    registrationId = String(body?.registration_id ?? "").trim();
    person = String(body?.person ?? "").trim();
    activity = String(body?.activity ?? "").trim();
    if (!registrationId && body?.code) {
      const code = String(body.code).trim().toUpperCase();
      const found = await createClient(url, serviceKey, {
        auth: { persistSession: false, autoRefreshToken: false },
      }).from("registrations").select("id").eq("participant_code", code).maybeSingle();
      registrationId = found.data?.id ?? "";
    }
  } catch {
    return json(400, { error: "The scan could not be read." });
  }

  if (!registrationId || person !== "participant") {
    return json(400, { error: "The scan could not be read." });
  }
  if (![
    "onsite_registration",
    "pendrive",
    "certificate",
    "day0",
    "day1",
    "day2",
    "day3",
    "day1_breakfast",
    "day1_lunch",
    "day1_dinner",
    "day2_breakfast",
    "day2_lunch",
    "day2_dinner",
    "day3_breakfast",
    "day3_lunch",
  ].includes(activity)) {
    return json(400, { error: "The scan could not be read." });
  }

  const admin = createClient(url, serviceKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });

  const since = new Date(Date.now() - 60 * 1000).toISOString();
  const { count: recent } = await admin.from("attendance_scans").select("id", { count: "exact", head: true })
    .eq("scanned_by", userData.user.id)
    .gte("scanned_at", since);
  if ((recent ?? 0) >= 30) {
    return json(429, { error: "Too many scans. Wait a moment." });
  }

  const inserted = await admin.from("attendance_scans").insert({
    registration_id: registrationId,
    person,
    activity,
    scanned_by: userData.user.id,
  }).select(columns).maybeSingle();

  let scan = inserted.data;
  let alreadyRecorded = false;
  if (inserted.error) {
    if (inserted.error.code !== "23505") {
      return json(400, { error: inserted.error.message });
    }
    alreadyRecorded = true;
    const existing = await admin.from("attendance_scans").select(columns)
      .eq("registration_id", registrationId)
      .eq("person", person)
      .eq("activity", activity)
      .maybeSingle();
    scan = existing.data;
  }

  const { data: rows } = await admin.from("attendance_scans").select("activity");
  const countsByActivity: Record<string, number> = {};
  for (const row of rows ?? []) {
    const key = String(row.activity);
    countsByActivity[key] = (countsByActivity[key] ?? 0) + 1;
  }

  return json(200, { scan, alreadyRecorded, countsByActivity });
});
