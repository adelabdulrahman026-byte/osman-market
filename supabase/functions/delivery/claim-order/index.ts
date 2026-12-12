// delivery/claim-order — the driver claims an order that is ready for
// pickup. Stores the driver identity on the order so the customer can see
// and contact them.
//
// Request : { "order_id": "..." }
// Response: { "ok": true }
import { adminClient, corsHeaders, json, requireDriver } from "../../_shared/utils.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const guard = await requireDriver(req);
  if (guard.error) return guard.error;

  const body = await req.json().catch(() => ({}));
  const admin = adminClient();

  const { data: profile } = await admin
    .from("profiles")
    .select("name, phone")
    .eq("id", guard.user.id)
    .maybeSingle();

  const {data:vehicle}=await admin.from('driver_vehicles').select('vehicle_type,model,plate_number').eq('driver_id',guard.user.id).maybeSingle();

  // Claim atomically: only succeeds while the order is unassigned + ready.
  const { data: order, error } = await admin
    .from("orders")
    .update({
      driver_id: guard.user.id,
      driver_vehicle_type:vehicle?.vehicle_type??'',
      driver_vehicle_model:vehicle?.model??'',
      driver_plate_number:vehicle?.plate_number??'',
      driver_name: profile?.name ?? "",
      driver_phone: profile?.phone ?? "",
    })
    .eq("id", body.order_id)
    .is("driver_id", null)
    .eq("status", "onTheWay")
    .select()
    .maybeSingle();

  if (error) return json({ ok: false, error: error.message }, 400);
  if (!order) {
    return json({
      ok: false,
      error: "الطلب ده اتاخد بكابتن تاني أو مش جاهز",
    }, 409);
  }

  await admin.from("notifications").insert({
    user_id: order.user_id,
    title: "الكابتن استلم طلبك 🛵",
    body:
      `الكابتن ${profile?.name || "عثمان ماركت"} في طريقه للمتجر يستلم طلب ${order.code}.`,
    kind: "order",
    order_id: order.id,
  });

  return json({ ok: true });
});
