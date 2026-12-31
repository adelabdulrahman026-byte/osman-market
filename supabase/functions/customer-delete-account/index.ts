// Deletes a customer's account at their own request.
//
// What goes: the login (password and the phone that opens it), the saved
// cards, the notifications, the watched products, the zone votes and the
// support threads — plus the name, photo, PIN and points on the profile.
//
// What stays: the orders, the payments and the wallet ledger. Those are the
// shop's records, and orders.user_id is `references auth.users on delete
// cascade`, so removing the auth row would take the order history with it.
// The row is therefore tombstoned instead: the profile keeps its id, loses
// every personal field, and the auth user is banned with a rotated password
// and a dead phone number, so nobody can sign in to it again.
import { adminClient, corsHeaders, json } from "../_shared/utils.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ ok: false, error: "method_not_allowed" }, 405);

  const admin = adminClient();
  const token = (req.headers.get("Authorization") ?? "").replace(/^Bearer\s+/i, "").trim();
  if (!token) return json({ ok: false, error: "unauthorized" }, 401);

  const { data: authData, error: authError } = await admin.auth.getUser(token);
  const user = authData?.user;
  if (authError || !user) return json({ ok: false, error: "unauthorized" }, 401);

  const uid = user.id;
  const { data: profile } = await admin
    .from("profiles")
    .select("id,role")
    .eq("id", uid)
    .maybeSingle();
  if (!profile || profile.role !== "customer") {
    return json({ ok: false, error: "not_a_customer" }, 403);
  }

  // Personal rows, deleted outright. Orders and money stay.
  const failed: string[] = [];
  const wipe = async (table: string, column: string) => {
    const { error } = await admin.from(table).delete().eq(column, uid);
    // A table that does not exist here must not stop the deletion; anything
    // else is reported so the app can say the account is not fully gone.
    if (error && !/does not exist|schema cache/i.test(error.message)) {
      failed.push(table);
    }
  };
  for (const table of [
    "saved_cards",
    "notifications",
    "stock_watch",
    "zone_votes",
    "push_diagnostics",
  ]) {
    await wipe(table, "user_id");
  }
  await wipe("customer_thread_messages", "customer_id");
  await wipe("customer_threads", "customer_id");

  const short = uid.replace(/-/g, "").slice(0, 10);
  const tombstonePhone = `deleted-${short}`;

  const { error: profileError } = await admin
    .from("profiles")
    .update({
      name: "حساب محذوف",
      phone: tombstonePhone,
      points: 0,
      photo_url: null,
      push_token: null,
      pin_hash: null,
      biometrics_enabled: false,
      whatsapp_verified: false,
    })
    .eq("id", uid);
  if (profileError) failed.push("profiles");

  // The login itself: a phone nobody owns, a password nobody knows, banned.
  const deadPhone = `+20${String(Date.now()).slice(-6)}${short.slice(0, 4)}`;
  const { error: userError } = await admin.auth.admin.updateUserById(uid, {
    phone: deadPhone,
    password: crypto.randomUUID() + crypto.randomUUID(),
    ban_duration: "876000h",
    user_metadata: { addresses: [], default_address: null, name: "حساب محذوف" },
  });
  if (userError) failed.push("auth");

  if (failed.length) {
    return json({ ok: false, error: "partial", failed }, 500);
  }
  return json({ ok: true });
});
