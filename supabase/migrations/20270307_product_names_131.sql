-- 20270307_product_names_131.sql
--
-- Product names: the 15 unnamed rows of «حلاقة», in id order, one batch.
--
-- Same rules as the batches before it. Shaving: foams, creams, razors and blades.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-12285 | فوم حلاقة بيج بن 200 مل
update public.products set name_en = 'Big Ben shaving foam 200 ml', name_fr = 'Mousse à raser Big Ben 200 ml' where id = 'pos-12285' and name_en is null;
-- pos-13394 | شفرات حلاقة بلاس دوركو 5+1
update public.products set name_en = 'Dorco Plus razor blades 5 plus 1', name_fr = 'Lames de rasoir Dorco Plus 5 plus 1' where id = 'pos-13394' and name_en is null;
-- pos-15475 | شفرات حلاقة هاش اب 3 شفرات
update public.products set name_en = 'Hash Up razor blades, 3 blades', name_fr = 'Lames de rasoir Hash Up, 3 lames' where id = 'pos-15475' and name_en is null;
-- pos-15904 | فوم حلاقة اكتيف مان 200 ملل
update public.products set name_en = 'Active Man shaving foam 200 ml', name_fr = 'Mousse à raser Active Man 200 ml' where id = 'pos-15904' and name_en is null;
-- pos-16856 | ماكينات حلاقة رجالي افوفا 5 قطع
update public.products set name_en = 'Afofa men''s razors, 5 pieces', name_fr = 'Rasoirs homme Afofa, 5 pièces' where id = 'pos-16856' and name_en is null;
-- pos-16857 | شفرات حلاقة نسائية افوفا 5 قطع
update public.products set name_en = 'Afofa women''s razor blades, 5 pieces', name_fr = 'Lames de rasoir femme Afofa, 5 pièces' where id = 'pos-16857' and name_en is null;
-- pos-17689 | شفرات حلاقة دوركو حريمى 10+2
update public.products set name_en = 'Dorco women''s razor blades 10 plus 2', name_fr = 'Lames de rasoir femme Dorco 10 plus 2' where id = 'pos-17689' and name_en is null;
-- pos-17693 | شفرات حلاقة دوركو رجالى 5+1
update public.products set name_en = 'Dorco men''s razor blades 5 plus 1', name_fr = 'Lames de rasoir homme Dorco 5 plus 1' where id = 'pos-17693' and name_en is null;
-- pos-2290 | كريم حلاقة انجرام ازرق 40جم
update public.products set name_en = 'Ingram blue shaving cream 40 g', name_fr = 'Crème à raser bleue Ingram 40 g' where id = 'pos-2290' and name_en is null;
-- pos-2294 | كريم حلاقة انجرام اخضر 40 جم
update public.products set name_en = 'Ingram green shaving cream 40 g', name_fr = 'Crème à raser verte Ingram 40 g' where id = 'pos-2294' and name_en is null;
-- pos-2314 | ماكينه حلاقه ناسيت
update public.products set name_en = 'Nacet razor', name_fr = 'Rasoir Nacet' where id = 'pos-2314' and name_en is null;
-- pos-2317 | ماكينه حلاقه جيليت بلو تو بلاس
update public.products set name_en = 'Gillette Blue II Plus razor', name_fr = 'Rasoir Gillette Blue II Plus' where id = 'pos-2317' and name_en is null;
-- pos-4369 | ماكينه حلاقة VIP كنترول جريب 1 ق
update public.products set name_en = 'VIP Control Grip razor, 1 piece', name_fr = 'Rasoir VIP Control Grip, 1 pièce' where id = 'pos-4369' and name_en is null;
-- pos-8975 | كريم حلاقة مان لوك نعناع 40جم خصم
update public.products set name_en = 'Man Look mint shaving cream 40 g, discount', name_fr = 'Crème à raser menthe Man Look 40 g, remise' where id = 'pos-8975' and name_en is null;
-- pos-8976 | كريم حلاقة مان لوك صبار 40جم خصم
update public.products set name_en = 'Man Look aloe shaving cream 40 g, discount', name_fr = 'Crème à raser aloès Man Look 40 g, remise' where id = 'pos-8976' and name_en is null;
