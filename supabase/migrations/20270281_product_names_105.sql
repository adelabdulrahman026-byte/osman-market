-- 20270281_product_names_105.sql
--
-- Product names: the 45 unnamed rows of «مخبوزات», in id order, one batch.
--
-- Same rules as the batches before it. ريتشارد بيك Rich Bake and بريد واى Breadway are the two bakeries; فرن pasta is the oven (baking) macaroni line.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-150 | مكرونة الملكه 400 جم فرن
update public.products set name_en = 'El Malika oven macaroni 400 g', name_fr = 'Macaroni au four El Malika 400 g' where id = 'pos-150' and name_en is null;
-- pos-156 | مكرونة الملكه 1 كجم فرن
update public.products set name_en = 'El Malika oven macaroni 1 kg', name_fr = 'Macaroni au four El Malika 1 kg' where id = 'pos-156' and name_en is null;
-- pos-1642 | مكرونة حواء 400 جم فرن
update public.products set name_en = 'Hawa oven macaroni 400 g', name_fr = 'Macaroni au four Hawa 400 g' where id = 'pos-1642' and name_en is null;
-- pos-17474 | باتيه دومتي فيتا زيتون
update public.products set name_en = 'Domty feta and olive puff pastry', name_fr = 'Feuilleté feta et olives Domty' where id = 'pos-17474' and name_en is null;
-- pos-1884 | مكرونة ريجينا 400 جم فرن
update public.products set name_en = 'Regina oven macaroni 400 g', name_fr = 'Macaroni au four Regina 400 g' where id = 'pos-1884' and name_en is null;
-- pos-2055 | كرواسون مولتو Xxl شيكولاتة
update public.products set name_en = 'Molto XXL chocolate croissant', name_fr = 'Croissant chocolat Molto XXL' where id = 'pos-2055' and name_en is null;
-- pos-2056 | كرواسون ميني 40 جرام مولتو شيكولاتة بندق
update public.products set name_en = 'Molto mini chocolate hazelnut croissant 40 g', name_fr = 'Mini croissant chocolat noisette Molto 40 g' where id = 'pos-2056' and name_en is null;
-- pos-2067 | كيك توينكز كريمة ايسينج
update public.products set name_en = 'Twinkies cream icing cake', name_fr = 'Gâteau Twinkies glaçage crème' where id = 'pos-2067' and name_en is null;
-- pos-2068 | كيك توينكز شيكولاتة ايسينج
update public.products set name_en = 'Twinkies chocolate icing cake', name_fr = 'Gâteau Twinkies glaçage chocolat' where id = 'pos-2068' and name_en is null;
-- pos-2071 | كيك توينكز كريمة 2ج
update public.products set name_en = 'Twinkies cream cake, pack of 2', name_fr = 'Gâteau Twinkies crème, lot de 2' where id = 'pos-2071' and name_en is null;
-- pos-2085 | كيك تودو بومب
update public.products set name_en = 'Todo Bomb cake', name_fr = 'Gâteau Todo Bomb' where id = 'pos-2085' and name_en is null;
-- pos-2087 | كيك تودو براونيز
update public.products set name_en = 'Todo brownies', name_fr = 'Brownies Todo' where id = 'pos-2087' and name_en is null;
-- pos-3025 | كيك 2 قطعة فان داى بطعم القهوة
update public.products set name_en = 'Van Day coffee cake, 2 pieces', name_fr = 'Gâteau au café Van Day, 2 pièces' where id = 'pos-3025' and name_en is null;
-- pos-3326 | باتيه ريتش بيك اطعم
update public.products set name_en = 'Rich Bake puff pastry', name_fr = 'Feuilleté Rich Bake' where id = 'pos-3326' and name_en is null;
-- pos-3334 | كب كيك راز شيكولاته
update public.products set name_en = 'Raz chocolate cupcake', name_fr = 'Cupcake chocolat Raz' where id = 'pos-3334' and name_en is null;
-- pos-3342 | توست ريتش بيك ردة
update public.products set name_en = 'Rich Bake bran toast', name_fr = 'Pain de mie au son Rich Bake' where id = 'pos-3342' and name_en is null;
-- pos-3343 | توست ريتش بيك حليب
update public.products set name_en = 'Rich Bake milk toast', name_fr = 'Pain de mie au lait Rich Bake' where id = 'pos-3343' and name_en is null;
-- pos-3344 | توست ريتش بيك سادة
update public.products set name_en = 'Rich Bake plain toast', name_fr = 'Pain de mie nature Rich Bake' where id = 'pos-3344' and name_en is null;
-- pos-3345 | توست ريتش بيك مالتي جرين بالحبوب المتنوعه
update public.products set name_en = 'Rich Bake multigrain toast', name_fr = 'Pain de mie multicéréales Rich Bake' where id = 'pos-3345' and name_en is null;
-- pos-3346 | بيتى بان ريتش بيك 6ق
update public.products set name_en = 'Rich Bake petit pain, pack of 6', name_fr = 'Petits pains Rich Bake, lot de 6' where id = 'pos-3346' and name_en is null;
-- pos-3347 | عيش ريتش بيك هامبورجر بالسمسم 4.5
update public.products set name_en = 'Rich Bake sesame burger buns 4.5 in', name_fr = 'Pains à burger au sésame Rich Bake 4,5 pouces' where id = 'pos-3347' and name_en is null;
-- pos-3352 | خبز ريتش بيك لبنانى كبير
update public.products set name_en = 'Rich Bake large Lebanese bread', name_fr = 'Grand pain libanais Rich Bake' where id = 'pos-3352' and name_en is null;
-- pos-3353 | عيش فينو ريتش بيك بالسمسم
update public.products set name_en = 'Rich Bake sesame fino bread', name_fr = 'Pain fino au sésame Rich Bake' where id = 'pos-3353' and name_en is null;
-- pos-3373 | بقسماط مطحون ريتش بيك 250جم
update public.products set name_en = 'Rich Bake ground breadcrumbs 250 g', name_fr = 'Chapelure Rich Bake 250 g' where id = 'pos-3373' and name_en is null;
-- pos-3374 | بقسماط مطحون ريتش بيك 500 جم
update public.products set name_en = 'Rich Bake ground breadcrumbs 500 g', name_fr = 'Chapelure Rich Bake 500 g' where id = 'pos-3374' and name_en is null;
-- pos-3461 | خبز ريتش بيك لبنانى صغير
update public.products set name_en = 'Rich Bake small Lebanese bread', name_fr = 'Petit pain libanais Rich Bake' where id = 'pos-3461' and name_en is null;
-- pos-3717 | (البستان) فرجللو جلاش
update public.products set name_en = 'El Bostan Fargallo goulash pastry', name_fr = 'Goulash Fargallo El Bostan' where id = 'pos-3717' and name_en is null;
-- pos-4137 | خبز سن ريتش بيك
update public.products set name_en = 'Rich Bake brown bread', name_fr = 'Pain complet Rich Bake' where id = 'pos-4137' and name_en is null;
-- pos-4140 | توست سادة بريد واى
update public.products set name_en = 'Breadway plain toast', name_fr = 'Pain de mie nature Breadway' where id = 'pos-4140' and name_en is null;
-- pos-4141 | توست رده بريد واى
update public.products set name_en = 'Breadway bran toast', name_fr = 'Pain de mie au son Breadway' where id = 'pos-4141' and name_en is null;
-- pos-4142 | توست حليب بريد واى
update public.products set name_en = 'Breadway milk toast', name_fr = 'Pain de mie au lait Breadway' where id = 'pos-4142' and name_en is null;
-- pos-4145 | بيتى بان بريد واى
update public.products set name_en = 'Breadway petit pain', name_fr = 'Petits pains Breadway' where id = 'pos-4145' and name_en is null;
-- pos-4241 | توست بريد واى مالتى جرين حبوب متنوعه
update public.products set name_en = 'Breadway multigrain toast', name_fr = 'Pain de mie multicéréales Breadway' where id = 'pos-4241' and name_en is null;
-- pos-4372 | مكرونة حواء 1 كجم فرن
update public.products set name_en = 'Hawa oven macaroni 1 kg', name_fr = 'Macaroni au four Hawa 1 kg' where id = 'pos-4372' and name_en is null;
-- pos-4867 | بقسماط مطحون بريد واى 450 جم
update public.products set name_en = 'Breadway ground breadcrumbs 450 g', name_fr = 'Chapelure Breadway 450 g' where id = 'pos-4867' and name_en is null;
-- pos-5438 | مكرونة الضحى 400 جم فرن
update public.products set name_en = 'El Doha oven macaroni 400 g', name_fr = 'Macaroni au four El Doha 400 g' where id = 'pos-5438' and name_en is null;
-- pos-5582 | تورتيلا بريد واى ردة صغير
update public.products set name_en = 'Breadway bran tortilla, small', name_fr = 'Tortilla au son Breadway, petit' where id = 'pos-5582' and name_en is null;
-- pos-5583 | تورتيلا بريد واى سادة صغير
update public.products set name_en = 'Breadway plain tortilla, small', name_fr = 'Tortilla nature Breadway, petit' where id = 'pos-5583' and name_en is null;
-- pos-6120 | فلافل بسمة نصف مقلية مجمدة 400جم
update public.products set name_en = 'Basma frozen half-fried falafel 400 g', name_fr = 'Falafel surgelé mi-frit Basma 400 g' where id = 'pos-6120' and name_en is null;
-- pos-6676 | تورتيلا بريد واى سادة كبير
update public.products set name_en = 'Breadway plain tortilla, large', name_fr = 'Tortilla nature Breadway, grand' where id = 'pos-6676' and name_en is null;
-- pos-6789 | توست ريتش بيك بالشوفان
update public.products set name_en = 'Rich Bake oat toast', name_fr = 'Pain de mie à l''avoine Rich Bake' where id = 'pos-6789' and name_en is null;
-- pos-7293 | مكرونة ايطاليانو 400جم فرن
update public.products set name_en = 'Italiano oven macaroni 400 g', name_fr = 'Macaroni au four Italiano 400 g' where id = 'pos-7293' and name_en is null;
-- pos-7436 | توست بريد واى البيريوش 500جم
update public.products set name_en = 'Breadway brioche toast 500 g', name_fr = 'Pain de mie brioché Breadway 500 g' where id = 'pos-7436' and name_en is null;
-- pos-8646 | مكرونة حواء 400جم ميني فرن
update public.products set name_en = 'Hawa mini oven macaroni 400 g', name_fr = 'Mini macaroni au four Hawa 400 g' where id = 'pos-8646' and name_en is null;
-- pos-901 | مكرونة دوبيلا أقلام شوفان 400جم
update public.products set name_en = 'Dubela oat penne 400 g', name_fr = 'Penne à l''avoine Dubela 400 g' where id = 'pos-901' and name_en is null;
