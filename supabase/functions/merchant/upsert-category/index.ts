// merchant/upsert-category — create or rename a catalog category.
//
// Request : { "id"?: string (empty = create), "name": string, "emoji"?: string, "sort"?: number }
// Response: { "ok": true, "id": "category-id" }
import { adminClient, corsHeaders, json, requireMerchant } from "../../_shared/utils.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const guard = await requireMerchant(req);
  if (guard.error) return guard.error;

  const body = await req.json().catch(() => ({}));
  const name = (body["name"] ?? "").toString().trim();
  if (name.length === 0) return json({ ok: false, error: "missing category name" }, 400);

  const emoji = (body["emoji"] ?? "").toString().trim() || "🛒";
  const sort = Number(body["sort"] ?? 0);
  let id = (body["id"] ?? "").toString().trim();
  if (id.length === 0) {
    id = `c_${name}`.replaceAll(" ", "_");
  }

  const admin = adminClient();
  const { error } = await admin.from("categories").upsert(
    { id, name, emoji, sort, image_url: (body["image_url"] ?? "").toString() },
    { onConflict: "id", ignoreDuplicates: false },
  );
  if (error) return json({ ok: false, error: error.message }, 400);
  return json({ ok: true, id });
});
