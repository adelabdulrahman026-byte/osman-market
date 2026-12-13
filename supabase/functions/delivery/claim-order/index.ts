// delivery/claim-order — the driver takes an order from the market.
//
// Available orders are the unassigned ones in confirmed / preparing / onTheWay
// (see delivery/my-orders). The claim itself — assign driver, move to
// onTheWay, capture an authorized hold — lives in claim.ts so it can be tested
// without an HTTP server.
//
// Request : { "order_id": "..." }
// Response: { "ok": true }
import { adminClient, corsHeaders, json, requireDriver } from "../../_shared/utils.ts";
import { claimOrder } from "./claim.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const guard = await requireDriver(req);
  if (guard.error) return guard.error;

  const body = await req.json().catch(() => ({}));
  const result = await claimOrder(adminClient(), guard.user.id, body.order_id);
  return json(result.body, result.status);
});
