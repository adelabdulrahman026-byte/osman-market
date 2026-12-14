// Paymob Accept (accept.paymob.com) adapter — the Egyptian gateway route.
//
// UNTESTED until a real Paymob account exists. Secrets (server-only):
//   PAYMOB_API_KEY               — from the Paymob dashboard
//   PAYMOB_CARD_INTEGRATION_ID   — card integration id
//   PAYMOB_FAWRY_INTEGRATION_ID  — Fawry integration id (optional)
//   PAYMOB_IFRAME_ID             — hosted payment page iframe id
//   PAYMOB_HMAC                  — webhook callback secret
//
// Flow (card): we register a Paymob order + payment key and hand the app a
// hosted payment page URL. The customer pays there (pre-authorization hold).
// The webhook records Paymob's transaction id; capture happens server-side
// when the merchant confirms / the order becomes ready.

const BASE = "https://accept.paymob.com";

function env(name: string): string {
  return Deno.env.get(name) ?? "";
}

/**
 * Test and live are separate secret sets, so switching is a config change and
 * not a code change: PAYMOB_*_TEST for test, PAYMOB_* for live, and
 * PAYMOB_MODE=live picks the live set. Test is the default, because a project
 * with only test keys should never be treated as live.
 */
export function paymobMode(): "test" | "live" {
  return (env("PAYMOB_MODE") || "test").toLowerCase() === "live"
    ? "live"
    : "test";
}

function key(name: string): string {
  return paymobMode() === "live" ? env(name) : env(`${name}_TEST`);
}

/** True when the current mode has an API key, so a caller can refuse to fake it. */
export function paymobConfigured(): boolean {
  return key("PAYMOB_API_KEY").trim().length > 0;
}

async function paymobToken(): Promise<string> {
  const apiKey = key("PAYMOB_API_KEY");
  if (!apiKey) {
    // Never fall through to a simulated hold: a fake authorization that looks
    // like a payment is worse than a clear refusal.
    throw new Error(
      `Paymob ${paymobMode()} key missing: ${
        paymobMode() === "test" ? "PAYMOB_API_KEY_TEST" : "PAYMOB_API_KEY"
      }`,
    );
  }
  const res = await fetch(`${BASE}/api/auth/tokens`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ api_key: apiKey }),
  });
  const data = await res.json().catch(() => ({}));
  if (!res.ok || !data.token) {
    throw new Error(data.detail ?? data.message ?? "Paymob auth failed");
  }
  return data.token as string;
}

export interface PaymobAuthorizeResult {
  reference: string; // Paymob order id
  paymentPageUrl: string;
  gatewayPayload: Record<string, unknown>;
}

export async function paymobAuthorize(opts: {
  orderId: string;
  amount: number;
  currency: string;
  method: string; // "card" | "fawry" | "wallet"
  customerPhone: string;
  customerName: string;
}): Promise<PaymobAuthorizeResult> {
  const token = await paymobToken();
  const amountCents = Math.round(opts.amount * 100);

  // 1) Register the order.
  const orderRes = await fetch(`${BASE}/api/ecommerce/orders`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      auth_token: token,
      delivery_needed: false,
      amount_cents: amountCents,
      currency: opts.currency,
      merchant_order_id: opts.orderId,
      items: [],
    }),
  });
  const orderData = await orderRes.json().catch(() => ({}));
  if (!orderRes.ok || !orderData.id) {
    throw new Error(orderData.detail ?? "Paymob order registration failed");
  }
  const paymobOrderId = orderData.id as number;

  // 2) Payment key for the right integration.
  const integrationId = opts.method === "fawry"
    ? key("PAYMOB_FAWRY_INTEGRATION_ID")
    : key("PAYMOB_CARD_INTEGRATION_ID");
  const names = opts.customerName.trim().split(/\s+/);
  const keyRes = await fetch(`${BASE}/api/acceptance/payment_keys`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      auth_token: token,
      amount_cents: amountCents,
      expiration: 3600,
      order_id: paymobOrderId,
      currency: opts.currency,
      integration_id: Number(integrationId),
      billing_data: {
        apartment: "NA",
        floor: "NA",
        building: "NA",
        street: "NA",
        city: "NA",
        country: "EG",
        state: "NA",
        postal_code: "NA",
        email: "customer@osmanmarket.app",
        phone_number: opts.customerPhone,
        first_name: names[0] || "عميل",
        last_name: names.slice(1).join(" ") || "عثمان ماركت",
      },
    }),
  });
  const keyData = await keyRes.json().catch(() => ({}));
  if (!keyRes.ok || !keyData.token) {
    throw new Error(keyData.detail ?? "Paymob payment key failed");
  }

  // 3) Hosted payment page.
  const iframe = key("PAYMOB_IFRAME_ID");
  const paymentPageUrl =
    `${BASE}/api/acceptance/iframes/${iframe}?payment_token=${keyData.token}`;

  return {
    reference: String(paymobOrderId),
    paymentPageUrl,
    gatewayPayload: {
      provider: "paymob",
      paymob_order_id: paymobOrderId,
      method: opts.method,
    },
  };
}

/** Capture a pre-authorized transaction (needs the transaction id recorded
 *  by the webhook when the customer paid). */
export async function paymobCapture(
  transactionId: string,
  amount: number,
): Promise<{ captured: boolean; error?: string }> {
  const token = await paymobToken();
  const res = await fetch(`${BASE}/api/acceptance/capture`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      auth_token: token,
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

/** Void a pre-authorized (not yet captured) transaction. */
export async function paymobVoid(
  transactionId: string,
): Promise<{ voided: boolean; error?: string }> {
  const token = await paymobToken();
  const res = await fetch(`${BASE}/api/acceptance/void_refund/void`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ auth_token: token, transaction_id: transactionId }),
  });
  const data = await res.json().catch(() => ({}));
  if (res.ok && (data.success === true || data.id != null)) {
    return { voided: true };
  }
  return {
    voided: false,
    error: data.detail ?? data.message ?? "Paymob void failed",
  };
}

/**
 * Refund a captured transaction. A captured payment cannot be voided, so this
 * is the only path that puts money back. Partial refunds are allowed up to the
 * captured amount; the refund is a transaction of its own and its id is the
 * reference to keep.
 */
export async function paymobRefund(
  transactionId: string,
  amount: number,
): Promise<{
  refunded: boolean;
  refundTransactionId?: string;
  error?: string;
}> {
  const token = await paymobToken();
  const res = await fetch(`${BASE}/api/acceptance/void_refund/refund`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      auth_token: token,
      transaction_id: transactionId,
      amount_cents: Math.round(amount * 100),
    }),
  });
  const data = await res.json().catch(() => ({}));
  if (res.ok && data.success === true) {
    return {
      refunded: true,
      refundTransactionId: data.id != null ? String(data.id) : undefined,
    };
  }
  return {
    refunded: false,
    error: data.detail ?? data.message ?? "Paymob refund failed",
  };
}

// Paymob HMAC verification: concatenate these fields (in this exact order)
// from the transaction object and HMAC-SHA512 them with the secret.
const HMAC_FIELDS = [
  "amount_cents",
  "created_at",
  "currency",
  "error_occured",
  "has_parent_transaction",
  "id",
  "integration_id",
  "is_3d_secure",
  "is_auth",
  "is_capture",
  "is_refunded",
  "is_standalone_payment",
  "is_voided",
  "order",
  "owner",
  "pending",
  "source_data.pan",
  "source_data.sub_type",
  "source_data.type",
  "success",
];

function dig(obj: Record<string, any>, path: string): string {
  const parts = path.split(".");
  let cur: any = obj;
  for (const part of parts) cur = cur?.[part];
  if (cur === null || cur === undefined) return "";
  if (typeof cur === "object" && cur.id !== undefined) return String(cur.id);
  return String(cur);
}

export async function verifyPaymobHmac(
  transaction: Record<string, any>,
  receivedHmac: string,
): Promise<boolean> {
  const secret = key("PAYMOB_HMAC");
  if (!secret) return false;
  const message = HMAC_FIELDS.map((f) => dig(transaction, f)).join("");
  const key = await crypto.subtle.importKey(
    "raw",
    new TextEncoder().encode(secret),
    { name: "HMAC", hash: "SHA-512" },
    false,
    ["sign"],
  );
  const sig = await crypto.subtle.sign(
    "HMAC",
    key,
    new TextEncoder().encode(message),
  );
  const hex = [...new Uint8Array(sig)]
    .map((b) => b.toString(16).padStart(2, "0"))
    .join("");
  return hex.toLowerCase() === receivedHmac.toLowerCase();
}
