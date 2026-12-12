# DEPLOYMENT.md — تشغيل عثمان ماركت على سيرفر حقيقي

Steps in order. Everything is copy-paste runnable.

## 1. Supabase project

1. Create a project at supabase.com (region closest to Egypt: eu-central-1).
2. Note the project URL and the anon key (Settings → API). The service-role
   key stays server-side only.

## 2. Database schema

For a **fresh** project: run `supabase/schema.sql` once in the SQL editor —
it creates every table, policy, trigger, storage bucket and publication
through Stage 4.

For the **existing live database** (schema.sql uses create-if-not-exists,
which never alters live tables), apply the per-stage changes in this order:

### Stage 0 — core fixes
```sql
alter table public.products add column if not exists subtitle text not null default '';
-- order_lines FK + created_at + dedupe:
alter table public.order_lines add column if not exists created_at timestamptz not null default now();
alter table public.order_lines
  drop constraint if exists order_lines_product_id_fkey,
  add constraint order_lines_product_id_fkey foreign key (product_id) references public.products(id);
create unique index if not exists order_lines_order_product_idx
  on public.order_lines (order_id, product_id);
alter table public.notifications drop constraint if exists notifications_kind_check;
alter table public.notifications add constraint notifications_kind_check
  check (kind in ('order','offer','account','zone','payment','promo','system'));
```

### Stage 1 — photos + barcodes
```sql
alter table public.products
  add column if not exists barcode text,
  add column if not exists image_url text;
-- then re-run the "Product images storage" section of schema.sql
-- (creates the product-images bucket + policies; safe to re-run)
```

### Stage 2 — substitutions
```sql
alter table public.order_lines
  add column if not exists status text not null default 'ok',
  add column if not exists substitute_product_id uuid references public.products(id),
  add column if not exists substitute_name text,
  add column if not exists substitute_price numeric,
  add column if not exists substitute_image_url text;
alter table public.order_lines drop constraint if exists order_lines_status_check;
alter table public.order_lines add constraint order_lines_status_check
  check (status in ('ok','substitute_offered','substituted','removed'));
alter table public.notifications drop constraint if exists notifications_kind_check;
alter table public.notifications add constraint notifications_kind_check
  check (kind in ('order','offer','account','zone','payment','promo','system','substitution'));
```

### Stage 3 — delivery + chat
```sql
alter table public.profiles drop constraint if exists profiles_role_check;
alter table public.profiles add constraint profiles_role_check
  check (role in ('customer','merchant','driver'));
alter table public.orders
  add column if not exists driver_id uuid references public.profiles(id),
  add column if not exists driver_name text,
  add column if not exists driver_phone text,
  add column if not exists pickup_photo_url text,
  add column if not exists dispatched_at timestamptz,
  add column if not exists delivered_at timestamptz;
-- then re-run from schema.sql:
--   * the "Order chat" section (order_messages table + policies + publication)
--   * the orders_select_driver policy
--   * the "Order pickup photos storage" section (order-photos bucket)
```

### Stage 4 — offers + content policies
```sql
-- re-run from schema.sql: the "Popup offers (market-controlled)" section
-- (offers table + offers_read + banners/zones/offers merchant write policies)
```

## 3. Edge functions

```bash
supabase login
supabase link --project-ref <project-ref>

supabase functions deploy \
  whatsapp-otp verify-whatsapp-otp \
  payment-authorize payment-capture payment-webhook respond-substitution \
  merchant/set-me merchant/my-orders merchant/my-products \
  merchant/upsert-products merchant/confirm-order merchant/reject-order \
  merchant/update-status merchant/propose-substitute \
  delivery/set-me delivery/my-orders delivery/claim-order \
  delivery/dispatch-order delivery/complete-order
```

## 4. Secrets

```bash
# WhatsApp OTP (current pilot provider)
supabase secrets set WHATSAPP_PILOT_TOKEN=... WHATSAPP_PILOT_SENDER=...

# Staff onboarding (recommended — without them anyone can self-promote)
supabase secrets set MERCHANT_INVITE_CODE=<pick-one> DELIVERY_INVITE_CODE=<pick-one>

# Payments — Paymob (the Egypt route). Without these the app runs the
# built-in demo gateway; nothing real is ever charged.
supabase secrets set PAYMENT_PROVIDER=paymob \
  PAYMOB_API_KEY=... \
  PAYMOB_CARD_INTEGRATION_ID=... \
  PAYMOB_IFRAME_ID=... \
  PAYMOB_HMAC=...
# optional: Fawry-through-Paymob
supabase secrets set PAYMOB_FAWRY_INTEGRATION_ID=...

# Webhook: in the Paymob dashboard set the transaction callback to
#   https://<project>.supabase.co/functions/v1/payment-webhook?hmac=...
# (Paymob appends the hmac itself; PAYMOB_HMAC verifies it.)
```

Legacy custom gateway (only if not using Paymob):
`PAYMENT_BASE_URL`, `PAYMENT_SECRET_KEY`, `PAYMENT_WEBHOOK_SECRET`.

## 5. App configuration + build

```bash
flutter pub get

SUPABASE="--dart-define=SUPABASE_URL=https://<project>.supabase.co \
          --dart-define=SUPABASE_ANON_KEY=<anon-key>"

flutter run $SUPABASE                       # customer app, dev
MERCHANT_BUILD=1 flutter run -t lib/main_merchant.dart $SUPABASE --dart-define=MERCHANT=true
DELIVERY_BUILD=1 flutter run $SUPABASE --dart-define=DELIVERY=true
```

Release builds for all three apps + the web storefront + iOS: **BUILD.md**.

## 6. First-run checklist

1. Sign into the market app with the merchant phone → enter
   MERCHANT_INVITE_CODE if set → the account becomes the merchant.
2. Same for each driver in the delivery app with DELIVERY_INVITE_CODE.
3. Market app → المنتجات: upload the Excel sheet (template downloadable
   in-app), add photos/barcodes.
4. Market app → المحتوى: create zones, banners and the first popup offer.
5. Place a test order from the customer app → confirm in the market app →
   claim it in the delivery app → scan, photo, dispatch, deliver.
6. Payment: without Paymob secrets everything runs in demo-hold mode —
   no real money moves. With secrets, test with Paymob's test card first.
