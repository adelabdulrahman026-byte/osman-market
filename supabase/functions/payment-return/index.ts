// payment-return — where PayMob sends the customer's browser after paying.
//
// Register it on the PayMob dashboard as the card integration's Redirect URL:
//   https://<project>.supabase.co/functions/v1/payment-return
//
// The app's checkout WebView watches for this URL and closes itself; this page
// is what the customer sees if the payment opened in an outside browser.
const page = `<!doctype html>
<html lang="ar" dir="rtl">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>عثمان ماركت</title>
<style>
  html,body{margin:0;height:100%;background:#f6f7fb;font-family:system-ui,-apple-system,"Segoe UI",Tahoma,sans-serif}
  .wrap{height:100%;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:14px;text-align:center;padding:24px}
  .tick{width:72px;height:72px;border-radius:50%;background:#e8f8ef;display:flex;align-items:center;justify-content:center;font-size:38px;color:#17a45a}
  h1{font-size:20px;margin:0;color:#1c2230}
  p{margin:0;color:#6b7280;font-size:14px;line-height:1.7;max-width:320px}
</style>
</head>
<body>
  <div class="wrap">
    <div class="tick">✓</div>
    <h1>تمام، رجعنا للتطبيق</h1>
    <p>لو صفحة الدفع قفلت لوحدها، ارجع لتطبيق عثمان ماركت وهتلاقي حالة الطلب اتحدثت.</p>
  </div>
</body>
</html>`;

Deno.serve((req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", {
      headers: { "Access-Control-Allow-Origin": "*" },
    });
  }
  return new Response(page, {
    headers: {
      "Content-Type": "text/html; charset=utf-8",
      "Cache-Control": "no-store",
      "Access-Control-Allow-Origin": "*",
    },
  });
});
