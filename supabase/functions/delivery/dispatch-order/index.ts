import { validateProof } from '../../_shared/delivery_proof.ts';
// delivery/dispatch-order — the driver leaves the market with the order.
// Requires the proof-of-pickup photo (uploaded to the order-photos bucket
// first). The photo is shown to the customer.
//
// Request : { "order_id": "...", "photo_url": "..." }
// Response: { "ok": true }
import { adminClient, corsHeaders, json, requireDriver } from "../../_shared/utils.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const guard = await requireDriver(req);
  if (guard.error) return guard.error;

  const body = await req.json().catch(() => ({}));
  const photoUrl = (body.photo_url ?? "").toString();
  if (!photoUrl) {
    return json({ ok: false, error: "صورة الطلب قبل الاستلام مطلوبة" }, 400);
  }

  const admin = adminClient();
  const {data:assigned,error:assignedError}=await admin.from('orders').select('id,status,driver_id,dispatched_at').eq('id',body.order_id).eq('driver_id',guard.user.id).eq('status','onTheWay').maybeSingle();
  if(assignedError || !assigned) return json({ok:false,error:'الطلب مش عندك أو مش جاهز'},409);
  if(assigned.dispatched_at) return json({ok:false,error:'الطلب خرج من المتجر بالفعل'},409);

  const selfie=await validateProof(admin,guard.user.id,body.order_id,'selfie',body.selfie_path);
  if(!selfie) return json({ok:false,error:'سيلفي الكابتن قبل التحرك مطلوب'},400);
  const {error:proofError}=await admin.from('delivery_proofs').upsert({order_id:body.order_id,driver_id:guard.user.id,kind:'selfie',storage_path:selfie});
  if(proofError) return json({ok:false,error:proofError.message},400);
  const { data: order, error } = await admin
    .from("orders")
    .update({
      pickup_photo_url: photoUrl,
      dispatched_at: new Date().toISOString(),
    })
    .eq("id", body.order_id)
    .eq("driver_id", guard.user.id)
    .eq("status", "onTheWay")
    .is("dispatched_at",null)
    .select()
    .maybeSingle();

  if (error) return json({ ok: false, error: error.message }, 400);
  if (!order) return json({ ok: false, error: "الطلب مش عندك أو مش جاهز" }, 409);

  await admin.from("notifications").insert({
    user_id: order.user_id,
    title: "طلبك في الطريق 🛵",
    body: `الكابتن استلم طلب ${order.code} من المتجر وجاي لك.`,
    kind: "order",
    order_id: order.id,
  });

  return json({ ok: true });
});
