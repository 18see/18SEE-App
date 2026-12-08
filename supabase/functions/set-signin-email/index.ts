// Organiser desk: set a sign-in email on a registration that has none.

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

function asCode(raw: string): string | null {
  const normalised = raw.trim().toUpperCase();
  if (/^18SEE-\d{4}$/.test(normalised)) return normalised;
  if (/^\d{4}$/.test(normalised)) return `18SEE-${normalised}`;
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
    return json(403, { error: "Only an organiser can set a sign-in email." });
  }

  let codeRaw = "";
  let emailRaw = "";
  let replace = false;
  try {
    const body = await req.json();
    codeRaw = String(body?.code ?? body?.participant_code ?? "");
    emailRaw = String(body?.email ?? "");
    replace = body?.replace === true;
  } catch {
    return json(400, { error: "Enter a registration number and an email address." });
  }

  const code = asCode(codeRaw);
  const email = emailRaw.trim().toLowerCase();
  if (!code || !email.includes("@")) {
    return json(400, { error: "Enter a registration number and an email address." });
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

  const existing = String(row.email ?? "").trim();
  if (!replace && existing !== "") {
    return json(409, { error: "This registration already has a sign-in email." });
  }
  if (replace && existing.toLowerCase() === email) {
    return json(200, { ok: true, code, email });
  }

  const { error: updateError } = await admin
    .from("registrations")
    .update({ email })
    .eq("id", row.id);

  if (updateError) {
    const message = String(updateError.message ?? "");
    if (updateError.code === "23505" || /unique|duplicate/i.test(message)) {
      return json(409, { error: "That email is already used on another registration." });
    }
    return json(500, { error: "The sign-in email could not be saved." });
  }

  return json(200, { ok: true, code, email });
});
