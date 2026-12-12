-- Existing installations need this migration before deploying category functions.
alter table public.categories add column if not exists image_url text not null default '';
alter table public.products add column if not exists stock integer not null default 100;
alter table public.products add column if not exists low_stock_threshold integer not null default 5 check (low_stock_threshold >= 0);
alter table public.zones add column if not exists delivery_fee numeric(10,2) not null default 12 check (delivery_fee >= 0);
alter table public.order_lines add column if not exists image_url text not null default '';
alter table public.order_lines add column if not exists barcode text not null default '';
alter table public.products add column if not exists vat_percent numeric(5,2) not null default 0 check (vat_percent >= 0 and vat_percent <= 100);
alter table public.products add column if not exists vat_included boolean not null default true;
alter table public.order_lines add column if not exists vat_percent numeric(5,2) not null default 0 check (vat_percent >= 0 and vat_percent <= 100);
alter table public.order_lines add column if not exists vat_included boolean not null default true;
alter table public.orders add column if not exists vat_amount numeric(10,2) not null default 0;
alter table public.orders add column if not exists vat_added numeric(10,2) not null default 0;
alter table public.zones add column if not exists polygon jsonb not null default '[]'::jsonb;
