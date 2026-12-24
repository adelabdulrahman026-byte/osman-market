// respond-substitution — the customer approves or rejects a substitute the
// merchant offered for one order line.
//
// Accept: the line's product/price become the substitute, the order subtotal
// and total are recomputed server-side.
// Reject: the line is removed from the order and the totals are recomputed.
// If nothing remains, the order is cancelled and any payment hold is voided.
//
// Accept picks one option out of the list the merchant offered on the line
// (order_lines.substitute_options). "option_index" is the position in that
// list, or "option_product_id" names the picked catalog product; with neither,
// the first option is taken. Lines offered before the list existed carry only
// the single substitute_* fields and keep working.
//
// Request : { "order_id": "...", "line_id": "...", "accept": true|false,
//             "option_index": 0, "option_product_id": "..." }
// Response: { "ok": true, "line": {...}, "subtotal": n, "total": n,
//             "order_cancelled": bool }
import { adminClient, corsHeaders, getUser, json } from "../_shared/utils.ts";
import { paymobVoid } from "../_shared/paymob.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const user = await getUser(req);
  if (!user) return json({ ok: false, error: "unauthorized" }, 401);

  const body = await req.json().catch(() => ({}));
  const admin = adminClient();

  const { data: order } = await admin
    .from("orders")
    .select("*")
    .eq("id", body.order_id)
    .maybeSingle();
  if (!order || order.user_id !== user.id) {
    return json({ ok: false, error: "الطلب مش موجود" }, 404);
  }
  if (order.merchant_confirmed || order.status === "cancelled") {
    return json({ ok: false, error: "الطلب اتأكد خلاص — ممنوع التعديل" }, 409);
  }

  const { data: line } = await admin
    .from("order_lines")
    .select("*")
    .eq("id", body.line_id)
    .eq("order_id", order.id)
    .maybeSingle();
  if (!line || line.status !== "substitute_offered") {
    return json({ ok: false, error: "مفيش عرض تبديل على الصنف ده" }, 409);
  }

  if (body.accept === true) {
    // Which substitute did the customer pick?
    const offered: any[] = Array.isArray(line.substitute_options)
      ? line.substitute_options.filter((option: any) => option && option.name)
      : [];
    let picked: any = null;
    if (offered.length > 0) {
      if (body.option_product_id != null) {
        picked = offered.find((option: any) =>
          String(option.product_id ?? "") === String(body.option_product_id)
        ) ?? null;
      } else if (body.option_index != null) {
        const index = Number(body.option_index);
        if (!Number.isInteger(index) || index < 0 || index >= offered.length) {
          return json({ ok: false, error: "البديل المطلوب مش في العرض — حدّث الصفحة وجرّب تاني" }, 409);
        }
        picked = offered[index];
      } else {
        picked = offered[0];
      }
      if (!picked) {
        return json({ ok: false, error: "البديل المطلوب مش في العرض — حدّث الصفحة وجرّب تاني" }, 409);
      }
    }

    const pickedProductId = picked ? (picked.product_id ?? null) : (line.substitute_product_id ?? null);
    const pickedName = picked ? String(picked.name) : line.substitute_name;
    const pickedImage = picked ? (picked.image_url ?? "") : (line.substitute_image_url ?? "");
    const pickedPrice = picked ? Number(picked.price) : line.substitute_price;

    let taxPercent = Number(line.vat_percent ?? 0), taxIncluded = line.vat_included !== false, barcode = line.barcode ?? "";
    if(pickedProductId) {
      const {data: product} = await admin.from("products").select("vat_percent,vat_included,barcode").eq("id",pickedProductId).maybeSingle();
      if(product) {taxPercent=Number(product.vat_percent ?? 0);taxIncluded=product.vat_included !== false;barcode=product.barcode ?? "";}
    }
    const { error } = await admin.from("order_lines").update({
      product_id: pickedProductId ?? line.product_id,
      product_name: pickedName,
      image_url: pickedImage,
      barcode,
      vat_percent: taxPercent,
      vat_included: taxIncluded,
      price: pickedPrice,
      status: "substituted",
      substitute_options: [],
    }).eq("id", line.id);
    if (error && /substitute_options/.test(error.message ?? "")) {
      const { error: retryError } = await admin.from("order_lines").update({
        product_id: pickedProductId ?? line.product_id,
        product_name: pickedName,
        image_url: pickedImage,
        barcode,
        vat_percent: taxPercent,
        vat_included: taxIncluded,
        price: pickedPrice,
        status: "substituted",
      }).eq("id", line.id);
      if (retryError) return json({ ok: false, error: retryError.message }, 400);
    } else if (error) {
      return json({ ok: false, error: error.message }, 400);
    }

    // One answer per card, and only if the card is there: the same guard as
    // the offer, so a second answer never stacks another message.
    const { data: alreadyAnswered } = await admin
      .from("order_messages")
      .select("id")
      .eq("line_id", line.id)
      .eq("kind", "substitute_answer")
      .limit(1);
    if (!Array.isArray(alreadyAnswered) || alreadyAnswered.length === 0) {
    // The customer's answer is a message in the same chat, tied to the card by
    // line_id: that is what closes the card for both sides. Without it the card
    // stayed open on screen after the line had already been settled.
    await admin.from("order_messages").insert({
      order_id: order.id,
      sender_id: user.id,
      sender_role: "customer",
      body: `وافقت على «${pickedName}»`,
      kind: "substitute_answer",
      payload: {
        accepted: true,
        name: pickedName,
        product_id: pickedProductId ?? null,
        price: pickedPrice,
      },
      line_id: line.id,
    });
    }
  } else {
    let { error } = await admin.from("order_lines")
      .update({ status: "removed", substitute_options: [] })
      .eq("id", line.id);
    if (error && /substitute_options/.test(error.message ?? "")) {
      ({ error } = await admin.from("order_lines")
        .update({ status: "removed" })
        .eq("id", line.id));
    }
    if (error) return json({ ok: false, error: error.message }, 400);

    const { data: rejectAnswered } = await admin
      .from("order_messages")
      .select("id")
      .eq("line_id", line.id)
      .eq("kind", "substitute_answer")
      .limit(1);
    if (!Array.isArray(rejectAnswered) || rejectAnswered.length === 0) await admin.from("order_messages").insert({
      order_id: order.id,
      sender_id: user.id,
      sender_role: "customer",
      body: "رفضت البدائل",
      kind: "substitute_answer",
      payload: { accepted: false },
      line_id: line.id,
    });
  }

  // Recompute totals from the surviving lines.
  const { data: lines } = await admin
    .from("order_lines")
    .select("price, quantity, status, vat_percent, vat_included")
    .eq("order_id", order.id);
  const alive = (lines ?? []).filter((l: any) => l.status !== "removed");
  const subtotal = alive.reduce(
    (sum: number, l: any) => sum + Number(l.price) * Number(l.quantity),
    0,
  );

  let orderCancelled = false;
  if (alive.length === 0) {
    // Everything was rejected → cancel the order and release the hold.
    orderCancelled = true;
    if (order.payment_state === "authorized") {
      const provider = Deno.env.get("PAYMENT_PROVIDER") ??
        (Deno.env.get("PAYMOB_API_KEY") ? "paymob" : "custom");
      const gateway = Deno.env.get("PAYMENT_BASE_URL");
      let voided = false;
      if (provider === "paymob") {
        const { data: payment } = await admin
          .from("payments")
          .select("gateway_payload")
          .eq("order_id", order.id)
          .order("authorized_at", { ascending: false })
          .limit(1)
          .maybeSingle();
        const txId = (payment?.gateway_payload as any)?.transaction_id;
        if (txId) {
          voided = (await paymobVoid(String(txId))).voided;
        }
      } else if (gateway && order.payment_reference) {
        const res = await fetch(`${gateway}/v1/payments/void`, {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
            Authorization: `Bearer ${Deno.env.get("PAYMENT_SECRET_KEY") ?? ""}`,
          },
          body: JSON.stringify({ reference: order.payment_reference }),
        }).catch(() => null);
        voided = res?.ok === true;
      } else {
        voided = true; // demo hold
      }
      if (!voided) {
        return json({
          ok: false,
          error: "فشل تحرير المبلغ المحجوز — حاول تاني",
        }, 502);
      }
      const now = new Date().toISOString();
      await admin.from("payments").update({ state: "voided", voided_at: now })
        .eq("order_id", order.id).eq("state", "authorized");
      await admin.from("orders").update({ payment_state: "refunded" })
        .eq("id", order.id);
    }
    await admin.from("orders").update({
      status: "cancelled",
      cancelled_at: new Date().toISOString(),
      cancel_reason: "كل الأصناف اترفضت بعد عروض التبديل",
      subtotal: 0,
      vat_amount: 0,
      vat_added: 0,
      total: 0,
    }).eq("id", order.id);
    await admin.from("notifications").insert({
      user_id: order.user_id,
      title: "اتلغى طلبك",
      body:
        `رفضت كل البدائل في طلب ${order.code} فالطلب اتلغى، وأي مبلغ محجوز هيرجع لك.`,
      kind: "order",
      order_id: order.id,
    });
    return json({
      ok: true,
      order_cancelled: true,
      subtotal: 0,
      vat_amount: 0,
      vat_added: 0,
      total: 0,
    });
  }

  const deliveryFee = Number(order.delivery_fee ?? 0);
  const discount = Math.min(Number(order.discount ?? 0), subtotal);
  const factor = subtotal > 0 ? (subtotal-discount)/subtotal : 0;
  let vatAmount=0, vatAdded=0;
  for(const l of alive) {const gross=Number(l.price)*Number(l.quantity)*factor, rate=Number(l.vat_percent ?? 0); const tax=l.vat_included !== false ? gross*rate/(100+rate) : gross*rate/100;vatAmount+=tax;if(l.vat_included === false) vatAdded+=tax;}
  vatAmount=Math.round(vatAmount*100)/100;vatAdded=Math.round(vatAdded*100)/100;
  const total = Math.round((subtotal-discount+deliveryFee+vatAdded)*100)/100;
  await admin.from("orders").update({ subtotal, discount, vat_amount:vatAmount, vat_added:vatAdded, total }).eq("id", order.id);

  const { data: updated } = await admin
    .from("order_lines")
    .select("*")
    .eq("id", line.id)
    .single();

  return json({
    ok: true,
    order_cancelled: false,
    line: updated,
    subtotal,
    total,
  });
});
