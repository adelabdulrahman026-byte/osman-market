// merchant/set-me — mark the signed-in user as the merchant for the market.
//
// Request : { "merchant_code": "M-001", "name": "الاسم", "invite_code": "..." }
// Response: { "ok": true }
//
// Auth: the caller must be signed in (OTP session). Only THEIR OWN profile is
// promoted — never another phone. If the MERCHANT_INVITE_CODE secret is set,
// the request must carry the matching invite_code so random users cannot
// self-promote.
import { adminClient, corsHeaders, getUser, json } from "../../_shared/utils.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const body = await req.json().catch(() => ({}));

  const user = await getUser(req);
  if (!user) return json({ ok: false, error: "unauthorized" }, 401);

  const inviteSecret = Deno.env.get("MERCHANT_INVITE_CODE");
  if (!inviteSecret) return json({ok:false,error:"Staff accounts must be provisioned by the administrator"},403);
  if (inviteSecret) {
    if ((body.invite_code ?? "") !== inviteSecret) {
      return json({ ok: false, error: "كود الدعوة غلط" }, 403);
    }
  }

  const code = (body.merchant_code ?? "").trim().toUpperCase() ||
    `M-${user.id.slice(0, 8).toUpperCase()}`;

  const admin = adminClient();
  const { data: existing } = await admin
    .from("profiles")
    .select("id")
    .eq("id", user.id)
    .maybeSingle();

  if (!existing) {
    // The on-auth-user-created trigger normally creates the profile; if it
    // failed we create it here so the merchant is not locked out.
    const phone = (user.phone ?? user.user_metadata?.phone ?? "").toString();
    const { error } = await admin.from("profiles").insert({
      id: user.id,
      phone,
      name: (body.name ?? user.user_metadata?.name ?? "").toString(),
      role: "merchant",
      merchant_code: code,
    });
    if (error) return json({ ok: false, error: error.message }, 400);
    return json({ ok: true, merchant_code: code });
  }

  const { error } = await admin
    .from("profiles")
    .update({
      role: "merchant",
      merchant_code: code,
      ...(body.name ? { name: body.name } : {}),
    })
    .eq("id", user.id);

  if (error) return json({ ok: false, error: error.message }, 400);
  return json({ ok: true, merchant_code: code });
});
