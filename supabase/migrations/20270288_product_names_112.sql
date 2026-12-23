-- 20270288_product_names_112.sql
--
-- Product names: the 40 unnamed rows of «تونة وأسماك معلبة», in id order, one batch.
--
-- Same rules as the batches before it. تونة قطعة واحدة single-piece, قطع chunk, مفتتة flaked, فصوص fillets, شرائح slices; حار spicy and بارد plain.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-1048 | تونة قطعة واحدة صن شاين فاتح 200جم
update public.products set name_en = 'Sunshine single-piece tuna, light 200 g', name_fr = 'Thon Sunshine une seule pièce, léger 200 g' where id = 'pos-1048' and name_en is null;
-- pos-1050 | تونة دولفين قطعة واحدة 200 جم
update public.products set name_en = 'Dolphin single-piece tuna 200 g', name_fr = 'Thon Dolphin une seule pièce 200 g' where id = 'pos-1050' and name_en is null;
-- pos-1051 | تونة صن شاين مفتتة حار 185 جم
update public.products set name_en = 'Sunshine flaked tuna, spicy 185 g', name_fr = 'Thon émietté Sunshine, épicé 185 g' where id = 'pos-1051' and name_en is null;
-- pos-1052 | تونة قطع صن شاين 185 جم
update public.products set name_en = 'Sunshine chunk tuna 185 g', name_fr = 'Thon en morceaux Sunshine 185 g' where id = 'pos-1052' and name_en is null;
-- pos-1053 | تونة مفتتة صن شاين 185 جم
update public.products set name_en = 'Sunshine flaked tuna 185 g', name_fr = 'Thon émietté Sunshine 185 g' where id = 'pos-1053' and name_en is null;
-- pos-1054 | تونة مفتتة دولفين 140جم
update public.products set name_en = 'Dolphin flaked tuna 140 g', name_fr = 'Thon émietté Dolphin 140 g' where id = 'pos-1054' and name_en is null;
-- pos-1055 | تونة قطع صن شاين 185 جم دايت
update public.products set name_en = 'Sunshine chunk tuna 185 g, diet', name_fr = 'Thon en morceaux Sunshine 185 g, allégé' where id = 'pos-1055' and name_en is null;
-- pos-1056 | تونة قطع دولفين 150جم
update public.products set name_en = 'Dolphin chunk tuna 150 g', name_fr = 'Thon en morceaux Dolphin 150 g' where id = 'pos-1056' and name_en is null;
-- pos-15276 | تونة قطع Amr 140 جم
update public.products set name_en = 'Amr chunk tuna 140 g', name_fr = 'Thon en morceaux Amr 140 g' where id = 'pos-15276' and name_en is null;
-- pos-15277 | تونة قطعة واحدة Amr 185 جم
update public.products set name_en = 'Amr single-piece tuna 185 g', name_fr = 'Thon Amr une seule pièce 185 g' where id = 'pos-15277' and name_en is null;
-- pos-15278 | تونة قطع Amr 185 جم
update public.products set name_en = 'Amr chunk tuna 185 g', name_fr = 'Thon en morceaux Amr 185 g' where id = 'pos-15278' and name_en is null;
-- pos-16163 | تونه قطع 140 جم امريكانا بزيت دوار الشمس
update public.products set name_en = 'Americana chunk tuna 140 g in sunflower oil', name_fr = 'Thon en morceaux Americana 140 g à l''huile de tournesol' where id = 'pos-16163' and name_en is null;
-- pos-16333 | سردين حار اي ام ار 125 جم
update public.products set name_en = 'IMR spicy sardines 125 g', name_fr = 'Sardines épicées IMR 125 g' where id = 'pos-16333' and name_en is null;
-- pos-16334 | سردين بارد اي ام ار 125 جم
update public.products set name_en = 'IMR plain sardines 125 g', name_fr = 'Sardines nature IMR 125 g' where id = 'pos-16334' and name_en is null;
-- pos-16387 | تونه مفتته 140 جم امريكانا حارة
update public.products set name_en = 'Americana flaked tuna 140 g, spicy', name_fr = 'Thon émietté Americana 140 g, épicé' where id = 'pos-16387' and name_en is null;
-- pos-17791 | تونة مفتتة Amr 140 جرام
update public.products set name_en = 'Amr flaked tuna 140 g', name_fr = 'Thon émietté Amr 140 g' where id = 'pos-17791' and name_en is null;
-- pos-17792 | تونة مفتتة بالفلفل Amr 140 جرام
update public.products set name_en = 'Amr flaked tuna with pepper 140 g', name_fr = 'Thon émietté au poivre Amr 140 g' where id = 'pos-17792' and name_en is null;
-- pos-18007 | سردين مغربى حار تميمه 125 جم
update public.products set name_en = 'Tamima Moroccan spicy sardines 125 g', name_fr = 'Sardines marocaines épicées Tamima 125 g' where id = 'pos-18007' and name_en is null;
-- pos-18008 | سردين مغربى بارد تميمه 125 جم
update public.products set name_en = 'Tamima Moroccan plain sardines 125 g', name_fr = 'Sardines marocaines nature Tamima 125 g' where id = 'pos-18008' and name_en is null;
-- pos-18514 | تونة فصوص صن شاين حار170 جم
update public.products set name_en = 'Sunshine tuna fillets, spicy 170 g', name_fr = 'Filets de thon Sunshine, épicés 170 g' where id = 'pos-18514' and name_en is null;
-- pos-18515 | تونة فصوص صن شاين ليمون وفلفل 170 جم
update public.products set name_en = 'Sunshine tuna fillets, lemon and pepper 170 g', name_fr = 'Filets de thon Sunshine, citron et poivre 170 g' where id = 'pos-18515' and name_en is null;
-- pos-18752 | تونه مفتته ماريو 200 جم
update public.products set name_en = 'Mario flaked tuna 200 g', name_fr = 'Thon émietté Mario 200 g' where id = 'pos-18752' and name_en is null;
-- pos-19138 | سردين 125 جرام امريكانا حار
update public.products set name_en = 'Americana spicy sardines 125 g', name_fr = 'Sardines épicées Americana 125 g' where id = 'pos-19138' and name_en is null;
-- pos-20134 | سمك الحرمين سردين 1 ك
update public.products set name_en = 'El Haramein sardines 1 kg', name_fr = 'Sardines El Haramein 1 kg' where id = 'pos-20134' and name_en is null;
-- pos-20166 | سردين دوبيلا بارد 125 ج
update public.products set name_en = 'Dubela plain sardines 125 g', name_fr = 'Sardines nature Dubela 125 g' where id = 'pos-20166' and name_en is null;
-- pos-20167 | سردين دوبيلا حار 125 جم
update public.products set name_en = 'Dubela spicy sardines 125 g', name_fr = 'Sardines épicées Dubela 125 g' where id = 'pos-20167' and name_en is null;
-- pos-4685 | فلسطينى زيتونه ناعمة
update public.products set name_en = 'Palestinian fine olives, by weight', name_fr = 'Olives fines palestiniennes, au poids' where id = 'pos-4685' and name_en is null;
-- pos-4769 | تونة جولد دولفين شرائح حار 170 جم
update public.products set name_en = 'Dolphin Gold tuna slices, spicy 170 g', name_fr = 'Tranches de thon Dolphin Gold, épicées 170 g' where id = 'pos-4769' and name_en is null;
-- pos-4771 | تونة جولد دولفين شرائح ليمون 170 جم
update public.products set name_en = 'Dolphin Gold tuna slices, lemon 170 g', name_fr = 'Tranches de thon Dolphin Gold, citron 170 g' where id = 'pos-4771' and name_en is null;
-- pos-4772 | تونه قطعه واحدة دولفين حار 200 جم
update public.products set name_en = 'Dolphin single-piece tuna, spicy 200 g', name_fr = 'Thon Dolphin une seule pièce, épicé 200 g' where id = 'pos-4772' and name_en is null;
-- pos-4773 | تونه مفتتة دولفين 200جم
update public.products set name_en = 'Dolphin flaked tuna 200 g', name_fr = 'Thon émietté Dolphin 200 g' where id = 'pos-4773' and name_en is null;
-- pos-4774 | تونه قطع دولفين 185 جم
update public.products set name_en = 'Dolphin chunk tuna 185 g', name_fr = 'Thon en morceaux Dolphin 185 g' where id = 'pos-4774' and name_en is null;
-- pos-4775 | تونة جولد دولفين شرائح 170جم
update public.products set name_en = 'Dolphin Gold tuna slices 170 g', name_fr = 'Tranches de thon Dolphin Gold 170 g' where id = 'pos-4775' and name_en is null;
-- pos-4939 | تونة مفتتة صن شاين اكسبريس 150 جم
update public.products set name_en = 'Sunshine Express flaked tuna 150 g', name_fr = 'Thon émietté Sunshine Express 150 g' where id = 'pos-4939' and name_en is null;
-- pos-5289 | تونة دولفين مفتته حارة 200 جم
update public.products set name_en = 'Dolphin flaked tuna, spicy 200 g', name_fr = 'Thon émietté Dolphin, épicé 200 g' where id = 'pos-5289' and name_en is null;
-- pos-5305 | تونة صن شاين قطع حار 185 جم
update public.products set name_en = 'Sunshine chunk tuna, spicy 185 g', name_fr = 'Thon en morceaux Sunshine, épicé 185 g' where id = 'pos-5305' and name_en is null;
-- pos-5853 | تونة مفتتة دولفين حار 140جم
update public.products set name_en = 'Dolphin flaked tuna, spicy 140 g', name_fr = 'Thon émietté Dolphin, épicé 140 g' where id = 'pos-5853' and name_en is null;
-- pos-5854 | تونة قطع دولفين حار 170جم
update public.products set name_en = 'Dolphin chunk tuna, spicy 170 g', name_fr = 'Thon en morceaux Dolphin, épicé 170 g' where id = 'pos-5854' and name_en is null;
-- pos-5855 | تونة قطع دولفين دايت 170جم
update public.products set name_en = 'Dolphin chunk tuna 170 g, diet', name_fr = 'Thon en morceaux Dolphin 170 g, allégé' where id = 'pos-5855' and name_en is null;
-- pos-6394 | تونة جولد دولفين شرائح مدخن 170جم
update public.products set name_en = 'Dolphin Gold smoked tuna slices 170 g', name_fr = 'Tranches de thon fumé Dolphin Gold 170 g' where id = 'pos-6394' and name_en is null;
