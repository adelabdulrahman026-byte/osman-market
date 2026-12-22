// payment-webhook — PayMob calls this when a transaction changes state.
//
// Register it on the PayMob dashboard (Settings > Payment Integrations > the
// card integration > Webhook URL):
//   https://<project>.supabase.co/functions/v1/payment-webhook
//
// PayMob also receives it per payment from the Intention itself
// (notification_url), so an order pays correctly even before the dashboard
// field is filled in.
//
// The callback is { type: "TRANSACTION", obj: {...} } with ?hmac=<sha512>.
// Every callback is verified against PAYMOB_HMAC before it is allowed to touch
// an order; an unverified one is rejected.
//
// The order is found by obj.order.merchant_order_id, which is our own order id
// (sent as special_reference when the intention was created). Nothing else in
// the payload is trusted to identify the order.
import { adminClient, corsHeaders, json } from "../_shared/utils.ts";
import { verifyPaymobHmac } from "../_shared/paymob.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  let body: any;
  try {
    body = await req.json();
  } catch {
    return json({ error: "invalid_json" }, 400);
  }

  if (body?.type !== "TRANSACTION" || !body?.obj) {
    // Anything else (a hand-made ping, another PayMob event type) is
    // acknowledged and ignored.
    return json({ ok: true, ignored: true });
  }

  const url = new URL(req.url);
  const hmac = url.searchParams.get("hmac") ?? String(body.hmac ?? "");
  if (!(await verifyPaymobHmac(body.obj, hmac))) {
    console.error("paymob callback with bad hmac rejected");
    return json({ error: "bad_hmac" }, 401);
  }

  return await handlePaymobTransaction(body.obj);
});

async function handlePaymobTransaction(tx: Record<string, any>) {
  const admin = adminClient();

  const merchantOrderId = tx?.order?.merchant_order_id != null
    ? String(tx.order.merchant_order_id)
    : null;
  const paymobOrderId = tx?.order?.id != null ? String(tx.order.id) : null;

  let query = admin.from("orders").select("*");
  if (merchantOrderId) query = query.eq("id", merchantOrderId);
  else if (paymobOrderId) query = query.eq("payment_reference", paymobOrderId);
  else return json({ error: "order_not_found" }, 404);

  const { data: order } = await query.maybeSingle();
  if (!order) {
    console.error("paymob callback for unknown order", merchantOrderId, paymobOrderId);
    return json({ error: "order_not_found" }, 404);
  }

  const now = new Date().toISOString();
  const success = tx?.success === true;
  const isAuth = tx?.is_auth === true;
  const isCapture = tx?.is_capture === true;
  const isVoided = tx?.is_voided === true;
  const isRefunded = tx?.is_refunded === true;
  const txId = tx?.id != null ? String(tx.id) : null;

  // Keep the transaction id on the latest payment row; payment-capture needs
  // it, and it is the reference for any refund later.
  if (txId) {
    const { data: payment } = await admin
      .from("payments")
      .select("id, gateway_payload")
      .eq("order_id", order.id)
      .order("authorized_at", { ascending: false })
      .limit(1)
      .maybeSingle();
    if (payment) {
      await admin.from("payments").update({
        gateway_payload: {
          ...((payment.gateway_payload as Record<string, unknown>) ?? {}),
          transaction_id: txId,
          paymob_success: success,
          paymob_is_auth: isAuth,
          paymob_is_capture: isCapture,
          paymob_updated_at: now,
        },
      }).eq("id", payment.id);
    }
  }

  // ── Money back ───────────────────────────────────────────────────────────
  if (isVoided || isRefunded) {
    if (order.payment_state !== "refunded") {
      await admin.from("orders").update({ payment_state: "refunded" })
        .eq("id", order.id);
      await admin.from("payments").update({
        state: "voided",
        voided_at: now,
      }).eq("order_id", order.id).neq("state", "voided");
      await admin.from("notifications").insert({
        user_id: order.user_id,
        title: "اتلغى الدفع",
        body: `تم إرجاع مبلغ طلب ${order.code}.`,
        kind: "payment",
        order_id: order.id,
      });
    }
    return json({ ok: true, state: "refunded" });
  }

  // ── A hold, not a payment (auth-only integration) ────────────────────────
  if (success && isAuth && !isCapture) {
    await admin.from("orders").update({ payment_state: "authorized" })
      .eq("id", order.id);
    return json({ ok: true, state: "authorized" });
  }

  // ── Paid ─────────────────────────────────────────────────────────────────
  // A purchase (the default intention flow) reports success with
  // is_auth = false and is_capture = false: the money was taken at once.
  if (success) {
    if (order.payment_state === "captured") {
      return json({ ok: true, state: "captured", duplicate: true });
    }
    await admin.from("orders").update({
      payment_state: "captured",
      captured_at: now,
      is_test_payment: false,
    }).eq("id", order.id);
    await admin.from("payments").update({
      state: "captured",
      captured_at: now,
    }).eq("order_id", order.id).neq("state", "captured");
    await admin.from("notifications").insert({
      user_id: order.user_id,
      title: "تم استلام الدفع 💳",
      body: `طلب ${order.code} اتدفع بنجاح.`,
      kind: "payment",
      order_id: order.id,
    });
    return json({ ok: true, state: "captured" });
  }

  // ── Failed attempt ───────────────────────────────────────────────────────
  if (order.payment_state !== "captured") {
    await admin.from("orders").update({ payment_state: "failed" })
      .eq("id", order.id);
    await admin.from("payments").update({ state: "failed" })
      .eq("order_id", order.id).neq("state", "captured");
    await admin.from("notifications").insert({
      user_id: order.user_id,
      title: "عملية الدفع ما تمتش",
      body: `محاولة الدفع لطلب ${order.code} فشلت — جرّب وسيلة تانية.`,
      kind: "payment",
      order_id: order.id,
    });
  }
  return json({ ok: true, state: "failed" });
}
