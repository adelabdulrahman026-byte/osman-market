// merchant/upsert-products — insert/update the market catalog.
//
// Request : { "products": [ {id, name, subtitle, price, unit, emoji?, category_id?, shop_id?, is_popular?} ] }
// Response: { "ok": true }
//
// Any shop_id that does not exist yet is created first, so the products FK
// never rejects a new market name.
//
// The merchant's `unit` is stored in `unit_label_override`, not in `unit`: the
// till owns `unit` and the POS sync rewrites it every cycle, so a word typed
// here would otherwise be gone by the next sync. A form that comes back
// carrying the till's own word is not an edit, and leaves the override alone.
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

  // The current word on each product, so an untouched field cannot wipe the
  // override the shop already set.
  const current = new Map<string, { unit: string; override: string | null }>();
  const ids = products
    .map((p) => (p["id"] ?? "").toString())
    .filter((id) => id.length > 0);
  if (ids.length > 0) {
    const { data: rows } = await admin
      .from("products")
      .select("id, unit, unit_label_override")
      .in("id", ids);
    for (const row of (rows ?? []) as Array<Record<string, unknown>>) {
      current.set(String(row.id), {
        unit: (row.unit ?? "").toString().trim(),
        override: row.unit_label_override == null ? null : String(row.unit_label_override),
      });
    }
  }

  const unitOverride = (p: Record<string, unknown>): string | null => {
    const typed = (p["unit"] ?? "").toString().trim();
    const before = current.get((p["id"] ?? "").toString());
    if (before && typed === before.unit) return before.override;
    return typed.length > 0 ? typed : null;
  };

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
    unit_label_override: unitOverride(p),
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
