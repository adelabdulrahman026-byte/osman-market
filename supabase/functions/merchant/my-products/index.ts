// merchant/my-products — the market product catalog for the merchant app.
//
// Response: { "products": [ {id, name, subtitle, price, unit, unit_label_override, emoji, category_id, shop_id, is_popular} ] }
import { adminClient, corsHeaders, json, requireMerchant } from "../../_shared/utils.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const guard = await requireMerchant(req);
  if (guard.error) return guard.error;

  const admin = adminClient();
  const base =
    "id, name, subtitle, barcode, image_url, stock, low_stock_threshold, vat_percent, vat_included, price, unit, unit_label_override, category_id, shop_id, emoji, is_popular";
  // The discount columns are read when the database has them. A project where
  // the flag has not been added yet still gets its products: the retry without
  // the flag answers with every discount switched on, which is what the app
  // did before the flag existed.
  const withDiscount = `${base}, online_price, old_price, discount_active`;
  let { data: products, error } = await admin
    .from("products")
    .select(withDiscount)
    .order("name", { ascending: true });

  if (error && /discount_active|online_price|old_price/i.test(error.message)) {
    const retry = await admin
      .from("products")
      .select(base)
      .order("name", { ascending: true });
    products = retry.data;
    error = retry.error;
  }

  if (error) return json({ ok: false, error: error.message }, 400);
  return json({ products });
});
