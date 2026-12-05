// Creates the first managing organiser. Pass the values in the environment.
// SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY come from the manager .env.
// ORGANISER_EMAIL, ORGANISER_PASSWORD, and ORGANISER_NAME are not stored in git.
//
// node tool/create_managing_organiser.mjs

import { readFileSync } from "node:fs";

function envFrom(path) {
  const values = {};
  for (const line of readFileSync(path, "utf8").split("\n")) {
    const trimmed = line.trim();
    if (!trimmed || trimmed.startsWith("#") || !trimmed.includes("=")) continue;
    const index = trimmed.indexOf("=");
    values[trimmed.slice(0, index)] = trimmed.slice(index + 1);
  }
  return values;
}

const fileEnv = envFrom(process.env.ENV_FILE || "/home/darshan/Desktop/18see-manager/.env");
const url = process.env.SUPABASE_URL || fileEnv.SUPABASE_URL;
const key = process.env.SUPABASE_SERVICE_ROLE_KEY || fileEnv.SUPABASE_SERVICE_ROLE_KEY;
const email = (process.env.ORGANISER_EMAIL || "").trim().toLowerCase();
const password = process.env.ORGANISER_PASSWORD || "";
const fullName = (process.env.ORGANISER_NAME || "").trim();

if (!url || !key || !email.includes("@") || password.length < 8 || fullName.length < 2) {
  console.error("Set ORGANISER_EMAIL, ORGANISER_PASSWORD (8+ characters), and ORGANISER_NAME.");
  process.exit(1);
}

const headers = {
  apikey: key,
  Authorization: `Bearer ${key}`,
  "Content-Type": "application/json",
};

const created = await fetch(`${url}/auth/v1/admin/users`, {
  method: "POST",
  headers,
  body: JSON.stringify({
    email,
    password,
    email_confirm: true,
    app_metadata: { role: "admin", can_manage_admins: true },
    user_metadata: { full_name: fullName },
  }),
});
const userBody = await created.json();
if (!created.ok) {
  console.error(userBody.msg || userBody.message || userBody.error_description || "Could not create the organiser.");
  process.exit(1);
}

const profile = await fetch(`${url}/rest/v1/organiser_profiles`, {
  method: "POST",
  headers: { ...headers, Prefer: "resolution=merge-duplicates" },
  body: JSON.stringify({
    user_id: userBody.id,
    email,
    full_name: fullName,
    can_manage_admins: true,
  }),
});
if (!profile.ok) {
  const text = await profile.text();
  console.error(text);
  process.exit(1);
}

console.log(`Managing organiser ready: ${email}`);
