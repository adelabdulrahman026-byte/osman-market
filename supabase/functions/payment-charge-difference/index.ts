// payment-charge-difference — settles the difference after the market weighs
// and packs.
//
// The owner's plan: the order is charged in full when it is placed. If the
// final price is higher (a weighed item came out heavier, a substitution cost
// more) the difference is charged to the card the customer saved at checkout,
// with no customer present (MIT). If it is lower, the difference goes back as a
// partial refund and the order stays paid.
//
// This function is written but NOT enabled: the Moto integration id and card
// tokenization are switched on by PayMob on the owner's account, and until
// PAYMOB_MOTO_INTEGRATION_ID exists the charge refuses to run (501) instead of
// trying anything. Cash orders never reach it — nothing touches their card,
// because there is no card.
//
// Request : { "order_id": "...", "action": "charge" | "refund" }
// Response: { "ok": true, "difference": 12.5, "charged": true }
//           { "ok": true, "difference": -8, "refunded": 8 }
import { adminClient, corsHeaders, json, requireMerchant } from "../_shared/utils.ts";
import {
  paymobChargeToken,
  paymobCreateMotoIntention,
  paymobMotoConfigured,
  paymobRefund,
} from "../_shared/paymob.ts";
import { priceDifference, refundableAmount, round2 } from "../_shared/refunds.ts";

interface PaymentRow {
  id: string;
  amount: number | string | null;
  state: string;
  gateway_payload: Record<string, unknown> | null;
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ ok: false, error: "method_not_allowed" }, 405);

  const guard = await requireMerchant(req);
  if (guard.error) return guard.error;

  const body = await req.json().catch(() => ({}));
  const action = String(body?.action ?? "charge");
  if (action !== "charge" && action !== "refund") {
    return json({ ok: false, error: "action لازم تكون charge أو refund" }, 400);
  }
  if (!body?.order_id) return json({ ok: false, error: "order_id مطلوب" }, 400);

  const admin = adminClient();
  const { data: order } = await admin
    .from("orders")
    .select("*")
    .eq("id", body.order_id)
    .maybeSingle();
  if (!order) return json({ ok: false, error: "الطلب مش موجود" }, 404);
  if (order.status === "cancelled") {
    return json({ ok: false, error: "الطلب ملغي — مفيش فرق يتسدد" }, 409);
  }
  if ((order.payment_method ?? "cash") === "cash") {
    return json({ ok: true, difference: 0, note: "cash_order" });
  }
  if (order.is_test_payment === true) {
    return json({ ok: true, difference: 0, note: "test_payment" });
  }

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
  if (captured <= 0) {
    return json({
      ok: false,
      error: "مفيش مبلغ متخصوم على الطلب — الفرق بيتحسب من اللي اتخصم",
    }, 409);
  }

  const refunded = round2(Number(order.refunded_amount ?? 0));
  const paid = round2(captured - refunded);
  const difference = priceDifference(paid, Number(order.total ?? 0));

  if (difference === 0) return json({ ok: true, difference: 0 });

  // ── The price went up: charge the difference to the saved card ────────────
  if (difference > 0) {
    if (action !== "charge") {
      return json({ ok: false, error: "السعر زاد — الفرق بيتخصم مش بيترجع" }, 409);
    }
    if (!paymobMotoConfigured()) {
      // The owner's account does not have the Moto integration yet. Nothing is
      // charged and nothing pretends to be.
      return json({
        ok: false,
        code: "difference_charge_not_enabled",
        error: "خصم الفرق لسه مش متفعّل على حساب PayMob",
      }, 501);
    }

    const { data: card } = await admin
      .from("saved_cards")
      .select("token, masked_pan")
      .eq("user_id", order.user_id)
      .order("created_at", { ascending: false })
      .limit(1)
      .maybeSingle();
    if (!card?.token) {
      // No saved card: the difference has to be collected another way, and a
      // person has to decide. Never deliver a shortfall quietly.
      await admin.from("orders").update({
        needs_review: true,
        review_reason: "difference_no_saved_card",
      }).eq("id", order.id);
      return json({
        ok: false,
        code: "no_saved_card",
        error: "العميل معندوش كارت محفوظ — الفرق محتاج تحصيل يدوي",
      }, 409);
    }

    const functionsBase = `${Deno.env.get("SUPABASE_URL")}/functions/v1`;
    const receiver = (order.address as Record<string, unknown> | null)?.["receiver"];
    const phone = (order.address as Record<string, unknown> | null)?.["phone"];

    try {
      const moto = await paymobCreateMotoIntention({
        orderId: order.id,
        amount: difference,
        currency: "EGP",
        customerPhone: String(phone ?? ""),
        customerName: String(receiver ?? ""),
        functionsBaseUrl: functionsBase,
      });
      const charge = await paymobChargeToken(card.token, moto.paymentToken);
      if (!charge.charged) {
        await admin.from("orders").update({
          needs_review: true,
          review_reason: "difference_charge_failed",
        }).eq("id", order.id);
        return json({
          ok: false,
          code: "charge_failed",
          error: charge.error ?? "خصم الفرق فشل",
        }, 502);
      }

      const now = new Date().toISOString();
      await admin.from("payments").insert({
        order_id: order.id,
        user_id: order.user_id,
        method: order.payment_method ?? "card",
        amount: difference,
        state: "captured",
        reference: moto.intentionId,
        captured_at: now,
        gateway_payload: {
          provider: "paymob",
          kind: "mit_difference",
          intention_id: moto.intentionId,
          transaction_id: charge.transactionId ?? null,
          card: card.masked_pan ?? null,
        },
      });
      await admin.from("notifications").insert({
        user_id: order.user_id,
        title: "فرق السعر اتخصم",
        body: `الطلب ${order.code} اتوزن، والسعر زاد ${difference} ج.م. `
          + `اتخصم الفرق من نفس الكارت.`,
        kind: "payment",
        order_id: order.id,
      });
      return json({ ok: true, difference, charged: true });
    } catch (err) {
      console.error("difference charge failed", order.id, err);
      await admin.from("orders").update({
        needs_review: true,
        review_reason: "difference_charge_failed",
      }).eq("id", order.id);
      return json({ ok: false, code: "charge_error", error: String(err) }, 502);
    }
  }

  // ── The price went down: return the difference ────────────────────────────
  if (action !== "refund") {
    return json({ ok: false, error: "السعر قل — الفرق بيترجع مش بيتخصم" }, 409);
  }
  const due = refundableAmount(captured, refunded);
  const back = Math.min(due, round2(-difference));
  if (back <= 0) return json({ ok: true, difference, refunded: 0 });

  const latest = rows.find((r) => r.state === "captured") ?? null;
  const payload = (latest?.gateway_payload ?? {}) as Record<string, unknown>;
  const txId = payload["transaction_id"] != null ? String(payload["transaction_id"]) : null;
  if (!txId) {
    return json({ ok: false, error: "مش لاقيين عملية الدفع الأصلية" }, 409);
  }

  const result = await paymobRefund(txId, back);
  if (!result.refunded) {
    await admin.from("orders").update({
      needs_review: true,
      review_reason: "difference_refund_failed",
    }).eq("id", order.id);
    return json({ ok: false, code: "refund_failed", error: result.error }, 502);
  }

  // payment-webhook writes the refunded total when the refund's own callback
  // arrives; here we only record what we asked for.
  const requests = Array.isArray(payload["refund_requests"])
    ? (payload["refund_requests"] as Array<Record<string, unknown>>)
    : [];
  await admin.from("payments").update({
    gateway_payload: {
      ...payload,
      refund_requests: [
        ...requests,
        {
          transaction_id: result.refundTransactionId ?? null,
          amount: back,
          at: new Date().toISOString(),
          reason: "price_difference",
        },
      ],
    },
  }).eq("id", latest!.id);

  await admin.from("notifications").insert({
    user_id: order.user_id,
    title: "رجّعنا فرق السعر",
    body: `الطلب ${order.code} اتوزن، والسعر قل ${back} ج.م. `
      + `الفرق راجع على نفس الكارت، والبنك بياخد عادةً من ٥ لـ ٧ أيام عمل.`,
    kind: "payment",
    order_id: order.id,
  });

  return json({ ok: true, difference, refunded: back });
});
