// merchant/nudge-substitution — the shop alerts the customer again about a
// substitution offer that is still waiting for an answer.
//
// This is not the offer push: the offer push already went out when the merchant
// proposed the substitute. This one is the merchant pressing a button in the
// chat because the customer has not answered, and it lands on the customer's
// phone as a ringing screen (a full-screen intent where the phone allows it,
// a loud heads-up where it does not).
//
// Rules this enforces, all of them on the server so a second tap cannot get
// past them:
//   - the line must still have a pending offer;
//   - one nudge per offer, ever (substitution_nudges primary key);
//   - and at most one nudge per order per 10 minutes, so two offers in a row
//     cannot ring the same customer twice inside a minute.
//
// Column names are the live ones, checked against public.orders and
// public.order_lines and against what merchant/propose-substitute already
// writes: the customer on an order is user_id (there is no customer_id), and a
// line's state is status (there is no line_status; lineStatus is only the Dart
// model's name for it). Both rows are read with select("*") so a future rename
// shows up as a missing value here rather than a query that fails before the
// guard runs.
//
// Request : { "order_id": "...", "line_id": "..." }
// Response: { "ok": true, "sent": 1 } | { ok: false, error } with 409/429.
import { adminClient, corsHeaders, json, requireMerchant } from "../../_shared/utils.ts";

const ORDER_FLOOR_MS = 10 * 60 * 1000;

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const guard = await requireMerchant(req);
  if (guard.error) return guard.error;

  const body = await req.json().catch(() => ({}));
  const orderId = (body.order_id ?? "").toString().trim();
  const lineId = (body.line_id ?? "").toString().trim();
  if (!orderId || !lineId) {
    return json({ ok: false, error: "order_id و line_id مطلوبين" }, 400);
  }

  const admin = adminClient();

  const { data: order } = await admin
    .from("orders")
    .select("*")
    .eq("id", orderId)
    .maybeSingle();
  if (!order) return json({ ok: false, error: "الطلب مش موجود" }, 404);

  const { data: line } = await admin
    .from("order_lines")
    .select("*")
    .eq("id", lineId)
    .eq("order_id", orderId)
    .maybeSingle();
  if (!line) return json({ ok: false, error: "السطر مش موجود" }, 404);
  if (line.status !== "substitute_offered") {
    return json({ ok: false, error: "مفيش بديل مستني رد العميل" }, 409);
  }

  // The offer's identity: the whole list when there is one, so re-offering the
  // same alternatives is the same offer, and a different one is a new offer.
  const options = Array.isArray(line.substitute_options)
    ? line.substitute_options
    : [];
  const offerKey = options.length > 0
    ? JSON.stringify(
      options.map((o: Record<string, unknown>) => [
        (o.product_id ?? "").toString(),
        (o.name ?? "").toString(),
        Number(o.price ?? 0),
      ]),
    )
    : JSON.stringify([
      (line.substitute_product_id ?? "").toString(),
      (line.substitute_name ?? "").toString(),
    ]);

  const { data: already } = await admin
    .from("substitution_nudges")
    .select("created_at")
    .eq("order_id", orderId)
    .eq("line_id", lineId)
    .eq("offer_key", offerKey)
    .maybeSingle();
  if (already) {
    return json({ ok: false, error: "العميل اتنبّه على العرض ده خلاص" }, 409);
  }

  const since = new Date(Date.now() - ORDER_FLOOR_MS).toISOString();
  const { data: recent } = await admin
    .from("substitution_nudges")
    .select("created_at")
    .eq("order_id", orderId)
    .gte("created_at", since)
    .limit(1);
  if (recent && recent.length > 0) {
    return json(
      { ok: false, error: "اتنبّه على الطلب ده قبل كده — استنى شوية" },
      429,
    );
  }

  // Record first: a push that fails after this is better than two ringing
  // screens from two taps racing each other.
  const { error: writeError } = await admin
    .from("substitution_nudges")
    .insert({
      order_id: orderId,
      line_id: lineId,
      offer_key: offerKey,
      sent_by: guard.user.id,
    });
  if (writeError) {
    return json({ ok: false, error: "مش قادرين نسجل التنبيه" }, 500);
  }

  const firstName = options.length > 0
    ? (options[0]?.name ?? line.substitute_name ?? "").toString()
    : (line.substitute_name ?? "").toString();

  const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
  const push = await fetch(`${supabaseUrl}/functions/v1/send-push`, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: `Bearer ${serviceKey}`,
    },
    body: JSON.stringify({
      app: "customer",
      user_ids: [order.user_id],
      title: "عثمان ماركت بيسألك على طلبك",
      body: firstName
        ? `فيه بديل مستني ردك: ${firstName}`
        : "فيه بديل مستني ردك على الطلب",
      channel_id: "osman_ringing_v1",
      // Data-only so the app itself builds the ringing notification with a
      // full-screen intent; a notification payload cannot carry one.
      data_only: true,
      data: {
        type: "substitution",
        order_id: orderId,
        line_id: lineId,
        nudge: "1",
        // The app builds the ringing notification itself from this, and it
        // picks the channel by this name: without it a nudge that arrives
        // while the app is in the background landed on the ordinary chime
        // channel, which never rings and cannot take the screen.
        channel_id: "osman_ringing_v2",
      },
    }),
  }).catch(() => null);

  // The nudge is recorded whatever the push answered: the merchant pressed the
  // button once, and a phone that was offline must not tempt a second tap.
  const answered = push ? await push.json().catch(() => null) : null;
  return json({ ok: true, sent: answered?.sent ?? 0 });
});
