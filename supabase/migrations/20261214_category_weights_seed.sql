-- 20261214_category_weights_seed.sql
-- Seeds category_weight_grams for every category real products carry, so a
-- product with no weight_grams falls back to a tuned figure instead of a guess.
-- Idempotent: re-running updates grams. Figures are per SINGLE retail unit as the
-- catalog sells it (the catalog sells water as bottles, not cartons). The merchant
-- can override any row, and a product-level weight_grams always wins.

insert into public.category_weight_grams (category_id, grams)
select t.category_id, case
    when n ~ 'مياه|ماء' then 1600
    when n ~ 'عطارة|عطاره' then 100
    when n ~ 'مخبوز' then 400
    when n ~ 'حلوي|حلويات|سناكس|بسكويت|شيكولاتة|شوكولاتة|ايس كريم|ياميش' then 200
    when n ~ 'عصير|عصائر|juice' then 1000
    when n ~ 'غازي' then 1000
    when n ~ 'مشروب|نسكافيه|قهوة|شاي|اعشاب|أعشاب|طاقة|رمضان' then 300
    when n ~ 'مجمد|فروزن|frozen|فراخ|لحوم|اسماك|أسماك' then 1000
    when n ~ 'جبن|البان|ألبان|زبادي|زبادى|dairy|فريش|fresh' then 500
    when n ~ 'خضرو|فاكه|veg' then 1000
    when n ~ 'زيوت|زيت' then 900
    when n ~ 'منظف|نظافة' then 1500
    when n ~ 'عناية|شعر|اسنان|أسنان|مزيل|حلاقة|يدين|فوط|حفاضات|معطرات' then 400
    when n ~ 'موازين' then 1500
    when n ~ 'تجميل|cosmetic' then 300
    when n ~ 'ورقيات|tissue' then 400
    when n ~ 'مكرونة|نودلز|بقوليات|بقالة|معلبات|معلبه' then 500
    when n ~ 'فكة' then 100
    when n ~ 'العاب|أطفال|اطفال|baby' then 500
    when n ~ 'بطاريات' then 200
    else 800
  end from (select distinct category_id from public.products where category_id is not null) t left join public.categories c on c.id = t.category_id cross join lateral (select coalesce(c.name,'')||' '||coalesce(t.category_id,'') as n) x
on conflict (category_id) do update set grams = excluded.grams, updated_at = now();