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
  const prices = `${base}, online_price, old_price`;
  // The discount columns are read when the database has them, one step at a
  // time: a project where the flag has not landed yet still gets its online
  // prices (and so its discount list), and a project with neither still gets
  // its products. A missing column is a Postgres 42703 in the message.
  let query = await admin
    .from("products")
    .select(`${prices}, discount_active`)
    .order("name", { ascending: true });
  if (query.error && /discount_active/i.test(query.error.message)) {
    query = await admin
      .from("products")
      .select(prices)
      .order("name", { ascending: true });
  }
  if (
    query.error &&
    /online_price|old_price/i.test(query.error.message)
  ) {
    query = await admin
      .from("products")
      .select(base)
      .order("name", { ascending: true });
  }
  const { data: products, error } = query;

  if (error) return json({ ok: false, error: error.message }, 400);
  return json({ products });
});

// Redeployed after the flag migration landed: the function reads
// discount_active when the column exists and falls back one step at a time.
