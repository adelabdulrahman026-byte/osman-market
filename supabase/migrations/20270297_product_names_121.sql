-- 20270297_product_names_121.sql
--
-- Product names: the 30 unnamed rows of «لجمالك», in id order, one batch.
--
-- Same rules as the batches before it. Beauty shelf: shower gel, perfume, creams, hair removers, one clothing dye and two sanitary pad rows.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-11770 | سائل استحمام 2 لتر ديفا عطر الجمال
update public.products set name_en = 'Diva shower gel 2 L, beauty scent', name_fr = 'Gel douche Diva 2 L, parfum beauté' where id = 'pos-11770' and name_en is null;
-- pos-11985 | عطر بخاخ 120 مل فوج انتعاش الندى
update public.products set name_en = 'Vogue spray perfume 120 ml, dew freshness', name_fr = 'Parfum vaporisateur Vogue 120 ml, fraîcheur rosée' where id = 'pos-11985' and name_en is null;
-- pos-12650 | برايت بوست نيوتروجينا جل كريم 50 مل
update public.products set name_en = 'Neutrogena Bright Boost gel cream 50 ml', name_fr = 'Crème gel Bright Boost Neutrogena 50 ml' where id = 'pos-12650' and name_en is null;
-- pos-13202 | عطر بخاخ 120 مل فوج موجة النشاط
update public.products set name_en = 'Vogue spray perfume 120 ml, energy wave', name_fr = 'Parfum vaporisateur Vogue 120 ml, vague d''énergie' where id = 'pos-13202' and name_en is null;
-- pos-15158 | برفان اكس ليفر 35 ملل جيب
update public.products set name_en = 'X Lever pocket perfume 35 ml', name_fr = 'Parfum de poche X Lever 35 ml' where id = 'pos-15158' and name_en is null;
-- pos-15782 | انواع مختلفه برفان
update public.products set name_en = 'Perfume, assorted types', name_fr = 'Parfum, types assortis' where id = 'pos-15782' and name_en is null;
-- pos-17290 | اكسبلشن برفان 65 مل
update public.products set name_en = 'Explosion perfume 65 ml', name_fr = 'Parfum Explosion 65 ml' where id = 'pos-17290' and name_en is null;
-- pos-17291 | اسينشيال برفان 50 ملل
update public.products set name_en = 'Essential perfume 50 ml', name_fr = 'Parfum Essential 50 ml' where id = 'pos-17291' and name_en is null;
-- pos-1777 | كريم سوفت نيفيا 20 مل
update public.products set name_en = 'Nivea Soft cream 20 ml', name_fr = 'Crème Nivea Soft 20 ml' where id = 'pos-1777' and name_en is null;
-- pos-1780 | كريم نيفيا 30مل ازرق
update public.products set name_en = 'Nivea cream 30 ml, blue tin', name_fr = 'Crème Nivea 30 ml, boîte bleue' where id = 'pos-1780' and name_en is null;
-- pos-1781 | كريم نيفيا 60 مل ازرق
update public.products set name_en = 'Nivea cream 60 ml, blue tin', name_fr = 'Crème Nivea 60 ml, boîte bleue' where id = 'pos-1781' and name_en is null;
-- pos-18102 | سائل استحمام 1 لتر ديفا عطر الفخامة
update public.products set name_en = 'Diva shower gel 1 L, luxury scent', name_fr = 'Gel douche Diva 1 L, parfum luxe' where id = 'pos-18102' and name_en is null;
-- pos-18103 | سائل استحمام 1 لتر ديفا عطر السعاده
update public.products set name_en = 'Diva shower gel 1 L, happiness scent', name_fr = 'Gel douche Diva 1 L, parfum bonheur' where id = 'pos-18103' and name_en is null;
-- pos-18104 | سائل استحمام 1 لتر ديفا عطر الانتعاش
update public.products set name_en = 'Diva shower gel 1 L, freshness scent', name_fr = 'Gel douche Diva 1 L, parfum fraîcheur' where id = 'pos-18104' and name_en is null;
-- pos-18105 | سائل استحمام 1 لتر ديفا عطر الطبيعة
update public.products set name_en = 'Diva shower gel 1 L, nature scent', name_fr = 'Gel douche Diva 1 L, parfum nature' where id = 'pos-18105' and name_en is null;
-- pos-18107 | سائل استحمام 1 لتر ديفا عطر الجمال
update public.products set name_en = 'Diva shower gel 1 L, beauty scent', name_fr = 'Gel douche Diva 1 L, parfum beauté' where id = 'pos-18107' and name_en is null;
-- pos-18500 | هاند ووش دوش نسيم عطرى 450 ملى
update public.products set name_en = 'Doush scented breeze hand wash 450 ml', name_fr = 'Savon mains brise parfumée Doush 450 ml' where id = 'pos-18500' and name_en is null;
-- pos-18582 | عطر اودي تواليت 100 ملل انشانتر شارمينغ
update public.products set name_en = 'Enchanteur Charming eau de toilette 100 ml', name_fr = 'Eau de toilette Enchanteur Charming 100 ml' where id = 'pos-18582' and name_en is null;
-- pos-19548 | سائل استحمام عطر رومانسيه ديفا 1 لتر
update public.products set name_en = 'Diva shower gel 1 L, romance scent', name_fr = 'Gel douche Diva 1 L, parfum romance' where id = 'pos-19548' and name_en is null;
-- pos-20311 | مزيل مكياج وايت 80 ق
update public.products set name_en = 'White makeup remover, 80 pads', name_fr = 'Démaquillant White, 80 disques' where id = 'pos-20311' and name_en is null;
-- pos-2316 | فينوس جيليت شفرات حريمى كيس 4 ماكينه
update public.products set name_en = 'Gillette Venus women''s razor blades, pack of 4', name_fr = 'Lames de rasoir Gillette Venus femme, paquet de 4' where id = 'pos-2316' and name_en is null;
-- pos-4475 | فوط نسائيه كير فرى عطر خفيف 20 ق
update public.products set name_en = 'Carefree sanitary pads, light scent, 20 pads', name_fr = 'Serviettes Carefree, parfum léger, 20 pièces' where id = 'pos-4475' and name_en is null;
-- pos-5484 | مزيل شعر أفوفا (تشكيلة)
update public.products set name_en = 'Afofa hair remover, assorted', name_fr = 'Épilateur Afofa, assortiment' where id = 'pos-5484' and name_en is null;
-- pos-5488 | مزيل شعر حرير بالزهور 100جم
update public.products set name_en = 'Harir floral hair remover 100 g', name_fr = 'Épilateur floral Harir 100 g' where id = 'pos-5488' and name_en is null;
-- pos-6409 | كريم مرطب دوف 50مل ضد التعرق
update public.products set name_en = 'Dove moisturising cream 50 ml, anti-perspirant', name_fr = 'Crème hydratante Dove 50 ml, anti-transpirant' where id = 'pos-6409' and name_en is null;
-- pos-836 | كريم فيت 100 مل بشره عاديه
update public.products set name_en = 'Veet cream 100 ml, normal skin', name_fr = 'Crème Veet 100 ml, peau normale' where id = 'pos-836' and name_en is null;
-- pos-8439 | صابون زيتوني نابلسي شاهين
update public.products set name_en = 'Shaheen Nabulsi olive soap', name_fr = 'Savon d''olive nabulsi Shaheen' where id = 'pos-8439' and name_en is null;
-- pos-8891 | كريم مركز دوف 75مل
update public.products set name_en = 'Dove concentrated cream 75 ml', name_fr = 'Crème concentrée Dove 75 ml' where id = 'pos-8891' and name_en is null;
-- pos-9446 | ملابس صبغه كحلى
update public.products set name_en = 'Navy clothing dye, by weight', name_fr = 'Teinture textile bleu marine, au poids' where id = 'pos-9446' and name_en is null;
-- pos-9966 | سبراى اكس 17 ملل برفان روائح مختلفة
update public.products set name_en = 'X spray perfume 17 ml, assorted scents', name_fr = 'Parfum vaporisateur X 17 ml, parfums assortis' where id = 'pos-9966' and name_en is null;
