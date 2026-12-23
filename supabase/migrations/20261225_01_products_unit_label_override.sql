-- products.unit_label_override — the shop's own word for one unit.
--
-- The till owns products.unit and pos_sync_apply rewrites it on every cycle, so
-- a word typed by hand there is gone by the next sync. This column holds the
-- merchant's own word instead: the catalogue and the merchant editor read it
-- first and fall back to products.unit.
--
-- Applied to the live project on 2026-12-23. Additive and nullable; a product
-- without a word keeps using products.unit. 284 rows carry a hand-set word in
-- production today - merchant data, not schema, so it is not part of this
-- migration.
--
-- IF NOT EXISTS so a replay against the project that already has the column is
-- a no-op instead of an error.

alter table public.products
  add column if not exists unit_label_override text;
