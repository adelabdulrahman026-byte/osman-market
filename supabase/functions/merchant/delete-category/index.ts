// merchant/delete-category — remove a category; its products keep selling
// with no category (category_id nulled first so the FK never rejects).
//
// Request : { "id": "category-id" }
// Response: { "ok": true }
import { adminClient, corsHeaders, json, requireMerchant } from "../../_shared/utils.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const guard = await requireMerchant(req);
  if (guard.error) return guard.error;

  const body = await req.json().catch(() => ({}));
  const id = (body["id"] ?? "").toString().trim();
  if (id.length === 0) return json({ ok: false, error: "missing category id" }, 400);

  const admin = adminClient();
  await admin.from("products").update({ category_id: null }).eq("category_id", id);
  const { error } = await admin.from("categories").delete().eq("id", id);
  if (error) return json({ ok: false, error: error.message }, 400);
  return json({ ok: true });
});
