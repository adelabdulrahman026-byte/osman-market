// A merchant or a rider asks for an account: name, mobile, password.
//
// No code and no message of any kind goes to the phone. The account is made
// here with the service role, which is also why it is made inactive: the role
// this function writes is always 'customer' and the asked-for role is kept in
// the user's metadata only. Nothing can grant itself a staff role through this
// door; the store activates the account afterwards, and only then can it sign
// in to the merchant or delivery app.
import { adminClient, corsHeaders, json, toWhatsApp } from "../_shared/utils.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ ok: false, error: "method_not_allowed" }, 405);

  const raw = await req.text();
  if (raw.length > 4096) return json({ ok: false, error: "request_too_large" }, 413);
  let b;
  try {
    b = JSON.parse(raw);
  } catch (_) {
    return json({ ok: false, error: "invalid_json" }, 400);
  }
  if (!b || typeof b !== "object" || Array.isArray(b)) {
    return json({ ok: false, error: "invalid_json" }, 400);
  }

  const phone = String(b.phone ?? "").replace(/\D/g, "");
  const name = String(b.name ?? "").trim();
  const password = typeof b.password === "string" ? b.password : "";
  const role = b.role === "merchant" ? "merchant" : "driver";

  if (!/^01[0125][0-9]{8}$/.test(phone)) {
    return json({ ok: false, error: "اكتب رقم موبايل مصري صحيح" }, 400);
  }
  if (name.length < 3 || name.length > 100) {
    return json({ ok: false, error: "اكتب اسمك بالكامل" }, 400);
  }
  if (password.length < 1 || password.length > 128) {
    return json({ ok: false, error: "اكتب كلمة المرور" }, 400);
  }

  const admin = adminClient();
  const full = "+" + toWhatsApp(phone);

  const { data: existing } = await admin
    .from("profiles")
    .select("id")
    .eq("phone", phone)
    .maybeSingle();
  if (existing) {
    return json(
      { ok: false, error: "الرقم ده عليه حساب بالفعل. جرّب تسجيل الدخول." },
      409,
    );
  }

  const { data: created, error } = await admin.auth.admin.createUser({
    phone: full,
    phone_confirm: true,
    password,
    user_metadata: { name, phone, requested_role: role },
  });
  if (error || !created.user) {
    return json(
      { ok: false, error: "تعذر إنشاء الحساب. جرّب تسجيل الدخول." },
      409,
    );
  }

  // The profile stays a customer profile until the store activates it: the
  // requested role lives in the metadata, never in the role column.
  const { error: pError } = await admin.from("profiles").upsert({
    id: created.user.id,
    phone,
    name,
    role: "customer",
    whatsapp_verified: false,
  });
  if (pError) {
    await admin.auth.admin.deleteUser(created.user.id);
    return json({ ok: false, error: "تعذر حفظ الحساب" }, 500);
  }

  return json({ ok: true, pending: true });
});
