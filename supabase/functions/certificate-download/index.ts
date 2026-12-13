// Presenting-author certificates. Signed-in authors can download from any
// network while hosting is still up; the stack is temporary, so they should
// save a local copy. Keep the decision aligned with lib/domain/certificate_access.dart.

import { createClient } from "https://esm.sh/@supabase/supabase-js@2.49.1";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const authorMessage = "Certificates are available to presenting authors.";
const notUploadedMessage = "Certificate is not uploaded yet.";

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
    return json(401, { error: "Sign in to download your certificate." });
  }

  const caller = createClient(url, anonKey, {
    global: { headers: { Authorization: authorization } },
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const { data: userData, error: userError } = await caller.auth.getUser();
  const registrationId = userData.user?.app_metadata?.registration_id as string | undefined;
  if (userError || !userData.user || !registrationId) {
    return json(401, { error: "Sign in to download your certificate." });
  }

  const admin = createClient(url, serviceKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const { data: registration } = await admin
    .from("registrations")
    .select("id, registering_for_paper, details_verified")
    .eq("id", registrationId)
    .maybeSingle();
  const presenting = registration?.registering_for_paper === true && registration?.details_verified === true;
  if (!presenting) return json(403, { error: authorMessage });

  const { data: certificate } = await admin
    .from("author_certificates")
    .select("storage_path")
    .eq("registration_id", registrationId)
    .limit(1)
    .maybeSingle();
  if (!certificate?.storage_path) {
    return json(404, { error: notUploadedMessage });
  }
  const signed = await admin.storage.from("certificates").createSignedUrl(certificate.storage_path, 60 * 5);
  if (signed.error || !signed.data?.signedUrl) {
    return json(500, { error: "The certificate could not be prepared." });
  }
  return json(200, { url: signed.data.signedUrl });
});
