-- 20270354_products_discount_active.sql
-- Not applied to the live project yet.
--
-- «جنب كل منتج زرار تشغيل/إلغاء للخصم»: the merchant switches one promotion off
-- without losing it. The till's online price stays on the row untouched, and
-- this flag decides whether the shop is running it, so switching it back on
-- restores the same number instead of asking for it again.
--
-- Everything that already carries an online price is running today, so the
-- column defaults to true: the customer app and the offers strip keep showing
-- the same discounts the moment this lands, with no backfill.
--
-- Reversible: alter table public.products drop column discount_active;

-- ١) عمود تشغيل/إلغاء الخصم على المنتج
alter table public.products
  add column if not exists discount_active boolean not null default true;

-- ٢) وصف العمود، عشان اللي يفتح الجدول بعدين يعرف معناه
comment on column public.products.discount_active is
  'هل الخصم شغال على المنتج. القيمة بتفضل موجودة في online_price لو اتقفل.';
