-- 20270294_product_names_118.sql
--
-- Product names: the 33 unnamed rows of «مناديل مبلله», in id order, one batch.
--
-- Same rules as the batches before it. Wet wipes: baby, pocket, makeup remover, furniture and car dashboard.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-11467 | واتر وايبس وايت مناديل مبللة 50 منديل
update public.products set name_en = 'White Water Wipes wet wipes, 50 wipes', name_fr = 'Lingettes White Water Wipes, 50 lingettes' where id = 'pos-11467' and name_en is null;
-- pos-12080 | مناديل مبلله هايجين حماية مزدوجة 40 منديل
update public.products set name_en = 'Hygien double protection wet wipes, 40 wipes', name_fr = 'Lingettes Hygien double protection, 40 lingettes' where id = 'pos-12080' and name_en is null;
-- pos-12410 | مناديل مبللة وايت جيب مشكلة
update public.products set name_en = 'White pocket wet wipes, assorted', name_fr = 'Lingettes de poche White, assorties' where id = 'pos-12410' and name_en is null;
-- pos-15029 | مناديل مبلله هايجين 40 منديل
update public.products set name_en = 'Hygien wet wipes, 40 wipes', name_fr = 'Lingettes Hygien, 40 lingettes' where id = 'pos-15029' and name_en is null;
-- pos-15030 | مناديل مبلله هايجين 40 منديل كوول ووتر
update public.products set name_en = 'Hygien Cool Water wet wipes, 40 wipes', name_fr = 'Lingettes Hygien Cool Water, 40 lingettes' where id = 'pos-15030' and name_en is null;
-- pos-15980 | اطفال وايت مناديل مبللة 100 م
update public.products set name_en = 'White baby wet wipes, 100 wipes', name_fr = 'Lingettes bébé White, 100 lingettes' where id = 'pos-15980' and name_en is null;
-- pos-16275 | مناديل مبللة كوين 80 منديل
update public.products set name_en = 'Queen wet wipes, 80 wipes', name_fr = 'Lingettes Queen, 80 lingettes' where id = 'pos-16275' and name_en is null;
-- pos-16411 | مناديل مبللة للسيارات وايت 20 منديل
update public.products set name_en = 'White car wet wipes, 20 wipes', name_fr = 'Lingettes auto White, 20 lingettes' where id = 'pos-16411' and name_en is null;
-- pos-16487 | مناديل مبلله 80 منديل اكستر هايجين بيبي بشرة حساسة
update public.products set name_en = 'Extra Hygien baby wet wipes, 80 wipes, sensitive skin', name_fr = 'Lingettes bébé Extra Hygien, 80 lingettes, peau sensible' where id = 'pos-16487' and name_en is null;
-- pos-16489 | مناديل مبلله 60منديل اكستر هايجين
update public.products set name_en = 'Extra Hygien wet wipes, 60 wipes', name_fr = 'Lingettes Extra Hygien, 60 lingettes' where id = 'pos-16489' and name_en is null;
-- pos-16595 | 15 منديل وايت مناديل مبللة روائح مختلفة
update public.products set name_en = 'White wet wipes, 15 wipes, assorted scents', name_fr = 'Lingettes White, 15 lingettes, parfums assortis' where id = 'pos-16595' and name_en is null;
-- pos-16690 | مناديل مبللة كوين 20 منديل
update public.products set name_en = 'Queen wet wipes, 20 wipes', name_fr = 'Lingettes Queen, 20 lingettes' where id = 'pos-16690' and name_en is null;
-- pos-17389 | مناديل مبلله ماكس تاتش 15 ق
update public.products set name_en = 'Max Touch wet wipes, 15 wipes', name_fr = 'Lingettes Max Touch, 15 lingettes' where id = 'pos-17389' and name_en is null;
-- pos-17390 | مناديل مبلله لازاله المكياج ماكس تاتش 20 ق
update public.products set name_en = 'Max Touch makeup remover wet wipes, 20 wipes', name_fr = 'Lingettes démaquillantes Max Touch, 20 lingettes' where id = 'pos-17390' and name_en is null;
-- pos-17742 | مناديل مبلله 60منديل اكستر هايجين كيوى
update public.products set name_en = 'Extra Hygien kiwi wet wipes, 60 wipes', name_fr = 'Lingettes Extra Hygien kiwi, 60 lingettes' where id = 'pos-17742' and name_en is null;
-- pos-18619 | مناديل مبلله 80 منديل اكستر هايجين لافندر
update public.products set name_en = 'Extra Hygien lavender wet wipes, 80 wipes', name_fr = 'Lingettes Extra Hygien lavande, 80 lingettes' where id = 'pos-18619' and name_en is null;
-- pos-18620 | مناديل مبلله 80 منديل اكسترا هايجين ليمون
update public.products set name_en = 'Extra Hygien lemon wet wipes, 80 wipes', name_fr = 'Lingettes Extra Hygien citron, 80 lingettes' where id = 'pos-18620' and name_en is null;
-- pos-19205 | مناديل مبللة بوكيتو 10 مناديل
update public.products set name_en = 'Pocketto wet wipes, 10 wipes', name_fr = 'Lingettes Pocketto, 10 lingettes' where id = 'pos-19205' and name_en is null;
-- pos-19313 | مناديل مبلله 80 منديل اكستر هايجين كول ميست
update public.products set name_en = 'Extra Hygien cool mist wet wipes, 80 wipes', name_fr = 'Lingettes Extra Hygien cool mist, 80 lingettes' where id = 'pos-19313' and name_en is null;
-- pos-19542 | مناديل مبلله هايجين حمايه منعشه 40 ق
update public.products set name_en = 'Hygien fresh protection wet wipes, 40 wipes', name_fr = 'Lingettes Hygien protection fraîcheur, 40 lingettes' where id = 'pos-19542' and name_en is null;
-- pos-19564 | مناديل مبلله جيب كول وايت
update public.products set name_en = 'White pocket cool wet wipes', name_fr = 'Lingettes de poche fraîcheur White' where id = 'pos-19564' and name_en is null;
-- pos-19565 | مناديل مبللة لافندر وايت
update public.products set name_en = 'White lavender wet wipes', name_fr = 'Lingettes White lavande' where id = 'pos-19565' and name_en is null;
-- pos-19875 | مناديل مبللة وايت ليمون 15 ق
update public.products set name_en = 'White lemon wet wipes, 15 wipes', name_fr = 'Lingettes White citron, 15 lingettes' where id = 'pos-19875' and name_en is null;
-- pos-20064 | مناديل مبلله ماكس تاتش للاثاث 24 منديل
update public.products set name_en = 'Max Touch furniture wet wipes, 24 wipes', name_fr = 'Lingettes meubles Max Touch, 24 lingettes' where id = 'pos-20064' and name_en is null;
-- pos-20065 | مناديل مبلله ماكس تاتش للتابلو السيارات 24 منديل
update public.products set name_en = 'Max Touch car dashboard wet wipes, 24 wipes', name_fr = 'Lingettes tableau de bord Max Touch, 24 lingettes' where id = 'pos-20065' and name_en is null;
-- pos-5072 | مناديل مبلله اكستر هايجين 80 منديل للبشرة الحساسة
update public.products set name_en = 'Extra Hygien wet wipes, 80 wipes, sensitive skin', name_fr = 'Lingettes Extra Hygien, 80 lingettes, peau sensible' where id = 'pos-5072' and name_en is null;
-- pos-6092 | مناديل مبلله هايجين للاطفال 80م
update public.products set name_en = 'Hygien baby wet wipes, 80 wipes', name_fr = 'Lingettes bébé Hygien, 80 lingettes' where id = 'pos-6092' and name_en is null;
-- pos-6093 | مناديل مبلله هايجين لافندر للاطفال 80م
update public.products set name_en = 'Hygien lavender baby wet wipes, 80 wipes', name_fr = 'Lingettes bébé Hygien lavande, 80 lingettes' where id = 'pos-6093' and name_en is null;
-- pos-6094 | مناديل مبلله هايجين مسك 40م
update public.products set name_en = 'Hygien musk wet wipes, 40 wipes', name_fr = 'Lingettes Hygien musc, 40 lingettes' where id = 'pos-6094' and name_en is null;
-- pos-6423 | مناديل مبلله اكستر هايجين 80 منديل انتعاش فاكهة
update public.products set name_en = 'Extra Hygien fruit fresh wet wipes, 80 wipes', name_fr = 'Lingettes Extra Hygien fraîcheur fruitée, 80 lingettes' where id = 'pos-6423' and name_en is null;
-- pos-6769 | مناديل وايت مبلله أطفال 20م
update public.products set name_en = 'White baby wet wipes, 20 wipes', name_fr = 'Lingettes bébé White, 20 lingettes' where id = 'pos-6769' and name_en is null;
-- pos-6770 | مناديل وايت مبللة أطفال 72م
update public.products set name_en = 'White baby wet wipes, 72 wipes', name_fr = 'Lingettes bébé White, 72 lingettes' where id = 'pos-6770' and name_en is null;
-- pos-7029 | مناديل مبلله هايجين بوكيتو عطور
update public.products set name_en = 'Hygien Pocketto wet wipes, perfumed', name_fr = 'Lingettes Hygien Pocketto, parfumées' where id = 'pos-7029' and name_en is null;
