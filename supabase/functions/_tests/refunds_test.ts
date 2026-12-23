// The difference refund, in numbers.
//
// The plan charges the order in full at checkout and settles the difference
// after weighing. The only thing that can go wrong quietly is the arithmetic:
// a difference refund read as a full one would mark a delivered order as
// refunded, and a full refund read as partial would leave a cancelled order
// looking paid. These are the rules, tested on their own.
import { assertEquals } from "jsr:@std/assert@1";
import {
  priceDifference,
  refundableAmount,
  splitRefund,
} from "../_shared/refunds.ts";

Deno.test("a refund of the difference leaves the order paid", () => {
  // 112 charged, 12 back: the order is still paid, 100 is still charged.
  const split = splitRefund({
    capturedAmount: 112,
    alreadyRefunded: 0,
    refundAmount: 12,
  });
  assertEquals(split.full, false);
  assertEquals(split.over, false);
  assertEquals(split.refunded, 12);
  assertEquals(split.remaining, 100);
});

Deno.test("a refund of the whole charge closes the order", () => {
  const split = splitRefund({
    capturedAmount: 112,
    alreadyRefunded: 0,
    refundAmount: 112,
  });
  assertEquals(split.full, true);
  assertEquals(split.remaining, 0);
});

Deno.test("two difference refunds that add up to the charge are a full one", () => {
  const first = splitRefund({
    capturedAmount: 112,
    alreadyRefunded: 0,
    refundAmount: 12,
  });
  assertEquals(first.full, false);
  const second = splitRefund({
    capturedAmount: 112,
    alreadyRefunded: first.refunded,
    refundAmount: 100,
  });
  assertEquals(second.full, true);
  assertEquals(second.refunded, 112);
});

Deno.test("a callback that claims more than was charged is flagged, not applied", () => {
  const split = splitRefund({
    capturedAmount: 112,
    alreadyRefunded: 12,
    refundAmount: 200,
  });
  assertEquals(split.over, true);
  assertEquals(split.full, false);
});

Deno.test("a refund on an order with no charge is a puzzle, not a full refund", () => {
  const split = splitRefund({
    capturedAmount: 0,
    alreadyRefunded: 0,
    refundAmount: 12,
  });
  assertEquals(split.over, true);
  assertEquals(split.full, false);
});

Deno.test("pennies do not turn a difference into a full refund", () => {
  const split = splitRefund({
    capturedAmount: 112,
    alreadyRefunded: 0,
    refundAmount: 111.99,
  });
  assertEquals(split.full, false);
  assertEquals(split.remaining, 0.01);
});

Deno.test("what can still go back is the charge minus what already did", () => {
  assertEquals(refundableAmount(112, 0), 112);
  assertEquals(refundableAmount(112, 12), 100);
  assertEquals(refundableAmount(112, 112), 0);
  assertEquals(refundableAmount(112, 200), 0);
});

Deno.test("the difference is the final price minus what is still charged", () => {
  assertEquals(priceDifference(112, 124.5), 12.5);
  assertEquals(priceDifference(112, 100), -12);
  assertEquals(priceDifference(112, 112), 0);
});
