// The claim itself, kept out of index.ts so it can be tested without starting
// an HTTP server. index.ts does auth + JSON and calls claimOrder().
//
// A driver takes an order from the market: one conditional update assigns the
// driver AND moves the order to onTheWay, so two drivers can never take the
// same order (the update only matches while driver_id is still null and the
// status is still claimable).
//
// Pay-when-ready: onTheWay is the "order is ready" moment, so an authorized
// hold is captured right after the claim wins. If the capture fails the claim
// is released again (driver cleared, order back to the status it had, still
// available) so no order leaves the market unpaid.
import { paymobCapture } from "../../_shared/paymob.ts";

export const CLAIMABLE = ["confirmed", "preparing", "onTheWay"];

export interface ClaimResult {
  status: number;
  body: Record<string, unknown>;
}

// Capture the customer's authorized hold. Returns an error message, or null
// when the money is captured. Mirrors merchant/update-status: the same rule
// applies whichever side moves the order to onTheWay.
export async function captureHold(
  admin: any,
  order: any,
): Promise<string | null> {
  const total = Number(order.total);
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
    if (!txId) return "العميل لسه مكملش الدفع على صفحة Paymob";
    const result = await paymobCapture(String(txId), total);
    if (!result.captured) {
      return result.error ?? "فشل خصم المبلغ — الطلب لسه ما اتجهزش";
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
        return data.error ?? "فشل خصم المبلغ المحجوز — الطلب لسه ما اتجهزش";
      }
    } catch (err) {
      console.error("capture failed", err);
      return "بوابة الدفع مش بترد — الطلب لسه ما اتجهزش";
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

  return null;
}

export async function claimOrder(
  admin: any,
  driverId: string,
  orderId: string,
): Promise<ClaimResult> {
  const { data: profile } = await admin
    .from("profiles")
    .select("name, phone")
    .eq("id", driverId)
    .maybeSingle();

  const { data: vehicle } = await admin
    .from("driver_vehicles")
    .select("vehicle_type,model,plate_number")
    .eq("driver_id", driverId)
    .maybeSingle();

  // Only used to put the order back where it was if the capture has to
  // release the claim.
  const { data: before } = await admin
    .from("orders")
    .select("status")
    .eq("id", orderId)
    .maybeSingle();

  // Claim atomically: only succeeds while the order is unassigned + claimable.
  const { data: order, error } = await admin
    .from("orders")
    .update({
      driver_id: driverId,
      driver_vehicle_type: vehicle?.vehicle_type ?? "",
      driver_vehicle_model: vehicle?.model ?? "",
      driver_plate_number: vehicle?.plate_number ?? "",
      driver_name: profile?.name ?? "",
      driver_phone: profile?.phone ?? "",
      status: "onTheWay",
    })
    .eq("id", orderId)
    .is("driver_id", null)
    .in("status", CLAIMABLE)
    .select()
    .maybeSingle();

  if (error) return { status: 400, body: { ok: false, error: error.message } };
  if (!order) {
    return {
      status: 409,
      body: { ok: false, error: "الطلب ده اتاخد بكابتن تاني أو مش جاهز" },
    };
  }

  // ── Ready = capture the hold ─────────────────────────────────────────────
  if (order.payment_state === "authorized") {
    const captureError = await captureHold(admin, order);
    if (captureError) {
      const back = CLAIMABLE.includes(before?.status ?? "")
        ? before!.status
        : "preparing";
      await admin.from("orders").update({
        driver_id: null,
        driver_vehicle_type: "",
        driver_vehicle_model: "",
        driver_plate_number: "",
        driver_name: "",
        driver_phone: "",
        status: back,
      }).eq("id", order.id).eq("driver_id", driverId);
      return { status: 502, body: { ok: false, error: captureError } };
    }
  }

  await admin.from("notifications").insert({
    user_id: order.user_id,
    title: "الكابتن استلم طلبك 🛵",
    body:
      `الكابتن ${profile?.name || "عثمان ماركت"} في طريقه للمتجر يستلم طلب ${order.code}.`,
    kind: "order",
    order_id: order.id,
  });

  return { status: 200, body: { ok: true } };
}
