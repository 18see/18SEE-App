// Participant certificates. Any signed-in user can download their own PDF
// from any network while hosting is still up; save a local copy. Keep the
// decision aligned with lib/domain/certificate_access.dart.

import { createClient } from "https://esm.sh/@supabase/supabase-js@2.49.1";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const notUploadedMessage = "Certificate is not uploaded yet.";

type CertKind = "participation" | "best_presentation" | "presentation";

function json(status: number, body: Record<string, unknown>) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...cors, "Content-Type": "application/json" },
  });
}

function pathKind(storagePath: string): CertKind | null {
  if (storagePath.endsWith("/certificate.pdf") || storagePath === "certificate.pdf") {
    return "participation";
  }
  if (storagePath.endsWith("/best_presentation_award.pdf")) {
    return "best_presentation";
  }
  if (storagePath.endsWith("/presentation.pdf")) {
    return "presentation";
  }
  return null;
}

function fileNameFor(kind: CertKind) {
  if (kind === "best_presentation") return "best_presentation_award.pdf";
  if (kind === "presentation") return "presentation.pdf";
  return "certificate.pdf";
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

  let kind: CertKind = "participation";
  let availabilityOnly = false;
  try {
    const body = await req.json().catch(() => ({}));
    if (body && typeof body === "object") {
      if (body.availabilityOnly === true) availabilityOnly = true;
      const raw = String(body.kind ?? "participation").trim();
      if (raw === "best_presentation" || raw === "participation" || raw === "presentation") kind = raw;
    }
  } catch {
    // empty body is fine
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

  const { data: rows } = await admin
    .from("author_certificates")
    .select("storage_path")
    .eq("registration_id", registrationId);

  const available = { participation: false, bestPresentation: false, presentation: false };
  const byKind: Partial<Record<CertKind, string>> = {};
  for (const row of rows ?? []) {
    const path = String(row.storage_path ?? "");
    const k = pathKind(path);
    if (!k) continue;
    byKind[k] = path;
    if (k === "participation") available.participation = true;
    if (k === "best_presentation") available.bestPresentation = true;
    if (k === "presentation") available.presentation = true;
  }

  if (availabilityOnly) {
    return json(200, { available });
  }

  const storagePath = byKind[kind] ?? `${registrationId}/${fileNameFor(kind)}`;
  if (!byKind[kind]) {
    return json(404, { error: notUploadedMessage, available });
  }

  const signed = await admin.storage.from("certificates").createSignedUrl(storagePath, 60 * 5);
  if (signed.error || !signed.data?.signedUrl) {
    return json(500, { error: "The certificate could not be prepared.", available });
  }
  return json(200, { url: signed.data.signedUrl, available, kind });
});
