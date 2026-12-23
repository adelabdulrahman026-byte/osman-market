// merchant/staff-upsert — owner only. Add, update, suspend or remove staff.
//
// Request: { action: "add",    phone, staff_role, permissions }
//          { action: "update", user_id, staff_role?, permissions?, active? }
//          { action: "remove", user_id }
// Adding promotes the account to role 'merchant'; removing demotes it back to
// 'customer'. The account must already exist (the staff member installs the
// app and signs up first).
import { adminClient, corsHeaders, json, requireMerchantPerm } from "../../_shared/utils.ts";

const VALID_ROLES = ["cashier", "order_manager", "catalog_manager"];
const VALID_PERMS = [
  "orders", "products", "content", "couriers",
  "customers", "reports", "points", "view_phone",
];

function cleanPerms(input: unknown): Record<string, boolean> {
  const out: Record<string, boolean> = {};
  const src = (input ?? {}) as Record<string, unknown>;
  for (const k of VALID_PERMS) out[k] = src[k] === true;
  return out;
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const guard = await requireMerchantPerm(req, null);
  if (guard.error) return guard.error;
  if (!guard.isOwner) return json({ ok: false, error: "لصاحب المتجر فقط" }, 403);

  const body = await req.json().catch(() => ({}));
  const action = (body.action ?? "").toString();
  const admin = adminClient();

  if (action === "add") {
    const phone = (body.phone ?? "").toString().replace(/\D/g, "");
    const role = VALID_ROLES.includes(body.staff_role) ? body.staff_role : "cashier";
    if (phone.length < 10) return json({ ok: false, error: "رقم الموبايل مش صح" }, 400);

    const { data: profile } = await admin
      .from("profiles")
      .select("id, role")
      .eq("phone", phone)
      .maybeSingle();
    if (!profile) {
      return json({ ok: false, error: "الرقم ده مش مسجل في التطبيق. خليه ينزّله ويعمل حساب الأول" }, 404);
    }
    if (profile.id === guard.user.id) {
      return json({ ok: false, error: "مينفعش تضيف نفسك كموظف" }, 400);
    }

    const { error: rErr } = await admin
      .from("profiles")
      .update({ role: "merchant" })
      .eq("id", profile.id);
    if (rErr) return json({ ok: false, error: rErr.message }, 400);

    const { error: sErr } = await admin.from("merchant_staff").upsert({
      user_id: profile.id,
      staff_role: role,
      permissions: cleanPerms(body.permissions),
      active: true,
      added_by: guard.user.id,
    }, { onConflict: "user_id" });
    if (sErr) return json({ ok: false, error: sErr.message }, 400);
    return json({ ok: true, user_id: profile.id });
  }

  if (action === "update") {
    const userId = (body.user_id ?? "").toString();
    if (!userId) return json({ ok: false, error: "user_id ناقص" }, 400);
    const patch: Record<string, unknown> = {};
    if (body.staff_role !== undefined) {
      if (!VALID_ROLES.includes(body.staff_role)) {
        return json({ ok: false, error: "دور غير معروف" }, 400);
      }
      patch.staff_role = body.staff_role;
    }
    if (body.permissions !== undefined) patch.permissions = cleanPerms(body.permissions);
    if (body.active !== undefined) patch.active = body.active === true;
    if (Object.keys(patch).length === 0) return json({ ok: false, error: "مفيش تعديل" }, 400);

    const { error } = await admin.from("merchant_staff").update(patch).eq("user_id", userId);
    if (error) return json({ ok: false, error: error.message }, 400);
    return json({ ok: true });
  }

  if (action === "remove") {
    const userId = (body.user_id ?? "").toString();
    if (!userId) return json({ ok: false, error: "user_id ناقص" }, 400);
    const { error: dErr } = await admin.from("merchant_staff").delete().eq("user_id", userId);
    if (dErr) return json({ ok: false, error: dErr.message }, 400);
    await admin.from("profiles").update({ role: "customer" }).eq("id", userId);
    return json({ ok: true });
  }

  return json({ ok: false, error: "action غير معروف" }, 400);
});
