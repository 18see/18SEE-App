import { createClient } from "https://esm.sh/@supabase/supabase-js@2.49.1";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const windowMs = 15 * 60 * 1000;
const attemptLimit = 8;
const unrecognised = "That registration number was not recognised.";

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

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json(405, { error: unrecognised });

  const url = Deno.env.get("SUPABASE_URL");
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!url || !serviceKey) return json(500, { error: "Sign-in is not configured." });

  let code = "";
  try {
    const body = await req.json();
    code = String(body?.code ?? "").trim().toUpperCase();
  } catch {
    return json(400, { error: unrecognised });
  }

  if (!/^18SEE-\d{4}$/.test(code)) return json(401, { error: unrecognised });

  const admin = createClient(url, serviceKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const ip = clientIp(req);
  const since = new Date(Date.now() - windowMs).toISOString();

  const [{ count: ipFailures }, { count: codeFailures }] = await Promise.all([
    admin.from("login_attempts").select("id", { count: "exact", head: true }).eq("ip", ip).eq("succeeded", false).gte("attempted_at", since),
    admin.from("login_attempts").select("id", { count: "exact", head: true }).eq("code", code).eq("succeeded", false).gte("attempted_at", since),
  ]);

  if ((ipFailures ?? 0) >= attemptLimit || (codeFailures ?? 0) >= attemptLimit) {
    return json(429, { error: "Too many attempts. Wait a few minutes and try again." });
  }

  const { data: row, error: rowError } = await admin
    .from("registrations")
    .select("id, participant_code, details_verified, auth_user_id")
    .eq("participant_code", code)
    .maybeSingle();

  if (rowError || !row || row.details_verified !== true) {
    await admin.from("login_attempts").insert({ ip, code, succeeded: false });
    return json(401, { error: unrecognised });
  }

  const email = `${code.toLowerCase()}@attendees.invalid`;
  let userId = (row.auth_user_id as string | null) ?? null;

  if (!userId) {
    const created = await admin.auth.admin.createUser({
      email,
      email_confirm: true,
      app_metadata: { role: "attendee", registration_id: row.id },
    });
    userId = created.data.user?.id ?? null;
    if (!userId) {
      const existing = await admin.auth.admin.generateLink({ type: "magiclink", email });
      userId = existing.data.user?.id ?? null;
    }
  }

  if (!userId) {
    await admin.from("login_attempts").insert({ ip, code, succeeded: false });
    return json(401, { error: unrecognised });
  }

  const updated = await admin.auth.admin.updateUserById(userId, {
    app_metadata: { role: "attendee", registration_id: row.id },
  });
  if (updated.error) {
    await admin.from("login_attempts").insert({ ip, code, succeeded: false });
    return json(401, { error: unrecognised });
  }

  await admin.from("registrations").update({ auth_user_id: userId }).eq("id", row.id);

  const link = await admin.auth.admin.generateLink({ type: "magiclink", email });
  const tokenHash = link.data.properties?.hashed_token;
  if (link.error || !tokenHash) {
    await admin.from("login_attempts").insert({ ip, code, succeeded: false });
    return json(401, { error: unrecognised });
  }

  const verified = await admin.auth.verifyOtp({ type: "magiclink", token_hash: tokenHash });
  const session = verified.data.session;
  if (verified.error || !session) {
    await admin.from("login_attempts").insert({ ip, code, succeeded: false });
    return json(401, { error: unrecognised });
  }

  await admin.from("login_attempts").insert({ ip, code, succeeded: true });
  return json(200, {
    access_token: session.access_token,
    refresh_token: session.refresh_token,
    expires_in: session.expires_in,
  });
});
