import { validateProof } from '../../_shared/delivery_proof.ts';
// delivery/complete-order — delivered to the customer. Adds the loyalty
// points the customer earns (total/10) server-side.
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
  const {data:assigned,error:assignedError}=await admin.from('orders').select('id,status,driver_id,dispatched_at').eq('id',body.order_id).eq('driver_id',guard.user.id).eq('status','onTheWay').maybeSingle();
  if(assignedError || !assigned) return json({ok:false,error:'الطلب مش عندك أو مش جاهز'},409);
  if(!assigned.dispatched_at) return json({ok:false,error:'سجّل الخروج من المتجر الأول'},409);


  const deliveryPhoto=await validateProof(admin,guard.user.id,body.order_id,'delivery',body.delivery_photo_path);
  if(!deliveryPhoto) return json({ok:false,error:'صورة تسليم الطلب مطلوبة'},400);
  const {error:proofError}=await admin.from('delivery_proofs').upsert({order_id:body.order_id,driver_id:guard.user.id,kind:'delivery',storage_path:deliveryPhoto});
  if(proofError) return json({ok:false,error:proofError.message},400);
  const { data: order, error } = await admin
    .from("orders")
    .update({
      status: "delivered",
      delivered_at: new Date().toISOString(),
    })
    .eq("id", body.order_id)
    .eq("driver_id", guard.user.id)
    .eq("status", "onTheWay")
    .is("delivered_at", null)
    .not("dispatched_at", "is", null)
    .select()
    .maybeSingle();

  if (error) return json({ ok: false, error: error.message }, 400);
  if (!order) {
    return json({ ok: false, error: "الطلب مش عندك أو اتسلّم قبل كده" }, 409);
  }

  // The order-status trigger awards points atomically in the same transaction.
  // Never read-then-write the profile balance here.
  const {data:award,error:awardError}=await admin.from('order_loyalty_awards')
    .select('points').eq('order_id',order.id).maybeSingle();
  const points=awardError?0:Number(award?.points??0);

  await admin.from("notifications").insert({
    user_id: order.user_id,
    title: "طلبك اتسلّم ✅",
    body: points > 0
      ? `طلب ${order.code} وصل. كسبت ${points} نقطة 🎁`
      : `طلب ${order.code} وصل. بالهنا والشفا!`,
    kind: "order",
    order_id: order.id,
  });

  return json({ ok: true, points });
});
