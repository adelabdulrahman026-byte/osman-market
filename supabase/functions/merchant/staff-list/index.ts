// merchant/staff-list — owner only. Every staff member with profile info.
import { adminClient, corsHeaders, json, requireMerchantPerm } from "../../_shared/utils.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const guard = await requireMerchantPerm(req, null);
  if (guard.error) return guard.error;
  if (!guard.isOwner) return json({ ok: false, error: "لصاحب المتجر فقط" }, 403);

  const admin = adminClient();
  const { data: rows, error } = await admin
    .from("merchant_staff")
    .select("user_id, staff_role, permissions, active, created_at")
    .order("created_at", { ascending: true });
  if (error) return json({ ok: false, error: error.message }, 400);

  const ids = (rows ?? []).map((r) => r.user_id);
  const { data: profiles } = ids.length
    ? await admin.from("profiles").select("id, name, phone").in("id", ids)
    : { data: [] as any[] };
  const byId = new Map((profiles ?? []).map((p: any) => [p.id, p]));

  return json({
    ok: true,
    staff: (rows ?? []).map((r) => ({
      user_id: r.user_id,
      name: (byId.get(r.user_id) as any)?.name ?? "",
      phone: (byId.get(r.user_id) as any)?.phone ?? "",
      staff_role: r.staff_role,
      permissions: r.permissions,
      active: r.active,
      created_at: r.created_at,
    })),
  });
});
