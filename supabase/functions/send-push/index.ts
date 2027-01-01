// send-push — the one place that talks to a push service.
//
// Two of them, since the apps are on AppGallery: Firebase Cloud Messaging for
// every phone with Google services, and Huawei Push Kit for a Huawei phone
// without them. Which one a token belongs to is recorded in device_tokens
// (provider = 'fcm' | 'hms'), because neither service accepts the other's
// token and a row that does not say cannot be sent at all.
//
// Any server-side caller (another edge function, a trigger through pg_net, a
// script) posts here instead of rolling its own FCM code:
//
//   POST /functions/v1/send-push
//   Authorization: Bearer <service role key>          (required; server-only)
//   {
//     "app": "customer" | "merchant" | "delivery",     (required)
//     "user_ids": ["<profile uuid>", ...],             (either this ...)
//     "phones":   ["01099990004", ...],                (... or this)
//     "title": "...", "body": "...",                   (required)
//     "channel_id": "osman_safety_v1",                 (required)
//     "sound": "safety_alert",                         (optional)
//     "data": { "type": "substitution", ... },         (optional, all strings)
//     "notification_id": "<uuid>"                      (optional: also records
//                                                       the push delivery row)
//   }
//
//   200 {
//     "ok": true,
//     "minted": true,                    the Firebase credential produced a token
//     "notification_id": "...",          echoed; the delivery row is written here
//     "sent": 2, "failed": 1,
//     "recipients": [
//       { "user_id": "...", "phone": "01099990004", "tokens": 2,
//         "sent": 1, "failed": 1,
//         "results": [ { "token": "abcd1234", "ok": true,
//                        "message_id": "projects/…/messages/123" },
//                      { "token": "efgh5678", "ok": false, "error": "…" } ] }
//     ]
//   }
//
// The sender never writes the notifications row: the caller owns it and writes
// it in its own transaction. The delivery row is the sender's job: pass
// notification_id and this function records the push channel itself, from the
// answer it just produced. That is the only design that works for a
// fire-and-forget caller: a trigger through pg_net never sees this response,
// so it could not write a truthful row. One row per (notification, channel):
// a retry replaces the row instead of stacking a second one.
//
// Nothing here throws on a bad token: a caller must never lose its own work
// because a phone was offline or a token was stale. A missing credential is
// reported in the body, not as a 500.
//
// Self-contained on purpose: the dashboard editor cannot deploy a function that
// imports the _shared directory, so the helpers it needs live in this file.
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

function b64url(input: string | Uint8Array): string {
  const bytes = typeof input === "string" ? new TextEncoder().encode(input) : input;
  let binary = "";
  for (const b of bytes) binary += String.fromCharCode(b);
  return btoa(binary).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

function pemToPkcs8(pem: string): ArrayBuffer {
  const body = pem
    .replace("-----BEGIN PRIVATE KEY-----", "")
    .replace("-----END PRIVATE KEY-----", "")
    .replace(/\s+/g, "");
  const raw = atob(body);
  const bytes = new Uint8Array(raw.length);
  for (let i = 0; i < raw.length; i++) bytes[i] = raw.charCodeAt(i);
  return bytes.buffer;
}

/**
 * Record the push channel for a notification the caller already wrote.
 *
 * Only runs when the caller passed notification_id. Best-effort by design: a
 * delivery record must never turn a successful send into an error. The upsert
 * key is (notification_id, channel), so a retried send updates its row.
 */
async function recordDelivery(
  admin: ReturnType<typeof adminClient>,
  notificationId: string | undefined,
  app: string,
  payload: Record<string, any>,
): Promise<void> {
  if (!notificationId) return;
  const sent = typeof payload.sent === "number" ? payload.sent : 0;
  const ok = sent > 0;
  const error = ok
    ? null
    : String(payload.error ?? "no_device_tokens").slice(0, 300);
  try {
    const { error: insertError } = await admin
      .from("notification_deliveries")
      .upsert(
        {
          notification_id: notificationId,
          channel: "push",
          status: ok ? "sent" : "failed",
          error,
          attempted_at: new Date().toISOString(),
          detail: { app, ...payload },
        },
        { onConflict: "notification_id,channel" },
      );
    if (insertError) console.log("delivery record failed", insertError.message);
  } catch (err) {
    console.log("delivery record failed", String(err).slice(0, 200));
  }
}

/** OAuth2 access token for FCM from the service-account JSON, or null. */
async function fcmToken(): Promise<{ token: string; projectId: string } | null> {
  // The project secret is FIREBASE_SERVICE_ACCOUNT; FCM_SERVICE_ACCOUNT is kept
  // as a fallback for a deployment that renamed it.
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
    const key = await crypto.subtle.importKey(
      "pkcs8",
      pemToPkcs8(creds.private_key),
      { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
      false,
      ["sign"],
    );
    const signature = await crypto.subtle.sign(
      "RSASSA-PKCS1-v1_5",
      key,
      new TextEncoder().encode(unsigned),
    );
    const assertion = `${unsigned}.${b64url(new Uint8Array(signature))}`;
    const res = await fetch("https://oauth2.googleapis.com/token", {
      method: "POST",
      headers: { "Content-Type": "application/x-www-form-urlencoded" },
      body: new URLSearchParams({
        grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
        assertion,
      }),
    });
    const data = await res.json().catch(() => ({}));
    if (!data.access_token) return null;
    return { token: data.access_token, projectId: creds.project_id };
  } catch (_) {
    return null;
  }
}

/** The AppGallery Connect credentials for one app, or null. */
function huaweiCreds(app: string): {
  appId: string;
  clientId: string;
  secret: string;
} | null {
  // One secret holding every app is the shape this deployment uses:
  //   HUAWEI_APP_CREDENTIALS = {"customer":{"app_id":"…","app_secret":"…"}, …}
  // The per-app variables are kept for a deployment that prefers them.
  const raw = Deno.env.get("HUAWEI_APP_CREDENTIALS");
  if (raw) {
    try {
      const one = JSON.parse(raw)?.[app];
      const secret = one?.app_secret ?? one?.client_secret;
      if (one?.app_id && secret) {
        return {
          appId: String(one.app_id),
          // The send URL takes the app id; the token takes the OAuth client id,
          // which is the same value for an Android app unless AGC says
          // otherwise.
          clientId: String(one.client_id ?? one.app_id),
          secret: String(secret),
        };
      }
    } catch (_) {
      // Not JSON: fall through to the per-app variables.
    }
  }
  const upper = app.toUpperCase();
  const appId = Deno.env.get(`HUAWEI_${upper}_APP_ID`);
  const secret = Deno.env.get(`HUAWEI_${upper}_APP_SECRET`);
  if (!appId || !secret) return null;
  return {
    appId,
    clientId: Deno.env.get(`HUAWEI_${upper}_CLIENT_ID`) ?? appId,
    secret,
  };
}

/** Huawei's OAuth2 access token, or null. One per send, not one per phone. */
async function huaweiToken(creds: {
  appId: string;
  clientId: string;
  secret: string;
}): Promise<string | null> {
  try {
    const res = await fetch("https://oauth-login.cloud.huawei.com/oauth2/v3/token", {
      method: "POST",
      headers: { "Content-Type": "application/x-www-form-urlencoded" },
      body: new URLSearchParams({
        grant_type: "client_credentials",
        client_id: creds.clientId,
        client_secret: creds.secret,
      }),
    });
    const data = await res.json().catch(() => ({}));
    return data.access_token ? String(data.access_token) : null;
  } catch (_) {
    return null;
  }
}

/** 01xxxxxxxxx from anything the app might have stored. */
function normalizePhone(value: unknown): string {
  const digits = String(value ?? "").replace(/\D/g, "");
  if (digits.startsWith("0020")) return "0" + digits.slice(4);
  if (digits.startsWith("20") && digits.length === 12) return "0" + digits.slice(2);
  return digits;
}

/** One message through Huawei Push Kit. Never throws. */
async function huaweiSend(opts: {
  creds: { appId: string; clientId: string; secret: string };
  accessToken: string | null;
  token: string;
  title: string;
  body: string;
  channel_id: string;
  data: Record<string, string>;
  data_only?: boolean;
}): Promise<{ ok: boolean; message_id?: string | null; error?: string }> {
  const accessToken = opts.accessToken ??
    await huaweiToken(opts.creds);
  if (!accessToken) return { ok: false, error: "huawei_token_failed" };
  try {
    // Huawei takes the custom payload as a JSON string, not an object, and it
    // reads the notification channel from the android block. A data-only
    // message is one with no notification block at all, which is how the
    // nudge about a substitution still reaches the app to ring.
    const message: Record<string, unknown> = {
      data: JSON.stringify(opts.data),
      token: [opts.token],
    };
    // Huawei has no equivalent of the full-screen intent a data message lets
    // the app draw, so a nudge that would ring through Firebase is sent here as
    // an ordinary notification on the market's own channel: it still arrives
    // loud, and a tap opens the ringing screen through the data block. The
    // difference is that the app is not pulled in front on its own.
    message.notification = { title: opts.title, body: opts.body };
    message.android = {
      urgency: "HIGH",
      notification: {
        channel_id: opts.channel_id,
        // Open the app on a tap; the data block then says which screen.
        click_action: { type: 1 },
      },
    };
    const res = await fetch(
      `https://push-api.cloud.huawei.com/v1/${opts.creds.appId}/messages:send`,
      {
        method: "POST",
        headers: {
          Authorization: `Bearer ${accessToken}`,
          "Content-Type": "application/json",
        },
        body: JSON.stringify({ validate_only: false, message }),
      },
    );
    const payload = await res.json().catch(() => ({}));
    // Huawei answers 200 with a code of its own: 80000000 is the only success.
    if (res.ok && String(payload?.code ?? "") === "80000000") {
      return { ok: true, message_id: payload?.requestId ?? null };
    }
    return {
      ok: false,
      error: JSON.stringify(payload?.msg ?? payload).slice(0, 200),
    };
  } catch (err) {
    return { ok: false, error: String(err).slice(0, 200) };
  }
}

interface PushRequest {
  app: string;
  phones: string[];
  userIds: string[];
  title: string;
  body: string;
  channel_id: string;
  data_only?: boolean;
  sound?: string;
  data: Record<string, string>;
  notification_id?: string;
}

function parseRequest(raw: any): PushRequest | { error: string } {
  const list = (value: any): string[] =>
    (Array.isArray(value) ? value : value == null ? [] : [value])
      .map((v: any) => String(v ?? "").trim())
      .filter((v: string) => v.length > 0);

  const phones = list(raw?.phones).map(normalizePhone).filter((p) => p.length >= 10);
  const userIds = list(raw?.user_ids);
  const app = String(raw?.app ?? "").trim();
  const title = String(raw?.title ?? "").trim();
  const body = String(raw?.body ?? "").trim();
  const channel_id = String(raw?.channel_id ?? "").trim();
  if (!phones.length && !userIds.length) {
    return { error: "user_ids أو phones مطلوبة" };
  }
  if (!["customer", "merchant", "delivery"].includes(app)) {
    return { error: "app لازم تكون customer أو merchant أو delivery" };
  }
  if (!title || !body) return { error: "title و body مطلوبين" };
  if (!channel_id) return { error: "channel_id مطلوب" };
  const data: Record<string, string> = {};
  for (const [k, v] of Object.entries(raw?.data ?? {})) {
    if (v != null) data[k] = String(v);
  }
  return {
    app,
    phones: [...new Set(phones)],
    userIds: [...new Set(userIds)],
    title,
    body,
    channel_id,
    // Carried through as a strict boolean. Without this the field never left
    // parseRequest, so every send took the ordinary notification path.
    data_only: raw?.data_only === true || raw?.data_only === "true",
    sound: raw?.sound ? String(raw.sound) : undefined,
    data,
    notification_id: raw?.notification_id ? String(raw.notification_id) : undefined,
  };
}

interface Recipient {
  user_id: string | null;
  phone: string;
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ ok: false, error: "method_not_allowed" }, 405);

  // Server-only: the caller must present a key that actually grants admin
  // access. Comparing against SUPABASE_SERVICE_ROLE_KEY alone is brittle (a
  // project can hold both a legacy JWT and a new sb_secret_ key), so the key is
  // proved with one privileged call instead.
  const presented = (req.headers.get("Authorization") ?? "").replace(/^Bearer\s+/i, "");
  if (!presented) return json({ ok: false, error: "unauthorized" }, 401);
  try {
    const probe = createClient(
      Deno.env.get("SUPABASE_URL")!,
      presented,
      { auth: { persistSession: false, autoRefreshToken: false } },
    );
    const { error: probeError } = await probe.auth.admin.listUsers({
      page: 1,
      perPage: 1,
    });
    if (probeError) return json({ ok: false, error: "unauthorized" }, 401);
  } catch (_) {
    return json({ ok: false, error: "unauthorized" }, 401);
  }

  const raw = await req.json().catch(() => ({}));
  const parsed = parseRequest(raw);
  if ("error" in parsed) return json({ ok: false, error: parsed.error }, 400);
  const { app, title, body, channel_id, sound, data, data_only } = parsed;

  const admin = adminClient();

  // Every exit below goes through here, so a caller that passed notification_id
  // gets its delivery row whatever the outcome, written from the same body the
  // caller (or nobody, in the trigger case) would have seen.
  const finish = async (payload: Record<string, any>, status = 200) => {
    await recordDelivery(admin, parsed.notification_id, app, payload);
    return json(payload, status);
  };

  // Recipients: a user_id is resolved to its profile phone, because that is what
  // device_tokens is keyed by. Explicit phones are accepted for triggers and
  // scripts that already hold one.
  const recipients: Recipient[] = parsed.phones.map((phone) => ({
    user_id: null,
    phone,
  }));
  if (parsed.userIds.length) {
    const { data: profiles, error: profileError } = await admin
      .from("profiles")
      .select("id, phone")
      .in("id", parsed.userIds);
    if (profileError) {
      return await finish({ ok: false, error: profileError.message, minted: false }, 400);
    }
    for (const profile of profiles ?? []) {
      const phone = normalizePhone((profile as any).phone);
      if (phone.length >= 10) {
        recipients.push({ user_id: (profile as any).id, phone });
      }
    }
  }
  if (!recipients.length) {
    return await finish({
      ok: true,
      minted: false,
      error: "no recipient phone resolved",
      sent: 0,
      failed: 0,
      recipients: [],
      notification_id: parsed.notification_id,
    });
  }

  const phones = [...new Set(recipients.map((r) => r.phone))];
  const { data: devices, error: tokenError } = await admin
    .from("device_tokens")
    .select("token, phone, app, provider")
    .in("phone", phones)
    .eq("app", app);
  if (tokenError) {
    return await finish({ ok: false, error: tokenError.message, minted: false, tokens: 0 }, 400);
  }

  interface DeviceToken {
    token: string;
    provider: string;
  }
  const tokensByPhone = new Map<string, DeviceToken[]>();
  for (const device of devices ?? []) {
    const phone = normalizePhone((device as any).phone);
    const token = (device as any).token;
    if (!token) continue;
    const bucket = tokensByPhone.get(phone) ?? [];
    bucket.push({
      token: String(token),
      provider: (device as any).provider === "hms" ? "hms" : "fcm",
    });
    tokensByPhone.set(phone, bucket);
  }

  const allTokens = [...tokensByPhone.values()].flat();
  const needsFcm = allTokens.length === 0 ||
    allTokens.some((d) => d.provider === "fcm");
  const needsHms = allTokens.some((d) => d.provider === "hms");

  // Mint even with no tokens, so a caller can tell "no device registered" apart
  // from "the credential is broken". A send whose phones are all Huawei needs
  // no Firebase credential at all, and minting one would report a failure that
  // has nothing to do with the send.
  const auth = needsFcm ? await fcmToken() : null;
  const hmsCreds = needsHms ? huaweiCreds(app) : null;
  if (needsHms && !hmsCreds) {
    return await finish({
      ok: false,
      error: "Huawei credential missing for this app",
      minted: false,
      tokens: allTokens.length,
      sent: 0,
      failed: 0,
      recipients: [],
      notification_id: parsed.notification_id,
    });
  }
  const hmsAuth = hmsCreds ? await huaweiToken(hmsCreds) : null;
  if (needsFcm && !auth) {
    return await finish({
      ok: false,
      error: "Firebase credential missing or rejected",
      minted: false,
      tokens: 0,
      sent: 0,
      failed: 0,
      recipients: [],
      notification_id: parsed.notification_id,
    });
  }

  const results: any[] = [];
  let sent = 0;
  let failed = 0;

  for (const recipient of recipients) {
    const devices = tokensByPhone.get(recipient.phone) ?? [];
    const perToken: any[] = [];
    for (const device of devices) {
      const token = device.token;
      // A Huawei phone is sent to through Huawei. Sending its token to Google
      // is refused, and sending a Firebase token to Huawei is refused too, so
      // the row's own provider decides and nothing is guessed.
      if (device.provider === "hms") {
        const answer = await huaweiSend({
          creds: hmsCreds!,
          accessToken: hmsAuth,
          token,
          title,
          body,
          channel_id,
          data,
          data_only,
        });
        if (answer.ok) {
          sent++;
          perToken.push({
            token: token.slice(0, 8),
            provider: "hms",
            ok: true,
            message_id: answer.message_id ?? null,
          });
        } else {
          failed++;
          perToken.push({
            token: token.slice(0, 8),
            provider: "hms",
            ok: false,
            error: String(answer.error ?? "").slice(0, 200),
          });
        }
        continue;
      }
      try {
        const res = await fetch(
          `https://fcm.googleapis.com/v1/projects/${auth!.projectId}/messages:send`,
          {
            method: "POST",
            headers: {
              Authorization: `Bearer ${auth!.token}`,
              "Content-Type": "application/json",
            },
            body: JSON.stringify({
              message: {
                token,
                // A data-only message is delivered to the app itself even in
                // the background, which is the only way it can build a
                // full-screen intent notification: FCM cannot draw one from a
                // notification payload. That is Android only. iOS has no such
                // thing, so it gets an ordinary alert through the apns block
                // instead of silence.
                ...(data_only
                  ? {
                    apns: {
                      payload: {
                        aps: {
                          alert: { title, body },
                          sound: "default",
                          "interruption-level": "time-sensitive",
                        },
                      },
                    },
                  }
                  : { notification: { title, body } }),
                data,
                android: data_only
                  ? { priority: "high" as const }
                  : {
                    priority: "high" as const,
                    notification: {
                      channel_id,
                      ...(sound ? { sound } : {}),
                    },
                  },
              },
            }),
          },
        );
        const payload = await res.json().catch(() => ({}));
        if (res.ok) {
          sent++;
          perToken.push({
            token: token.slice(0, 8),
            provider: "fcm",
            ok: true,
            message_id: payload?.name ?? null,
          });
        } else {
          failed++;
          perToken.push({
            token: token.slice(0, 8),
            provider: "fcm",
            ok: false,
            error: JSON.stringify(payload?.error ?? payload).slice(0, 200),
          });
        }
      } catch (err) {
        // One bad token must never stop the rest, and never bubble up.
        failed++;
        perToken.push({
          token: token.slice(0, 8),
          provider: "fcm",
          ok: false,
          error: String(err).slice(0, 200),
        });
      }
    }
    results.push({
      user_id: recipient.user_id,
      phone: recipient.phone,
      tokens: devices.length,
      sent: perToken.filter((t) => t.ok).length,
      failed: perToken.filter((t) => !t.ok).length,
      results: perToken,
    });
  }

  return await finish({
    ok: true,
    minted: true,
    app,
    channel_id,
    notification_id: parsed.notification_id,
    sent,
    failed,
    recipients: results,
  });
});
