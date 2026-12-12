// merchant/update-status — move an order through the merchant workflow.
//
// Pay-when-ready: moving an order to "onTheWay" is the "order is ready"
// moment. If the customer has an authorized hold, we:
//   1. notify the customer of the final cost,
//   2. capture the hold (Paymob or the custom gateway),
//   3. only then advance the status — a failed capture blocks it.
//
// Request : { "order_id": "...", "status": "preparing|onTheWay|delivered" }
import { adminClient, corsHeaders, json, requireMerchant } from "../../_shared/utils.ts";
import { paymobCapture } from "../../_shared/paymob.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const guard = await requireMerchant(req);
  if (guard.error) return guard.error;

  const body = await req.json().catch(() => ({}));
  const status = (body.status ?? "").toString();
  const allowed = ["preparing", "onTheWay", "delivered"];
  if (!allowed.includes(status)) return json({ ok: false, error: "حالة مش صح" }, 400);

  const admin = adminClient();
  const { data: order } = await admin
    .from("orders")
    .select("*")
    .eq("id", body.order_id)
    .maybeSingle();
  if (!order || order.status === "cancelled") {
    return json({ ok: false, error: "الطلب مش موجود أو ملغي" }, 404);
  }

  // ── Ready = capture the hold ─────────────────────────────────────────────
  if (status === "onTheWay" && order.payment_state === "authorized") {
    const total = Number(order.total);

    await admin.from("notifications").insert({
      user_id: order.user_id,
      title: "طلبك جهز 🎉",
      body:
        `طلب ${order.code} جاهز وتكلفته ${total} ج.م — هنبدأ خصم المبلغ المحجوز دلوقتي.`,
      kind: "payment",
      order_id: order.id,
    });

    const provider = Deno.env.get("PAYMENT_PROVIDER") ??
      (Deno.env.get("PAYMOB_API_KEY") ? "paymob" : "custom");
    const gateway = Deno.env.get("PAYMENT_BASE_URL");
    const now = new Date().toISOString();

    if (provider === "paymob") {
      const { data: payment } = await admin
        .from("payments")
        .select("id, gateway_payload")
        .eq("order_id", order.id)
        .eq("state", "authorized")
        .order("authorized_at", { ascending: false })
        .limit(1)
        .maybeSingle();
      const txId = (payment?.gateway_payload as any)?.transaction_id;
      if (!txId) {
        return json({
          ok: false,
          error: "العميل لسه مكملش الدفع على صفحة Paymob",
        }, 409);
      }
      const result = await paymobCapture(String(txId), total);
      if (!result.captured) {
        return json({
          ok: false,
          error: result.error ?? "فشل خصم المبلغ — الطلب لسه ما اتجهزش",
        }, 502);
      }
      await admin.from("payments").update({ state: "captured", captured_at: now })
        .eq("id", payment!.id);
    } else if (gateway && order.payment_reference) {
      try {
        const res = await fetch(`${gateway}/v1/payments/capture`, {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
            Authorization: `Bearer ${Deno.env.get("PAYMENT_SECRET_KEY") ?? ""}`,
          },
          body: JSON.stringify({
            reference: order.payment_reference,
            order_id: order.id,
            amount: total,
          }),
        });
        const data = await res.json().catch(() => ({}));
        if (!res.ok || data.captured !== true) {
          return json({
            ok: false,
            error: data.error ?? "فشل خصم المبلغ المحجوز — الطلب لسه ما اتجهزش",
          }, 502);
        }
      } catch (err) {
        console.error("capture failed", err);
        return json({
          ok: false,
          error: "بوابة الدفع مش بترد — الطلب لسه ما اتجهزش",
        }, 502);
      }
      await admin.from("payments").update({ state: "captured", captured_at: now })
        .eq("order_id", order.id).eq("state", "authorized");
    } else {
      // Demo mode: no gateway configured, capture the simulated hold.
      await admin.from("payments").update({ state: "captured", captured_at: now })
        .eq("order_id", order.id).eq("state", "authorized");
    }

    await admin.from("orders").update({
      payment_state: "captured",
      captured_at: now,
    }).eq("id", order.id);

    await admin.from("notifications").insert({
      user_id: order.user_id,
      title: "تم خصم قيمة طلبك 💳",
      body: `تم خصم ${total} ج.م لطلب ${order.code} بنجاح.`,
      kind: "payment",
      order_id: order.id,
    });
  }

  const { error } = await admin
    .from("orders")
    .update({ status })
    .eq("id", order.id);
  return error ? json({ ok: false, error: error.message }, 400) : json({ ok: true });
});
