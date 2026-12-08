// Presenting-author certificates. The allowlist is the IITR_CIDRS secret
// (comma-separated IPv4 addresses or CIDR blocks), so it changes without an
// app release. The app never checks the IP itself.
// Keep the decision aligned with lib/domain/certificate_access.dart.

import { createClient } from "https://esm.sh/@supabase/supabase-js@2.49.1";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const wifiMessage = "Connect to IIT Roorkee Wi‑Fi to download.";
const authorMessage = "Certificates are available to presenting authors.";

function json(status: number, body: Record<string, unknown>) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...cors, "Content-Type": "application/json" },
  });
}

function ipv4ToInt(value: string) {
  const parts = value.trim().split(".");
  if (parts.length !== 4) return null;
  let result = 0;
  for (const part of parts) {
    const octet = Number(part);
    if (!Number.isInteger(octet) || octet < 0 || octet > 255) return null;
    result = ((result << 8) | octet) >>> 0;
  }
  return result;
}

function ipv4InCidr(ip: string, cidr: string) {
  const [baseRaw, bitsRaw] = cidr.split("/");
  const base = ipv4ToInt(baseRaw ?? "");
  const addr = ipv4ToInt(ip);
  const bits = Number(bitsRaw);
  if (base === null || addr === null || !Number.isInteger(bits) || bits < 0 || bits > 32) return false;
  if (bits === 0) return true;
  const mask = (0xffffffff << (32 - bits)) >>> 0;
  return (base & mask) === (addr & mask);
}

function ipAllowed(ip: string, allowlist: string[]) {
  const trimmed = ip.trim();
  for (const rule of allowlist) {
    const item = rule.trim();
    if (!item) continue;
    if (item.includes("/")) {
      if (ipv4InCidr(trimmed, item)) return true;
    } else if (item === trimmed) {
      return true;
    }
  }
  return false;
}

function clientIp(req: Request) {
  const forwarded = req.headers.get("x-forwarded-for") ?? "";
  const first = forwarded.split(",")[0]?.trim();
  return first || req.headers.get("cf-connecting-ip") || "";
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

  const allowlist = (Deno.env.get("IITR_CIDRS") ?? "").split(",").map((item) => item.trim()).filter(Boolean);
  if (!ipAllowed(clientIp(req), allowlist)) return json(403, { error: wifiMessage });

  const { data: certificate } = await admin
    .from("author_certificates")
    .select("storage_path")
    .eq("registration_id", registrationId)
    .limit(1)
    .maybeSingle();
  if (!certificate?.storage_path) {
    return json(404, { error: "Your certificate is not ready yet." });
  }
  const signed = await admin.storage.from("certificates").createSignedUrl(certificate.storage_path, 60 * 5);
  if (signed.error || !signed.data?.signedUrl) {
    return json(500, { error: "The certificate could not be prepared." });
  }
  return json(200, { url: signed.data.signedUrl });
});
