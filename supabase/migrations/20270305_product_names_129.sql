-- 20270305_product_names_129.sql
--
-- Product names: the 20 unnamed rows of «ملمعات», in id order, one batch.
--
-- Same rules as the batches before it. Polishes: glass, furniture, wood and shoe, mostly Maxil, Pledge, Glassy and Farida.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-12854 | ملمع موبيليا رشاش فايتر فلاش 500 مل
update public.products set name_en = 'Fighter Flash furniture polish spray 500 ml', name_fr = 'Cire meubles en spray Fighter Flash 500 ml' where id = 'pos-12854' and name_en is null;
-- pos-12885 | ملمع زجاج جلاسي 600 ملل
update public.products set name_en = 'Glassy glass cleaner 600 ml', name_fr = 'Nettoyant vitres Glassy 600 ml' where id = 'pos-12885' and name_en is null;
-- pos-13007 | ملمع احذية سيلفر شفاف اسفنجي
update public.products set name_en = 'Silver clear sponge shoe polish', name_fr = 'Cirage incolore Silver éponge' where id = 'pos-13007' and name_en is null;
-- pos-13008 | ملمع احذية سيلفر شفاف اسفنجة
update public.products set name_en = 'Silver clear shoe polish sponge', name_fr = 'Cirage incolore Silver éponge' where id = 'pos-13008' and name_en is null;
-- pos-13947 | ملمع زجاج بركس 500 مل لافندر
update public.products set name_en = 'Brex lavender glass cleaner 500 ml', name_fr = 'Nettoyant vitres lavande Brex 500 ml' where id = 'pos-13947' and name_en is null;
-- pos-14090 | ملمع زجاج فريده عرض
update public.products set name_en = 'Farida glass cleaner, offer', name_fr = 'Nettoyant vitres Farida, offre' where id = 'pos-14090' and name_en is null;
-- pos-14598 | ملمع زجاج جلاسي 600 ملل تفاح
update public.products set name_en = 'Glassy apple glass cleaner 600 ml', name_fr = 'Nettoyant vitres pomme Glassy 600 ml' where id = 'pos-14598' and name_en is null;
-- pos-15735 | ملمع زجاج ومنظف فريده اثاث 600 ملل
update public.products set name_en = 'Farida furniture glass cleaner and polish 600 ml', name_fr = 'Nettoyant et cire meubles Farida 600 ml' where id = 'pos-15735' and name_en is null;
-- pos-17053 | ملمع اخشاب ماكسيل رشاش لافندر 700 مللى
update public.products set name_en = 'Maxil lavender wood polish spray 700 ml', name_fr = 'Cire bois lavande en spray Maxil 700 ml' where id = 'pos-17053' and name_en is null;
-- pos-17091 | ملمع اثاث بليدج 400 ملل عرض
update public.products set name_en = 'Pledge furniture polish 400 ml, offer', name_fr = 'Cire meubles Pledge 400 ml, offre' where id = 'pos-17091' and name_en is null;
-- pos-17877 | ملمع احذية 75 مل سيلفر ابيض
update public.products set name_en = 'Silver white shoe polish 75 ml', name_fr = 'Cirage blanc Silver 75 ml' where id = 'pos-17877' and name_en is null;
-- pos-18298 | ملمع زجاج جلاسي رشاش 600 مللى
update public.products set name_en = 'Glassy glass cleaner spray 600 ml', name_fr = 'Nettoyant vitres en spray Glassy 600 ml' where id = 'pos-18298' and name_en is null;
-- pos-18303 | ملمع اخشاب ماكسيل رشاش كلاسيك 700مللى
update public.products set name_en = 'Maxil classic wood polish spray 700 ml', name_fr = 'Cire bois classique en spray Maxil 700 ml' where id = 'pos-18303' and name_en is null;
-- pos-18370 | ملمع زجاج جلاسي 600 ملل أحمر
update public.products set name_en = 'Glassy red glass cleaner 600 ml', name_fr = 'Nettoyant vitres rouge Glassy 600 ml' where id = 'pos-18370' and name_en is null;
-- pos-18855 | ملمع اثاث بليدج اوريجينال 300 ملل
update public.products set name_en = 'Pledge original furniture polish 300 ml', name_fr = 'Cire meubles original Pledge 300 ml' where id = 'pos-18855' and name_en is null;
-- pos-19562 | ملمع زجاج وايت
update public.products set name_en = 'White glass cleaner', name_fr = 'Nettoyant vitres White' where id = 'pos-19562' and name_en is null;
-- pos-1975 | رشاش ويندكس ازرق 500 مل
update public.products set name_en = 'Windex blue spray 500 ml', name_fr = 'Spray Windex bleu 500 ml' where id = 'pos-1975' and name_en is null;
-- pos-1980 | ملمع اثاث بليدج الاصلي 300 مل
update public.products set name_en = 'Pledge original furniture polish 300 ml', name_fr = 'Cire meubles original Pledge 300 ml' where id = 'pos-1980' and name_en is null;
-- pos-7069 | كريستال ماكسيل ملمع متعدد 700مل
update public.products set name_en = 'Crystal Maxil multi-purpose polish 700 ml', name_fr = 'Cire multi-usages Crystal Maxil 700 ml' where id = 'pos-7069' and name_en is null;
-- pos-8155 | كريستال ماكسيل ملمع 6*1 أصلي 700مل
update public.products set name_en = 'Crystal Maxil 6 in 1 original polish 700 ml', name_fr = 'Cire 6 en 1 original Crystal Maxil 700 ml' where id = 'pos-8155' and name_en is null;
