// merchant/upsert-products — insert/update the market catalog.
//
// Request : { "products": [ {id, name, subtitle, price, unit, emoji?, category_id?, shop_id?, is_popular?} ] }
// Response: { "ok": true }
//
// Any shop_id that does not exist yet is created first, so the products FK
// never rejects a new market name.
import { adminClient, corsHeaders, json, requireMerchant } from "../../_shared/utils.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const guard = await requireMerchant(req);
  if (guard.error) return guard.error;

  const body = await req.json().catch(() => ({}));
  const products = (body.products as Array<Record<string, unknown>>) ?? [];
  if (products.length === 0) return json({ ok: true });

  if (products.some((p) => !p.id || !p.name || !Number.isFinite(Number(p.price)) || Number(p.price) <= 0 || !Number.isInteger(Number(p.stock ?? 0)) || Number(p.stock ?? 0) < 0 || !Number.isInteger(Number(p.low_stock_threshold ?? 5)) || Number(p.low_stock_threshold ?? 5) < 0)) {
    return json({ ok: false, error: "Invalid product price or stock" }, 400);
  }
  if(products.some((p) => !Number.isFinite(Number(p.vat_percent ?? 0)) || Number(p.vat_percent ?? 0) < 0 || Number(p.vat_percent ?? 0) > 100)) return json({ok:false,error:"Invalid VAT percentage"},400);
  const admin = adminClient();

  // Make sure every referenced shop exists (products.shop_id → shops.id).
  const shopIds = [
    ...new Set(
      products
        .map((p) => (p["shop_id"] ?? "").toString().trim())
        .filter((id) => id.length > 0),
    ),
  ];
  if (shopIds.length > 0) {
    await admin.from("shops").upsert(
      shopIds.map((id) => ({ id, name: id })),
      { onConflict: "id", ignoreDuplicates: true },
    );
  }

  const payload = products.map((p) => ({
    id: p["id"],
    name: p["name"],
    subtitle: (p["subtitle"] ?? "").toString(),
    barcode: (p["barcode"] ?? p["subtitle"] ?? "").toString(),
    image_url: (p["image_url"] ?? "").toString(),
    price: Number(p["price"] ?? 0),
    vat_percent: Number(p["vat_percent"] ?? 0),
    vat_included: p["vat_included"] !== false,
    stock: Math.max(0, Math.floor(Number(p["stock"] ?? 0))),
    low_stock_threshold: Math.max(0, Math.floor(Number(p["low_stock_threshold"] ?? 5))),
    unit: (p["unit"] ?? "").toString(),
    emoji: (p["emoji"] ?? "").toString() || "🛒",
    category_id: (p["category_id"] ?? "").toString() || null,
    shop_id: (p["shop_id"] ?? "").toString() || null,
    is_popular: Boolean(p["is_popular"] ?? false),
  }));

  const { error } = await admin.from("products").upsert(payload, {
    onConflict: "id",
    ignoreDuplicates: false,
  });
  if (error) return json({ ok: false, error: error.message }, 400);
  return json({ ok: true });
});
