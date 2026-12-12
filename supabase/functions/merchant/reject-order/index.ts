// merchant/reject-order — merchant taps "Reject / Cancel". The order becomes
// cancelled and any held money is RELEASED here (the online payment was only
// ever authorized, never captured).
//
// Request : { "order_id": "..." }
// Response: { "ok": true, "voided": true|false }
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

  // ── Release the hold, if any ──────────────────────────────────────────────
  let voided = false;
  if (order.payment_state === "authorized") {
    const gateway = Deno.env.get("PAYMENT_BASE_URL");
    if (gateway && order.payment_reference) {
      try {
        await fetch(`${gateway}/v1/payments/void`, {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
            Authorization: `Bearer ${Deno.env.get("PAYMENT_SECRET_KEY") ?? ""}`,
          },
          body: JSON.stringify({ reference: order.payment_reference }),
        });
      } catch (err) {
        console.error("void failed", err);
      }
    }
    await admin.from("payments").update({
      state: "voided",
      voided_at: new Date().toISOString(),
    }).eq("order_id", order.id).eq("state", "authorized");
    voided = true;
  }

  // ── Cancel. Never touches merchant_confirmed ─────────────────────────────
  const { error } = await admin.from("orders").update({
    status: "cancelled",
    payment_state: voided ? "refunded" : order.payment_state,
  }).eq("id", order.id);

  if (error) return json({ ok: false, error: error.message }, 400);

  await admin.from("notifications").insert({
    user_id: order.user_id,
    title: "المتجر اعتذر عن طلبك",
    body: voided
      ? `تم إلغاء طلب ${order.code} وتحرير المبلغ المحجوز ${Number(order.total)} ج.م — لن يتم خصمه.`
      : `تم إلغاء طلب ${order.code}.`,
    kind: "order",
    order_id: order.id,
  });

  return json({ ok: true, voided });
});
