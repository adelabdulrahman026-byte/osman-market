// Shared helpers for the عثمان ماركت edge functions.
//
// Deploy with:
//   supabase functions deploy whatsapp-otp verify-whatsapp-otp \
//     payment-authorize payment-capture payment-webhook --no-verify-jwt
//
// Secrets (set once, never shipped to the app):
//   supabase secrets set WHATSAPP_PILOT_TOKEN=... \
//     WHATSAPP_PILOT_SENDER=... PAYMENT_BASE_URL=... PAYMENT_SECRET_KEY=...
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

/**
 * Who may sign in to the customer app.
 *
 * One phone can be both a customer and a member of staff: the market owner
 * shops in the customer app with the same number he runs the merchant app
 * with. So the customer app accepts every staff role. profiles.role is never
 * changed by this: the merchant functions require role = 'merchant'.
 */
export const customerAppRoles = ['customer', 'merchant', 'driver'] as const;

export function isCustomerAppRole(role: unknown): boolean {
  return typeof role === 'string' && (customerAppRoles as readonly string[]).includes(role);
}
