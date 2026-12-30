// A captain asks for an account, with everything the store needs to decide.
//
// No code and no message of any kind goes to the phone. The account is made
// here with the service role. It is created as a driver in the waiting state
// ('pending'), which is the same gate the app already reads: a pending driver
// can sign in and see the waiting screen, and cannot take work until the store
// approves him. Nothing can grant itself a working account through this door.
//
// The pictures arrive in this request and are written to the private
// 'driver-documents' bucket from here, because the captain is not signed in
// yet when he sends them and the bucket has no anonymous write path.
//
// The schema has no column for the English name, the second number or the
// national number, so they travel in the note of the ID row as one small JSON
// object, which the store's review screen reads back. Nothing here invents a
// table: when the database can hold them properly, this is the one place that
// changes.
import { adminClient, corsHeaders, json, toWhatsApp } from "../_shared/utils.ts";

const BUCKET = "driver-documents";
const KINDS = [
  "photo",
  "selfie_right",
  "selfie_left",
  "id_front",
  "id_back",
  "licence",
  "vehicle",
  "plate",
];

type Photo = { kind: string; data: string };

function bad(error: string, status = 400) {
  return json({ ok: false, error }, status);
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return bad("method_not_allowed", 405);

  const raw = await req.text();
  if (raw.length > 16_000_000) return bad("request_too_large", 413);
  let b: Record<string, unknown>;
  try {
    b = JSON.parse(raw);
  } catch (_) {
    return bad("invalid_json");
  }
  if (!b || typeof b !== "object" || Array.isArray(b)) return bad("invalid_json");

  const phone = String(b.phone ?? "").replace(/\D/g, "");
  const phone2 = String(b.phone2 ?? "").replace(/\D/g, "");
  const name = String(b.name ?? "").replace(/\s+/g, " ").trim();
  const nameEn = String(b.name_en ?? "").replace(/\s+/g, " ").trim();
  const nationalId = String(b.national_id ?? "").replace(/\D/g, "");
  const password = typeof b.password === "string" ? b.password : "";
  const role = b.role === "merchant" ? "merchant" : "driver";
  const vehicle = (b.vehicle ?? {}) as Record<string, unknown>;
  const vehicleType = String(vehicle.type ?? "");
  const plate = String(vehicle.plate ?? "").replace(/\s+/g, " ").trim();
  const photos = Array.isArray(b.photos) ? (b.photos as Photo[]) : [];

  if (!/^01[0125][0-9]{8}$/.test(phone)) return bad("اكتب رقم موبايل مصري صحيح");
  if (phone2 && !/^01[0125][0-9]{8}$/.test(phone2)) {
    return bad("الرقم التاني مش صحيح");
  }
  if (name.length < 3 || name.length > 120) return bad("اكتب اسمك بالكامل");
  if (password.length < 4 || password.length > 128) {
    return bad("كلمة السر ٤ حروف على الأقل");
  }

  // A merchant application keeps the older, shorter shape.
  if (role === "merchant") {
    return await createAccount({ name, phone, password, role: "merchant" });
  }

  if (!["motorcycle", "bicycle", "foot"].includes(vehicleType)) {
    return bad("اختار المركبة");
  }
  if (!/^[A-Za-z][A-Za-z ]+$/.test(nameEn) || nameEn.split(" ").length < 2) {
    return bad("اكتب الاسم الإنجليزي: الاسم الأول واسم العيلة");
  }
  if (nationalId && nationalId.length !== 14) {
    return bad("الرقم القومي ١٤ رقم");
  }
  if (vehicleType !== "foot" && !plate) return bad("اكتب رقم اللوحة");

  const required = vehicleType === "foot"
    ? ["photo", "selfie_right", "selfie_left", "id_front", "id_back"]
    : ["photo", "selfie_right", "selfie_left", "id_front", "id_back", "licence", "vehicle", "plate"];
  const sent = new Set(photos.map((p) => String(p.kind ?? "")));
  for (const kind of required) {
    if (!sent.has(kind)) return bad(`الصورة الناقصة: ${kind}`);
  }
  for (const p of photos) {
    if (!KINDS.includes(String(p.kind))) return bad("صورة غير معروفة");
    if (typeof p.data !== "string" || p.data.length < 100) {
      return bad("صورة غير مقروءة");
    }
    if (p.data.length > 3_000_000) return bad("الصورة كبيرة أوي");
  }

  const admin = adminClient();

  const { data: existing } = await admin
    .from("profiles")
    .select("id")
    .eq("phone", phone)
    .maybeSingle();
  if (existing) {
    return bad("الرقم ده عليه حساب بالفعل. جرّب تسجيل الدخول.", 409);
  }

  const created = await createAccount({
    name,
    phone,
    password,
    role: "driver",
    extra: {
      name_en: nameEn,
      phone2,
      national_id: nationalId,
      vehicle_type: vehicleType,
      plate_number: plate,
    },
  }, { createOnly: true });
  if (!created.ok || !created.userId) return created.response;

  const userId = created.userId;
  const written: string[] = [];
  try {
    // 1. The pictures, into the private bucket under his own folder.
    for (const photo of photos) {
      const kind = String(photo.kind);
      const bytes = Uint8Array.from(atob(photo.data), (c) => c.charCodeAt(0));
      const path = `${userId}/${kind}-${Date.now()}.jpg`;
      const { error } = await admin.storage
        .from(BUCKET)
        .upload(path, bytes, { contentType: "image/jpeg", upsert: true });
      if (error) throw new Error(`upload:${kind}:${error.message}`);
      written.push(path);

      const note = kind === "id_front"
        ? JSON.stringify({
          name_en: nameEn,
          phone2,
          national_id: nationalId,
          id_name: String(b.id_name ?? ""),
          vehicle_type: vehicleType,
          plate_number: plate,
        })
        : "";
      const { error: docError } = await admin.from("driver_documents").upsert({
        driver_id: userId,
        kind,
        storage_path: path,
        status: "pending",
        note,
      }, { onConflict: "driver_id,kind" });
      if (docError) throw new Error(`document:${kind}:${docError.message}`);
    }

    // 2. The vehicle he works on.
    const { error: vehicleError } = await admin.from("driver_vehicles").upsert({
      driver_id: userId,
      vehicle_type: vehicleType,
      model: "",
      plate_number: vehicleType === "foot" ? "" : plate,
      chassis_number: "",
    }, { onConflict: "driver_id" });
    if (vehicleError) throw new Error(`vehicle:${vehicleError.message}`);

    // 3. The account waits for the store, with his name as the card reads it.
    const { error: profileError } = await admin
      .from("profiles")
      .update({
        name,
        role: "driver",
        driver_account_state: "pending",
        driver_account_state_at: new Date().toISOString(),
        driver_account_state_reason: null,
      })
      .eq("id", userId);
    if (profileError) throw new Error(`profile:${profileError.message}`);
  } catch (error) {
    // Never leave half an application behind: remove what was written and the
    // account with it, so he can send it again with the same number.
    for (const path of written) {
      await admin.storage.from(BUCKET).remove([path]).catch(() => {});
    }
    await admin.from("driver_documents").delete().eq("driver_id", userId);
    await admin.from("driver_vehicles").delete().eq("driver_id", userId);
    await admin.auth.admin.deleteUser(userId);
    return bad(
      `تعذر حفظ الطلب (${String(error).slice(0, 120)}). جرّب تاني.`,
      500,
    );
  }

  return json({ ok: true, pending: true, driver_id: userId });
});

type Account = {
  name: string;
  phone: string;
  password: string;
  role: "driver" | "merchant";
  extra?: Record<string, unknown>;
};

async function createAccount(
  account: Account,
  options: { createOnly?: boolean } = {},
): Promise<{ ok: boolean; userId?: string; response: Response }> {
  const admin = adminClient();
  const full = "+" + toWhatsApp(account.phone);

  const { data: created, error } = await admin.auth.admin.createUser({
    phone: full,
    phone_confirm: true,
    password: account.password,
    user_metadata: {
      name: account.name,
      phone: account.phone,
      requested_role: account.role,
      ...(account.extra ?? {}),
    },
  });
  if (error || !created.user) {
    return {
      ok: false,
      response: bad("تعذر إنشاء الحساب. جرّب تسجيل الدخول.", 409),
    };
  }

  const { error: pError } = await admin.from("profiles").upsert({
    id: created.user.id,
    phone: account.phone,
    name: account.name,
    role: account.role === "merchant" ? "customer" : "driver",
    whatsapp_verified: false,
  });
  if (pError) {
    await admin.auth.admin.deleteUser(created.user.id);
    return { ok: false, response: bad("تعذر حفظ الحساب", 500) };
  }

  if (options.createOnly) {
    return {
      ok: true,
      userId: created.user.id,
      response: json({ ok: true, pending: true }),
    };
  }
  return {
    ok: true,
    userId: created.user.id,
    response: json({ ok: true, pending: true }),
  };
}
