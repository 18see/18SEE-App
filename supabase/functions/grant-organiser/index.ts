// Managing organiser: add/update a registration on the organiser allowlist.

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

function canManage(meta: Record<string, unknown> | undefined) {
  const value = meta?.can_manage_admins;
  return value === true || value === "true";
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
  const meta = (userData.user?.app_metadata ?? {}) as Record<string, unknown>;
  if (userError || !userData.user || meta.role !== "admin" || !canManage(meta)) {
    return json(403, { error: "Only a managing organiser can change organiser access." });
  }

  let codeRaw = "";
  let emailRaw = "";
  let canManageAdmins = false;
  try {
    const body = await req.json();
    codeRaw = String(body?.code ?? body?.participant_code ?? "");
    emailRaw = String(body?.email ?? "");
    canManageAdmins = body?.can_manage_admins === true;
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

  const existing = String(row.email ?? "").trim().toLowerCase();
  if (existing === "") {
    const { error: updateError } = await admin.from("registrations").update({ email }).eq("id", row.id);
    if (updateError) {
      const message = String(updateError.message ?? "");
      if (updateError.code === "23505" || /unique|duplicate/i.test(message)) {
        return json(409, { error: "That email is already used on another registration." });
      }
      return json(500, { error: "Organiser access could not be saved." });
    }
  } else if (existing !== email) {
    return json(409, {
      error: `This registration already uses ${existing}. Enter that email so sign-in can match.`,
    });
  }

  const { error: upsertError } = await admin.from("app_organisers").upsert({
    participant_code: code,
    email,
    can_manage_admins: canManageAdmins,
  });
  if (upsertError) {
    return json(500, { error: "Organiser access could not be saved." });
  }

  return json(200, { ok: true, code, email, can_manage_admins: canManageAdmins });
});
