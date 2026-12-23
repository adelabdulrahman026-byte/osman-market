// merchant/my-orders — recent 366-day history, including completed orders.
// Subject to configured Supabase row limits; server aggregation needed at scale.
//
// Response: { "orders": [ {id, code, status, total, lines: [{product_id, quantity, name, emoji, unit, price}] } ] }
import { adminClient, corsHeaders, json, requireMerchant } from "../../_shared/utils.ts";



Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const guard = await requireMerchant(req);
  if (guard.error) return guard.error;

  const admin = adminClient();

  // A card order whose money has not landed is not the market's business: it
  // stays out of this list until the payment webhook confirms it. Expire the
  // ones the customer walked away from first, so an unpaid order never shows
  // up here even if the scheduler is down.
  await admin.rpc("expire_unpaid_orders", { p_minutes: 15 }).then(
    () => {},
    () => {},
  );

  const { data: orders, error } = await admin
    .from("orders")
    .select("*")
    .gte("created_at", new Date(Date.now() - 366 * 86400000).toISOString())
    .neq("status", "awaitingPayment")
    .order("created_at", { ascending: false });

  if (error) return json({ ok: false, error: error.message }, 400);

  const out = [];
  for (const o of orders ?? []) {
    const { data: lines } = await admin
      .from("order_lines")
      .select("id, product_id, quantity, product_name, image_url, barcode, vat_percent, vat_included, emoji, unit, price, status, substitute_product_id, substitute_name, substitute_price, substitute_image_url")
      .eq("order_id", o.id)
      .order("created_at", { ascending: true });

    out.push({
      id: o.id,
      code: o.code,
      status: o.status,
      total: Number(o.total ?? 0),
      subtotal: Number(o.subtotal ?? 0),
      vat_amount: Number(o.vat_amount ?? 0),
      vat_added: Number(o.vat_added ?? 0),
      delivery_fee: Number(o.delivery_fee ?? 0),
      discount: Number(o.discount ?? 0),
      payment_method: o.payment_method ?? "cash",
      payment_state: o.payment_state ?? "none",
      driver_name:o.driver_name,driver_phone:o.driver_phone,driver_plate_number:o.driver_plate_number,driver_vehicle_model:o.driver_vehicle_model,driver_vehicle_type:o.driver_vehicle_type,
      note: o.note ?? "",
      address: (o.address as Record<string, unknown>) ?? {},
      zone: o.zone_name ?? "",
      created_at: o.created_at,
      lines: (lines ?? []).map((l: Record<string, any>) => ({
        id: l.id as string,
        product_id: l.product_id as string,
        quantity: (l.quantity as number) ?? 1,
        name: (l.product_name as string) ?? "",
        image_url: l.image_url ?? "",
        barcode: l.barcode ?? "",
        vat_percent: Number(l.vat_percent ?? 0),
        vat_included: l.vat_included !== false,
        emoji: (l.emoji as string) ?? "🛒",
        unit: (l.unit as string) ?? "",
        price: Number(l.price ?? 0),
        status: (l.status as string) ?? "ok",
        substitute_product_id: l.substitute_product_id ?? null,
        substitute_name: l.substitute_name ?? null,
        substitute_price:
          l.substitute_price != null ? Number(l.substitute_price) : null,
        substitute_image_url: l.substitute_image_url ?? null,
      })),
    });
  }

  return json({ orders: out });
});
