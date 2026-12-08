// Organiser desk: search registrations by name, phone, email, code, or institution.

import { createClient } from "https://esm.sh/@supabase/supabase-js@2.49.1";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const columns =
  "id, participant_code, full_name, badge_name, email, mobile, designation, affiliation, department, country, category, food_preference, registering_for_paper, paper_id, paper_title, photo_path, details_verified";

const limit = 20;

function json(status: number, body: Record<string, unknown>) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...cors, "Content-Type": "application/json" },
  });
}

function digitsOnly(value: string) {
  return value.replace(/\D+/g, "");
}

function asCode(raw: string): string | null {
  const normalised = raw.trim().toUpperCase();
  if (/^18SEE-\d{4}$/.test(normalised)) return normalised;
  if (/^\d{4}$/.test(normalised)) return `18SEE-${normalised}`;
  return null;
}

function includes(haystack: string | null | undefined, needle: string) {
  return (haystack ?? "").toLowerCase().includes(needle);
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
    return json(403, { error: "Only an organiser can search registrations." });
  }

  let q = "";
  try {
    const body = await req.json();
    q = String(body?.q ?? "").trim();
  } catch {
    return json(400, { error: "Enter a name, phone, email, or registration number." });
  }

  if (q.length < 2) {
    return json(400, { error: "Enter at least two characters to search." });
  }

  const needle = q.toLowerCase();
  const needleDigits = digitsOnly(q);
  const code = asCode(q);

  const admin = createClient(url, serviceKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const { data: rows, error } = await admin.from("registrations").select(columns);
  if (error) {
    return json(500, { error: "Registrations could not be searched." });
  }

  type Row = Record<string, unknown> & {
    participant_code?: string | null;
    full_name?: string | null;
    badge_name?: string | null;
    email?: string | null;
    mobile?: string | null;
    affiliation?: string | null;
    department?: string | null;
    details_verified?: boolean | null;
  };

  const matched = ((rows ?? []) as Row[]).filter((row) => {
    if (code && (row.participant_code ?? "").toUpperCase() === code) return true;
    if (includes(row.full_name, needle)) return true;
    if (includes(row.badge_name, needle)) return true;
    if (includes(row.email, needle)) return true;
    if (includes(row.participant_code, needle)) return true;
    if (includes(row.affiliation, needle)) return true;
    if (includes(row.department, needle)) return true;
    if (includes(row.mobile, needle)) return true;
    if (needleDigits.length >= 4 && digitsOnly(row.mobile ?? "").includes(needleDigits)) return true;
    return false;
  });

  matched.sort((left, right) => {
    const leftVerified = left.details_verified === true ? 0 : 1;
    const rightVerified = right.details_verified === true ? 0 : 1;
    if (leftVerified !== rightVerified) return leftVerified - rightVerified;
    if (code) {
      const leftExact = (left.participant_code ?? "").toUpperCase() === code ? 0 : 1;
      const rightExact = (right.participant_code ?? "").toUpperCase() === code ? 0 : 1;
      if (leftExact !== rightExact) return leftExact - rightExact;
    }
    return (left.full_name ?? "").localeCompare(right.full_name ?? "", "en");
  });

  return json(200, { results: matched.slice(0, limit) });
});
