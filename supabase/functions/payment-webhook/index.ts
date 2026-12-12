// payment-webhook — your gateway calls this when a Fawry code is paid at a
// store, or a card transaction changes state. It keeps orders/payments in
// sync and notifies the customer.
//
// Configure the webhook URL in your gateway dashboard:
//   https://<project>.supabase.co/functions/v1/payment-webhook
//
// Expected payload (adapt to your gateway):
//   { "reference": "...", "order_id": "...", "status": "PAID|AUTHORIZED|VOIDED|FAILED",
//     "amount": 240.5, "fawry_code": "12345678" }
//
// Secret: PAYMENT_WEBHOOK_SECRET — sent by the gateway as x-webhook-secret.
import { adminClient, corsHeaders, json } from "../_shared/utils.ts";
import { verifyPaymobHmac } from "../_shared/paymob.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  const expected = Deno.env.get("PAYMENT_WEBHOOK_SECRET");
  if (expected && req.headers.get("x-webhook-secret") !== expected) {
    return json({ error: "unauthorized" }, 401);
  }

  let body: any;
  try {
    body = await req.json();
  } catch {
    return json({ error: "invalid_json" }, 400);
  }

  // ── Paymob transaction callback ───────────────────────────────────────────
  // Paymob posts { type: "TRANSACTION", obj: {...} } with the HMAC as a query
  // param. PAYMOB_HMAC must be set; unverified callbacks are rejected.
  if (body?.type === "TRANSACTION" && body?.obj) {
    const url = new URL(req.url);
    const hmac = url.searchParams.get("hmac") ?? "";
    if (!(await verifyPaymobHmac(body.obj, hmac))) {
      return json({ error: "bad_hmac" }, 401);
    }
    return await handlePaymobTransaction(body.obj);
  }

  const admin = adminClient();
  let query = admin.from("orders").select("*");
  if (body.order_id) query = query.eq("id", body.order_id);
  else if (body.reference) query = query.eq("payment_reference", body.reference);
  else return json({ error: "missing_reference" }, 400);

  const { data: order } = await query.maybeSingle();
  if (!order) return json({ error: "order_not_found" }, 404);

  const status = (body.status ?? "").toUpperCase();
  const now = new Date().toISOString();

  if (status === "PAID" || status === "CAPTURED") {
    // Fawry cash payment at a store counts as merchant-confirmed money.
    await admin.from("orders").update({
      payment_state: "captured",
      captured_at: now,
      merchant_confirmed: true,
      merchant_confirmed_at: order.merchant_confirmed_at ?? now,
      status: order.status === "awaitingMerchant" ? "confirmed" : order.status,
      fawry_code: body.fawry_code ?? order.fawry_code,
    }).eq("id", order.id);
    await admin.from("payments").update({ state: "captured", captured_at: now })
      .eq("order_id", order.id).eq("state", "authorized");
    await admin.from("notifications").insert({
      user_id: order.user_id,
      title: "تم استلام الدفع 💳",
      body: `طلب ${order.code} اتدفع بنجاح`,
      kind: "order",
      order_id: order.id,
    });
  } else if (status === "VOIDED" || status === "EXPIRED" || status === "REFUNDED") {
    await admin.from("orders").update({ payment_state: "refunded" }).eq("id", order.id);
    await admin.from("payments").update({ state: "voided", voided_at: now })
      .eq("order_id", order.id).eq("state", "authorized");
  } else if (status === "FAILED") {
    await admin.from("orders").update({ payment_state: "failed" }).eq("id", order.id);
    await admin.from("payments").update({ state: "failed" })
      .eq("order_id", order.id).eq("state", "authorized");
  }

  return json({ ok: true });
});

/** Paymob transaction callback → orders/payments sync.
 *  is_auth (hold) keeps the order authorized and records the transaction id
 *  that payment-capture needs later. is_capture marks money received. */
async function handlePaymobTransaction(tx: Record<string, any>) {
  const admin = adminClient();
  const paymobOrderId = tx?.order?.id != null ? String(tx.order.id) : null;
  const merchantOrderId = tx?.order?.merchant_order_id != null
    ? String(tx.order.merchant_order_id)
    : null;

  let orderQuery = admin.from("orders").select("*");
  if (merchantOrderId) orderQuery = orderQuery.eq("id", merchantOrderId);
  else if (paymobOrderId) orderQuery = orderQuery.eq("payment_reference", paymobOrderId);
  else return json({ error: "order_not_found" }, 404);

  const { data: order } = await orderQuery.maybeSingle();
  if (!order) return json({ error: "order_not_found" }, 404);

  const now = new Date().toISOString();
  const success = tx?.success === true;
  const isAuth = tx?.is_auth === true;
  const isCapture = tx?.is_capture === true;
  const isVoided = tx?.is_voided === true;
  const txId = tx?.id != null ? String(tx.id) : null;

  // Record the transaction id on the latest payment row.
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
        },
      }).eq("id", payment.id);
    }
  }

  if (isVoided) {
    await admin.from("orders").update({ payment_state: "refunded" })
      .eq("id", order.id);
    await admin.from("payments").update({ state: "voided", voided_at: now })
      .eq("order_id", order.id).eq("state", "authorized");
    return json({ ok: true, state: "voided" });
  }

  if (success && isCapture) {
    await admin.from("orders").update({
      payment_state: "captured",
      captured_at: now,
    }).eq("id", order.id);
    await admin.from("payments").update({ state: "captured", captured_at: now })
      .eq("order_id", order.id).eq("state", "authorized");
    await admin.from("notifications").insert({
      user_id: order.user_id,
      title: "تم استلام الدفع 💳",
      body: `طلب ${order.code} اتدفع بنجاح`,
      kind: "payment",
      order_id: order.id,
    });
    return json({ ok: true, state: "captured" });
  }

  if (success && isAuth) {
    // Hold placed. For Fawry through Paymob the bill reference arrives here.
    const fawryCode = tx?.data?.bill_reference != null
      ? String(tx.data.bill_reference)
      : null;
    if (fawryCode) {
      await admin.from("orders").update({ fawry_code: fawryCode })
        .eq("id", order.id);
    }
    return json({ ok: true, state: "authorized" });
  }

  if (!success) {
    await admin.from("notifications").insert({
      user_id: order.user_id,
      title: "عملية الدفع ما تمتش",
      body: `محاولة الدفع لطلب ${order.code} فشلت — جرّب وسيلة تانية.`,
      kind: "payment",
      order_id: order.id,
    });
    return json({ ok: true, state: "failed" });
  }

  return json({ ok: true });
}
