// payment-authorize — puts a HOLD on the customer's money. Nothing is
// deducted here. Capture happens only in payment-capture after the merchant
// confirms the order.
//
// Request : { "order_id": "...", "amount": 240.5, "currency": "EGP",
//             "method": "card|fawry|wallet", "customer_phone": "010..." }
// Response: { "authorized": true, "reference": "...", "fawry_code": "12345678" }
//
// Secrets:
//   PAYMENT_BASE_URL    — your gateway, e.g. https://pay.osmanmarket.com
//   PAYMENT_SECRET_KEY  — server-side key (never shipped to the app)
//
// Without PAYMENT_BASE_URL the function runs in demo mode and returns a
// simulated hold so the whole flow can be tested before Fawry is connected.
import { adminClient, corsHeaders, json, userClient } from "../_shared/utils.ts";
import { paymobAuthorize } from "../_shared/paymob.ts";

// Provider routing: PAYMENT_PROVIDER=paymob (or a PAYMOB_API_KEY present)
// uses the Paymob adapter; otherwise the custom gateway contract
// (PAYMENT_BASE_URL); otherwise a simulated demo hold.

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
  if (order.payment_state === "authorized" || order.payment_state === "captured") {
    return json({
      authorized: true,
      reference: order.payment_reference,
      fawry_code: order.fawry_code,
    });
  }

  const amount = Number(body.amount ?? order.total);
  let reference: string | null = null;
  let fawryCode: string | null = null;
  let gatewayPayload: unknown = null;
  let paymentPageUrl: string | null = null;

  const provider = Deno.env.get("PAYMENT_PROVIDER") ??
    (Deno.env.get("PAYMOB_API_KEY") ? "paymob" : "custom");
  const gateway = Deno.env.get("PAYMENT_BASE_URL");

  if (provider === "paymob") {
    // ── Paymob: register order + payment key, hand back the hosted page ────
    try {
      const result = await paymobAuthorize({
        orderId: order.id,
        amount,
        currency: body.currency ?? "EGP",
        method: order.payment_method,
        customerPhone: body.customer_phone ?? "",
        customerName: "",
      });
      reference = result.reference;
      paymentPageUrl = result.paymentPageUrl;
      gatewayPayload = result.gatewayPayload;
    } catch (err) {
      console.error("paymob authorize failed", err);
      return json({
        authorized: false,
        error: "مقدرناش نجهّز صفحة الدفع. جرّب تاني.",
      }, 502);
    }
  } else if (gateway) {
    // ── Your gateway contract ───────────────────────────────────────────────
    const res = await fetch(`${gateway}/v1/payments/authorize`, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${Deno.env.get("PAYMENT_SECRET_KEY") ?? ""}`,
      },
      body: JSON.stringify({
        order_id: order.id,
        amount,
        currency: body.currency ?? "EGP",
        method: order.payment_method,
        customer_phone: body.customer_phone ?? "",
      }),
    });
    const data = await res.json().catch(() => ({}));
    gatewayPayload = data;
    if (!res.ok || data.authorized !== true) {
      return json({
        authorized: false,
        error: data.error ?? "تم رفض العملية من بوابة الدفع",
      }, 502);
    }
    reference = data.reference ?? null;
    fawryCode = data.fawry_code ?? null;
  } else {
    // Demo hold.
    reference = `EDGE-${Date.now()}-${Math.floor(Math.random() * 900)}`;
    if (order.payment_method === "fawry") {
      fawryCode = String(Math.floor(10000000 + Math.random() * 89999999));
    }
    gatewayPayload = { demo: true };
  }

  await admin.from("payments").insert({
    order_id: order.id,
    user_id: auth.user.id,
    method: order.payment_method,
    amount,
    state: "authorized",
    reference,
    fawry_code: fawryCode,
    gateway_payload: gatewayPayload,
  });

  await admin
    .from("orders")
    .update({
      payment_state: "authorized",
      payment_reference: reference,
      fawry_code: fawryCode,
    })
    .eq("id", order.id);

  return json({
    authorized: true,
    reference,
    fawry_code: fawryCode,
    payment_page_url: paymentPageUrl,
  });
});
