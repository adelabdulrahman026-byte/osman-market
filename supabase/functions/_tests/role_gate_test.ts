// Kept for the day the owner decides a merchant phone may shop in the customer
// app. Nothing in the app or the functions calls this helper right now: the
// three sign-in functions are back to their customer-only check, exactly as
// they were before b113, so this file only proves the helper itself behaves.
import { assertEquals } from "jsr:@std/assert@1";
import { isCustomerAppRole, customerAppRoles } from "../_shared/utils.ts";

Deno.test("a merchant-role profile would be accepted by the gate", () => {
  assertEquals(isCustomerAppRole("merchant"), true);
});

Deno.test("customer and driver roles pass too", () => {
  assertEquals(isCustomerAppRole("customer"), true);
  assertEquals(isCustomerAppRole("driver"), true);
});

Deno.test("unknown, empty and missing roles are refused", () => {
  for (const r of ["admin", "Customer", " customer", "", null, undefined, 0, {}]) {
    assertEquals(isCustomerAppRole(r), false, `refused: ${JSON.stringify(r)}`);
  }
});

Deno.test("the role list is exactly the three roles the schema allows", () => {
  assertEquals([...customerAppRoles], ["customer", "merchant", "driver"]);
});
