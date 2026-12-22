// merchant/confirm-order — the merchant taps "Confirm". The order is marked
// merchant_confirmed and moves to status "confirmed".
//
// Money rule (Stage 2): money is NOT captured here anymore. The customer's
// hold is only captured when the order is ready (see merchant/update-status
// with status "onTheWay") — "pay when ready". Capture failure there blocks
// the status change; the hold stays open.
//
// Confirmation is refused while any substitution offer is still waiting for
// the customer's answer.
//
// Request : { "order_id": "..." }
// Response: { "ok": true }
import { adminClient, corsHeaders, json, requireMerchant } from "../../_shared/utils.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const guard = await requireMerchant(req);
  if (guard.error) return guard.error;

  const body = await req.json().catch(() => ({}));
  const admin = adminClient();

  const { data: order } = await admin
    .from("orders")
    .select("*")
    .eq("id", body.order_id)
    .maybeSingle();
  if (!order) return json({ ok: false, error: "الطلب مش موجود" }, 404);
  if (order.status === "cancelled") {
    return json({ ok: false, error: "الطلب ملغي" }, 409);
  }

  // No open substitution offers.
  const { data: pending } = await admin
    .from("order_lines")
    .select("id")
    .eq("order_id", order.id)
    .eq("status", "substitute_offered")
    .limit(1);
  if ((pending ?? []).length > 0) {
    return json({
      ok: false,
      error: "لسه فيه عرض تبديل مستني رد العميل — استنى رده الأول",
    }, 409);
  }

  const { error } = await admin.from("orders").update({
    merchant_confirmed: true,
    merchant_confirmed_at: new Date().toISOString(),
    status: "confirmed",
  }).eq("id", order.id);
  if (error) return json({ ok: false, error: error.message }, 400);

  await admin.from("notifications").insert({
    user_id: order.user_id,
    title: "المتجر أكّد طلبك ✅",
    // The card was charged at checkout (see payment_copy.dart on the app side):
    // this line must not promise a charge that already happened. If PayMob
    // enables an authorisation hold, put the old wording back.
    body:
      `طلب ${order.code} اتأكد وجاري تجهيزه. اتخصم منك ${Number(order.total)} ج.م بالفعل.`,
    kind: "order",
    order_id: order.id,
  });

  return json({ ok: true });
});
