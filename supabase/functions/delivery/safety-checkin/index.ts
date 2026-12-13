// delivery/safety-checkin — the driver answered a safety check-in, or never did.
//
// Writes the event on the order (order_safety_events), so the market can see it
// on the order later, tells the merchant accounts in-app, and pushes to their
// phones when FCM is configured. Push failures never fail the call: the record
// is the durable part.
//
// Request : { "order_id": "...", "trigger": "impact"|"stationary",
//             "outcome": "no_answer"|"accident_ok"|"emergency_call",
//             "occurred_at": "<iso>", "lat": 31.2, "lng": 29.9 }
// Response: { "ok": true, "event_id": "...", "notified": 1, "pushed": 1 }
// Self-contained on purpose: this file is deployed from the dashboard editor,
// which cannot resolve a relative import. Keeping the shared helpers inline is
// what makes the deployed body byte-identical to this file, so it can never
// drift from the repo the way the substitution functions did.
import { createClient } from "npm:@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

function adminClient() {
  return createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    { auth: { persistSession: false } },
  );
}

async function getUser(req: Request) {
  const user = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_ANON_KEY")!,
    {
      global: {
        headers: { Authorization: req.headers.get("Authorization") ?? "" },
      },
      auth: { persistSession: false },
    },
  );
  const { data: auth } = await user.auth.getUser();
  return auth?.user ?? null;
}

async function requireDriver(
  req: Request,
): Promise<{ user: any; error?: undefined } | { user?: undefined; error: Response }> {
  const user = await getUser(req);
  if (!user) return { error: json({ ok: false, error: "unauthorized" }, 401) };
  const admin = adminClient();
  const { data: profile } = await admin
    .from("profiles")
    .select("role")
    .eq("id", user.id)
    .maybeSingle();
  if (profile?.role !== "driver") {
    return { error: json({ ok: false, error: "مش حساب كابتن توصيل" }, 403) };
  }
  return { user };
}

const TRIGGERS = ["impact", "stationary"];
const OUTCOMES = ["no_answer", "accident_ok", "emergency_call"];

const OUTCOME_TEXT: Record<string, string> = {
  no_answer: "مفيش رد من الكابتن على تنبيه السلامة لمدة دقيقتين",
  accident_ok: "الكابتن قال إنه تعرّض لحادث وهو بخير",
  emergency_call: "الكابتن طلب الاتصال بالطوارئ",
};

const TRIGGER_TEXT: Record<string, string> = {
  impact: "ارتطام أو فرملة قوية",
  stationary: "مفيش حركة أكتر من ٥ دقايق",
};

/**
 * Hand the push to send-push, the one place that talks to FCM. Best effort by
 * design: a push that fails must never cost the caller its record, so this
 * returns the number sent and swallows everything else.
 */
async function sendPush(payload: {
  app: string;
  phones: string[];
  title: string;
  body: string;
  channel_id: string;
  data?: Record<string, string>;
  notification_id?: string;
}): Promise<number> {
  try {
    const res = await fetch(
      `${Deno.env.get("SUPABASE_URL")}/functions/v1/send-push`,
      {
        method: "POST",
        headers: {
          Authorization: `Bearer ${Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")}`,
          "Content-Type": "application/json",
        },
        body: JSON.stringify(payload),
      },
    );
    const data = await res.json().catch(() => ({}));
    return typeof data.sent === "number" ? data.sent : 0;
  } catch (_) {
    return 0;
  }
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const guard = await requireDriver(req);
  if (guard.error) return guard.error;

  const body = await req.json().catch(() => ({}));
  const orderId = (body.order_id ?? "").toString();
  const trigger = (body.trigger ?? "").toString();
  const outcome = (body.outcome ?? "").toString();
  if (!orderId) return json({ ok: false, error: "order_id مطلوب" }, 400);
  if (!TRIGGERS.includes(trigger)) {
    return json({ ok: false, error: "trigger غير معروف" }, 400);
  }
  if (!OUTCOMES.includes(outcome)) {
    return json({ ok: false, error: "outcome غير معروف" }, 400);
  }

  const admin = adminClient();
  const { data: order, error: orderError } = await admin
    .from("orders")
    .select("id, code, status, driver_id, dispatched_at, user_id")
    .eq("id", orderId)
    .eq("driver_id", guard.user.id)
    .maybeSingle();
  if (orderError) return json({ ok: false, error: orderError.message }, 400);
  if (!order || !order.dispatched_at) {
    return json({ ok: false, error: "الطلب مش عندك أو لسه ما خرجش" }, 409);
  }
  if (order.status !== "onTheWay" && order.status !== "delivered") {
    return json({ ok: false, error: "الطلب مش في توصيل" }, 409);
  }

  const occurredAt = body.occurred_at
    ? new Date(body.occurred_at.toString())
    : new Date();
  const lat = typeof body.lat === "number" && Math.abs(body.lat) <= 90 ? body.lat : null;
  const lng = typeof body.lng === "number" && Math.abs(body.lng) <= 180 ? body.lng : null;

  const occurredIso = Number.isNaN(occurredAt.getTime())
    ? new Date().toISOString()
    : occurredAt.toISOString();

  // Idempotent on (order, when, what): a retry after a failed notification must
  // not leave a second row on the order.
  const { data: existing } = await admin
    .from("order_safety_events")
    .select("id, notified_at")
    .eq("order_id", orderId)
    .eq("occurred_at", occurredIso)
    .eq("outcome", outcome)
    .maybeSingle();

  let eventId = existing?.id as string | undefined;
  if (!eventId) {
    const { data: event, error: insertError } = await admin
      .from("order_safety_events")
      .insert({
        order_id: orderId,
        driver_id: guard.user.id,
        trigger,
        outcome,
        lat,
        lng,
        occurred_at: occurredIso,
      })
      .select("id")
      .maybeSingle();
    if (insertError) {
      return json({ ok: false, recorded: false, error: insertError.message }, 400);
    }
    eventId = event?.id as string | undefined;
  }

  // The market hears about every check-in that reports a problem, and about
  // the one nobody answered. "لم يحدث شيء" stays with the driver.
  if (outcome === "nothing_happened") {
    return json({
      ok: false,
      recorded: Boolean(eventId),
      notified: 0,
      pushed: 0,
      event_id: eventId ?? null,
    });
  }

  const title = outcome === "no_answer"
    ? `تنبيه سلامة — طلب ${order.code}`
    : `سلامة الكابتن — طلب ${order.code}`;
  const text = `${OUTCOME_TEXT[outcome] ?? "تنبيه سلامة"} (${TRIGGER_TEXT[trigger]})`;

  const { data: merchants } = await admin
    .from("profiles")
    .select("id, phone")
    .eq("role", "merchant");

  let notified = 0;
  for (const merchant of merchants ?? []) {
    const { error } = await admin.from("notifications").insert({
      user_id: merchant.id,
      title,
      body: text,
      kind: "system",
      order_id: orderId,
    });
    if (!error) notified++;
  }

  let pushed = 0;
  try {
    const phones = (merchants ?? [])
      .map((m: any) => m.phone)
      .filter((p: any) => typeof p === "string" && p.length > 0);
    if (phones.length) {
      pushed = await sendPush({
        app: "merchant",
        phones,
        title,
        body: text,
        // The merchant app's siren channel: res/raw/safety_alert. Naming a
        // channel the app never created would fall back to the default sound.
        channel_id: "osman_safety_v1",
        data: { type: "safety", order_id: orderId },
      });
    }
  } catch (_) {
    /* Push is best-effort; the record and the in-app rows already landed. */
  }

  if (notified > 0 && eventId) {
    await admin
      .from("order_safety_events")
      .update({ notified_at: new Date().toISOString() })
      .eq("id", eventId);
  }
  if (pushed > 0 && eventId) {
    await admin
      .from("order_safety_events")
      .update({ pushed_at: new Date().toISOString() })
      .eq("id", eventId);
  }

  // ok means a recipient actually got it. A record that landed while nobody
  // was told is reported as recorded-but-not-notified, so the app can say so.
  return json({
    ok: notified > 0,
    recorded: Boolean(eventId),
    event_id: eventId ?? null,
    notified,
    pushed,
  });
});
