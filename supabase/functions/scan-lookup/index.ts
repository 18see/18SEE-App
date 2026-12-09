// Organiser scan: resolve raw QR / typed text to a registration.
// Accepts 18SEE-XXXX or bare XXXX (normalised server-side).

import { createClient } from "https://esm.sh/@supabase/supabase-js@2.49.1";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const columns =
  "id, participant_code, full_name, badge_name, email, mobile, designation, affiliation, department, country, category, food_preference, registering_for_paper, paper_id, paper_title, photo_path, details_verified";

function json(status: number, body: Record<string, unknown>) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...cors, "Content-Type": "application/json" },
  });
}

function clipRaw(raw: string, max = 40) {
  const cleaned = raw.replace(/\s+/g, " ").trim();
  if (cleaned.length <= max) return cleaned;
  return `${cleaned.slice(0, max)}…`;
}

/** Returns 18SEE-XXXX or null. */
function normaliseCode(raw: string): string | null {
  const normalised = raw.trim().toUpperCase();
  if (!normalised) return null;
  if (/18SEE-\d{4}#SPOUSE/.test(normalised)) return null;

  const exact = normalised.match(/^18SEE-\d{4}$/);
  if (exact) return exact[0];

  if (/^\d{4}$/.test(normalised)) return `18SEE-${normalised}`;

  const embedded = normalised.match(/18SEE-\d{4}/);
  if (embedded) {
    const end = (embedded.index ?? 0) + embedded[0].length;
    if (normalised.slice(end, end + 7) === "#SPOUSE") return null;
    return embedded[0];
  }

  const bare = normalised.match(/(?<!\d)(\d{4})(?!\d)/);
  if (bare) return `18SEE-${bare[1]}`;
  return null;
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
    return json(403, { error: "Only an organiser can look up a registration." });
  }

  let raw = "";
  try {
    const body = await req.json();
    raw = String(body?.raw ?? body?.code ?? "");
  } catch {
    return json(400, { error: "The scan could not be read." });
  }

  if (/18SEE-\d{4}#SPOUSE/i.test(raw) || /#spouse/i.test(raw.trim())) {
    return json(400, {
      error: "Use the accompanying person’s own 18SEE registration QR, not a #spouse badge.",
    });
  }

  const code = normaliseCode(raw);
  if (!code) {
    const sample = clipRaw(raw);
    return json(400, {
      error: sample
        ? `That QR code is not an 18SEE registration number. Read: ${sample}`
        : "That QR code is not an 18SEE registration number.",
    });
  }

  const admin = createClient(url, serviceKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const { data: row } = await admin
    .from("registrations")
    .select(columns)
    .eq("participant_code", code)
    .maybeSingle();

  if (!row) {
    return json(404, { error: "That registration number was not recognised." });
  }
  if (String(row.affiliation ?? "").trim() === "Extra" && row.details_verified !== true) {
    return json(404, { error: "This Extra badge has not been assigned yet." });
  }

  return json(200, { registration: row, code });
});
