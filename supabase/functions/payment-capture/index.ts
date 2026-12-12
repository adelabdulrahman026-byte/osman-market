// payment-capture — deducts the money ONLY after the merchant confirmed the
// order, or releases the hold when action = "void".
//
// Request : { "order_id": "...", "reference": "...", "amount": 240.5 }
//        or { "reference": "...", "action": "void" }
// Response: { "captured": true } / { "voided": true }
//
// The merchant_confirmed guard is the whole point of the two-phase design:
// even if a client calls this early, the server refuses to capture.
import { adminClient, corsHeaders, json, userClient } from "../_shared/utils.ts";
import { paymobCapture, paymobVoid } from "../_shared/paymob.ts";

const provider = () =>
  Deno.env.get("PAYMENT_PROVIDER") ??
  (Deno.env.get("PAYMOB_API_KEY") ? "paymob" : "custom");

/** The Paymob transaction id recorded by the webhook for this order. */
async function paymobTransactionId(
  admin: ReturnType<typeof adminClient>,
  orderId: string,
): Promise<string | null> {
  const { data } = await admin
    .from("payments")
    .select("gateway_payload")
    .eq("order_id", orderId)
    .order("authorized_at", { ascending: false })
    .limit(1)
    .maybeSingle();
  const payload = data?.gateway_payload as Record<string, unknown> | null;
  return (payload?.["transaction_id"] as string | undefined) ?? null;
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

  // Void can be triggered by the customer (cancel) or by expiry jobs.
  const user = userClient(req);
  const { data: auth } = await user.auth.getUser();

  let query = admin.from("orders").select("*");
  if (body.order_id) query = query.eq("id", body.order_id);
  else if (body.reference) query = query.eq("payment_reference", body.reference);
  else return json({ error: "order_id أو reference مطلوب" }, 400);
  if (auth?.user) query = query.eq("user_id", auth.user.id);

  const { data: order } = await query.maybeSingle();
  if (!order) return json({ error: "الطلب مش موجود" }, 404);

  const gateway = Deno.env.get("PAYMENT_BASE_URL");
  const secret = Deno.env.get("PAYMENT_SECRET_KEY") ?? "";

  // ── Release the hold ──────────────────────────────────────────────────────
  if (voiding) {
    if (order.payment_state !== "authorized") {
      return json({ voided: true, note: "لا يوجد حجز نشط" });
    }
    if (provider() === "paymob") {
      const txId = await paymobTransactionId(admin, order.id);
      if (txId) {
        const result = await paymobVoid(txId);
        if (!result.voided) {
          return json({ error: result.error ?? "فشل تحرير المبلغ" }, 502);
        }
      }
    } else if (gateway && order.payment_reference) {
      await fetch(`${gateway}/v1/payments/void`, {
        method: "POST",
        headers: { "Content-Type": "application/json", Authorization: `Bearer ${secret}` },
        body: JSON.stringify({ reference: order.payment_reference }),
      }).catch((err) => console.error("void failed", err));
    }
    await admin.from("payments").update({
      state: "voided",
      voided_at: new Date().toISOString(),
    }).eq("order_id", order.id).eq("state", "authorized");
    await admin.from("orders").update({ payment_state: "refunded" }).eq("id", order.id);
    return json({ voided: true });
  }

  // ── Capture: merchant confirmation is mandatory ───────────────────────────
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

  const amount = Number(body.amount ?? order.total);
  if (provider() === "paymob") {
    const txId = await paymobTransactionId(admin, order.id);
    if (!txId) {
      return json({
        captured: false,
        error: "العميل لسه مكملش الدفع على صفحة Paymob",
      }, 409);
    }
    const result = await paymobCapture(txId, amount);
    if (!result.captured) {
      return json({ captured: false, error: result.error ?? "فشل الخصم" }, 502);
    }
  } else if (gateway) {
    const res = await fetch(`${gateway}/v1/payments/capture`, {
      method: "POST",
      headers: { "Content-Type": "application/json", Authorization: `Bearer ${secret}` },
      body: JSON.stringify({
        reference: order.payment_reference,
        order_id: order.id,
        amount,
      }),
    });
    const data = await res.json().catch(() => ({}));
    if (!res.ok || data.captured !== true) {
      return json({ captured: false, error: data.error ?? "فشل الخصم" }, 502);
    }
  }

  const now = new Date().toISOString();
  await admin.from("payments").update({
    state: "captured",
    captured_at: now,
  }).eq("order_id", order.id).eq("state", "authorized");

  await admin.from("orders").update({
    payment_state: "captured",
    captured_at: now,
  }).eq("id", order.id);

  await admin.from("notifications").insert({
    user_id: order.user_id,
    title: "تم الدفع بعد تأكيد المتجر ✅",
    body: `تم خصم ${amount} ج.م لطلب ${order.code}`,
    kind: "order",
    order_id: order.id,
  });

  return json({ captured: true });
});
