// merchant/my-products — the market product catalog for the merchant app.
//
// Response: { "products": [ {id, name, subtitle, price, unit, unit_label_override, emoji, category_id, shop_id, is_popular} ] }
import { adminClient, corsHeaders, json, requireMerchant } from "../../_shared/utils.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const guard = await requireMerchant(req);
  if (guard.error) return guard.error;

  const admin = adminClient();
  const { data: products, error } = await admin
    .from("products")
    .select("id, name, subtitle, barcode, image_url, stock, low_stock_threshold, vat_percent, vat_included, price, unit, unit_label_override, category_id, shop_id, emoji, is_popular")
    .order("name", { ascending: true });

  if (error) return json({ ok: false, error: error.message }, 400);
  return json({ products });
});
