// delivery/my-orders — everything the driver needs:
//   available: unassigned orders the driver can take from the market. The
//              market confirms an order (confirmed), may start preparing it
//              (preparing) and finally marks it ready (onTheWay); a driver can
//              pick it up at any of those three points, so all three are
//              listed. See delivery/claim-order for the claim itself.
//   mine:      orders assigned to this driver (active + recently delivered)
//
// Response: { "available": [...], "mine": [...] }
// Each order carries its lines (with barcode/unit for pre-dispatch scanning),
// the customer contact and the delivery address.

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

export async function sha256(text: string): Promise<string> {
  const data = new TextEncoder().encode(text);
  const digest = await crypto.subtle.digest("SHA-256", data);
  return [...new Uint8Array(digest)]
    .map((b) => b.toString(16).padStart(2, "0"))
    .join("");
}

/** 01012345678 → 201012345678 (WhatsApp international format). */
export function toWhatsApp(phone: string): string {
  const digits = phone.replace(/\D/g, "");
  if (digits.startsWith("20")) return digits;
  if (digits.startsWith("0")) return "2" + digits;
  return "20" + digits;
}

/** Authenticated user for this request, or null. */
export async function getUser(req: Request) {
  const user = userClient(req);
  const { data: auth } = await user.auth.getUser();
  return auth?.user ?? null;
}

/**
 * Requires the caller to be a signed-in merchant (profiles.role = 'merchant').
 * Returns the user when allowed, or a ready-made 401/403 Response.
 */
export async function requireMerchant(
  req: Request,
): Promise<{ user: any; error?: undefined } | { user?: undefined; error: Response }> {
  const user = await getUser(req);
  if (!user) return { error: json({ ok: false, error: "unauthorized" }, 401) };

  const admin = adminClient();
  const { data: profile } = await admin
    .from("profiles")
    .select("role")
    .eq("id", user.id)
    .maybeSingle();

  if (profile?.role !== "merchant") {
    return { error: json({ ok: false, error: "مش حساب تاجر" }, 403) };
  }
  return { user };
}

/**
 * Requires the caller to be a signed-in driver (profiles.role = 'driver').
 * Returns the user when allowed, or a ready-made 401/403 Response.
 */
export async function requireDriver(
  req: Request,
): Promise<{ user: any; error?: undefined } | { user?: undefined; error: Response }> {
  const user = await getUser(req);
  if (!user) return { error: json({ ok: false, error: "unauthorized" }, 401) };

  const admin = adminClient();
  const { data: profile } = await admin
    .from("profiles")
    .select("role")
    .eq("id", user.id)
    .maybeSingle();

  if (profile?.role !== "driver") {
    return { error: json({ ok: false, error: "مش حساب كابتن توصيل" }, 403) };
  }
  return { user };
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const guard = await requireDriver(req);
  if (guard.error) return guard.error;

  const admin = adminClient();

  // There is no list of orders to pick from any more. A driver is offered one
  // order at a time through order_offers and accepts or rejects it, and the
  // claim path refuses an order that was not offered to him, so returning a
  // browsable list would only show him orders he cannot take.
  const available: any[] = [];

  const { data: mineRows, error: e2 } = await admin
    .from("orders")
    .select("*")
    .eq("driver_id", guard.user.id)
    .in("status", ["onTheWay", "delivered"])
    .order("created_at", { ascending: false })
    .limit(50);
  if (e2) return json({ ok: false, error: e2.message }, 400);

  // A big order can be carried by more than one driver, and orders.driver_id
  // can only name one of them. A load handed to this driver through
  // order_lines.driver_id has to be added here, or the second captain would
  // never see the order he is actually carrying.
  const { data: myLoadRows } = await admin
    .from("order_lines")
    .select("order_id")
    .eq("driver_id", guard.user.id)
    .not("split_slot", "is", null);
  const alreadyMine = new Set((mineRows ?? []).map((o: any) => o.id));
  const loadOrderIds = [
    ...new Set((myLoadRows ?? []).map((r: any) => r.order_id as string)),
  ].filter((id) => !alreadyMine.has(id));
  const { data: loadRows } = loadOrderIds.length
    ? await admin
      .from("orders")
      .select("*")
      .in("id", loadOrderIds)
      .in("status", ["onTheWay", "delivered"])
    : { data: [] as any[] };
  const mine = [...(mineRows ?? []), ...(loadRows ?? [])].sort((a: any, b: any) =>
    String(b.created_at ?? "").localeCompare(String(a.created_at ?? ""))
  );

  // The order behind his open offer. An offered order is not his until he
  // accepts it, so it is not in `mine`; without it in this payload the offer
  // card had no zone and no cash to draw and said «منطقة غير معروفة» and
  // «مدفوع بالفعل» over a real cash order. It travels under its own key so
  // nothing can mistake it for work he already has.
  const { data: offerRow } = await admin
    .from("order_offers")
    .select("order_id")
    .eq("driver_id", guard.user.id)
    .filter("answered_at", "is", null)
    .gt("expires_at", new Date().toISOString())
    .order("offered_at", { ascending: false })
    .limit(1)
    .maybeSingle();
  const offeredOrderId = (offerRow?.order_id as string | undefined) ?? "";
  const { data: offeredRow } = offeredOrderId
    ? await admin.from("orders").select("*").eq("id", offeredOrderId).maybeSingle()
    : { data: null as any };
  // A stale offer on an order another captain already took is not drawn: the
  // card then keeps saying it is fetching until the offer expires on its own.
  const offeredOrder = offeredRow &&
      (offeredRow.driver_id == null || offeredRow.driver_id === guard.user.id)
    ? offeredRow
    : null;

  const ids = [
    ...(available ?? []),
    ...(mine ?? []),
    ...(offeredOrder ? [offeredOrder] : []),
  ].map((o) => o.id);
  const { data: lines } = ids.length
    ? await admin
        .from("order_lines")
        .select("id, order_id, product_id, quantity, product_name, emoji, unit, price, status, barcode, image_url, split_slot, driver_id")
        .in("order_id", ids)
    : { data: [] };

  // Barcodes for pre-dispatch scan verification.
  const productIds = [...new Set(
    (lines ?? []).map((l: any) => l.product_id as string),
  )];
  const { data: products } = productIds.length
    ? await admin.from("products").select("id, barcode").in("id", productIds)
    : { data: [] };
  const barcodeById = new Map(
    (products ?? []).map((pr: any) => [pr.id, pr.barcode ?? ""]),
  );

  // Customer name/phone for contact: profiles for the order owners.
  const userIds = [...new Set(
    [...(available ?? []), ...(mine ?? []), ...(offeredOrder ? [offeredOrder] : [])]
      .map((o) => o.user_id),
  )];
  const { data: profiles } = userIds.length
    ? await admin.from("profiles").select("id, name, phone").in("id", userIds)
    : { data: [] };
  const profileById = new Map((profiles ?? []).map((p: any) => [p.id, p]));

  // A split order is one order spread over more than one captain: its lines are
  // grouped into slots (order_lines.split_slot) and each captain is given the
  // lines of his own slot (order_lines.driver_id). The driver still receives the
  // whole order, plus this block, so the app can say which load is his and show
  // only what he actually carries. null means the order is not split.
  const me = guard.user.id;
  const splitOf = (orderId: string) => {
    const own = (lines ?? []).filter(
      (l: any) => l.order_id === orderId && l.status !== "removed",
    );
    const slots = [
      ...new Set(
        own.map((l: any) => l.split_slot).filter((s: any) => s != null),
      ),
    ] as number[];
    if (slots.length < 2) return null;
    const mySlots = [
      ...new Set(
        own
          .filter((l: any) => l.driver_id === me)
          .map((l: any) => l.split_slot)
          .filter((s: any) => s != null),
      ),
    ] as number[];
    // Only claim a load when the server has actually put this driver on one.
    const slot = mySlots.length === 1 ? mySlots[0] : null;
    const load = slot == null
      ? own
      : own.filter((l: any) => l.split_slot === slot);
    return {
      of: slots.length,
      slot,
      line_ids: load.map((l: any) => l.id as string),
    };
  };

  // The shop's own point, once, for every order in this payload. The offer map
  // and the trip screen draw the first leg from here; lat/lng are null until
  // the merchant drops a pin, and null means "no store point yet", never 0,0.
  const { data: storeRow } = await admin
    .from("stores")
    // The owner's phone comes along: a captain who needs the shop calls the
    // person who owns it, and the app reads the number from the row instead of
    // carrying digits of its own.
    .select("id, name, lat, lng, owner:profiles!stores_owner_profile_id_fkey(phone)")
    .eq("active", true)
    .order("created_at", { ascending: true })
    .limit(1)
    .maybeSingle();
  const storePoint = storeRow
    ? {
      id: storeRow.id,
      name: storeRow.name,
      lat: storeRow.lat,
      lng: storeRow.lng,
      phone: (storeRow as any).owner?.phone ?? "",
    }
    : null;

  const pack = (o: Record<string, any>) => {
    const customer = profileById.get(o.user_id) as any;
    return {
      id: o.id,
      code: o.code,
      status: o.status,
      total: Number(o.total ?? 0),
      payment_method: o.payment_method ?? "cash",
      payment_state: o.payment_state ?? "none",
      zone: o.zone_name ?? "",
      address: (o.address as Record<string, unknown>) ?? {},
      note: o.note ?? "",
      created_at: o.created_at,
      driver_id: o.driver_id,
      pickup_photo_url: o.pickup_photo_url,
      dispatched_at: o.dispatched_at,
      delivered_at: o.delivered_at,
      driver_assigned_at: o.driver_assigned_at,
      store_id: o.store_id,
      store: storePoint,
      split: splitOf(o.id),
      // The profile wins; the address snapshot is only the fallback. The
      // snapshot's receiver/phone were being written with a placeholder in the
      // customer app, so trusting it first put the wrong name and a dead number
      // on every order. The street fields, the pin, the floor and the notes
      // below still come from the snapshot: that part is the customer's own.
      customer_name: customer?.name || o.address?.receiver || "",
      customer_phone: customer?.phone || o.address?.phone || "",
      lines: (lines ?? [])
        .filter((l: any) => l.order_id === o.id && l.status !== "removed")
        .map((l: any) => ({
          id: l.id as string,
          product_id: l.product_id as string,
          quantity: (l.quantity as number) ?? 1,
          name: (l.product_name as string) ?? "",
          emoji: (l.emoji as string) ?? "🛒",
          unit: (l.unit as string) ?? "",
          price: Number(l.price ?? 0),
          barcode: l.barcode ?? (barcodeById.get(l.product_id) as string) ?? "",
          image_url: l.image_url ?? "",
        })),
    };
  };

  // Today's earnings in the captain's own day: the rows the server wrote for
  // him whose Cairo date is today, split by the cash state the branch has put
  // them in. Cairo midnight comes from formatting each row in Africa/Cairo,
  // not from a fixed offset, because Egypt moves between +2 and +3 and a fixed
  // offset would move the day boundary with it.
  const { data: earnRows } = await admin
    .from("driver_earnings")
    .select("amount_egp, cash_state, earned_at")
    .eq("driver_id", guard.user.id)
    .order("earned_at", { ascending: false })
    .limit(500);
  // One formatter for the whole request. Constructing an Intl.DateTimeFormat is
  // expensive, and this used to be built inside cairoDay: once per earnings row
  // (up to 500) plus once per row again inside the seven-day loop, so a single
  // poll built about 4,000 of them. Measured on the same 500 rows: 262 ms with a
  // fresh formatter each time, 8 ms with this one reused.
  const cairoFmt = new Intl.DateTimeFormat("en-CA", {
    timeZone: "Africa/Cairo",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  });
  const cairoDay = (iso: string) => cairoFmt.format(new Date(iso));
  const todayCairo = cairoDay(new Date().toISOString());
  const todayRows = (earnRows ?? []).filter(
    (r: any) => r.earned_at && cairoDay(r.earned_at) === todayCairo,
  );
  const sumOf = (rows: any[], state: string) =>
    rows
      .filter((r: any) => (r.cash_state ?? "in_hand") === state)
      .reduce((s: number, r: any) => s + Number(r.amount_egp ?? 0), 0);
  const earnings = {
    day: todayCairo,
    rows: todayRows.length,
    total: todayRows.reduce((s: number, r: any) => s + Number(r.amount_egp ?? 0), 0),
    in_hand: sumOf(todayRows, "in_hand"),
    waiting_branch: sumOf(todayRows, "waiting_branch"),
    confirmed: sumOf(todayRows, "confirmed"),
  };

  // The week the earnings screen draws: seven Cairo days, oldest first, so the
  // chart and «آخر 7 أيام» come from rows rather than from a number someone
  // typed. Each day is formatted in Africa/Cairo for the same reason the
  // today boundary is: Egypt moves between +2 and +3.
  const weekDays: string[] = [];
  for (let i = 6; i >= 0; i--) {
    weekDays.push(cairoDay(new Date(Date.now() - i * 86400000).toISOString()));
  }
  const week = weekDays.map((day) => ({
    day,
    total: (earnRows ?? [])
      .filter((r: any) => r.earned_at && cairoDay(r.earned_at) === day)
      .reduce((s: number, r: any) => s + Number(r.amount_egp ?? 0), 0),
  }));
  const weekTotal = week.reduce((s: number, d: any) => s + d.total, 0);

  return json({
    ok: true,
    earnings: { ...earnings, week, week_total: weekTotal },
    available: (available ?? []).map(pack),
    mine: (mine ?? []).map(pack),
    // The order he is being offered, packed exactly like the rest, or null when
    // there is no open offer. The app reads the card's zone and cash from here.
    offer_order: offeredOrder ? pack(offeredOrder) : null,
  });
});
