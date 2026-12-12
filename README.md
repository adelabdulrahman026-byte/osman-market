# عثمان ماركت 🛒

تطبيق Flutter عربي (RTL) لتسوق البقالة والتوصيل السريع، بتصميم حديث مستوحى من
«طلبات» بهوية زرقاء وأيقونات ثلاثية الأبعاد مبنية بالكامل داخل Flutter.

> التطبيق يعمل **فورًا في وضع التجربة** بدون أي سيرفر. كل التكاملات
> (Supabase / واتساب OTP / بوابة الدفع / الإشعارات) جاهزة للربط عبر
> `--dart-define` و Edge Functions المرفقة.

---

## المميزات

- **وجه رئيسي جديد كليًا**: هيدر متدرج، بانرات فوق/وسط/تحت، أقسام دائرية،
  منتجات رائجة، متاجر قريبة، عروض اليوم، وشبكة منتجات.
- **تسجيل برقم الموبايل + OTP واتساب** عبر WhatsApp Pilot (Edge Functions).
- **دفع على مرحلتين**: حجز المبلغ فقط عند الطلب، و**لا يتم الخصم إلا بعد تأكيد
  المتجر**. دعم الدفع عند الاستلام، البطاقات، وفوري (كود من 8 أرقام).
- **حماية الدفع بالبصمة / Face ID / رمز الهاتف**، مع رقم سري (PIN) كبديل.
- **تحديد GPS تلقائي** عند الفتح، اختيار الزون، و**تصويت/طلب مناطق جديدة**
  لمعرفة أكثر الأماكن طلبًا.
- **إشعارات داخل التطبيق** (صندوق وارد + Realtime) **وخارجه** (إشعارات نظام)،
  مع نقطة ربط جاهزة لـ FCM/OneSignal.
- سلة، كود خصم، توصيل مجاني فوق 200 ج.م، تتبع الطلب خطوة بخطوة، وإعادة الطلب.

---

## التشغيل السريع (وضع التجربة)

```bash
flutter pub get
flutter run                 # أو على الويب: flutter run -d chrome
```

- كود OTP التجريبي: **1234**
- الرقم السري التجريبي: **1234**
- زر «دخول سريع للتجربة» في شاشة الترحيب يدخلك مباشرة.
- أكواد الخصم: `OSMAN20` / `OSMAN25` / `FREEDEL`.

لبناء APK أو الويب:

```bash
flutter build apk --release
flutter build web --release
```

---

## الربط بـ Supabase

1. أنشئ مشروعًا على [supabase.com](https://supabase.com).
2. نفّذ محتوى `supabase/schema.sql` في SQL Editor (الجداول + RLS + الدوال).
3. انشر الدوال:

```bash
supabase functions deploy whatsapp-otp verify-whatsapp-otp \
  payment-authorize payment-capture payment-webhook --no-verify-jwt
```

4. اضبط الأسرار (لا تُ shipped للتطبيق أبدًا):

```bash
supabase secrets set \
  WHATSAPP_PILOT_TOKEN=... \
  WHATSAPP_PILOT_BASE_URL=https://api.whatsapppilot.com \
  PAYMENT_BASE_URL=https://pay.osmanmarket.com \
  PAYMENT_SECRET_KEY=... \
  PAYMENT_WEBHOOK_SECRET=...
```

5. شغّل التطبيق بمفاتيح المشروع:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJ...
```

بمجرد وجود المفتاحين يتحول التطبيق تلقائيًا من وضع التجربة إلى الوضع المتصل.

> بديل أسهل: انسخ `config.example.json` إلى `config.json`، املأ المفاتيح، ثم
> شغّل `flutter run --dart-define-from-file=config.json`.
> (لا ترفع `config.json` الحقيقي إلى مستودع عام.)

### مفاتيح اختيارية إضافية

| المفتاح | الوظيفة |
|---|---|
| `PAYMENT_BASE_URL` | بوابة الدفع الخاصة بك (تُستدعى مباشرة لو Supabase غير مفعّل) |
| `PAYMENT_PUBLIC_KEY` | مفتاح عام يُرسل مع الطلب المباشر للبوابة |
| `FAWRY_MERCHANT_CODE` | كود تاجر فوري |
| `WHATSAPP_OTP_FUNCTION` / `WHATSAPP_VERIFY_FUNCTION` | أسماء دوال OTP |
| `PAYMENT_AUTHORIZE_FUNCTION` / `PAYMENT_CAPTURE_FUNCTION` | أسماء دوال الدفع |

---

## بوابة الدفع (فوري / بطاقات)

العقد بسيط ومقصود أن تنفّذه أنت في بوابتك. الدوال المرفقة تستدعي:

```http
POST {PAYMENT_BASE_URL}/v1/payments/authorize
Authorization: Bearer {PAYMENT_SECRET_KEY}
{ "order_id": "...", "amount": 240.5, "currency": "EGP",
  "method": "card|fawry", "customer_phone": "010..." }
→ { "authorized": true, "reference": "...", "fawry_code": "12345678" }

POST {PAYMENT_BASE_URL}/v1/payments/capture
{ "reference": "...", "order_id": "...", "amount": 240.5 }
→ { "captured": true }

POST {PAYMENT_BASE_URL}/v1/payments/void
{ "reference": "..." }
```

**قاعدة الخصم** مطبّقة في السيرفر: `payment-capture` ترفض الخصم ما دام
`orders.merchant_confirmed = false`. الدفع عند الاستلام يتجاوز البوابة تمامًا.
عند إلغاء الطلب أو انتهاء الحجز يُستدعى `void` لتحرير المبلغ.

---

## واتساب OTP (WhatsApp Pilot)

- `whatsapp-otp`: يولّد كودًا من 4 أرقام، يخزّن بصمته، ويرسله عبر WhatsApp Pilot.
- `verify-whatsapp-otp`: يتحقق، ينشئ/يجلب مستخدم Supabase، ويعيد
  `access_token` + `refresh_token` ليضعهما التطبيق في الجلسة.
- عدّل أسماء الحقول في `whatsapp-otp/index.ts` حسب باقة WhatsApp Pilot لديك.
- لتجربة محلية بدون إرسال فعلي: `supabase secrets set OTP_DEMO_MODE=true`.

---

## الإشعارات

- **داخل التطبيق**: جدول `notifications` + Realtime، وتُعرض في صندوق الوارد.
- **خارج التطبيق**: `flutter_local_notifications` لإشعارات النظام.
- **Push عن بُعد**: النقطة الوحيدة للربط هي
  `NotificationService.registerPushToken()` — ضع فيها FCM/OneSignal، خزّن
  التوكن في `profiles.push_token`، وأرسل من trigger على جدول الإشعارات.

---

## الزونات و GPS

- عند الفتح يحاول التطبيق تحديد الموقع تلقائيًا (`geolocator`) واختيار أقرب زون
  ضمن نصف قطره.
- خارج النطاق: يمكن للعميل **التصويت** لزون غير مفعّل أو **طلب منطقة جديدة**.
- الأصوات تُخزّن محليًا وتُزامن عبر الدالة `vote_zone` (صوت واحد لكل مستخدم).

---

## هيكل الكود

```
lib/
  core/        config.dart, theme.dart, format.dart
  models.dart  نماذج البيانات (منتجات، طلبات، زونات، إشعارات...)
  data/        demo_data.dart (بيانات وضع التجربة)
  services/    storage, supabase, auth, biometric, location, notification, payment
  state/       app_state.dart + app_scope.dart   (تطبيق العميل)
  merchant/    state.dart, merchant_main.dart, merchant_auth_page.dart,
               merchant_dashboard_page.dart, merchant_orders_page.dart,
               merchant_order_detail_page.dart, merchant_products_page.dart
               (تطبيق البائع — Phase 1)
  widgets/     ui.dart (نظام التصميم المشترك)
  pages/       auth, home, categories, product, cart, checkout,
               orders, order_detail, account, notifications, zone, app_shell
supabase/
  schema.sql   الجداول + RLS + الدوال (+ جداول البائع: profiles.role/merchant_code)
  functions/   whatsapp-otp, verify-whatsapp-otp,
               payment-authorize, payment-capture, payment-webhook,
               merchant/{set-me, my-orders, my-products, upsert-products,
                          confirm-order, reject-order, update-status}
```

---

## البائع — تطبيق المتجر (Phase 1)

مشروع واحد، دخولان: التطبيق (العميل) + تطبيق المتجر (البائع).

- **تطبيق البائع**: `MERCHANT_BUILD=1 flutter build apk --release -t lib/main_merchant.dart --dart-define=MERCHANT=true`
  (أو `.\tool\build_merchant.ps1`). يشتغل مع نفس البيانات: في وضع التجربة يفتح
  بطلبات تجريبية، وفي وضع Supabase يحتاج حساب تاجر فعلي بكلمة مرور.
- **ملفات البائع**: `lib/merchant/*`، ودوال السيرفر `supabase/functions/merchant/*`.

وظائف البائع في Phase 1:
- لوحة الإحصائيات (عدد طلبي الانتظار، قيد التجهيز، عدد المنتجات، الإجمالي).
- طلبات العميل (قائمة + تفاصيل).
- تفاصيل الطلب: تحقق المنتجات (أدخل الباركود/الكود لكل منتج أو اختر الصح)،
  أكد الطلب (يشترط: المبلغ محجوز فقط للعميل، خصم من حساب البائع — إلغاء
  الطلب يحرّر المبلغ)، أو ارفض/إلغاء الطلب.
- إدارة المنتجات: إضافة منتج جديد، أو رفع جماعي من ملف CSV (مصدّر من إكسيل)
  عبر `openFile`.

> خارج Phase 1 (قائمة بالتخطيط): **تطبيق الدليفري**، **الموقع الإلكتروني**،
> وتحسينات التطبيق (إشعارات تخفيف، تبديل الطلب، دليفري داخل التطبيق)،
> ورفع المنتجات بصور وباركود في التفاصيل.

---

## الاختبارات

```bash
flutter analyze
flutter test
```

تغطي الاختبارات: تدفق الدفع على مرحلتين، تحرير الحجز عند الإلغاء، التصويت على
الزون، وواجهة المستخدم (تسجيل الدخول، السلة، إتمام الطلب بـ PIN، والحساب).

---

## ملاحظات Android

- `MainActivity` من نوع `FlutterFragmentActivity` (مطلوب لـ `local_auth`).
- أذونات الموقع/الإشعارات/البصمة مضافة في `AndroidManifest.xml`.
- `minSdk = 23`، مع desugaring مطلوب لـ `flutter_local_notifications`.
