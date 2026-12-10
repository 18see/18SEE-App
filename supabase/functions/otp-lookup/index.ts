// Organiser desk: show the latest still-valid sign-in code for a registration.

import { createClient } from "https://esm.sh/@supabase/supabase-js@2.49.1";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const noneActive = "No active sign-in code. Ask them to tap Continue again.";

function json(status: number, body: Record<string, unknown>) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...cors, "Content-Type": "application/json" },
  });
}

function maskEmail(email: string) {
  const [name, domain] = email.split("@");
  if (!name || !domain) return "their registration email";
  return `${name.slice(0, 1)}•••@${domain}`;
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
    return json(403, { error: "Only an organiser can look up a sign-in code." });
  }

  let code = "";
  try {
    const body = await req.json();
    code = String(body?.code ?? "").trim().toUpperCase();
  } catch {
    return json(400, { error: "Enter a registration number, like 18SEE-4821." });
  }
  if (/^\d{4}$/.test(code)) {
    code = `18SEE-${code}`;
  }
  if (!/^18SEE-\d{4}$/.test(code)) {
    return json(400, { error: "Enter a registration number, like 18SEE-4821." });
  }

  const admin = createClient(url, serviceKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });

  const { data: row } = await admin
    .from("registrations")
    .select("id, email")
    .eq("participant_code", code)
    .maybeSingle();
  if (!row) {
    return json(404, { error: "That registration number was not recognised." });
  }

  const { data: challenge } = await admin
    .from("attendee_login_otps")
    .select("otp_code, expires_at, attempts")
    .eq("registration_id", row.id)
    .order("created_at", { ascending: false })
    .limit(1)
    .maybeSingle();

  const otp = String(challenge?.otp_code ?? "").trim();
  const expired = !challenge || Date.parse(challenge.expires_at) < Date.now();
  const tooMany = (challenge?.attempts ?? 0) >= 5;
  if (!otp || expired || tooMany) {
    return json(404, { error: noneActive });
  }

  return json(200, {
    otp,
    expires_at: challenge.expires_at,
    email_hint: maskEmail(String(row.email ?? "")),
  });
});
