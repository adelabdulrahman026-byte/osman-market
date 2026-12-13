// delivery/my-orders — everything the driver needs:
//   available: unassigned orders the driver can take from the market. The
//              market confirms an order (confirmed), may start preparing it
//              (preparing) and finally marks it ready (onTheWay); a driver can
//              pick it up at any of those three points, so all three are
//              listed. See delivery/claim-order for the claim itself.
//   mine:      orders assigned to this driver (active + recently delivered)
//
// Response: { "available": [...], "mine": [...] }
// Each order carries its lines (with barcode/unit for pre-dispatch scanning),
// the customer contact and the delivery address.
import { adminClient, corsHeaders, json, requireDriver } from "../../_shared/utils.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const guard = await requireDriver(req);
  if (guard.error) return guard.error;

  const admin = adminClient();

  const { data: available, error: e1 } = await admin
    .from("orders")
    .select("*")
    .is("driver_id", null)
    .in("status", ["confirmed", "preparing", "onTheWay"])
    .order("created_at", { ascending: true })
    .limit(50);
  if (e1) return json({ ok: false, error: e1.message }, 400);

  const { data: mine, error: e2 } = await admin
    .from("orders")
    .select("*")
    .eq("driver_id", guard.user.id)
    .in("status", ["onTheWay", "delivered"])
    .order("created_at", { ascending: false })
    .limit(50);
  if (e2) return json({ ok: false, error: e2.message }, 400);

  const ids = [...(available ?? []), ...(mine ?? [])].map((o) => o.id);
  const { data: lines } = ids.length
    ? await admin
        .from("order_lines")
        .select("id, order_id, product_id, quantity, product_name, emoji, unit, price, status, barcode, image_url")
        .in("order_id", ids)
    : { data: [] };

  // Barcodes for pre-dispatch scan verification.
  const productIds = [...new Set(
    (lines ?? []).map((l: any) => l.product_id as string),
  )];
  const { data: products } = productIds.length
    ? await admin.from("products").select("id, barcode").in("id", productIds)
    : { data: [] };
  const barcodeById = new Map(
    (products ?? []).map((pr: any) => [pr.id, pr.barcode ?? ""]),
  );

  // Customer name/phone for contact: profiles for the order owners.
  const userIds = [...new Set(
    [...(available ?? []), ...(mine ?? [])].map((o) => o.user_id),
  )];
  const { data: profiles } = userIds.length
    ? await admin.from("profiles").select("id, name, phone").in("id", userIds)
    : { data: [] };
  const profileById = new Map((profiles ?? []).map((p: any) => [p.id, p]));

  const pack = (o: Record<string, any>) => {
    const customer = profileById.get(o.user_id) as any;
    return {
      id: o.id,
      code: o.code,
      status: o.status,
      total: Number(o.total ?? 0),
      payment_method: o.payment_method ?? "cash",
      payment_state: o.payment_state ?? "none",
      zone: o.zone_name ?? "",
      address: (o.address as Record<string, unknown>) ?? {},
      note: o.note ?? "",
      created_at: o.created_at,
      driver_id: o.driver_id,
      pickup_photo_url: o.pickup_photo_url,
      dispatched_at: o.dispatched_at,
      customer_name: o.address?.receiver || customer?.name || "",
      customer_phone: o.address?.phone || customer?.phone || "",
      lines: (lines ?? [])
        .filter((l: any) => l.order_id === o.id && l.status !== "removed")
        .map((l: any) => ({
          id: l.id as string,
          product_id: l.product_id as string,
          quantity: (l.quantity as number) ?? 1,
          name: (l.product_name as string) ?? "",
          emoji: (l.emoji as string) ?? "🛒",
          unit: (l.unit as string) ?? "",
          price: Number(l.price ?? 0),
          barcode: l.barcode ?? (barcodeById.get(l.product_id) as string) ?? "",
          image_url: l.image_url ?? "",
        })),
    };
  };

  return json({
    ok: true,
    available: (available ?? []).map(pack),
    mine: (mine ?? []).map(pack),
  });
});
