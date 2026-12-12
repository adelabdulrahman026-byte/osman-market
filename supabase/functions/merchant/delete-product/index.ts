// merchant/delete-product — remove one product from the market catalog.
//
// Request : { "id": "product-id" }
// Response: { "ok": true }
//
// Deleting is idempotent: removing an already-missing id still returns ok.
import { adminClient, corsHeaders, json, requireMerchant } from "../../_shared/utils.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const guard = await requireMerchant(req);
  if (guard.error) return guard.error;

  const body = await req.json().catch(() => ({}));
  const id = (body["id"] ?? "").toString().trim();
  if (id.length === 0) return json({ ok: false, error: "missing product id" }, 400);

  const admin = adminClient();
  const { error } = await admin.from("products").delete().eq("id", id);
  if (error) return json({ ok: false, error: error.message }, 400);
  return json({ ok: true });
});
