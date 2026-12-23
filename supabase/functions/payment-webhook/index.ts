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
import { verifyCardTokenHmac, verifyPaymobHmac } from "../_shared/paymob.ts";
import { round2, splitRefund } from "../_shared/refunds.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  let body: any;
  try {
    body = await req.json();
  } catch {
    return json({ error: "invalid_json" }, 400);
  }

  // A saved card arrives as its own callback, with its own signature. It is
  // not a payment: it only tells us the token to charge later, for the
  // difference the market finds after weighing.
  if (body?.type === "TOKEN" && body?.obj) {
    const tokenUrl = new URL(req.url);
    const tokenHmac = tokenUrl.searchParams.get("hmac") ?? String(body.hmac ?? "");
    if (!(await verifyCardTokenHmac(body.obj, tokenHmac))) {
      console.error("paymob card-token callback with bad hmac rejected");
      return json({ error: "bad_hmac" }, 401);
    }
    return await handleCardToken(body.obj);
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
  // A refund of the difference is not the end of the order: it is a partial
  // refund on an order that stays paid. Only a refund that covers the whole
  // charge moves the order to refunded.
  if (isVoided || isRefunded) {
    return await handleMoneyBack(admin, order, tx, { isVoided, now, txId });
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

interface PaymentRowLite {
  id: string;
  amount: number | string | null;
  state: string;
  gateway_payload: Record<string, unknown> | null;
}

function refundsOf(row: PaymentRowLite): Array<Record<string, unknown>> {
  const list = row.gateway_payload?.["refunds"];
  return Array.isArray(list) ? (list as Array<Record<string, unknown>>) : [];
}

// A saved card, from PayMob's own token callback. It is not a payment: it only
// gives us the token the difference charge will use later, on the customer's
// account, once the market has weighed the order.
async function handleCardToken(token: Record<string, any>) {
  const admin = adminClient();
  const value = String(token?.token ?? "");
  if (!value) return json({ ok: true, ignored: true });

  // order_id here is PayMob's own order id, which is what we keep as
  // payment_reference when the intention is created.
  const paymobOrderId = token?.order_id != null ? String(token.order_id) : null;
  let order: { id: string; user_id: string } | null = null;
  if (paymobOrderId) {
    const { data } = await admin
      .from("orders")
      .select("id, user_id")
      .eq("payment_reference", paymobOrderId)
      .limit(1)
      .maybeSingle();
    order = (data as { id: string; user_id: string } | null) ?? null;
  }
  if (!order) {
    console.error("card token for an order we do not know", paymobOrderId);
    return json({ ok: true, stored: false });
  }

  // The first card a customer saves becomes the primary one; a card that is
  // already stored keeps whatever it was, including being primary.
  const { data: existing } = await admin
    .from("saved_cards")
    .select("id")
    .eq("token", value)
    .maybeSingle();

  let primary = false;
  if (!existing) {
    const { count } = await admin
      .from("saved_cards")
      .select("id", { count: "exact", head: true })
      .eq("user_id", order.user_id);
    primary = (count ?? 0) === 0;
  }

  const row: Record<string, unknown> = {
    user_id: order.user_id,
    token: value,
    masked_pan: token?.masked_pan ?? null,
    brand: token?.card_subtype ?? null,
    expiry_month: token?.expiry_month ?? null,
    expiry_year: token?.expiry_year ?? null,
    order_id: order.id,
  };
  if (!existing) row["is_primary"] = primary;

  const { error } = await admin.from("saved_cards")
    .upsert(row, { onConflict: "token" });

  if (error) {
    console.error("storing the saved card failed", error.message);
    return json({ ok: true, stored: false });
  }
  return json({ ok: true, stored: true });
}

// Money going back. Two shapes:
//   • a void releases a hold that never became a charge;
//   • a refund returns some or all of a charge that was taken.
// Only a refund that covers the whole charge makes the order refunded. A
// smaller one — the price difference after weighing — leaves the order paid.
async function handleMoneyBack(
  admin: ReturnType<typeof adminClient>,
  order: Record<string, any>,
  tx: Record<string, any>,
  flags: { isVoided: boolean; now: string; txId: string | null },
) {
  const { isVoided, now, txId } = flags;

  const { data: paymentRows } = await admin
    .from("payments")
    .select("id, amount, state, gateway_payload")
    .eq("order_id", order.id);
  const rows = (paymentRows ?? []) as PaymentRowLite[];

  // PayMob retries callbacks. A refund we have already written down is a repeat.
  if (txId && rows.some((row) =>
    refundsOf(row).some((r) => String(r?.["transaction_id"] ?? "") === txId)
  )) {
    return json({ ok: true, duplicate: true });
  }

  const capturedAmount = round2(
    rows.filter((r) => r.state === "captured")
      .reduce((sum, r) => sum + Number(r.amount ?? 0), 0),
  );

  // A void on a hold: nothing was ever charged, so there is no amount to weigh.
  if (isVoided && capturedAmount <= 0) {
    if (order.payment_state !== "refunded") {
      await admin.from("orders").update({ payment_state: "refunded" })
        .eq("id", order.id);
      await admin.from("payments").update({ state: "voided", voided_at: now })
        .eq("order_id", order.id).neq("state", "voided");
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

  const charged = capturedAmount > 0
    ? capturedAmount
    : round2(Number(order.total ?? 0));
  const refundAmount = tx?.amount_cents != null
    ? round2(Number(tx.amount_cents) / 100)
    : charged;
  const split = splitRefund({
    capturedAmount: charged,
    alreadyRefunded: Number(order.refunded_amount ?? 0),
    refundAmount,
  });

  if (split.over) {
    console.error("refund larger than the charge", order.id, refundAmount, charged);
    await admin.from("orders").update({
      needs_review: true,
      review_reason: "refund_exceeds_capture",
    }).eq("id", order.id);
    return json({ ok: true, state: "review" });
  }

  const latestCaptured = rows.find((r) => r.state === "captured") ?? null;
  const entry = { transaction_id: txId, amount: split.amount, at: now };
  if (latestCaptured) {
    await admin.from("payments").update({
      gateway_payload: {
        ...(latestCaptured.gateway_payload ?? {}),
        refunds: [...refundsOf(latestCaptured), entry],
      },
    }).eq("id", latestCaptured.id);
  }

  if (split.full) {
    await admin.from("orders").update({
      payment_state: "refunded",
      refunded_amount: split.refunded,
    }).eq("id", order.id);
    await admin.from("payments").update({ state: "voided", voided_at: now })
      .eq("order_id", order.id).neq("state", "voided");
    await admin.from("notifications").insert({
      user_id: order.user_id,
      title: "اتلغى الدفع",
      body: `تم إرجاع ${split.refunded} ج.م لطلب ${order.code}.`,
      kind: "payment",
      order_id: order.id,
    });
    return json({ ok: true, state: "refunded", refunded: split.refunded });
  }

  // Partial: the order stays paid, only the difference came back.
  await admin.from("orders").update({ refunded_amount: split.refunded })
    .eq("id", order.id);
  await admin.from("notifications").insert({
    user_id: order.user_id,
    title: "رجّعنا فرق السعر",
    body: `تم إرجاع ${split.amount} ج.م من طلب ${order.code} على نفس الكارت، `
      + `والباقي ${split.remaining} ج.م مدفوع زي ما هو.`,
    kind: "payment",
    order_id: order.id,
  });
  return json({
    ok: true,
    state: "partially_refunded",
    refunded: split.refunded,
  });
}
