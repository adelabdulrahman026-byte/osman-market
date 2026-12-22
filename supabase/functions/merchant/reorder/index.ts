// merchant/reorder — number a table's rows 1, 2, 3… in the order the merchant
// arranged them, in one call.
//
// Request : { "table": "categories" | "brands", "ids": string[] }
// Response: { "ok": true, "count": number }
//
// Categories keep their order in `sort`; brands keep theirs in `featured_sort`,
// the column the catalogue already has. No new column, no migration.
import { adminClient, corsHeaders, json, requireMerchant } from "../../_shared/utils.ts";

const COLUMNS: Record<string, string> = {
  categories: "sort",
  brands: "featured_sort",
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const guard = await requireMerchant(req);
  if (guard.error) return guard.error;

  const body = await req.json().catch(() => ({}));
  const table = (body["table"] ?? "").toString().trim();
  const column = COLUMNS[table];
  if (!column) return json({ ok: false, error: "جدول غير معروف" }, 400);

  const ids = Array.isArray(body["ids"])
    ? (body["ids"] as unknown[]).map((v) => v?.toString() ?? "").filter((v) => v.length > 0)
    : [];
  if (ids.length === 0) return json({ ok: false, error: "مفيش ترتيب" }, 400);
  if (ids.length > 2000) return json({ ok: false, error: "الترتيب كبير أوي" }, 400);

  const admin = adminClient();
  for (let i = 0; i < ids.length; i++) {
    const { error } = await admin
      .from(table)
      .update({ [column]: i + 1 })
      .eq("id", ids[i]);
    if (error) {
      return json({ ok: false, error: `مقدرناش نحفظ ترتيب ${ids[i]}: ${error.message}` }, 400);
    }
  }
  return json({ ok: true, count: ids.length });
});
