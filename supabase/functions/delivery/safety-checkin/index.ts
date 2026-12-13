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

function b64url(input: string | Uint8Array): string {
  const text = typeof input === "string"
    ? input
    : String.fromCharCode(...input);
  return btoa(text).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

/** OAuth2 access token for FCM from the service-account JSON, or null. */
async function fcmToken(): Promise<{ token: string; projectId: string } | null> {
  // The project secret is FIREBASE_SERVICE_ACCOUNT; FCM_SERVICE_ACCOUNT is kept
  // as a fallback for a deployment that renamed it. Reading only the second name
  // silently skipped every push.
  const raw = Deno.env.get("FCM_SERVICE_ACCOUNT") ??
    Deno.env.get("FIREBASE_SERVICE_ACCOUNT");
  if (!raw) return null;
  try {
    const creds = JSON.parse(raw);
    const now = Math.floor(Date.now() / 1000);
    const unsigned = `${b64url(JSON.stringify({ alg: "RS256", typ: "JWT" }))}.${
      b64url(JSON.stringify({
        iss: creds.client_email,
        scope: "https://www.googleapis.com/auth/firebase.messaging",
        aud: "https://oauth2.googleapis.com/token",
        iat: now,
        exp: now + 3600,
      }))
    }`;
    const pem = (creds.private_key as string)
      .replace("-----BEGIN PRIVATE KEY-----", "")
      .replace("-----END PRIVATE KEY-----", "")
      .replace(/\s+/g, "");
    const der = Uint8Array.from(atob(pem), (c) => c.charCodeAt(0));
    const key = await crypto.subtle.importKey(
      "pkcs8",
      der,
      { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
      false,
      ["sign"],
    );
    const signature = new Uint8Array(
      await crypto.subtle.sign(
        "RSASSA-PKCS1-v1_5",
        key,
        new TextEncoder().encode(unsigned),
      ),
    );
    const assertion = `${unsigned}.${b64url(signature)}`;
    const response = await fetch("https://oauth2.googleapis.com/token", {
      method: "POST",
      headers: { "Content-Type": "application/x-www-form-urlencoded" },
      body: new URLSearchParams({
        grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
        assertion,
      }),
    });
    const data = await response.json();
    if (!data.access_token) return null;
    return { token: data.access_token, projectId: creds.project_id };
  } catch (_) {
    return null;
  }
}

async function pushToMerchants(
  tokens: string[],
  title: string,
  body: string,
  orderId: string,
): Promise<number> {
  if (!tokens.length) return 0;
  const auth = await fcmToken();
  if (!auth) return 0;
  let sent = 0;
  for (const token of tokens) {
    try {
      const response = await fetch(
        `https://fcm.googleapis.com/v1/projects/${auth.projectId}/messages:send`,
        {
          method: "POST",
          headers: {
            Authorization: `Bearer ${auth.token}`,
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            message: {
              token,
              notification: { title, body },
              data: { order_id: orderId, kind: "safety" },
              android: {
                priority: "high",
                notification: { channel_id: "osman_alerts", sound: "alert_loop" },
              },
            },
          }),
        },
      );
      if (response.ok) sent++;
    } catch (_) {
      /* One bad token must not stop the rest. */
    }
  }
  return sent;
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
      const { data: devices } = await admin
        .from("device_tokens")
        .select("token")
        .in("phone", phones)
        .eq("app", "merchant");
      pushed = await pushToMerchants(
        (devices ?? []).map((d: any) => d.token).filter(Boolean),
        title,
        text,
        orderId,
      );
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
