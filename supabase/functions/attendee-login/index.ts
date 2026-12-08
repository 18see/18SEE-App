import { createClient } from "https://esm.sh/@supabase/supabase-js@2.49.1";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const windowMs = 15 * 60 * 1000;
const attemptLimit = 8;
const unrecognised = "That registration number was not recognised.";
const incorrectOtp = "The email code is not correct.";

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

async function sha256(value: string) {
  const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(value));
  return [...new Uint8Array(digest)].map((byte) => byte.toString(16).padStart(2, "0")).join("");
}

function maskEmail(email: string) {
  const [name, domain] = email.split("@");
  if (!name || !domain) return "your registration email";
  return `${name.slice(0, 1)}•••@${domain}`;
}

function sessionIdFromToken(token: string) {
  try {
    const part = token.split(".")[1];
    if (!part) return null;
    const padded = part.replace(/-/g, "+").replace(/_/g, "/");
    const json = JSON.parse(atob(padded));
    return typeof json.session_id === "string" ? json.session_id : null;
  } catch {
    return null;
  }
}

async function sendOtpEmail(to: string, otp: string) {
  if (!to.includes("@")) return false;
  if (await sendViaResend(to, otp)) return true;
  return sendViaSmtp(to, otp);
}

async function sendViaResend(to: string, otp: string) {
  const key = Deno.env.get("RESEND_API_KEY");
  const from = Deno.env.get("OTP_FROM") ?? "18SEE <onboarding@resend.dev>";
  if (!key) return false;
  const response = await fetch("https://api.resend.com/emails", {
    method: "POST",
    headers: {
      Authorization: `Bearer ${key}`,
      "Content-Type": "application/json",
      "User-Agent": "18see-login/1.0",
    },
    body: JSON.stringify({
      from,
      to,
      subject: "Your 18SEE sign-in code",
      text: otpText(otp),
    }),
  });
  if (!response.ok) console.error("resend send failed", response.status);
  return response.ok;
}

async function sendViaSmtp(to: string, otp: string) {
  const hostname = Deno.env.get("SMTP_HOST");
  const username = Deno.env.get("SMTP_USER");
  const password = Deno.env.get("SMTP_PASSWORD");
  if (!hostname || !username || !password) return false;
  const { SMTPClient } = await import("https://deno.land/x/denomailer@1.6.0/mod.ts");
  const client = new SMTPClient({
    connection: {
      hostname,
      port: 465,
      tls: true,
      auth: { username, password },
    },
  });
  try {
    await client.send({
      from: `18SEE <${username}>`,
      to,
      subject: "Your 18SEE sign-in code",
      content: otpText(otp),
    });
    return true;
  } catch (error) {
    console.error("smtp send failed", error instanceof Error ? error.message : "unknown");
    return false;
  } finally {
    try {
      await client.close();
    } catch {
      // The connection is already closed when send fails.
    }
  }
}

function otpText(otp: string) {
  return `Your 18SEE sign-in code is ${otp}. It expires in 10 minutes.`;
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json(405, { error: unrecognised });

  const url = Deno.env.get("SUPABASE_URL");
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!url || !serviceKey) return json(500, { error: "Sign-in is not configured." });

  let code = "";
  let otp = "";
  try {
    const body = await req.json();
    code = String(body?.code ?? "").trim().toUpperCase();
    otp = String(body?.otp ?? "").trim();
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
    .select("id, participant_code, full_name, email, auth_user_id")
    .eq("participant_code", code)
    .maybeSingle();

  const canSignIn = !rowError && hasSignInEmail(row);

  if (otp) {
    if (!canSignIn || !row) {
      await admin.from("login_attempts").insert({ ip, code, succeeded: false });
      return json(401, { error: unrecognised });
    }
    const { data: challenge } = await admin
      .from("attendee_login_otps")
      .select("id, otp_hash, expires_at, attempts")
      .eq("registration_id", row.id)
      .order("created_at", { ascending: false })
      .limit(1)
      .maybeSingle();
    const expired = !challenge || Date.parse(challenge.expires_at) < Date.now();
    const tooMany = (challenge?.attempts ?? 0) >= 5;
    const hash = await sha256(`${row.id}:${otp}`);
    const matches = !!challenge && challenge.otp_hash === hash && !expired && !tooMany;
    if (!matches) {
      if (challenge?.id) {
        await admin.from("attendee_login_otps").update({ attempts: (challenge.attempts ?? 0) + 1 }).eq("id", challenge.id);
      }
      await admin.from("login_attempts").insert({ ip, code, succeeded: false });
      return json(401, { error: incorrectOtp });
    }
    if (challenge?.id) {
      await admin.from("attendee_login_otps").update({ otp_code: null }).eq("id", challenge.id);
    }
    return issueSession(admin, url, serviceKey, row, ip, code);
  }

  if (!canSignIn || !row) {
    await admin.from("login_attempts").insert({ ip, code, succeeded: false });
    return json(401, { error: unrecognised });
  }

  const digits = crypto.getRandomValues(new Uint8Array(6));
  const oneTime = [...digits].map((byte) => String(byte % 10)).join("");
  const { error: otpError } = await admin.from("attendee_login_otps").insert({
    registration_id: row.id,
    otp_hash: await sha256(`${row.id}:${oneTime}`),
    otp_code: oneTime,
    expires_at: new Date(Date.now() + 10 * 60 * 1000).toISOString(),
  });
  if (otpError) return json(401, { error: unrecognised });
  const sent = await sendOtpEmail(String(row.email ?? ""), oneTime);
  if (!sent) {
    await admin.from("attendee_login_otps").delete().eq("registration_id", row.id);
    await admin.from("login_attempts").insert({ ip, code, succeeded: false });
    return json(503, { error: "The sign-in email could not be sent. Try again." });
  }
  return json(200, { otp_required: true, email_hint: maskEmail(String(row.email ?? "")) });
});

function hasSignInEmail(row: { email?: string | null } | null): boolean {
  return !!row && String(row.email ?? "").includes("@");
}

function organiserGrant(
  registrationEmail: string,
  allow: { email?: string | null; can_manage_admins?: boolean | null } | null,
) {
  const mailed = registrationEmail.trim().toLowerCase();
  const listed = String(allow?.email ?? "").trim().toLowerCase();
  const admin = !!allow && mailed.includes("@") && listed.length > 0 && listed === mailed;
  return { role: admin ? "admin" : "attendee", canManage: admin && allow?.can_manage_admins === true };
}

async function issueSession(
  admin: ReturnType<typeof createClient>,
  url: string,
  serviceKey: string,
  row: { id: string; auth_user_id: string | null; email?: string | null; full_name?: string | null },
  ip: string,
  code: string,
) {
  const email = `${code.toLowerCase()}@attendees.invalid`;
  const { data: allow } = await admin
    .from("app_organisers")
    .select("email, can_manage_admins")
    .eq("participant_code", code)
    .maybeSingle();
  const grant = organiserGrant(String(row.email ?? ""), allow);
  const metadata = {
    role: grant.role,
    registration_id: row.id,
    can_manage_admins: grant.canManage,
  };
  let userId = row.auth_user_id ?? null;

  if (!userId) {
    const created = await admin.auth.admin.createUser({
      email,
      email_confirm: true,
      app_metadata: metadata,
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

  const updated = await admin.auth.admin.updateUserById(userId, { app_metadata: metadata });
  if (updated.error) {
    await admin.from("login_attempts").insert({ ip, code, succeeded: false });
    return json(401, { error: unrecognised });
  }

  await admin.from("registrations").update({ auth_user_id: userId }).eq("id", row.id);
  if (grant.role === "admin") {
    await admin.from("organiser_profiles").upsert({
      user_id: userId,
      email: String(row.email ?? "").trim().toLowerCase(),
      full_name: String(row.full_name ?? "").trim() || code,
      can_manage_admins: grant.canManage,
    });
  }

  const limit = Number(Deno.env.get("MAX_DEVICE_SESSIONS") ?? "2");
  const { data: active } = await admin
    .from("registration_device_sessions")
    .select("id, auth_session_id, created_at")
    .eq("registration_id", row.id)
    .is("revoked_at", null)
    .order("created_at", { ascending: true });
  const rows = active ?? [];
  const overflow = rows.length >= limit ? rows.length - limit + 1 : 0;
  for (const existing of rows.slice(0, overflow)) {
    if (existing.auth_session_id) {
      await fetch(`${url}/auth/v1/admin/users/${userId}/sessions/${existing.auth_session_id}`, {
        method: "DELETE",
        headers: { apikey: serviceKey, Authorization: `Bearer ${serviceKey}` },
      });
    }
    await admin.from("registration_device_sessions").update({ revoked_at: new Date().toISOString() }).eq("id", existing.id);
  }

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

  const authSessionId = sessionIdFromToken(session.access_token);
  if (authSessionId) {
    await admin.from("registration_device_sessions").insert({
      registration_id: row.id,
      auth_session_id: authSessionId,
    });
  }

  await admin.from("login_attempts").insert({ ip, code, succeeded: true });
  return json(200, {
    access_token: session.access_token,
    refresh_token: session.refresh_token,
    expires_in: session.expires_in,
  });
}
