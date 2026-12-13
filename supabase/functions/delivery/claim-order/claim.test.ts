// Tests for the delivery claim: assign + move to onTheWay atomically, and
// release the claim again when the customer's hold cannot be captured.
//
//   deno test -A supabase/functions/delivery/claim-order/claim.test.ts
import { assert, assertEquals } from "jsr:@std/assert@1";
import { CLAIMABLE, claimOrder } from "./claim.ts";

type Call = {
  table: string;
  op: "select" | "update" | "insert";
  patch?: Record<string, unknown>;
  row?: Record<string, unknown>;
  filters: Record<string, unknown>;
};

const DRIVER = "driver-uuid";

function fakeAdmin(script: {
  claimResult: { data: any; error?: any };
  beforeStatus?: string;
}) {
  const calls: Call[] = [];

  const resolveMaybe = (call: Call) => {
    if (call.table === "profiles") {
      return { data: { name: "اخمد", phone: "01555555555" }, error: null };
    }
    if (call.table === "driver_vehicles") {
      return {
        data: { vehicle_type: "motorcycle", model: "Honda", plate_number: "1234" },
        error: null,
      };
    }
    if (call.table === "orders" && call.op === "select") {
      return {
        data: script.beforeStatus ? { status: script.beforeStatus } : null,
        error: null,
      };
    }
    if (call.table === "orders" && call.op === "update") {
      return script.claimResult;
    }
    return { data: null, error: null };
  };

  const admin = {
    from(table: string) {
      const call: Call = { table, op: "select", filters: {} };
      calls.push(call);
      const builder: any = {
        select: () => builder,
        eq: (k: string, v: unknown) => {
          call.filters[`eq:${k}`] = v;
          return builder;
        },
        is: (k: string, v: unknown) => {
          call.filters[`is:${k}`] = v;
          return builder;
        },
        in: (k: string, v: unknown) => {
          call.filters[`in:${k}`] = v;
          return builder;
        },
        order: () => builder,
        limit: () => builder,
        update: (patch: Record<string, unknown>) => {
          call.op = "update";
          call.patch = patch;
          return builder;
        },
        insert: (row: Record<string, unknown>) => {
          call.op = "insert";
          call.row = row;
          return builder;
        },
        maybeSingle: () => Promise.resolve(resolveMaybe(call)),
        then: (res: any, rej: any) =>
          Promise.resolve({ data: null, error: null }).then(res, rej),
      };
      return builder;
    },
  };

  return { admin, calls };
}

const claimWrites = (calls: Call[]) =>
  calls.filter((c) =>
    c.table === "orders" && c.op === "update" && c.patch?.driver_id === DRIVER
  );

const releaseWrites = (calls: Call[]) =>
  calls.filter((c) =>
    c.table === "orders" && c.op === "update" && c.patch?.driver_id === null
  );

const notifications = (calls: Call[]) =>
  calls.filter((c) => c.table === "notifications" && c.op === "insert");

Deno.test("claim assigns the driver and moves the order to onTheWay", async () => {
  const claimed = {
    id: "order-1",
    code: "OSM-2001",
    user_id: "customer-1",
    total: 120,
    payment_state: "none",
    status: "onTheWay",
    driver_id: DRIVER,
  };
  const { admin, calls } = fakeAdmin({
    claimResult: { data: claimed, error: null },
    beforeStatus: "confirmed",
  });

  const result = await claimOrder(admin, DRIVER, "order-1");

  assertEquals(result.status, 200);
  assertEquals(result.body.ok, true);

  const writes = claimWrites(calls);
  assertEquals(writes.length, 1, "exactly one claim update");
  assertEquals(writes[0].patch!.status, "onTheWay");
  assertEquals(writes[0].patch!.driver_name, "اخمد");
  assertEquals(writes[0].patch!.driver_phone, "01555555555");
  assertEquals(writes[0].patch!.driver_plate_number, "1234");
  assertEquals(writes[0].filters["is:driver_id"], null);
  assertEquals(writes[0].filters["in:status"], CLAIMABLE);
  assertEquals(releaseWrites(calls).length, 0, "nothing released");
  assertEquals(notifications(calls).length, 1, "customer told");
});

Deno.test("an order already taken by another driver is refused", async () => {
  const { admin, calls } = fakeAdmin({
    claimResult: { data: null, error: null },
    beforeStatus: "confirmed",
  });

  const result = await claimOrder(admin, DRIVER, "order-1");

  assertEquals(result.status, 409);
  assertEquals(notifications(calls).length, 0);
  assertEquals(releaseWrites(calls).length, 0);
});

Deno.test("a failed capture releases the claim back to confirmed", async () => {
  Deno.env.set("PAYMENT_BASE_URL", "http://127.0.0.1:9");
  try {
    const claimed = {
      id: "order-2",
      code: "OSM-2002",
      user_id: "customer-2",
      total: 80,
      payment_state: "authorized",
      payment_reference: "ref-2",
      status: "onTheWay",
      driver_id: DRIVER,
    };
    const { admin, calls } = fakeAdmin({
      claimResult: { data: claimed, error: null },
      beforeStatus: "confirmed",
    });

    const result = await claimOrder(admin, DRIVER, "order-2");

    assertEquals(result.status, 502);
    assertEquals(result.body.ok, false);
    const releases = releaseWrites(calls);
    assertEquals(releases.length, 1, "claim released");
    assertEquals(releases[0].patch!.status, "confirmed");
    assertEquals(releases[0].filters["eq:driver_id"], DRIVER);
    assertEquals(notifications(calls).length, 0, "customer not told about a claim that did not happen");
  } finally {
    Deno.env.delete("PAYMENT_BASE_URL");
  }
});

Deno.test("claimable statuses are the three the list shows", () => {
  assertEquals(CLAIMABLE, ["confirmed", "preparing", "onTheWay"]);
});
