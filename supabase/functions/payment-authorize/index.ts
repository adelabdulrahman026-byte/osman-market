// payment-authorize — starts a card payment for an order.
//
// Real gateway: creates a PayMob Intention and returns PayMob's hosted
// checkout URL. No money moves until the customer pays on that page; the
// webhook (payment-webhook) then marks the order paid.
//
// Simulated path: the store's old behaviour, kept behind the switch in
// public.payment_settings (provider = 'simulated', or 'auto' with no PayMob
// secrets installed). It records a hold and returns simulated: true, and the
// app marks the order is_test_payment so fake money stays separable.
//
// Request : { "order_id": "...", "amount": 240.5, "currency": "EGP",
//             "method": "card|fawry|wallet", "customer_phone": "010..." }
// Response: { "authorized": true, "simulated": false,
//             "reference": "...", "payment_page_url": "https://accept.paymob.com/..." }
//
// Secrets: PAYMOB_SECRET_KEY, PAYMOB_PUBLIC_KEY, PAYMOB_CARD_INTEGRATION_ID,
//          PAYMOB_HMAC (see _shared/paymob.ts)
import { adminClient, corsHeaders, json, userClient } from "../_shared/utils.ts";
import {
  paymobConfigured,
  paymobCreateCheckout,
  paymobMissing,
} from "../_shared/paymob.ts";

type Provider = "auto" | "paymob" | "simulated";

async function providerSetting(
  admin: ReturnType<typeof adminClient>,
): Promise<Provider> {
  const { data } = await admin
    .from("payment_settings")
    .select("provider")
    .eq("id", 1)
    .maybeSingle();
  const value = String(data?.provider ?? "auto");
  return value === "paymob" || value === "simulated" ? value : "auto";
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  const user = userClient(req);
  const { data: auth } = await user.auth.getUser();
  if (!auth?.user) return json({ authorized: false, error: "unauthorized" }, 401);

  let body: {
    order_id?: string;
    amount?: number;
    currency?: string;
    method?: string;
    customer_phone?: string;
  };
  try {
    body = await req.json();
  } catch {
    return json({ authorized: false, error: "invalid_json" }, 400);
  }

  const admin = adminClient();
  const { data: order } = await admin
    .from("orders")
    .select("*")
    .eq("id", body.order_id)
    .eq("user_id", auth.user.id)
    .maybeSingle();

  if (!order) return json({ authorized: false, error: "الطلب مش موجود" }, 404);
  if (order.payment_method === "cash") {
    return json({ authorized: false, error: "الدفع عند الاستلام لا يحتاج بوابة" }, 400);
  }
  // Money already taken: nothing to start again.
  if (order.payment_state === "captured") {
    return json({
      authorized: true,
      simulated: order.is_test_payment === true,
      reference: order.payment_reference,
      payment_page_url: null,
    });
  }

  const amount = Number(body.amount ?? order.total);
  const setting = await providerSetting(admin);
  const configured = paymobConfigured();
  const provider: "paymob" | "simulated" = setting === "auto"
    ? (configured ? "paymob" : "simulated")
    : setting;

  if (provider === "paymob" && !configured) {
    // Explicitly asked for the gateway but the project is missing secrets:
    // refuse loudly instead of pretending the customer paid.
    console.error("paymob selected but secrets missing:", paymobMissing().join(", "));
    return json({
      authorized: false,
      code: "gateway_unavailable",
      error: "بوابة الدفع مش متظبطة على السيرفر. كلّم الدعم.",
    }, 503);
  }

  if (provider === "simulated") {
    const reference = `TEST-${order.id}`;
    // The payments row is written here as well as by the trigger in
    // 20261216_test_card_payments.sql: an order created before this call has
    // is_test_payment = false at insert time, so the trigger did not fire.
    const { data: existing } = await admin
      .from("payments")
      .select("id")
      .eq("order_id", order.id)
      .limit(1)
      .maybeSingle();
    if (!existing) {
      await admin.from("payments").insert({
        order_id: order.id,
        user_id: auth.user.id,
        method: order.payment_method,
        amount,
        state: "authorized",
        reference,
        gateway_payload: { test: true },
      });
    }
    await admin.from("orders").update({
      payment_state: "authorized",
      payment_reference: reference,
      is_test_payment: true,
    }).eq("id", order.id);
    return json({ authorized: true, simulated: true, reference });
  }

  // ── Real PayMob intention ────────────────────────────────────────────────
  const functionsBase = `${Deno.env.get("SUPABASE_URL")}/functions/v1`;
  const profilePhone = String(body.customer_phone ?? "");
  const customerName = String(
    (order.address as Record<string, unknown> | null)?.["receiver"] ?? "",
  );

  try {
    const checkout = await paymobCreateCheckout({
      orderId: order.id,
      amount,
      currency: body.currency ?? "EGP",
      customerPhone: profilePhone,
      customerName,
      functionsBaseUrl: functionsBase,
      // Only once the owner's card integration has tokenization switched on:
      // with it off PayMob rejects the whole intention and nobody can pay.
      saveCard: Deno.env.get("PAYMOB_SAVE_CARD") === "1",
    });

    await admin.from("payments").insert({
      order_id: order.id,
      user_id: auth.user.id,
      method: order.payment_method,
      amount,
      state: "authorized",
      reference: checkout.reference || checkout.intentionId,
      gateway_payload: checkout.gatewayPayload,
    });

    await admin.from("orders").update({
      payment_state: "authorized",
      payment_reference: checkout.reference || checkout.intentionId,
      is_test_payment: false,
      // The unpaid clock starts here, when the page the customer is looking at
      // was created, not when the row was written.
      payment_started_at: new Date().toISOString(),
    }).eq("id", order.id);

    return json({
      authorized: true,
      simulated: false,
      reference: checkout.reference || checkout.intentionId,
      payment_page_url: checkout.checkoutUrl,
    });
  } catch (err) {
    console.error("paymob intention failed", err);
    return json({
      authorized: false,
      code: "gateway_error",
      error: "مقدرناش نجهّز صفحة الدفع. جرّب تاني أو ادفع كاش.",
    }, 502);
  }
});
