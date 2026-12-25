// merchant/propose-substitute — the merchant offers replacements for one order
// line (out of stock, better quality available...). The customer picks one of
// them, or declines them all, in the app before the order can be confirmed.
//
// The list is stored on the line as `substitute_options` (jsonb array of
// {product_id, name, price, image_url}) and the first item is mirrored onto the
// single substitute_* columns while the offer is pending, so a reader that only
// knows the single fields still sees an offer.
//
// Money rule: an option priced HIGHER than the original line is refused when a
// payment hold is already open — the hold only covers the original total. The
// whole request is refused and the message names the option, so the merchant
// fixes the list instead of the customer finding out at accept time.
//
// Request : {
//   "order_id": "...",
//   "line_id": "...",                       // order_lines.id
//   "options": [                             // several substitutes (preferred)
//     {"product_id": "...", "name": "...", "price": 25.5, "image_url": "..."},
//     ...
//   ]
//   OR the single form:
//   "substitute_product_id": "..."           // optional, from the catalog
//   OR "substitute_name": "...", "substitute_price": 25.5,
//      "substitute_image_url": "..."         // optional
// }
// Response: { "ok": true, "options": [...] }
import { adminClient, corsHeaders, json, requireMerchant } from "../../_shared/utils.ts";

type Option = {
  product_id: string | null;
  name: string;
  price: number;
  image_url: string | null;
  vat_percent: number;
  vat_included: boolean;
};

const MAX_OPTIONS = 6;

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

  const options: Option[] = [];
  const rawOptions: unknown[] | null = Array.isArray(body.options) ? body.options : null;

  if (rawOptions && rawOptions.length > 0) {
    if (rawOptions.length > MAX_OPTIONS) {
      return json({
        ok: false,
        error: `أقصى عدد بدائل للصنف الواحد ${MAX_OPTIONS}`,
      }, 400);
    }
    for (const raw of rawOptions) {
      const item = (raw ?? {}) as Record<string, unknown>;
      const productId = item.product_id ? String(item.product_id) : null;
      let name = (item.name ?? "").toString().trim();
      let price = item.price != null ? Number(item.price) : null;
      let imageUrl = item.image_url != null ? String(item.image_url) : null;
      let vat = Number(line.vat_percent ?? 0);
      let vatIncluded = line.vat_included !== false;

      if (productId) {
        // The catalog is the authority for a picked product: name, price and
        // picture come from the row, not from the request.
        const { data: product } = await admin
          .from("products")
          .select("id, name, price, image_url, vat_percent, vat_included, stock")
          .eq("id", productId)
          .maybeSingle();
        if (!product) continue; // a product that left the catalog is not offered
        // Offering what the shelf does not have is the one thing that must not
        // happen: an empty product is skipped here, on the server, whatever the
        // app allowed. A weighed line in stock is fine, a zero is not.
        if (Number(product.stock ?? 0) <= 0) continue;
        name = product.name;
        price = Number(product.price);
        imageUrl = product.image_url ?? "";
        vat = Number(product.vat_percent ?? 0);
        vatIncluded = product.vat_included !== false;
      }

      if (!name || price == null || Number.isNaN(price) || price < 0) continue;
      options.push({
        product_id: productId,
        name,
        price,
        image_url: imageUrl,
        vat_percent: vat,
        vat_included: vatIncluded,
      });
    }
    if (options.length === 0) {
      return json({ ok: false, error: "مفيش بديل صالح في اللي اخترته" }, 400);
    }
  } else {
    // One substitute, the old way: a catalog product or free text + price.
    let substituteName = (body.substitute_name ?? "").toString().trim();
    let substitutePrice = body.substitute_price != null
      ? Number(body.substitute_price)
      : null;
    let substituteImageUrl = body.substitute_image_url != null
      ? String(body.substitute_image_url)
      : null;
    const substituteProductId = body.substitute_product_id ?? null;

    let substituteVat = Number(line.vat_percent ?? 0);
    let substituteVatIncluded = line.vat_included !== false;
    if (substituteProductId) {
      const { data: product } = await admin
        .from("products")
        .select("id, name, price, image_url, vat_percent, vat_included, stock")
        .eq("id", substituteProductId)
        .maybeSingle();
      if (!product) return json({ ok: false, error: "المنتج البديل مش موجود" }, 404);
      // Same rule as the list form: nothing out of stock goes to a customer.
      if (Number(product.stock ?? 0) <= 0) {
        return json(
          { ok: false, error: `«${product.name}» مش متوفر في المخزن` },
          409,
        );
      }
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
    options.push({
      product_id: substituteProductId,
      name: substituteName,
      price: substitutePrice,
      image_url: substituteImageUrl,
      vat_percent: substituteVat,
      vat_included: substituteVatIncluded,
    });
  }

  const originalTotal = Number(line.price) * Number(line.quantity) *
    (line.vat_included !== false ? 1 : 1 + Number(line.vat_percent ?? 0) / 100);
  if (order.payment_state === "authorized") {
    for (const option of options) {
      const optionTotal = option.price * Number(line.quantity) *
        (option.vat_included ? 1 : 1 + option.vat_percent / 100);
      if (optionTotal > originalTotal) {
        const shown = options.length > 1 ? `البديل «${option.name}»` : "البديل";
        return json({
          ok: false,
          error:
            `${shown} أغلى من الأصل — مبلغ الدفع المحجوز مش هيغطيه. اعرض بديل بنفس السعر أو أقل.`,
        }, 409);
      }
    }
  }

  const first = options[0];
  const patch: Record<string, unknown> = {
    status: "substitute_offered",
    substitute_product_id: first.product_id,
    substitute_name: first.name,
    substitute_price: first.price,
    substitute_image_url: first.image_url,
    substitute_options: options,
  };
  let { error } = await admin.from("order_lines").update(patch).eq("id", line.id);
  if (error && /substitute_options/.test(error.message ?? "")) {
    // The column has not been migrated yet: keep the single-substitute offer
    // working instead of losing the merchant's action.
    delete patch.substitute_options;
    ({ error } = await admin.from("order_lines").update(patch).eq("id", line.id));
  }
  if (error) return json({ ok: false, error: error.message }, 400);

  const names = options.map((option) => `«${option.name}»`);
  // The sold-out item's name lives in order_lines.product_name: the line has
  // no `name` column, so reading one wrote the literal string «undefined» into
  // the notification, into the chat message and into the card's payload, which
  // is where the customer's card reads its title from.
  const soldOutName = (line.product_name ?? "").toString().trim() ||
    "الصنف";
  const bodyText = options.length === 1
    ? `المنتج «${soldOutName}» مش متوفر — المتجر بيقترح ${names[0]} بداله في طلب ${order.code}. وافق أو ارفض من التطبيق.`
    : `المنتج «${soldOutName}» مش متوفر — المتجر بيقترح ${options.length} بدائل: ${names.join("، ")}. اختار واحد منهم أو ارفضهم من التطبيق.`;

  await admin.from("notifications").insert({
    user_id: order.user_id,
    title: "اقتراح تبديل في طلبك 🔄",
    body: bodyText,
    kind: "substitution",
    order_id: order.id,
  });

  // The card in the order's chat. Without this row the offer lived only on the
  // line and in a notification, so the customer opened the chat and saw
  // nothing: the proposal has to be a message in the thread, not a line status
  // the chat never reads. kind 'substitute_offer' is what draws the card, and
  // line_id is what lets the customer's answer close exactly this one.
  // One card per line, whoever writes it: the live system already had a card
  // in some of these threads before this function wrote one, and two cards for
  // one offer would ask the customer to answer twice.
  const { data: existingCard } = await admin
    .from("order_messages")
    .select("id")
    .eq("line_id", line.id)
    .eq("kind", "substitute_offer")
    .limit(1);
  const alreadyCarded = Array.isArray(existingCard) && existingCard.length > 0;
  const { error: cardError } = alreadyCarded ? { error: null } : await admin.from("order_messages").insert({
    order_id: order.id,
    sender_id: guard.user.id,
    sender_role: "merchant",
    body: bodyText,
    kind: "substitute_offer",
    payload: {
      product_name: soldOutName,
      options: options.map((option) => ({
        product_id: option.product_id,
        name: option.name,
        price: option.price,
        image_url: option.image_url,
      })),
    },
    line_id: line.id,
  });
  if (cardError) {
    // The offer is already on the line, so the customer can still answer it
    // from the order; say so instead of pretending the chat has it.
    console.error("substitute card not written:", cardError.message);
  }

  return json({ ok: true, options, chat_card: !cardError });
});
