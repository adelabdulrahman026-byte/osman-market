// send-whatsapp — one narrow door to WhatsApp Pilot for the market apps.
//
// It exists so the merchant app can send the substitute-confirmation message
// through the same WhatsApp line the OTP already uses, without either app
// holding the token and without opening a general-purpose messaging endpoint.
//
// Request : POST { "phone": "01012345678", "text": "..." }
// Response: { "sent": true }  or  { "error": "..." }
//
// Secrets (same ones whatsapp-otp already uses):
//   WHATSAPP_PILOT_TOKEN      — required
//   WHATSAPP_PILOT_BASE_URL   — default https://api.whatsapppilot.com
//   WHATSAPP_PILOT_SEND_PATH  — default /v1/messages/send
//
// Two limits on purpose: only a phone number and a text are accepted, so this
// cannot be turned into a broadcast tool, and the text length is capped. It
// also refuses to run without the shared secret below, so only our own apps
// can call it.
import { corsHeaders, json, toWhatsApp } from "../_shared/utils.ts";

const MAX_TEXT = 900;

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  // Caller must present the shared app secret. Set APP_SHARED_SECRET in the
  // function secrets; the apps send it in the x-app-secret header.
  const shared = Deno.env.get("APP_SHARED_SECRET");
  if (!shared || req.headers.get("x-app-secret") !== shared) {
    return json({ error: "unauthorized" }, 401);
  }

  let body: { phone?: string; text?: string };
  try {
    body = await req.json();
  } catch {
    return json({ error: "invalid_json" }, 400);
  }

  const phone = (body.phone ?? "").replace(/\D/g, "");
  const text = (body.text ?? "").trim();
  if (!/^01[0125][0-9]{8}$/.test(phone)) {
    return json({ error: "رقم موبايل مصري غير صحيح" }, 400);
  }
  if (text.isEmpty) return json({ error: "الرسالة فاضية" }, 400);
  if (text.length > MAX_TEXT) {
    return json({ error: `الرسالة أطول من ${MAX_TEXT} حرف` }, 400);
  }

  const baseUrl = Deno.env.get("WHATSAPP_PILOT_BASE_URL") ??
    "https://api.whatsapppilot.com";
  const sendPath = Deno.env.get("WHATSAPP_PILOT_SEND_PATH") ?? "/v1/messages/send";
  const token = Deno.env.get("WHATSAPP_PILOT_TOKEN");
  if (!token) return json({ error: "whatsapp_not_configured" }, 500);

  try {
    const res = await fetch(`${baseUrl}${sendPath}`, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${token}`,
      },
      body: JSON.stringify({
        to: toWhatsApp(phone),
        type: "text",
        message: text,
      }),
    });
    if (!res.ok) {
      const detail = await res.text();
      console.error("WhatsApp Pilot error", res.status, detail);
      return json({ error: "send_failed", status: res.status }, 502);
    }
  } catch (err) {
    console.error("WhatsApp Pilot unreachable", err);
    return json({ error: "whatsapp_unreachable" }, 502);
  }

  return json({ sent: true });
});
