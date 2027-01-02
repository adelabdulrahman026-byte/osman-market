#!/usr/bin/env python3
"""Build tool/sql-update-once.html: one page, one copy button, every migration
the app needs from 20261231 and 20270356 to 20270364, in order.

The SQL is taken verbatim from supabase/migrations so the page can never drift
from what the repo holds. Run it after changing any of those files.
"""
import json
import pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
MIGRATIONS = [
    ("20261231_app_release_policy", "سياسة إصدار التطبيق — أقل نسخة مطلوبة ورابط التحديث"),
    ("20270356", "السعر قبل الخصم على سطر الطلب — عشان الفاتورة تعرض «وفّرت»"),
    ("20270357", "الدفع من محفظة عثمان باي + الإرجاع للمحفظة عند الإلغاء"),
    ("20270358", "تسليم الكاش بين الطيار والفرع"),
    ("20270359", "مواعيد المحل والحد الأدنى للطلب والطلبات المجدولة"),
    ("20270360", "رسوم طرق الدفع والإكرامية + جدول إكراميات الطيارين"),
    ("20270361", "إشعار العميل لما التاجر يضيفله نقاط"),
    ("20270362", "كسر اللفة في سياسة جدول الموظفين"),
    ("20270363", "مسح كارت العميل يلاقي عميل لسه معندوش نقاط"),
    ("20270364", "ياميش ترجّع اللي مش ياميش لأقسامه"),
    ("20270370_invoices_shifts_dispatch", "الفواتير والشيفتات ونظام التوزيع"),
]

def read_sql(stamp: str) -> str:
    # A full stem names one file; a bare date must match exactly one migration
    # that day, or the page would silently carry the wrong SQL.
    exact = ROOT / "supabase" / "migrations" / f"{stamp}.sql"
    found = [exact] if exact.exists() else sorted(
        (ROOT / "supabase" / "migrations").glob(f"{stamp}_*.sql"))
    if len(found) != 1:
        raise SystemExit(f"expected one file for {stamp}, found {found}")
    return found[0].read_text(encoding="utf-8").strip("\n")

def main() -> None:
    parts = []
    for stamp, title in MIGRATIONS:
        rule = "-- " + "═" * 58
        parts.append(f"{rule}\n-- {stamp}\n{rule}\n\n{read_sql(stamp)}\n")
    sql = "\n".join(parts)

    listed = "،\n  ".join(f"<b>{stamp}</b> ({title})" for stamp, title in MIGRATIONS)
    page = f"""<!doctype html>
<html lang="ar" dir="rtl">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>عثمان ماركت - تحديث قاعدة البيانات (مرة واحدة)</title>
<style>
  body {{ margin:0; background:#EEF4FF; font-family: -apple-system, "Segoe UI", Tahoma, Arial, sans-serif; color:#0B2A5B; -webkit-text-size-adjust:100%; }}
  .wrap {{ max-width: 720px; margin: 0 auto; padding: 20px 16px 44px; }}
  .pill {{ display:inline-block; background:#DCEBFF; color:#1D5FD0; border-radius:999px; padding:6px 14px; font-size:14px; font-weight:700; }}
  h1 {{ font-size: 22px; margin: 10px 0 4px; }}
  .sub {{ color:#4A6491; font-size: 15px; margin: 0 0 16px; line-height:1.7; }}
  .card {{ background:#fff; border-radius: 18px; padding: 18px; box-shadow: 0 6px 20px rgba(20,50,110,.08); margin-bottom: 14px; }}
  .step {{ display:flex; gap:12px; align-items:flex-start; margin: 12px 0; font-size: 17px; line-height: 1.55; }}
  .num {{ flex:0 0 28px; height:28px; border-radius:50%; background:#1D5FD0; color:#fff; display:flex; align-items:center; justify-content:center; font-weight:700; font-size:15px; }}
  button.copy {{ width:100%; border:0; border-radius:16px; background:#1D5FD0; color:#fff; font-size:20px; font-weight:800; padding:20px 10px; cursor:pointer; }}
  button.copy:active {{ background:#17489E; }}
  a.open {{ display:block; text-align:center; margin-top:12px; border-radius:16px; border:2px solid #1D5FD0; color:#1D5FD0; background:#fff; font-size:18px; font-weight:700; padding:16px 10px; text-decoration:none; }}
  .done {{ margin-top:12px; color:#0A7A43; font-weight:700; font-size:16px; }}
  .meta {{ color:#4A6491; font-size:14px; }}
  pre {{ background:#F6F9FF; border:1px solid #DDE7F8; border-radius:12px; padding:12px; overflow:auto; max-height:320px; font-size:11px; line-height:1.5; direction:ltr; text-align:left; }}
  #fallback {{ position:absolute; left:-9999px; top:0; }}
</style>
</head>
<body>
<div class="wrap">
  <span class="pill">تتنفّذ مرة واحدة</span>
  <h1>تحديث قاعدة البيانات — الإكرامية والرسوم والمواعيد</h1>
  <p class="sub">الصفحة دي فيها الخمس migrations بالترتيب اللي لازم يتحفظ بيه:
  {listed}.
  الكود مكتوب بحيث لو اتنفّذ أكتر من مرة مايحصلش خطأ ولا يتغير حاجة بالغلط.</p>

  <div class="card">
    <div class="step"><div class="num">١</div><div>دوس الزرار الكبير <b>«انسخ الكود»</b> — هينسخ الخمسة مع بعض بالترتيب.</div></div>
    <div class="step"><div class="num">٢</div><div>افتح صفحة SQL من اللينك اللي تحت، الصق الكود في المربع الكبير، ودوس <b>Run</b> مرة واحدة.</div></div>
    <div class="step"><div class="num">٣</div><div>لو ظهر <b>Success. No rows returned</b> يبقى خلصنا — مفيش خطوة تانية.</div></div>
    <button class="copy" id="copy">انسخ الكود كله</button>
    <div class="done" id="done"></div>
    <a class="open" href="https://supabase.com/dashboard/project/jswandwvasileehciyyt/sql/new" target="_blank" rel="noopener">افتح صفحة SQL في سوبابيز</a>
  </div>

  <div class="card">
    <p class="meta" style="margin:0 0 8px">الكود اللي هيتنسخ (الخمس migrations بالترتيب):</p>
    <pre id="sql"></pre>
  </div>
</div>
<textarea id="fallback" readonly></textarea>
<script>
const SQL = {json.dumps(sql)};
document.getElementById('sql').textContent = SQL;
async function copy() {{
  const done = document.getElementById('done');
  try {{ await navigator.clipboard.writeText(SQL); }}
  catch (e) {{ const t = document.getElementById('fallback'); t.value = SQL; t.select(); document.execCommand('copy'); }}
  done.textContent = 'اتنسخ ✓ الصقه في صفحة سوبابيز ودوس Run';
}}
document.getElementById('copy').addEventListener('click', copy);
</script>
</body>
</html>
"""
    out = ROOT / "tool" / "sql-update-once.html"
    out.write_text(page, encoding="utf-8")
    print(f"wrote {out} ({len(sql)} chars of SQL)")

if __name__ == "__main__":
    main()
