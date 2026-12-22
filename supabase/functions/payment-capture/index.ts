// payment-capture — settles a card order once the market confirms it.
//
// With PayMob's hosted checkout the money is normally taken when the customer
// pays, and payment-webhook has already marked the order paid by the time the
// merchant taps confirm. This function then just agrees with the webhook.
//
// If the card integration is auth-only, the webhook reports a hold instead and
// this is the call that captures it — still only after merchant_confirmed.
//
// Request : { "order_id": "...", "reference": "...", "amount": 240.5 }
//        or { "reference": "...", "action": "void" }
// Response: { "captured": true } / { "voided": true }
import { adminClient, corsHeaders, json, userClient } from "../_shared/utils.ts";
import { paymobCapture, paymobVoid } from "../_shared/paymob.ts";

interface PaymentRow {
  gateway_payload: Record<string, unknown> | null;
}

async function latestPayment(
  admin: ReturnType<typeof adminClient>,
  orderId: string,
): Promise<PaymentRow | null> {
  const { data } = await admin
    .from("payments")
    .select("gateway_payload")
    .eq("order_id", orderId)
    .order("authorized_at", { ascending: false })
    .limit(1)
    .maybeSingle();
  return (data as PaymentRow | null) ?? null;
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  let body: { order_id?: string; reference?: string; amount?: number; action?: string };
  try {
    body = await req.json();
  } catch {
    return json({ error: "invalid_json" }, 400);
  }

  const admin = adminClient();
  const voiding = body.action === "void";

  const user = userClient(req);
  const { data: auth } = await user.auth.getUser();

  let query = admin.from("orders").select("*");
  if (body.order_id) query = query.eq("id", body.order_id);
  else if (body.reference) query = query.eq("payment_reference", body.reference);
  else return json({ error: "order_id أو reference مطلوب" }, 400);
  if (auth?.user) query = query.eq("user_id", auth.user.id);

  const { data: order } = await query.maybeSingle();
  if (!order) return json({ error: "الطلب مش موجود" }, 404);

  const payment = await latestPayment(admin, order.id);
  const payload = payment?.gateway_payload ?? {};
  const txId = payload["transaction_id"] != null
    ? String(payload["transaction_id"])
    : null;
  const txIsAuth = payload["paymob_is_auth"] === true;
  const now = new Date().toISOString();

  // ── Release a hold ───────────────────────────────────────────────────────
  if (voiding) {
    if (order.payment_state !== "authorized") {
      return json({ voided: true, note: "لا يوجد حجز نشط" });
    }
    if (txId && txIsAuth) {
      const result = await paymobVoid(txId);
      if (!result.voided) {
        return json({ error: result.error ?? "فشل تحرير المبلغ" }, 502);
      }
    }
    await admin.from("payments").update({ state: "voided", voided_at: now })
      .eq("order_id", order.id).eq("state", "authorized");
    await admin.from("orders").update({ payment_state: "refunded" }).eq("id", order.id);
    return json({ voided: true });
  }

  // ── Capture: merchant confirmation is mandatory ──────────────────────────
  if (!order.merchant_confirmed) {
    return json({
      captured: false,
      error: "المتجر لسه مأكدش الطلب — ممنوع خصم المبلغ",
    }, 409);
  }
  if (order.payment_state === "captured") return json({ captured: true });
  if (order.payment_state !== "authorized") {
    return json({ captured: false, error: "مفيش مبلغ محجوز للخصم" }, 400);
  }

  if (order.is_test_payment === true) {
    // Simulated path: there is no gateway, the hold simply becomes the
    // payment. The database triggers keep the payments row in step.
    await admin.from("orders").update({
      payment_state: "captured",
      captured_at: now,
    }).eq("id", order.id);
    return json({ captured: true, simulated: true });
  }

  if (!txId) {
    return json({
      captured: false,
      error: "العميل لسه مكملش الدفع على صفحة Paymob",
    }, 409);
  }

  if (txIsAuth) {
    const amount = Number(body.amount ?? order.total);
    const result = await paymobCapture(txId, amount);
    if (!result.captured) {
      return json({ captured: false, error: result.error ?? "فشل الخصم" }, 502);
    }
  }

  await admin.from("payments").update({ state: "captured", captured_at: now })
    .eq("order_id", order.id).eq("state", "authorized");

  await admin.from("orders").update({
    payment_state: "captured",
    captured_at: now,
  }).eq("id", order.id);

  await admin.from("notifications").insert({
    user_id: order.user_id,
    title: "تم الدفع بعد تأكيد المتجر ✅",
    body: `تم خصم ${Number(order.total)} ج.م لطلب ${order.code}`,
    kind: "order",
    order_id: order.id,
  });

  return json({ captured: true });
});
