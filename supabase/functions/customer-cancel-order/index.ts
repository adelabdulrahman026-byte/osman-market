// customer-cancel-order — the customer cancels their own order.
//
// Under the plan the owner confirmed, the card is charged in full when the
// order is placed. So cancelling before the market delivers is no longer just a
// status change: the money has to go back. This is the customer's half of what
// merchant/reject-order already does for the market.
//
//   • captured money  → REFUND through PayMob, of whatever is still owed back
//   • authorized hold → VOID it (nothing was ever charged)
//   • simulated order → nothing to move
//   • unpaid order    → just cancel it; it never reached the market
//
// A refund that fails does NOT cancel the order: a paid order must never be
// cancelled quietly with the customer's money still with us.
//
// Request : { "order_id": "..." }
// Response: { "ok": true, "cancelled": true, "refunded": 112.5 }
import { adminClient, corsHeaders, json, userClient } from "../_shared/utils.ts";
import { paymobRefund, paymobVoid } from "../_shared/paymob.ts";
import { refundableAmount, round2 } from "../_shared/refunds.ts";

interface PaymentRow {
  id: string;
  amount: number | string | null;
  state: string;
  gateway_payload: Record<string, unknown> | null;
}

function requestsOf(row: PaymentRow | null): Array<Record<string, unknown>> {
  const list = row?.gateway_payload?.["refund_requests"];
  return Array.isArray(list) ? (list as Array<Record<string, unknown>>) : [];
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ ok: false, error: "method_not_allowed" }, 405);

  const user = userClient(req);
  const { data: auth } = await user.auth.getUser();
  if (!auth?.user) return json({ ok: false, error: "unauthorized" }, 401);

  const body = await req.json().catch(() => ({}));
  if (!body?.order_id) return json({ ok: false, error: "order_id مطلوب" }, 400);

  const admin = adminClient();
  const { data: order } = await admin
    .from("orders")
    .select("*")
    .eq("id", body.order_id)
    .eq("user_id", auth.user.id)
    .maybeSingle();
  if (!order) return json({ ok: false, error: "الطلب مش موجود" }, 404);

  if (order.status === "delivered") {
    return json({ ok: false, error: "الطلب اتسلم — مش بيتلغي من هنا" }, 409);
  }
  if (order.status === "cancelled") {
    return json({
      ok: true,
      cancelled: true,
      refunded: Number(order.refunded_amount ?? 0),
      note: "already_cancelled",
    });
  }

  const now = new Date().toISOString();
  const { data: paymentRows } = await admin
    .from("payments")
    .select("id, amount, state, gateway_payload, authorized_at")
    .eq("order_id", order.id)
    .order("authorized_at", { ascending: false });
  const rows = (paymentRows ?? []) as PaymentRow[];

  const captured = round2(
    rows.filter((r) => r.state === "captured")
      .reduce((sum, r) => sum + Number(r.amount ?? 0), 0),
  );
  const alreadyRefunded = round2(Number(order.refunded_amount ?? 0));
  const due = refundableAmount(captured, alreadyRefunded);

  const latest = rows[0] ?? null;
  const payload = (latest?.gateway_payload ?? {}) as Record<string, unknown>;
  const txId = payload["transaction_id"] != null
    ? String(payload["transaction_id"])
    : null;
  const txIsAuth = payload["paymob_is_auth"] === true;

  let refunded = 0;
  let voided = false;
  let moneyError: string | null = null;

  if (order.is_test_payment !== true) {
    if (due > 0) {
      if (!txId) {
        moneyError = "مش لاقيين عملية الدفع على البوابة — كلّم الدعم";
      } else {
        const result = await paymobRefund(txId, due);
        if (result.refunded) {
          refunded = due;
          // The refund's own callback (payment-webhook) is what writes the
          // refunded total down, so a retried callback cannot count twice.
          // Here we only record what we asked the gateway for.
          await admin.from("payments").update({
            gateway_payload: {
              ...payload,
              refund_requests: [
                ...requestsOf(latest),
                {
                  transaction_id: result.refundTransactionId ?? null,
                  amount: due,
                  at: now,
                  reason: "customer_cancelled",
                },
              ],
            },
          }).eq("id", latest!.id);
        } else {
          console.error("customer cancel refund failed", order.id, result.error);
          moneyError = result.error ?? "فشل إرجاع المبلغ";
        }
      }
    } else if (order.payment_state === "authorized" && txId && txIsAuth) {
      const result = await paymobVoid(txId);
      if (result.voided) voided = true;
      else moneyError = result.error ?? "فشل تحرير المبلغ";
    }
  }

  // The money could not go back: keep the order as it is and say so.
  if (moneyError) {
    return json({ ok: false, error: moneyError }, 502);
  }

  const totalRefunded = round2(alreadyRefunded + refunded);
  const fullyRefunded = captured > 0 && totalRefunded >= captured - 0.005;
  // Nothing was ever charged (a hold that was released, or an intention the
  // customer abandoned): the order is not waiting on any money.
  const nothingCharged = captured <= 0 && order.payment_state === "authorized";
  const nextPaymentState = fullyRefunded || nothingCharged
    ? "refunded"
    : order.payment_state;

  const { error } = await admin.from("orders").update({
    status: "cancelled",
    payment_state: nextPaymentState,
  }).eq("id", order.id);
  if (error) return json({ ok: false, error: error.message }, 400);

  if (fullyRefunded) {
    await admin.from("payments").update({ state: "voided", voided_at: now })
      .eq("order_id", order.id).neq("state", "voided");
  }

  await admin.from("notifications").insert({
    user_id: order.user_id,
    title: "تم إلغاء الطلب",
    body: refunded > 0
      ? `اتلغى طلب ${order.code} وبدأنا إرجاع ${refunded} ج.م على نفس الكارت. `
        + `البنك بياخد عادةً من ٥ لـ ٧ أيام عمل.`
      : voided
      ? `اتلغى طلب ${order.code} وتحرر المبلغ المحجوز — مش هيتخصم منك حاجة.`
      : `اتلغى طلب ${order.code}.`,
    kind: "payment",
    order_id: order.id,
  });

  return json({
    ok: true,
    cancelled: true,
    refunded,
    voided,
    payment_state: nextPaymentState,
  });
});
