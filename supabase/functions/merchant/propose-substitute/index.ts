// merchant/propose-substitute — the merchant offers a replacement for one
// order line (out of stock, better quality available...). The customer must
// approve or reject it in the app before the order can be confirmed.
//
// Money rule: a substitute priced HIGHER than the original line is refused
// when a payment hold is already open — the hold only covers the original
// total. Same-price or cheaper substitutes are fine.
//
// !! DRIFT WARNING, checked 2026-12-12 !!
// The deployed function (name: merchant-propose-substitute) is longer than this
// file and is the one that actually sends the WhatsApp list to the customer.
// This copy has no WhatsApp send at all, so deploying it over the live function
// would silently stop the customer from being offered a substitute on WhatsApp.
// Bring the live code back here before the next deploy of this function.
//
// Request : {
//   "order_id": "...",
//   "line_id": "...",                       // order_lines.id
//   "substitute_product_id": "..."          // optional, from the catalog
//   OR "substitute_name": "...", "substitute_price": 25.5,
//      "substitute_image_url": "..."        // optional
// }
// Response: { "ok": true }
import { adminClient, corsHeaders, json, requireMerchant } from "../../_shared/utils.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const guard = await requireMerchant(req);
  if (guard.error) return guard.error;

  const body = await req.json().catch(() => ({}));
  if (!body.order_id || !body.line_id) {
    return json({ ok: false, error: "order_id و line_id مطلوبين" }, 400);
  }

  const admin = adminClient();

  const { data: order } = await admin
    .from("orders")
    .select("*")
    .eq("id", body.order_id)
    .maybeSingle();
  if (!order) return json({ ok: false, error: "الطلب مش موجود" }, 404);
  if (order.merchant_confirmed) {
    return json({ ok: false, error: "الطلب اتأكد خلاص — ممنوع التبديل" }, 409);
  }
  if (order.status === "cancelled") {
    return json({ ok: false, error: "الطلب ملغي" }, 409);
  }

  const { data: line } = await admin
    .from("order_lines")
    .select("*")
    .eq("id", body.line_id)
    .eq("order_id", order.id)
    .maybeSingle();
  if (!line) return json({ ok: false, error: "الصنف مش موجود في الطلب" }, 404);
  if (line.status !== "ok") {
    return json({ ok: false, error: "فيه عرض تبديل على الصنف ده بالفعل" }, 409);
  }

  // Resolve the substitute: a catalog product, or free text + price.
  let substituteName = (body.substitute_name ?? "").toString().trim();
  let substitutePrice = body.substitute_price != null
    ? Number(body.substitute_price)
    : null;
  let substituteImageUrl = body.substitute_image_url != null
    ? String(body.substitute_image_url)
    : null;
  let substituteProductId = body.substitute_product_id ?? null;

  let substituteVat = Number(line.vat_percent ?? 0);
  let substituteVatIncluded = line.vat_included !== false;
  if (substituteProductId) {
    const { data: product } = await admin
      .from("products")
      .select("id, name, price, image_url,vat_percent,vat_included")
      .eq("id", substituteProductId)
      .maybeSingle();
    if (!product) return json({ ok: false, error: "المنتج البديل مش موجود" }, 404);
    substituteName = substituteName || product.name;
    substitutePrice = substitutePrice ?? Number(product.price);
    substituteImageUrl = substituteImageUrl ?? product.image_url;
    substituteVat = Number(product.vat_percent ?? 0);
    substituteVatIncluded = product.vat_included !== false;
  }

  if (!substituteName || substitutePrice == null || substitutePrice < 0) {
    return json({
      ok: false,
      error: "لازم تحدد اسم وسعر المنتج البديل",
    }, 400);
  }

  const originalTotal = Number(line.price) * Number(line.quantity) * (line.vat_included !== false ? 1 : 1 + Number(line.vat_percent ?? 0)/100);
  const substituteTotal = substitutePrice * Number(line.quantity) * (substituteVatIncluded ? 1 : 1 + substituteVat/100);
  if (order.payment_state === "authorized" && substituteTotal > originalTotal) {
    return json({
      ok: false,
      error:
        "البديل أغلى من الأصل — مبلغ الدفع المحجوز مش هيغطيه. اعرض بديل بنفس السعر أو أقل.",
    }, 409);
  }

  const { error } = await admin
    .from("order_lines")
    .update({
      status: "substitute_offered",
      substitute_product_id: substituteProductId,
      substitute_name: substituteName,
      substitute_price: substitutePrice,
      substitute_image_url: substituteImageUrl,
    })
    .eq("id", line.id);
  if (error) return json({ ok: false, error: error.message }, 400);

  await admin.from("notifications").insert({
    user_id: order.user_id,
    title: "اقتراح تبديل في طلبك 🔄",
    body:
      `المنتج «${line.name}» مش متوفر — المتجر بيقترح «${substituteName}» بداله في طلب ${order.code}. وافق أو ارفض من التطبيق.`,
    kind: "substitution",
    order_id: order.id,
  });

  return json({ ok: true });
});
