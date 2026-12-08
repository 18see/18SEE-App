// Public Extra-badge claim: fill details once for affiliation = Extra rows.

import { createClient } from "https://esm.sh/@supabase/supabase-js@2.49.1";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const windowMs = 15 * 60 * 1000;
const attemptLimit = 20;
const namedFood = new Set(["Vegetarian", "Non-Vegetarian"]);

function json(status: number, body: Record<string, unknown>) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...cors, "Content-Type": "application/json" },
  });
}

function clientIp(req: Request) {
  const forwarded = req.headers.get("x-forwarded-for") ?? "";
  const first = forwarded.split(",")[0]?.trim();
  return first || req.headers.get("cf-connecting-ip") || "unknown";
}

function isClaimable(row: {
  affiliation?: string | null;
  email?: string | null;
  details_verified?: boolean | null;
}) {
  return (
    String(row.affiliation ?? "").trim() === "Extra" &&
    String(row.email ?? "").trim() === "" &&
    row.details_verified !== true
  );
}

function required(value: unknown, label: string) {
  const text = String(value ?? "").trim();
  if (!text) throw new Error(`Enter ${label}.`);
  return text;
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json(405, { error: "This action is not available." });

  const url = Deno.env.get("SUPABASE_URL");
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!url || !serviceKey) return json(500, { error: "Claim is not configured." });

  let body: Record<string, unknown>;
  try {
    body = await req.json();
  } catch {
    return json(400, { error: "The request could not be read." });
  }

  const action = String(body.action ?? "").trim().toLowerCase();
  const code = String(body.code ?? "").trim().toUpperCase();
  if (!/^18SEE-\d{4}$/.test(code)) {
    return json(400, { error: "Enter a registration number, like 18SEE-4821." });
  }

  const admin = createClient(url, serviceKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const ip = clientIp(req);
  const since = new Date(Date.now() - windowMs).toISOString();
  const { count: ipFailures } = await admin
    .from("login_attempts")
    .select("id", { count: "exact", head: true })
    .eq("ip", ip)
    .eq("succeeded", false)
    .gte("attempted_at", since);
  if ((ipFailures ?? 0) >= attemptLimit) {
    return json(429, { error: "Too many attempts. Wait a few minutes and try again." });
  }

  const { data: row, error: rowError } = await admin
    .from("registrations")
    .select("id, participant_code, full_name, badge_name, email, affiliation, category, details_verified")
    .eq("participant_code", code)
    .maybeSingle();

  if (rowError || !row) {
    await admin.from("login_attempts").insert({ ip, code, succeeded: false });
    return json(404, { error: "That registration number was not recognised." });
  }

  if (action === "lookup") {
    if (!isClaimable(row)) {
      return json(200, {
        claimable: false,
        category: row.category ?? "",
        placeholder_name: row.full_name ?? "",
        message: "This badge is already filled in and cannot be changed.",
      });
    }
    return json(200, {
      claimable: true,
      category: row.category ?? "",
      placeholder_name: row.full_name ?? "",
    });
  }

  if (action !== "claim") {
    return json(400, { error: "Unknown action." });
  }

  if (!isClaimable(row)) {
    await admin.from("login_attempts").insert({ ip, code, succeeded: false });
    return json(409, { error: "This badge is already filled in and cannot be changed." });
  }

  let fullName = "";
  let badgeName = "";
  let email = "";
  let mobile = "";
  let designation = "";
  let department = "";
  let institution = "";
  let country = "";
  let foodPreference = "";
  try {
    fullName = required(body.full_name, "your full name");
    badgeName = required(body.badge_name, "the name for the badge");
    email = required(body.email, "an email address").toLowerCase();
    if (!email.includes("@")) throw new Error("Enter a valid email address.");
    mobile = required(body.mobile, "a mobile number");
    designation = required(body.designation, "your designation");
    department = required(body.department, "your department");
    institution = required(body.affiliation ?? body.institution, "your institution");
    if (institution.toLowerCase() === "extra") throw new Error("Enter your real institution.");
    country = required(body.country, "your country");
    foodPreference = required(body.food_preference, "a food preference");
    // Named options match the main portal; anything else is free text from "Other".
    if (foodPreference === "Other") {
      throw new Error("Please enter your food preference.");
    }
    if (!namedFood.has(foodPreference) && foodPreference.length < 2) {
      throw new Error("Enter a food preference.");
    }
    if (body.consent !== true) throw new Error("Confirm consent to continue.");
  } catch (error) {
    const message = error instanceof Error ? error.message : "Check the form and try again.";
    return json(400, { error: message });
  }

  const now = new Date().toISOString();
  const updated = await admin
    .from("registrations")
    .update({
      full_name: fullName,
      badge_name: badgeName,
      email,
      mobile,
      designation,
      department,
      affiliation: institution,
      country,
      food_preference: foodPreference,
      consent: true,
      status: "submitted",
      details_verified: true,
      verified_at: now,
      updated_at: now,
    })
    .eq("id", row.id)
    .eq("affiliation", "Extra")
    .eq("details_verified", false)
    .select("id, participant_code, category, full_name")
    .maybeSingle();

  if (updated.error) {
    const msg = updated.error.message ?? "";
    if (msg.toLowerCase().includes("registrations_email_unique") || updated.error.code === "23505") {
      return json(409, { error: "That email is already used on another registration." });
    }
    return json(400, { error: "The details could not be saved." });
  }
  if (!updated.data) {
    await admin.from("login_attempts").insert({ ip, code, succeeded: false });
    return json(409, { error: "This badge is already filled in and cannot be changed." });
  }

  await admin.from("login_attempts").insert({ ip, code, succeeded: true });
  return json(200, {
    ok: true,
    participant_code: updated.data.participant_code,
    category: updated.data.category,
    full_name: updated.data.full_name,
  });
});
