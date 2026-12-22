// PayMob Accept (accept.paymob.com) adapter — the Egyptian gateway route.
//
// Uses PayMob's current flow: create an Intention, then hand the customer
// PayMob's hosted Unified Checkout page. The card details never touch the app
// or this server.
//
// Secrets (server-only, set on the Supabase project):
//   PAYMOB_SECRET_KEY             sk_live_… / sk_test_…  (server only)
//   PAYMOB_PUBLIC_KEY             pk_live_… / pk_test_…  (safe in a URL)
//   PAYMOB_CARD_INTEGRATION_ID    the card integration id from the dashboard
//   PAYMOB_HMAC                   callback signing secret
//   PAYMOB_BASE_URL               optional, defaults to https://accept.paymob.com
//
// Mode is read from the key itself (sk_live_… is live), so a test set and a
// live set never get mixed up silently.

const DEFAULT_BASE = "https://accept.paymob.com";

function env(name: string): string {
  return Deno.env.get(name) ?? "";
}

export function paymobBaseUrl(): string {
  return (env("PAYMOB_BASE_URL") || DEFAULT_BASE).replace(/\/+$/, "");
}

export function paymobMode(): "test" | "live" {
  return env("PAYMOB_SECRET_KEY").trim().startsWith("sk_live_") ? "live" : "test";
}

/** Names of the secrets that are missing, in dashboard order. */
export function paymobMissing(): string[] {
  const needed: Array<[string, string]> = [
    ["PAYMOB_SECRET_KEY", env("PAYMOB_SECRET_KEY")],
    ["PAYMOB_PUBLIC_KEY", env("PAYMOB_PUBLIC_KEY")],
    ["PAYMOB_CARD_INTEGRATION_ID", env("PAYMOB_CARD_INTEGRATION_ID")],
    ["PAYMOB_HMAC", env("PAYMOB_HMAC")],
  ];
  return needed.filter(([, value]) => value.trim().length === 0).map(([k]) => k);
}

/** True when every value a card payment needs is installed. */
export function paymobConfigured(): boolean {
  return paymobMissing().length === 0;
}

function secretKey(): string {
  const key = env("PAYMOB_SECRET_KEY").trim();
  if (!key) throw new Error("Paymob secret key missing: PAYMOB_SECRET_KEY");
  return key;
}

function authHeaders(): Record<string, string> {
  return {
    "Content-Type": "application/json",
    // PayMob wants the literal word "Token", not "Bearer".
    Authorization: `Token ${secretKey()}`,
  };
}

export interface PaymobCheckout {
  /** PayMob's order id for this intention. */
  reference: string;
  /** PayMob's intention id (correlates refunds and support tickets). */
  intentionId: string | null;
  /** The hosted page the customer pays on. */
  checkoutUrl: string;
  gatewayPayload: Record<string, unknown>;
}

/**
 * Creates a PayMob Intention and returns the hosted checkout URL.
 *
 * `orderId` is sent as `special_reference`, which PayMob returns in the
 * transaction callback as `order.merchant_order_id` — that is how the webhook
 * finds our order again without trusting anything else in the callback.
 */
export async function paymobCreateCheckout(opts: {
  orderId: string;
  amount: number;
  currency: string;
  customerPhone: string;
  customerName: string;
  /** Public base of this project's functions, e.g. https://x.supabase.co/functions/v1 */
  functionsBaseUrl: string;
}): Promise<PaymobCheckout> {
  const amountCents = Math.round(opts.amount * 100);
  if (!(amountCents > 0)) throw new Error("Paymob: amount must be positive");

  const names = opts.customerName.trim().split(/\s+/);
  const phone = opts.customerPhone.replace(/[^\d+]/g, "");

  const body = {
    amount: amountCents,
    currency: opts.currency || "EGP",
    payment_methods: [Number(env("PAYMOB_CARD_INTEGRATION_ID"))],
    items: [],
    billing_data: {
      apartment: "NA",
      floor: "NA",
      building: "NA",
      street: "NA",
      city: "NA",
      state: "NA",
      country: "EG",
      postal_code: "NA",
      email: "orders@osmanmarket.app",
      phone_number: phone || "NA",
      first_name: names[0] || "عميل",
      last_name: names.slice(1).join(" ") || "عثمان ماركت",
    },
    special_reference: opts.orderId,
    notification_url: `${opts.functionsBaseUrl}/payment-webhook`,
    redirection_url: `${opts.functionsBaseUrl}/payment-return`,
  };

  const res = await fetch(`${paymobBaseUrl()}/v1/intention/`, {
    method: "POST",
    headers: authHeaders(),
    body: JSON.stringify(body),
  });
  const data = await res.json().catch(() => ({}));
  if (!res.ok || !data.client_secret) {
    const detail = data?.detail ?? data?.message ?? data?.error ?? "";
    throw new Error(
      `Paymob intention failed (${res.status})${detail ? `: ${detail}` : ""}`,
    );
  }

  const publicKey = env("PAYMOB_PUBLIC_KEY").trim();
  const clientSecret = String(data.client_secret);
  const checkoutUrl = `${paymobBaseUrl()}/unifiedcheckout/?publicKey=${
    encodeURIComponent(publicKey)
  }&clientSecret=${encodeURIComponent(clientSecret)}`;

  return {
    reference: String(data.intention_order_id ?? data.id ?? ""),
    intentionId: data.id != null ? String(data.id) : null,
    checkoutUrl,
    gatewayPayload: {
      provider: "paymob",
      mode: paymobMode(),
      intention_id: data.id != null ? String(data.id) : null,
      intention_order_id: data.intention_order_id ?? null,
      order_id: opts.orderId,
      amount_cents: amountCents,
    },
  };
}

/** Capture an authorized (held) transaction. Purchases need no capture. */
export async function paymobCapture(
  transactionId: string,
  amount: number,
): Promise<{ captured: boolean; error?: string }> {
  const res = await fetch(`${paymobBaseUrl()}/api/acceptance/capture`, {
    method: "POST",
    headers: authHeaders(),
    body: JSON.stringify({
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

/** Void a hold that was never captured. */
export async function paymobVoid(
  transactionId: string,
): Promise<{ voided: boolean; error?: string }> {
  const res = await fetch(`${paymobBaseUrl()}/api/acceptance/void_refund/void`, {
    method: "POST",
    headers: authHeaders(),
    body: JSON.stringify({ transaction_id: transactionId }),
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
 * Refund money that was already taken. A captured payment cannot be voided,
 * so this is the only path that puts money back.
 */
export async function paymobRefund(
  transactionId: string,
  amount: number,
): Promise<{ refunded: boolean; refundTransactionId?: string; error?: string }> {
  const res = await fetch(
    `${paymobBaseUrl()}/api/acceptance/void_refund/refund`,
    {
      method: "POST",
      headers: authHeaders(),
      body: JSON.stringify({
        transaction_id: transactionId,
        amount_cents: Math.round(amount * 100),
      }),
    },
  );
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
  const secret = env("PAYMOB_HMAC").trim();
  if (!secret || !receivedHmac) return false;
  const message = HMAC_FIELDS.map((f) => dig(transaction, f)).join("");
  const cryptoKey = await crypto.subtle.importKey(
    "raw",
    new TextEncoder().encode(secret),
    { name: "HMAC", hash: "SHA-512" },
    false,
    ["sign"],
  );
  const sig = await crypto.subtle.sign(
    "HMAC",
    cryptoKey,
    new TextEncoder().encode(message),
  );
  const hex = [...new Uint8Array(sig)]
    .map((b) => b.toString(16).padStart(2, "0"))
    .join("");
  return hex.toLowerCase() === receivedHmac.trim().toLowerCase();
}
