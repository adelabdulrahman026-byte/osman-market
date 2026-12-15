// delivery/report-problem — a captain on the road tells the branch that
// something went wrong at the customer's door: the customer is not answering,
// the address is wrong, or he cannot find the place.
//
// Request:  { "order_id": "<uuid>", "problem": "<one of PROBLEMS>" }
// Response: { "ok": true, "id": "<complaint id>" }
//           { "ok": false, "error": "<sentence>" } with a 4xx
//
// One row in complaints per tap, and the three checks below are the whole of
// it: the caller is the driver carrying that order, the order is still on the
// way, and the problem is one of the three labels the app draws. The phone
// written on the row is the caller's own profile phone, never a number sent
// from the phone, so a captain cannot file a complaint in someone else's name.

// Self-contained on purpose: the dashboard editor cannot deploy a function that
// imports the _shared directory, so the helpers it needs are copied below and
// must stay identical to supabase/functions/_shared/utils.ts.
import { createClient } from "npm:@supabase/supabase-js@2";

export const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

export function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

/** Service-role client: bypasses RLS. Only used inside edge functions. */
export function adminClient() {
  return createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    { auth: { persistSession: false } },
  );
}

/** Client bound to the caller's JWT so RLS applies. */
export function userClient(req: Request) {
  return createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_ANON_KEY")!,
    {
      global: { headers: { Authorization: req.headers.get("Authorization") ?? "" } },
      auth: { persistSession: false },
    },
  );
}

/** Authenticated user for this request, or null. */
export async function getUser(req: Request) {
  const user = userClient(req);
  const { data: auth } = await user.auth.getUser();
  return auth?.user ?? null;
}

// The three labels the trip sheet draws. The server refuses anything else so
// the merchant's complaints list can never fill with text a build invented.
export const PROBLEMS = [
  "العميل مش بيرد",
  "العنوان غلط",
  "مش لاقي المكان",
];

// complaints.kind for this path. The merchant already reads that column.
export const KIND = "delivery_problem";

// The status an order has to be in for a captain to be standing at a door.
export const ON_THE_WAY = "onTheWay";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") {
    return json({ ok: false, error: "method not allowed" }, 405);
  }

  const user = await getUser(req);
  if (!user) return json({ ok: false, error: "unauthorized" }, 401);

  let body: Record<string, unknown> = {};
  try {
    body = await req.json();
  } catch {
    return json({ ok: false, error: "bad json" }, 400);
  }

  const orderId = String(body?.order_id ?? "").trim();
  const problem = String(body?.problem ?? "").trim();
  if (!orderId) return json({ ok: false, error: "order_id مطلوب" }, 400);
  if (!PROBLEMS.includes(problem)) {
    return json({ ok: false, error: "نوع المشكلة مش معروف" }, 400);
  }

  const admin = adminClient();

  // The caller's own row: role and the phone the branch will call back.
  const { data: profile } = await admin
    .from("profiles")
    .select("id, role, phone")
    .eq("id", user.id)
    .maybeSingle();
  if (!profile || profile.role !== "driver") {
    return json({ ok: false, error: "مش حساب كابتن توصيل" }, 403);
  }
  const phone = String(profile.phone ?? "").trim();

  const { data: order } = await admin
    .from("orders")
    .select("id, code, status, driver_id")
    .eq("id", orderId)
    .maybeSingle();
  if (!order) return json({ ok: false, error: "الطلب مش موجود" }, 404);

  // Carrying it means orders.driver_id is his, or a load of a split order is
  // his through order_lines.driver_id. Same rule my-orders uses to build the
  // list, so a captain cannot report on an order he cannot see.
  let carrying = order.driver_id === user.id;
  if (!carrying) {
    const { data: load } = await admin
      .from("order_lines")
      .select("id")
      .eq("order_id", orderId)
      .eq("driver_id", user.id)
      .limit(1);
    carrying = (load ?? []).length > 0;
  }
  if (!carrying) return json({ ok: false, error: "الطلب ده مش عليك" }, 403);

  if (order.status !== ON_THE_WAY) {
    return json({ ok: false, error: "الطلب مش في الطريق" }, 409);
  }

  // The complaints table has no order_id column, so the id goes in note: the
  // code alone would not survive a re-used or edited code, and whoever
  // reconciles the complaint needs the exact order.
  const { data: row, error } = await admin
    .from("complaints")
    .insert({
      phone,
      kind: KIND,
      reason: problem,
      note: orderId,
      order_code: order.code ?? "",
    })
    .select("id")
    .maybeSingle();
  if (error) return json({ ok: false, error: error.message }, 400);

  return json({ ok: true, id: row?.id ?? null });
});
