// merchant/export — the shop's Excel sheets, built on the server.
//
// Three reports, one function, because they read the same functions and must
// never disagree with the screen:
//
//   { "report": "stats",     "days": 30 }   the stats sheet: summary, products,
//                                           payments, zones
//   { "report": "zones",     "days": 30 }   the zones sheet on its own
//   { "report": "customers", "days": 3650 } one row per customer
//
//   "from" and "to" (yyyy-mm-dd) replace "days" when the owner picked a range:
//   the same window the screen is showing.
//
// The numbers come from public.merchant_stats / public.merchant_customers_export
// called with the caller's own token, so those functions see the caller and
// refuse anyone who is not the shop. Nothing is read with the service role and
// nothing is computed here: this function only lays rows out in a workbook.
//
// The answer is base64, not a file: the app already knows how to save a
// workbook the merchant picks a place for, and a JSON body survives the
// platform's response limits where a binary would need a bucket and a link.
//
// Response: { ok: true, filename, base64, rows } | { ok: false, error }
import * as XLSX from "npm:xlsx@0.18.5";
import { corsHeaders, json, requireMerchant, userClient } from "../../_shared/utils.ts";

type Row = (string | number)[];

const METHOD_LABELS: Record<string, string> = {
  cash: "كاش عند الاستلام",
  card: "فيزا / كارت",
  fawry: "فوري",
  wallet: "محفظة عثمان",
};

function sheetFromRows(rows: Row[], cols: number[]): XLSX.WorkSheet {
  const sheet = XLSX.utils.aoa_to_sheet(rows as unknown as unknown[][]);
  sheet["!cols"] = cols.map((wch) => ({ wch }));
  return sheet;
}

function book(sheets: { name: string; rows: Row[]; cols: number[] }[]) {
  const wb = XLSX.utils.book_new();
  for (const s of sheets) {
    XLSX.utils.book_append_sheet(wb, sheetFromRows(s.rows, s.cols), s.name);
  }
  // Arabic in a right-to-left sheet: the first cell of a row is the rightmost.
  wb.Workbook = { Views: [{ RTL: true }] };
  return wb;
}

function money(value: unknown): number {
  const n = Number(value ?? 0);
  return Number.isFinite(n) ? Math.round(n * 100) / 100 : 0;
}

function num(value: unknown): number {
  const n = Number(value ?? 0);
  return Number.isFinite(n) ? n : 0;
}

/// The period the sheet covers, in words the owner uses, and only from the days
/// the function says it read: a picked range is never called «النهارده».
function periodLabel(days: number): string {
  return days <= 1 ? "النهارده" : `${days} يوم`;
}

function summaryRows(stats: any): Row[] {
  const orders = stats?.orders ?? {};
  const moneyBag = stats?.money ?? {};
  const products = stats?.products ?? {};
  // The days the function actually read, not a guess from the request.
  const first = String(stats?.first_day ?? stats?.from ?? "").slice(0, 10);
  const last = String(stats?.last_day ?? stats?.to ?? "").slice(0, 10);
  const lastOrder = String(stats?.last_order_day ?? "").slice(0, 10);
  const rows: Row[] = [
    ["الفترة", periodLabel(num(stats?.days))],
    ["من", first],
    ["إلى", last],
    [],
    ["كل الطلبات", num(orders.total)],
    ["طلبات مسلّمة", num(orders.delivered)],
    ["طلبات شغالة", num(orders.active)],
    ["بانتظار القبول", num(orders.awaiting)],
    ["طلبات ملغية", num(orders.cancelled)],
    [],
    ["قيمة الطلبات المسلّمة", money(moneyBag.revenue)],
    ["متوسط الطلب المسلّم", money(moneyBag.average)],
    ["قيمة التوصيل", money(moneyBag.delivery_fees)],
    ["الخصومات", money(moneyBag.discounts)],
    [],
    ["منتجات اتباعت في الفترة", num(products.sold_products)],
  ];
  // A sheet of zeros says why: when the period had no orders, the shop's last
  // order day sits right under the period instead of leaving the reader to
  // think the file is broken.
  if (num(orders.total) === 0 && lastOrder) {
    rows.push(["مفيش طلبات في الفترة دي — آخر طلب كان", lastOrder]);
  }
  return rows;
}

function productRows(stats: any): Row[] {
  const products = stats?.products ?? {};
  const rows: Row[] = [["المجموعة", "المنتج", "الكمية"]];

  const groups: [string, unknown][] = [
    ["الأكثر مبيعًا", products.top],
    ["طلب متوسط", products.mid],
    ["طلب قليل", products.low],
  ];
  const total = groups.reduce(
    (n, [, list]) => n + (Array.isArray(list) ? list.length : 0),
    0,
  );
  // No sales in the period is one sentence, not the same empty-group line three
  // times — that read as a broken sheet.
  if (total === 0) {
    rows.push(["المنتجات", "مفيش مبيعات في الفترة دي", 0]);
    return rows;
  }
  for (const [label, list] of groups) {
    const items = Array.isArray(list) ? list : [];
    if (items.length === 0) continue;
    for (const item of items as any[]) {
      rows.push([label, String(item?.name ?? ""), num(item?.qty)]);
    }
  }
  return rows;
}

function paymentRows(stats: any): Row[] {
  const payments = Array.isArray(stats?.payments) ? stats.payments : [];
  const total = stats?.payments_total ?? {};
  const rows: Row[] = [["طريقة الدفع", "عدد الطلبات", "الإجمالي"]];
  for (const method of ["card", "cash", "wallet", "fawry"]) {
    const found = payments.find((p: any) => String(p?.method ?? "") === method);
    rows.push([
      METHOD_LABELS[method] ?? method,
      num(found?.orders),
      money(found?.total),
    ]);
  }
  rows.push(["الإجمالي", num(total.orders), money(total.total)]);
  return rows;
}

/// Every area the shop worked, with its share of the period's orders, then the
/// areas customers asked for that it does not cover. It used to read a «voted»
/// list that no longer exists, so the sheet said «مفيش منطقة متصوّت عليها» on a
/// shop with orders in three areas.
function zoneRows(stats: any): Row[] {
  const zones = stats?.zones ?? {};
  const byOrders = Array.isArray(zones.by_orders) ? zones.by_orders : [];
  const uncovered = Array.isArray(zones.uncovered) ? zones.uncovered : [];
  const rows: Row[] = [[
    "المجموعة",
    "المنطقة",
    "عدد الطلبات",
    "النسبة من الطلبات %",
    "الإجمالي",
    "أصوات",
    "طلبات إضافة",
  ]];
  if (byOrders.length === 0) {
    rows.push(["مناطق الشغل", "مفيش طلبات في الفترة دي", 0, 0, 0, 0, 0]);
  } else {
    for (const zone of byOrders as any[]) {
      rows.push([
        "مناطق الشغل",
        String(zone?.name ?? ""),
        num(zone?.orders),
        num(zone?.share),
        money(zone?.total),
        "",
        "",
      ]);
    }
    rows.push(["إجمالي الطلبات على المناطق", "", num(zones.orders_total), 100, "", "", ""]);
  }
  if (uncovered.length === 0) {
    rows.push(["خارج التغطية والناس طلبتها", "مفيش مناطق مطلوبة لسه", "", "", "", 0, 0]);
  }
  for (const zone of uncovered as any[]) {
    rows.push([
      "خارج التغطية والناس طلبتها",
      String(zone?.name ?? ""),
      "",
      "",
      "",
      num(zone?.votes),
      num(zone?.requests),
    ]);
  }
  return rows;
}

function customerRows(list: any[]): Row[] {
  const rows: Row[] = [["الاسم", "الموبايل", "المنطقة", "عدد الطلبات", "المسلّمة", "إجمالي المشتريات", "آخر طلب"]];
  for (const customer of list) {
    rows.push([
      String(customer?.customer_name ?? ""),
      String(customer?.phone ?? ""),
      String(customer?.zone ?? ""),
      num(customer?.orders),
      num(customer?.delivered),
      money(customer?.total_spent),
      String(customer?.last_order_at ?? "").slice(0, 10),
    ]);
  }
  return rows;
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const guard = await requireMerchant(req);
  if (guard.error) return guard.error;

  const body = await req.json().catch(() => ({}));
  const report = String(body.report ?? "stats").toLowerCase();
  const days = Math.max(1, Math.min(Number(body.days ?? 1) || 1, 3650));
  // A range the owner picked wins over the period, the same rule the screen
  // follows, so the sheet and the screen always cover the same days.
  const from = (body.from ?? "").toString().trim();
  const to = (body.to ?? "").toString().trim();
  const range = /^\d{4}-\d{2}-\d{2}$/.test(from) && /^\d{4}-\d{2}-\d{2}$/.test(to)
    ? { p_from: from, p_to: to }
    : {};

  // The caller's own token: the stats functions check the caller's role and
  // would refuse the service role, which has no user.
  const client = userClient(req);

  let wb: XLSX.WorkBook;
  let filename: string;
  let rows = 0;

  try {
    if (report === "customers") {
      const { data, error } = await client.rpc("merchant_customers_export", { p_days: days, ...range });
      if (error) return json({ ok: false, error: error.message }, 400);
      const list = Array.isArray(data) ? data : [];
      const sheet = customerRows(list);
      rows = Math.max(sheet.length - 1, 0);
      wb = book([{ name: "العملاء", rows: sheet, cols: [26, 16, 18, 12, 12, 18, 14] }]);
      filename = `osman_customers_${new Date().toISOString().slice(0, 10)}.xlsx`;
    } else {
      const { data, error } = await client.rpc("merchant_stats", { p_days: days, ...range });
      if (error) return json({ ok: false, error: error.message }, 400);
      const stats = data ?? {};
      if (report === "zones") {
        const sheet = zoneRows(stats);
        rows = Math.max(sheet.length - 1, 0);
        wb = book([{ name: "المناطق", rows: sheet, cols: [26, 24, 12, 20, 14, 10, 14] }]);
        filename = `osman_zones_${new Date().toISOString().slice(0, 10)}.xlsx`;
      } else {
        const summary = summaryRows(stats);
        const products = productRows(stats);
        const payments = paymentRows(stats);
        const zones = zoneRows(stats);
        rows = Math.max(summary.length + products.length + payments.length + zones.length - 4, 0);
        wb = book([
          { name: "الملخص", rows: summary, cols: [34, 20] },
          { name: "المنتجات", rows: products, cols: [18, 40, 12] },
          { name: "الدفع", rows: payments, cols: [24, 14, 16] },
          { name: "المناطق", rows: zones, cols: [20, 24, 12, 14, 10, 10] },
        ]);
        filename = `osman_stats_${new Date().toISOString().slice(0, 10)}.xlsx`;
      }
    }
  } catch (error) {
    return json({ ok: false, error: String(error).slice(0, 300) }, 500);
  }

  const base64 = XLSX.write(wb, { type: "base64", bookType: "xlsx" });
  return json({ ok: true, filename, base64, rows });
});
