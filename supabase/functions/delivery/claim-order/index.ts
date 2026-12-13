// delivery/claim-order — the driver takes an order from the market.
//
// Available orders are the unassigned ones in confirmed / preparing / onTheWay
// (see delivery/my-orders). Claiming assigns the driver AND moves the order to
// onTheWay in one conditional update, so two drivers can never take the same
// order: the update only matches while driver_id is still null and the status
// is still claimable.
//
// Pay-when-ready: onTheWay is the "order is ready" moment, so an authorized
// hold is captured right after the claim wins. If the capture fails the claim
// is released again (driver cleared, order back to the status it had, still
// available) and the driver is told, so no order leaves the market unpaid.
//
// Self-contained on purpose: the dashboard editor cannot add files to a
// function, so everything this function needs lives in this one file, the same
// way delivery/safety-checkin does. The _shared helpers below are copies of
// supabase/functions/_shared/utils.ts and must stay identical to it.
//
// Request : { "order_id": "..." }
// Response: { "ok": true }
import { createClient } from "npm:@supabase/supabase-js@2";

export const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

export function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

/** Service-role client: bypasses RLS. Only used inside edge functions. */
export function adminClient() {
  return createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    { auth: { persistSession: false } },
  );
}

/** Client bound to the caller's JWT so RLS applies. */
export function userClient(req: Request) {
  return createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_ANON_KEY")!,
    {
      global: { headers: { Authorization: req.headers.get("Authorization") ?? "" } },
      auth: { persistSession: false },
    },
  );
}

export async function sha256(text: string): Promise<string> {
  const data = new TextEncoder().encode(text);
  const digest = await crypto.subtle.digest("SHA-256", data);
  return [...new Uint8Array(digest)]
    .map((b) => b.toString(16).padStart(2, "0"))
    .join("");
}

/** 01012345678 → 201012345678 (WhatsApp international format). */
export function toWhatsApp(phone: string): string {
  const digits = phone.replace(/\D/g, "");
  if (digits.startsWith("20")) return digits;
  if (digits.startsWith("0")) return "2" + digits;
  return "20" + digits;
}

/** Authenticated user for this request, or null. */
export async function getUser(req: Request) {
  const user = userClient(req);
  const { data: auth } = await user.auth.getUser();
  return auth?.user ?? null;
}

/**
 * Requires the caller to be a signed-in merchant (profiles.role = 'merchant').
 * Returns the user when allowed, or a ready-made 401/403 Response.
 */
export async function requireMerchant(
  req: Request,
): Promise<{ user: any; error?: undefined } | { user?: undefined; error: Response }> {
  const user = await getUser(req);
  if (!user) return { error: json({ ok: false, error: "unauthorized" }, 401) };

  const admin = adminClient();
  const { data: profile } = await admin
    .from("profiles")
    .select("role")
    .eq("id", user.id)
    .maybeSingle();

  if (profile?.role !== "merchant") {
    return { error: json({ ok: false, error: "مش حساب تاجر" }, 403) };
  }
  return { user };
}

/**
 * Requires the caller to be a signed-in driver (profiles.role = 'driver').
 * Returns the user when allowed, or a ready-made 401/403 Response.
 */
export async function requireDriver(
  req: Request,
): Promise<{ user: any; error?: undefined } | { user?: undefined; error: Response }> {
  const user = await getUser(req);
  if (!user) return { error: json({ ok: false, error: "unauthorized" }, 401) };

  const admin = adminClient();
  const { data: profile } = await admin
    .from("profiles")
    .select("role")
    .eq("id", user.id)
    .maybeSingle();

  if (profile?.role !== "driver") {
    return { error: json({ ok: false, error: "مش حساب كابتن توصيل" }, 403) };
  }
  return { user };
}

// Paymob capture, inlined: this function has to stay deployable from the
// dashboard editor, which cannot resolve the _shared import (same reason
// delivery/safety-checkin is self-contained). Mirrors _shared/paymob.ts.
const PAYMOB_BASE = "https://accept.paymob.com";

async function paymobCapture(
  transactionId: string,
  amount: number,
): Promise<{ captured: boolean; error?: string }> {
  const apiKey = Deno.env.get("PAYMOB_API_KEY") ?? "";
  const authRes = await fetch(`${PAYMOB_BASE}/api/auth/tokens`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ api_key: apiKey }),
  });
  const authData = await authRes.json().catch(() => ({}));
  if (!authRes.ok || !authData.token) {
    return { captured: false, error: authData.detail ?? "Paymob auth failed" };
  }
  const res = await fetch(`${PAYMOB_BASE}/api/acceptance/capture`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      auth_token: authData.token,
      transaction_id: transactionId,
      amount_cents: Math.round(amount * 100),
    }),
  });
  const data = await res.json().catch(() => ({}));
  if (res.ok && (data.success === true || data.id != null)) {
    return { captured: true };
  }
  return {
    captured: false,
    error: data.detail ?? data.message ?? "Paymob capture failed",
  };
}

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

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const guard = await requireDriver(req);
  if (guard.error) return guard.error;

  const body = await req.json().catch(() => ({}));
  const result = await claimOrder(adminClient(), guard.user.id, body.order_id);
  return json(result.body, result.status);
});
