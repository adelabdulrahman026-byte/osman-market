// sms.ts — the only place that talks to an SMS provider for the phone code.
//
// The app asks for the code by SMS, and WhatsApp is the fallback when the SMS
// cannot be delivered. Which provider sends is decided by the environment, so
// connecting a real account later is a secret change, not a code change:
//
//   SMS_PROVIDER=stub     (default) sends nothing, reports that it would
//   SMS_PROVIDER=twilio   TWILIO_ACCOUNT_SID, TWILIO_AUTH_TOKEN, TWILIO_FROM
//   SMS_PROVIDER=vonage   VONAGE_API_KEY, VONAGE_API_SECRET, VONAGE_FROM
//   SMS_PROVIDER=generic  SMS_HTTP_URL, SMS_HTTP_TOKEN, SMS_HTTP_SENDER
//
// Nothing here logs the message text or the code.

export type SmsOutcome =
  | { sent: true; provider: string; messageId?: string }
  | { sent: false; provider: string; reason: string };

const TIMEOUT_MS = 8000;

function env(name: string): string {
  return (Deno.env.get(name) ?? "").trim();
}

/** A local Egyptian number in the form providers want: +20 and nine digits. */
export function toE164Egypt(phone: string): string {
  const digits = phone.replace(/\D/g, "");
  const local = digits.startsWith("20") ? digits.slice(2) : digits;
  return `+20${local.replace(/^0+/, "")}`;
}

export function smsProviderName(): string {
  return env("SMS_PROVIDER").toLowerCase() || "stub";
}

/** True when the chosen provider has everything it needs to send. */
export function smsConfigured(): boolean {
  switch (smsProviderName()) {
    case "twilio":
      return !!(env("TWILIO_ACCOUNT_SID") && env("TWILIO_AUTH_TOKEN") &&
        env("TWILIO_FROM"));
    case "vonage":
      return !!(env("VONAGE_API_KEY") && env("VONAGE_API_SECRET") &&
        env("VONAGE_FROM"));
    case "generic":
      return !!(env("SMS_HTTP_URL") && env("SMS_HTTP_TOKEN"));
    case "stub":
      return true;
    default:
      return false;
  }
}

async function post(
  url: string,
  headers: Record<string, string>,
  body: unknown,
): Promise<{ ok: boolean; status: number; text: string }> {
  const res = await fetch(url, {
    method: "POST",
    headers,
    body: JSON.stringify(body),
    signal: AbortSignal.timeout(TIMEOUT_MS),
  });
  const text = await res.text();
  return { ok: res.ok, status: res.status, text };
}

/**
 * Sends one SMS. Never throws: a provider that is missing, slow or refusing
 * comes back as `sent: false` with a short reason, and the caller decides
 * whether to fall back to WhatsApp.
 */
export async function sendSms(
  phone: string,
  text: string,
): Promise<SmsOutcome> {
  const provider = smsProviderName();
  const to = toE164Egypt(phone);

  if (provider === "stub") {
    // Deliberately silent: this is the state before the store has an SMS
    // account, and the caller treats it as "could not deliver".
    return { sent: false, provider, reason: "stub_not_delivering" };
  }

  if (!smsConfigured()) {
    return { sent: false, provider, reason: "not_configured" };
  }

  try {
    if (provider === "twilio") {
      const sid = env("TWILIO_ACCOUNT_SID");
      const auth = btoa(`${sid}:${env("TWILIO_AUTH_TOKEN")}`);
      const res = await post(
        `https://api.twilio.com/2010-04-01/Accounts/${sid}/Messages.json`,
        {
          "Content-Type": "application/x-www-form-urlencoded",
          Authorization: `Basic ${auth}`,
        },
        new URLSearchParams({
          To: to,
          From: env("TWILIO_FROM"),
          Body: text,
        }),
      );
      if (!res.ok) {
        console.error("twilio error", res.status, res.text.slice(0, 200));
        return { sent: false, provider, reason: `twilio_${res.status}` };
      }
      return { sent: true, provider };
    }

    if (provider === "vonage") {
      const res = await post(
        "https://rest.nexmo.com/sms/json",
        { "Content-Type": "application/json" },
        {
          api_key: env("VONAGE_API_KEY"),
          api_secret: env("VONAGE_API_SECRET"),
          from: env("VONAGE_FROM"),
          to: to.replace("+", ""),
          text,
          type: "unicode",
        },
      );
      if (!res.ok) {
        console.error("vonage error", res.status, res.text.slice(0, 200));
        return { sent: false, provider, reason: `vonage_${res.status}` };
      }
      return { sent: true, provider };
    }

    if (provider === "generic") {
      const res = await post(
        env("SMS_HTTP_URL"),
        {
          "Content-Type": "application/json",
          Authorization: `Bearer ${env("SMS_HTTP_TOKEN")}`,
        },
        { to, text, sender: env("SMS_HTTP_SENDER") || undefined },
      );
      if (!res.ok) {
        console.error("sms http error", res.status, res.text.slice(0, 200));
        return { sent: false, provider, reason: `http_${res.status}` };
      }
      return { sent: true, provider };
    }

    return { sent: false, provider, reason: "unknown_provider" };
  } catch (error) {
    console.error("sms provider unreachable", provider, String(error));
    return { sent: false, provider, reason: "unreachable" };
  }
}
