-- id: product_reviews_avatar
-- الاسم: صورة صاحب التقييم مع التقييم

-- A review carries the picture its author picked (1 to 6, the same six the
-- account screen offers). Nothing personal: no phone, no name beyond what the
-- customer already typed, and a review written before this column existed
-- simply has no picture and the app falls back to the first one.
--
-- The app tolerates the column being absent, so creating it changes nothing
-- until a review is written after it exists.

alter table public.product_reviews
  add column if not exists avatar_id smallint
  check (avatar_id is null or (avatar_id >= 1 and avatar_id <= 6));

comment on column public.product_reviews.avatar_id is
  'Which of the six ready avatars the author picked, 1-6. Null means the app shows the first one.';
