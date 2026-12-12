# بناء التطبيق على جهازك — خطوة بخطوة

ده أبسط طريق توصل بيه لملف APK يتثبت على أي موبايل أندرويد. كل اللي محتاجه
جهاز ويندوز أو ماك عليه إنترنت، وحوالي ٥ جيجا مساحة فاضية.

الكود نفسه جاهز ومختبر (flutter analyze بدون أخطاء، و١٠/١٠ اختبارات ناجحة،
والـ APK اتبنى فعلاً واتأكدنا منه على سيرفر بناء).

---

## ١. نزّل Flutter SDK

- من الموقع الرسمي: https://docs.flutter.dev/get-started/install
- اختار نظامك (Windows أو macOS) واختار Android.
- ويندوز: هينزل ملف zip. فك الضغط في مكان سهل زي `C:\flutter`.
- ماك: فك الضغط في مجلد `flutter` جوه مجلدك الشخصي.

## ٢. نزّل Android Studio

- من https://developer.android.com/studio
- مش هنستخدمه للبرمجة، لكنه بيثبّت معاه Android SDK اللي البناء محتاجه.
- بعد التثبيت افتحه مرة واحدة وخلّيه يكمل تحميل المكونات (SDK).

## ٣. ظبط الـ PATH

**ويندوز:**
1. ابحث في قائمة Start عن "Environment Variables" (متغيرات البيئة).
2. ضيف `C:\flutter\bin` لمتغير `Path`.

**ماك** (في Terminal):
```bash
echo 'export PATH="$HOME/flutter/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

## ٤. تأكد إن كل حاجة تمام

افتح نافذة أوامر جديدة (Command Prompt أو Terminal) واكتب:

```bash
flutter doctor
```

لو طلعلك تحذير عن Android licenses، نفّذ:

```bash
flutter doctor --android-licenses
```

واقبل كل الرخص بحرف y.

## ٥. ابنِ التطبيق

روح لمجلد المشروع (اللي فيه الملف ده) ونفّذ:

```bash
cd osman_market
flutter pub get
flutter build apk --release
```

أول مرة ممكن تاخد من ١٠ لـ ٢٠ دقيقة (بتحمّل مكتبات كتير). اللي بعدها دقايق.

## ٦. هتلاقي الـ APK هنا

```
osman_market\build\app\outputs\flutter-apk\app-release.apk
```

انقله للموبايل (كيبل أو واتساب أو Google Drive)، افتحه من الموبايل،
ووافق على "التثبيت من مصادر غير معروفة" لما يطلب.

---

## التطبيقات التلاتة

نفس المشروع بيطلع تلاتة تطبيقات. اللي فوق بيبني **تطبيق العميل**.
للباقي:

```bash
# تطبيق التاجر (السوبر ماركت)
MERCHANT_BUILD=1 flutter build apk --release -t lib/main_merchant.dart --dart-define=MERCHANT=true

# تطبيق الدليفري
DELIVERY_BUILD=1 flutter build apk --release -t lib/main_delivery.dart --dart-define=DELIVERY=true
```

(ملحوظة: عشان كل واحد ياخد اسمه وأيقونته الصح عند التثبيت، شغّل البناء
بمتغير البيئة المناسب زي ما BUILD.md شارح بالتفصيل. على ويندوز PowerShell:
`$env:MERCHANT_BUILD=1` قبل أمر التاجر، و`$env:DELIVERY_BUILD=1` قبل أمر
الدليفري. التلاتة بيتثبتوا جنب بعض عادي لأن لكل واحد معرّف مختلف.)

## ربط التطبيق بالسيرفر الحقيقي (Supabase)

من غير إعدادات السيرفر التطبيق شغال بوضع تجريبي (بيانات عرض). عشان يربط
بقاعدة البيانات بتاعتك، اتبع DEPLOYMENT.md (إنشاء مشروع Supabase + الأوامر
بالترتيب) وبعدين ابنِ كده:

```bash
flutter build apk --release ^
  --dart-define=SUPABASE_URL=https://xxxx.supabase.co ^
  --dart-define=SUPABASE_ANON_KEY=مفتاحك_هنا
```

(على ماك/لينكس شيل `^` وخلي الأمر سطر واحد أو استخدم `\`.)

## ملاحظات

- النسخة دي موقّعة بمفتاح تجريبي، عشان كده بتتثبت مباشرة. قبل النشر على
  Google Play هتحتاج مفتاح توقيع خاص (خطوة موثقة في BUILD.md) وتفعيل
  minify من android/app/build.gradle (معلّمين مكانها بتعليق).
- آيفون: لازم ماك + حساب Apple Developer، والخطوات في BUILD.md §5
  (سكربت tool/setup_ios.sh بيجهز كل حاجة).
- لو `flutter doctor` اشتكى من حاجة تانية، غالبًا الحل مكتوب في نفس رسالته.
