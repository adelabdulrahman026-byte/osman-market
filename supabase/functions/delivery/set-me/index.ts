// delivery/set-me — mark the signed-in user as a delivery driver.
//
// Request : { "name": "الاسم", "invite_code": "..." }
// Response: { "ok": true }
//
// Auth: the caller must be signed in. Only THEIR OWN profile is promoted. If
// the DELIVERY_INVITE_CODE secret is set, the request must carry it.
import { adminClient, corsHeaders, getUser, json } from "../../_shared/utils.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const body = await req.json().catch(() => ({}));

  const user = await getUser(req);
  if (!user) return json({ ok: false, error: "unauthorized" }, 401);

  const inviteSecret = Deno.env.get("DELIVERY_INVITE_CODE");
  if (!inviteSecret) return json({ok:false,error:"Staff accounts must be provisioned by the merchant"},403);
  if ((body.invite_code ?? "") !== inviteSecret) {
    return json({ ok: false, error: "كود الدعوة غلط" }, 403);
  }

  const admin = adminClient();
  const { data: existing } = await admin
    .from("profiles")
    .select("id")
    .eq("id", user.id)
    .maybeSingle();

  if (!existing) {
    const phone = (user.phone ?? user.user_metadata?.phone ?? "").toString();
    const { error } = await admin.from("profiles").insert({
      id: user.id,
      phone,
      name: (body.name ?? user.user_metadata?.name ?? "").toString(),
      role: "driver",
    });
    if (error) return json({ ok: false, error: error.message }, 400);
    return json({ ok: true });
  }

  const { error } = await admin
    .from("profiles")
    .update({
      role: "driver",
      ...(body.name ? { name: body.name } : {}),
    })
    .eq("id", user.id);

  if (error) return json({ ok: false, error: error.message }, 400);
  return json({ ok: true });
});
