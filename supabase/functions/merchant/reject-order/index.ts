// merchant/reject-order — merchant taps "Reject / Cancel".
//
// Real gateway money is handled here, in the only two shapes it can take:
//   • captured (the customer already paid)  → REFUND through PayMob
//   • authorized (a hold, not yet money)    → VOID the hold
// A simulated order holds nothing, so it is simply cancelled.
//
// Request : { "order_id": "..." }
// Response: { "ok": true, "refunded": true|false, "voided": true|false }
import { adminClient, corsHeaders, json, requireMerchant } from "../../_shared/utils.ts";
import { paymobRefund, paymobVoid } from "../../_shared/paymob.ts";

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

  const { data: payment } = await admin
    .from("payments")
    .select("gateway_payload")
    .eq("order_id", order.id)
    .order("authorized_at", { ascending: false })
    .limit(1)
    .maybeSingle();
  const payload = (payment?.gateway_payload ?? {}) as Record<string, unknown>;
  const txId = payload["transaction_id"] != null ? String(payload["transaction_id"]) : null;
  const txIsAuth = payload["paymob_is_auth"] === true;
  const now = new Date().toISOString();

  let refunded = false;
  let voided = false;
  let moneyError: string | null = null;

  if (order.is_test_payment !== true) {
    if (order.payment_state === "captured" && txId) {
      // The customer's money is with us: it has to go back.
      const result = await paymobRefund(txId, Number(order.total));
      if (result.refunded) {
        refunded = true;
        // payments.state has no 'refunded' value (see payments_state_check): a
        // refunded payment is a captured payment that was voided, and the
        // refund's own transaction id is kept in the payload.
        await admin.from("payments").update({
          state: "voided",
          voided_at: now,
          gateway_payload: {
            ...payload,
            refund_transaction_id: result.refundTransactionId ?? null,
            refunded_at: now,
          },
        }).eq("order_id", order.id).eq("state", "captured");
      } else {
        // Never cancel a paid order silently when the money could not go back.
        console.error("paymob refund failed", order.id, result.error);
        moneyError = result.error ?? "فشل إرجاع المبلغ";
      }
    } else if (order.payment_state === "authorized" && txId && txIsAuth) {
      const result = await paymobVoid(txId);
      if (result.voided) voided = true;
      else {
        console.error("paymob void failed", order.id, result.error);
        moneyError = result.error ?? "فشل تحرير المبلغ";
      }
    } else if (order.payment_state === "authorized" && !txId) {
      // The customer never paid: nothing to release.
      voided = true;
    }
  } else if (order.payment_state === "authorized") {
    voided = true;
  }

  if (moneyError) {
    return json({ ok: false, error: moneyError }, 502);
  }

  const nextPaymentState = refunded
    ? "refunded"
    : voided
    ? (order.payment_state === "authorized" ? "refunded" : order.payment_state)
    : order.payment_state;

  const { error } = await admin.from("orders").update({
    status: "cancelled",
    payment_state: nextPaymentState,
  }).eq("id", order.id);

  if (error) return json({ ok: false, error: error.message }, 400);

  await admin.from("notifications").insert({
    user_id: order.user_id,
    title: "المتجر اعتذر عن طلبك",
    body: refunded
      ? `تم إلغاء طلب ${order.code} وإرجاع ${Number(order.total)} ج.م لحسابك.`
      : voided && order.payment_state === "authorized"
      ? `تم إلغاء طلب ${order.code} وتحرير المبلغ المحجوز ${Number(order.total)} ج.م — لن يتم خصمه.`
      : `تم إلغاء طلب ${order.code}.`,
    kind: "order",
    order_id: order.id,
  });

  return json({ ok: true, refunded, voided });
});
