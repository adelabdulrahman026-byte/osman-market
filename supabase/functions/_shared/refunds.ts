// The money maths behind a difference refund, with no Deno, no network and no
// database in it, so the rules can be read and tested on their own.
//
// The owner's plan charges the order in full at checkout and settles the
// difference after the market weighs and packs. When the price went down the
// difference goes back to the card — and that refund is a *partial* refund of
// the order, not the end of it: the order stays paid, the customer keeps the
// rest of the charge, and the order is still the market's to deliver.
//
// Every amount here is in pounds, not cents, and is rounded to two decimals so
// a float artefact can never make a partial refund look like a full one.

export function round2(value: number): number {
  return Math.round((Number(value) || 0) * 100) / 100;
}

export interface RefundSplit {
  /** What this callback actually returned, in pounds. */
  amount: number;
  /** Everything returned for this order so far, after this callback. */
  refunded: number;
  /** What is still owed back to the customer. */
  remaining: number;
  /** The whole charge is back: the order is refunded. */
  full: boolean;
  /** The callback claims more than was ever charged: a person must look. */
  over: boolean;
}

export function splitRefund(opts: {
  capturedAmount: number;
  alreadyRefunded: number;
  refundAmount: number;
}): RefundSplit {
  const captured = round2(Math.max(0, opts.capturedAmount));
  const already = round2(Math.max(0, opts.alreadyRefunded));
  const amount = round2(Math.max(0, opts.refundAmount));

  if (captured <= 0) {
    // Nothing was ever charged on this order, so any refund is a puzzle rather
    // than a full refund.
    return { amount, refunded: amount, remaining: 0, full: false, over: true };
  }

  const refunded = round2(already + amount);
  const over = refunded > captured + 0.005;
  const full = !over && refunded >= captured - 0.005;
  return {
    amount,
    refunded,
    remaining: Math.max(0, round2(captured - Math.min(refunded, captured))),
    full,
    over,
  };
}

/** How much of the charge can still go back, given what already has. */
export function refundableAmount(
  capturedAmount: number,
  alreadyRefunded: number,
): number {
  const captured = round2(Math.max(0, capturedAmount));
  const already = round2(Math.max(0, alreadyRefunded));
  return Math.max(0, round2(captured - Math.min(already, captured)));
}

/** The difference between what was charged and what the order finally costs. */
export function priceDifference(chargedAmount: number, finalAmount: number): number {
  return round2((Number(finalAmount) || 0) - (Number(chargedAmount) || 0));
}
