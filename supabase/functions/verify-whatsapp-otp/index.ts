// verify-whatsapp-otp — checks the code, creates/loads the Supabase user and
// returns a real session (access_token + refresh_token) that the app feeds
// into supabase.auth.setSession().
//
// Request : { "phone": "01012345678", "code": "1234", "name": "عثمان محمد" }
// Response: { "verified": true, "access_token": "...", "refresh_token": "..." }
import { adminClient, corsHeaders, json, sha256 } from "../_shared/utils.ts";

const MAX_ATTEMPTS = 5;

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  // Retired: this route mints a passwordless session. It stays off unless the owner sets
  // LEGACY_OTP_LOGIN_UNTIL (ISO date) for a bounded migration window for old apps.
  const until = Date.parse(Deno.env.get("LEGACY_OTP_LOGIN_UNTIL") ?? "");
  if (!Number.isFinite(until) || Date.now() > until) {
    return json({ verified: false, error: "حدّث التطبيق لآخر نسخة وادخل بالرقم وكلمة المرور" }, 410);
  }

  let body: { phone?: string; code?: string; name?: string };
  try {
    body = await req.json();
  } catch {
    return json({ error: "invalid_json" }, 400);
  }

  const phone = (body.phone ?? "").replace(/\D/g, "");
  const code = (body.code ?? "").trim();
  const name = (body.name ?? "").trim();
  if (!phone || !/^\d{4}$/.test(code)) {
    return json({ verified: false, error: "اكتب الكود المكوّن من ٤ أرقام" }, 400);
  }

  const admin = adminClient();

  const { data: challenge } = await admin
    .from("otp_challenges")
    .select("*")
    .eq("phone", phone)
    .eq("consumed", false)
    .order("created_at", { ascending: false })
    .limit(1)
    .maybeSingle();

  if (!challenge) {
    return json({ verified: false, error: "اطلب كود جديد الأول" }, 400);
  }
  if (new Date(challenge.expires_at).getTime() < Date.now()) {
    return json({ verified: false, error: "الكود انتهى، اطلب كود جديد" }, 400);
  }
  if (challenge.attempts >= MAX_ATTEMPTS) {
    return json({ verified: false, error: "محاولات كتير، اطلب كود جديد" }, 429);
  }

  const expected = await sha256(`osman_market:${phone}:${code}`);
  if (expected !== challenge.code_hash) {
    await admin
      .from("otp_challenges")
      .update({ attempts: challenge.attempts + 1 })
      .eq("id", challenge.id);
    return json({ verified: false, error: "الكود غلط، جرّب تاني" }, 400);
  }

  await admin.from("otp_challenges").update({ consumed: true }).eq("id", challenge.id);

  // ── Find or create the auth user ──────────────────────────────────────────
  // Phone-only users get a deterministic internal email so we can mint a
  // session with generateLink + verifyOtp.
  const internalEmail = `${phone}@otp.osmanmarket.app`;
  let userId: string | null = null;

  const { data: profile } = await admin
    .from("profiles")
    .select("id,role")
    .eq("phone", phone)
    .maybeSingle();
  if (profile) {
    if (profile.role !== "customer") {
      return json({ verified: false, error: "تعذر فتح الجلسة" }, 403);
    }
    userId = profile.id;
  }

  if (!userId) {
    const { data: created, error: createError } = await admin.auth.admin.createUser({
      email: internalEmail,
      email_confirm: true,
      phone,
      phone_confirm: true,
      user_metadata: { name: name || challenge.name, phone },
    });
    if (createError) {
      return json({ verified: false, error: "تعذر إنشاء الحساب" }, 500);
    }
    userId = created.user.id;
  }

  await admin
    .from("profiles")
    .update({ whatsapp_verified: true, ...(name ? { name } : {}) })
    .eq("id", userId);

  // ── Mint a session ────────────────────────────────────────────────────────
  const { data: link, error: linkError } = await admin.auth.admin.generateLink({
    type: "magiclink",
    email: internalEmail,
  });
  if (linkError || !link?.properties?.hashed_token) {
    return json({ verified: false, error: "تعذر فتح الجلسة" }, 500);
  }

  const { data: session, error: verifyError } = await admin.auth.verifyOtp({
    token_hash: link.properties.hashed_token,
    type: "magiclink",
  });
  if (verifyError || !session.session) {
    return json({ verified: false, error: "تعذر فتح الجلسة" }, 500);
  }

  return json({
    verified: true,
    access_token: session.session.access_token,
    refresh_token: session.session.refresh_token,
    expires_in: session.session.expires_in,
    user_id: userId,
  });
});
