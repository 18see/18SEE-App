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

type Body = {
  action?: string;
  email?: string;
  password?: string;
  full_name?: string;
  can_manage_admins?: boolean;
  user_id?: string;
  registration_id?: string;
};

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
  const meta = userData.user?.app_metadata ?? {};
  if (userError || !userData.user || meta.role !== "admin" || meta.can_manage_admins !== true) {
    return json(403, { error: "Only a managing organiser can do that." });
  }

  let body: Body;
  try {
    body = await req.json();
  } catch {
    return json(400, { error: "The request could not be read." });
  }

  const admin = createClient(url, serviceKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });

  if (body.action === "create") {
    const email = String(body.email ?? "").trim().toLowerCase();
    const password = String(body.password ?? "");
    const fullName = String(body.full_name ?? "").trim();
    const canManage = body.can_manage_admins === true;
    if (!email.includes("@") || password.length < 8 || fullName.length < 2) {
      return json(400, { error: "Enter a name, an email, and a password of at least 8 characters." });
    }
    const created = await admin.auth.admin.createUser({
      email,
      password,
      email_confirm: true,
      app_metadata: { role: "admin", can_manage_admins: canManage },
      user_metadata: { full_name: fullName },
    });
    if (created.error || !created.data.user) {
      return json(400, { error: created.error?.message ?? "The organiser could not be added." });
    }
    const { error } = await admin.from("organiser_profiles").upsert({
      user_id: created.data.user.id,
      email,
      full_name: fullName,
      can_manage_admins: canManage,
    });
    if (error) return json(400, { error: error.message });
    return json(200, { user_id: created.data.user.id });
  }

  if (body.action === "set_password") {
    const userId = String(body.user_id ?? "");
    const password = String(body.password ?? "");
    if (!userId || password.length < 8) {
      return json(400, { error: "Enter a password of at least 8 characters." });
    }
    if (userId === userData.user.id && body.can_manage_admins === false) {
      return json(400, { error: "Keep your own managing access so the team is not locked out." });
    }
    const existing = await admin.auth.admin.getUserById(userId);
    const previous = existing.data.user?.app_metadata ?? {};
    if (previous.role !== "admin") return json(404, { error: "That organiser was not found." });
    const canManage = body.can_manage_admins ?? previous.can_manage_admins === true;
    const updated = await admin.auth.admin.updateUserById(userId, {
      password,
      app_metadata: { ...previous, role: "admin", can_manage_admins: canManage },
    });
    if (updated.error) return json(400, { error: updated.error.message });
    await admin.from("organiser_profiles").update({ can_manage_admins: canManage }).eq("user_id", userId);
    return json(200, { user_id: userId });
  }

  if (body.action === "revoke_registration_sessions") {
    const registrationId = String(body.registration_id ?? "").trim();
    if (!registrationId) return json(400, { error: "Choose a registration." });
    const { data: registration } = await admin.from("registrations").select("auth_user_id").eq("id", registrationId).maybeSingle();
    const attendeeId = registration?.auth_user_id as string | null;
    if (attendeeId) {
      await fetch(`${url}/auth/v1/admin/users/${attendeeId}/logout`, {
        method: "POST",
        headers: {
          apikey: serviceKey,
          Authorization: `Bearer ${serviceKey}`,
          "Content-Type": "application/json",
        },
        body: JSON.stringify({ scope: "global" }),
      });
    }
    await admin.from("registration_device_sessions")
      .update({ revoked_at: new Date().toISOString() })
      .eq("registration_id", registrationId)
      .is("revoked_at", null);
    return json(200, { revoked: true });
  }

  return json(400, { error: "This action is not available." });
});
