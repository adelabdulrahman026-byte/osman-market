// Deletes a merchant account, or one staff account, at the owner's request.
//
// Why it exists: the stores require an in-app path that actually removes the
// account, not a button that only hides it.
//
// Owner deleting their own account: the login is banned and its password
// rotated, and the profile is tombstoned (name, phone and push token gone).
// Orders and money stay — they are the shop's records, and orders do not
// reference the merchant account.
//
// Owner deleting a staff account: the staff row is removed and the login is
// banned the same way, so the person cannot sign in again. The activity log
// keeps their name on what they did, because that record is what the owner
// reads when something went wrong.
//
// Nobody else can call it: a staff account may delete only itself, and only
// the owner may delete someone else.
import { adminClient, corsHeaders, json } from "../_shared/utils.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ ok: false, error: "method_not_allowed" }, 405);

  const admin = adminClient();
  const token = (req.headers.get("Authorization") ?? "").replace(/^Bearer\s+/i, "").trim();
  if (!token) return json({ ok: false, error: "unauthorized" }, 401);

  const { data: authData, error: authError } = await admin.auth.getUser(token);
  const caller = authData?.user;
  if (authError || !caller) return json({ ok: false, error: "unauthorized" }, 401);

  const body = await req.json().catch(() => ({}));
  const targetId = (body?.staff_user_id ?? "").toString().trim() || caller.id;

  const { data: callerProfile } = await admin
    .from("profiles")
    .select("id,role")
    .eq("id", caller.id)
    .maybeSingle();
  if (!callerProfile || !["merchant", "admin"].includes(callerProfile.role)) {
    return json({ ok: false, error: "not_a_merchant" }, 403);
  }

  // A staff account: allowed to delete itself only.
  const { data: callerStaff } = await admin
    .from("merchant_staff")
    .select("user_id,staff_role")
    .eq("user_id", caller.id)
    .maybeSingle();
  const callerIsStaff = callerStaff != null;

  if (targetId !== caller.id && callerIsStaff) {
    return json({ ok: false, error: "only_the_owner_can_delete_staff" }, 403);
  }

  // The target must be a merchant-side account, never a customer or a driver.
  const { data: targetProfile } = await admin
    .from("profiles")
    .select("id,role")
    .eq("id", targetId)
    .maybeSingle();
  if (!targetProfile || !["merchant", "admin"].includes(targetProfile.role)) {
    return json({ ok: false, error: "not_a_merchant_account" }, 404);
  }

  const short = targetId.replace(/-/g, "").slice(0, 10);

  // Staff row first, so the account loses its access even if the login call
  // below fails.
  if (targetId !== caller.id) {
    const { error: staffError } = await admin
      .from("merchant_staff")
      .delete()
      .eq("user_id", targetId);
    if (staffError) {
      return json({ ok: false, error: "staff_delete_failed", detail: staffError.message }, 500);
    }
  }

  const { error: profileError } = await admin
    .from("profiles")
    .update({
      name: "حساب محذوف",
      phone: `deleted-${short}`,
      push_token: null,
      photo_url: null,
    })
    .eq("id", targetId);
  if (profileError) {
    return json({ ok: false, error: "profile_update_failed", detail: profileError.message }, 500);
  }

  // Kill the login: a rotated password nobody knows plus a ban, so the old
  // session cannot be refreshed and the phone cannot sign in again.
  const rotated = crypto.randomUUID() + crypto.randomUUID();
  const { error: banError } = await admin.auth.admin.updateUserById(targetId, {
    password: rotated,
    ban_duration: "876000h",
  });
  if (banError) {
    return json({ ok: false, error: "login_ban_failed", detail: banError.message }, 500);
  }

  return json({ ok: true, deleted: targetId, self: targetId === caller.id });
});
