// whatsapp-otp — sends a 4-digit OTP to the customer's WhatsApp via
// WhatsApp Pilot. The token lives ONLY here (server secret), never in the app.
//
// Request : { "phone": "01012345678", "name": "عثمان محمد", "channel": "whatsapp" }
// Response: { "sent": true, "expires_in": 120 }
//
// Secrets:
//   WHATSAPP_PILOT_TOKEN   — your WhatsApp Pilot API token
//   WHATSAPP_PILOT_BASE_URL— default https://api.whatsapppilot.com
//   WHATSAPP_PILOT_SEND_PATH — default /v1/messages/send (adapt to your plan)
//   OTP_DEMO_MODE          — "true" returns debug_code for local testing only
import { adminClient, corsHeaders, json, sha256, toWhatsApp } from "../_shared/utils.ts";

const TTL_SECONDS = 120;

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  let body: { phone?: string; name?: string };
  try {
    body = await req.json();
  } catch {
    return json({ error: "invalid_json" }, 400);
  }

  const phone = (body.phone ?? "").replace(/\D/g, "");
  const name = (body.name ?? "").trim();
  if (!/^01[0125][0-9]{8}$/.test(phone)) {
    return json({ error: "رقم موبايل مصري غير صحيح" }, 400);
  }

  const admin = adminClient();

  // Simple rate limit: max 3 codes per phone per 10 minutes.
  const since = new Date(Date.now() - 10 * 60 * 1000).toISOString();
  const { count } = await admin
    .from("otp_challenges")
    .select("id", { count: "exact", head: true })
    .eq("phone", phone)
    .gte("created_at", since);
  if ((count ?? 0) >= 3) {
    return json({ error: "استنى دقيقة وجرّب تاني" }, 429);
  }

  const code = String(Math.floor(1000 + Math.random() * 9000));
  const { error: insertError } = await admin.from("otp_challenges").insert({
    phone,
    name,
    code_hash: await sha256(`osman_market:${phone}:${code}`),
    expires_at: new Date(Date.now() + TTL_SECONDS * 1000).toISOString(),
  });
  if (insertError) return json({ error: "تعذر إنشاء الكود" }, 500);

  // ── Deliver through WhatsApp Pilot ────────────────────────────────────────
  const baseUrl = Deno.env.get("WHATSAPP_PILOT_BASE_URL") ??
    "https://api.whatsapppilot.com";
  const sendPath = Deno.env.get("WHATSAPP_PILOT_SEND_PATH") ?? "/v1/messages/send";
  const token = Deno.env.get("WHATSAPP_PILOT_TOKEN");

  let delivered = false;
  if (token) {
    try {
      const res = await fetch(`${baseUrl}${sendPath}`, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          Authorization: `Bearer ${token}`,
        },
        body: JSON.stringify({
          // Adapt these field names to your WhatsApp Pilot plan/template.
          to: toWhatsApp(phone),
          type: "text",
          message:
            `كود تأكيد عثمان ماركت: ${code}\nصالح لمدة دقيقتين. متشاركهوش مع حد.`,
        }),
      });
      delivered = res.ok;
      if (!res.ok) console.error("WhatsApp Pilot error", res.status, await res.text());
    } catch (err) {
      console.error("WhatsApp Pilot unreachable", err);
    }
  }

  const demo = Deno.env.get("OTP_DEMO_MODE") === "true";
  if (!delivered && !demo) {
    return json({ error: "مقدرناش نبعت الكود على واتساب. جرّب تاني." }, 502);
  }

  return json({
    sent: true,
    expires_in: TTL_SECONDS,
    ...(demo ? { debug_code: code } : {}),
  });
});
