// payment-config — tells the customer app which payment methods are enabled
// and whether a real payment provider is connected (until then the app
// labels online methods "وضع تجريبي").
//
// Response: { "ok": true, "test_mode": true,
//             "methods": { "cash": true, "card": true, "fawry": true, "wallet": true } }
import { adminClient, corsHeaders, json } from "../_shared/utils.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });

  const admin = adminClient();
  const { data } = await admin
    .from("store_settings")
    .select("payment_methods")
    .eq("id", 1)
    .maybeSingle();
  const stored = (data?.payment_methods ?? {}) as Record<string, unknown>;
  const methods = {
    cash: true, // cash on delivery can never be switched off
    card: stored.card !== false,
    fawry: stored.fawry !== false,
    wallet: stored.wallet !== false,
  };
  // A real provider exists only when Paymob or a custom gateway is configured.
  const hasProvider = Boolean(
    Deno.env.get("PAYMOB_API_KEY") || Deno.env.get("PAYMENT_BASE_URL"),
  );
  return json({ ok: true, test_mode: !hasProvider, methods });
});
