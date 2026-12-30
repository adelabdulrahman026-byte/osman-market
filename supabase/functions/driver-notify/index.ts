// Tells a captain the store's decision, the moment the store makes it.
//
// The merchant app has just written the decision with
// merchant_set_driver_status; this function only delivers the news. It is
// called by the merchant app with the merchant's own token, checks that the
// caller really is a merchant, and then asks send-push to talk to the phone.
//
// Nothing here decides anything: the status it announces is read back from the
// profile row, never taken from the request. A caller cannot announce an
// approval that did not happen.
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

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ ok: false, error: "method_not_allowed" }, 405);

  const url = Deno.env.get("SUPABASE_URL")!;
  const service = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
  const auth = req.headers.get("Authorization") ?? "";
  if (!auth.toLowerCase().startsWith("bearer ")) {
    return json({ ok: false, error: "unauthorized" }, 401);
  }

  // Who is asking: the caller's own token, resolved against the profiles table.
  const asCaller = createClient(url, Deno.env.get("SUPABASE_ANON_KEY")!, {
    global: { headers: { Authorization: auth } },
    auth: { persistSession: false },
  });
  const { data: userData } = await asCaller.auth.getUser();
  const callerId = userData?.user?.id;
  if (!callerId) return json({ ok: false, error: "unauthorized" }, 401);

  const admin = createClient(url, service, { auth: { persistSession: false } });
  const { data: caller } = await admin
    .from("profiles")
    .select("role")
    .eq("id", callerId)
    .maybeSingle();
  if (caller?.role !== "merchant") {
    return json({ ok: false, error: "not_merchant" }, 403);
  }

  let body: Record<string, unknown> = {};
  try {
    body = await req.json();
  } catch (_) {
    return json({ ok: false, error: "invalid_json" }, 400);
  }
  const driverId = String(body.driver_id ?? "");
  if (!/^[0-9a-f-]{36}$/i.test(driverId)) {
    return json({ ok: false, error: "bad_driver" }, 400);
  }

  const { data: driver } = await admin
    .from("profiles")
    .select("id, name, driver_account_state, driver_account_state_reason")
    .eq("id", driverId)
    .maybeSingle();
  if (!driver) return json({ ok: false, error: "driver_not_found" }, 404);

  const state = String(driver.driver_account_state ?? "");
  if (state !== "approved" && state !== "rejected") {
    // Pending is not news; nothing is sent for it.
    return json({ ok: true, sent: false, reason: "no_decision" });
  }

  const reason = String(driver.driver_account_state_reason ?? "").trim();
  const title = state === "approved" ? "حسابك اتفعّل" : "حسابك اترفض";
  const text = state === "approved"
    ? "التاجر اعتمد حسابك. افتح التطبيق وابدأ تستلم طلبات."
    : (reason.isEmpty
      ? "التاجر رفض اعتماد حسابك. راجع بياناتك وورقك."
      : `التاجر رفض اعتماد حسابك: ${reason}`);

  const response = await fetch(`${url}/functions/v1/send-push`, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: `Bearer ${service}`,
    },
    body: JSON.stringify({
      app: "delivery",
      user_ids: [driverId],
      title,
      body: text,
      channel_id: "osman_updates",
      data: {
        type: state === "approved" ? "driver_approved" : "driver_rejected",
        status: state,
      },
    }),
  });
  const sent = await response.json().catch(() => ({}));
  return json({ ok: true, sent: true, push: sent });
});
