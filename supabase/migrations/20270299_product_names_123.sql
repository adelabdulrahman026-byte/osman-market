-- 20270299_product_names_123.sql
--
-- Product names: the 27 unnamed rows of «فوط صحيه», in id order, one batch.
--
-- Same rules as the batches before it. Sanitary pads: Always, Carefree, Sofy and Private.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-11130 | ماكسى طويل اولويز 8 فوطة
update public.products set name_en = 'Always Maxi long, 8 pads', name_fr = 'Always Maxi long, 8 serviettes' where id = 'pos-11130' and name_en is null;
-- pos-11689 | طويل اولويز نعومة الريش 26 فوطه
update public.products set name_en = 'Always Feather Soft long, 26 pads', name_fr = 'Always Feather Soft long, 26 serviettes' where id = 'pos-11689' and name_en is null;
-- pos-11690 | طويل اولويز نعومة الريش 28 فوطه
update public.products set name_en = 'Always Feather Soft long, 28 pads', name_fr = 'Always Feather Soft long, 28 serviettes' where id = 'pos-11690' and name_en is null;
-- pos-12077 | نعومة الريش اولويز طويل 16فوطة
update public.products set name_en = 'Always Feather Soft long, 16 pads', name_fr = 'Always Feather Soft long, 16 serviettes' where id = 'pos-12077' and name_en is null;
-- pos-12079 | نعومة الريش اولويز طويل 14فوطة
update public.products set name_en = 'Always Feather Soft long, 14 pads', name_fr = 'Always Feather Soft long, 14 serviettes' where id = 'pos-12079' and name_en is null;
-- pos-13557 | فوط صحية ماكسي سميكة اولويز 16 قطعه +2
update public.products set name_en = 'Always Maxi thick sanitary pads, 16 plus 2', name_fr = 'Serviettes Always Maxi épaisses, 16 plus 2' where id = 'pos-13557' and name_en is null;
-- pos-13580 | بروتيكيت بلاس مفرد طويل اولويز 7 فوطة
update public.products set name_en = 'Always Protect Plus single long, 7 pads', name_fr = 'Always Protect Plus single long, 7 serviettes' where id = 'pos-13580' and name_en is null;
-- pos-13581 | بروتيكت بلس سميك طويل جدا اولويز 24 فوطة
update public.products set name_en = 'Always Protect Plus thick extra long, 24 pads', name_fr = 'Always Protect Plus épaisses extra long, 24 serviettes' where id = 'pos-13581' and name_en is null;
-- pos-13939 | فوط صحية 26 فوطة اولويز سميك وطويل
update public.products set name_en = 'Always thick and long sanitary pads, 26 pads', name_fr = 'Serviettes Always épaisses et longues, 26 pièces' where id = 'pos-13939' and name_en is null;
-- pos-15218 | بروتيكت بلس طويل جدا جدا اولويز 12 فوطة
update public.products set name_en = 'Always Protect Plus extra extra long, 12 pads', name_fr = 'Always Protect Plus extra extra long, 12 serviettes' where id = 'pos-15218' and name_en is null;
-- pos-15797 | مخده طويل جدا اولويز 14 فوطه
update public.products set name_en = 'Always pillow extra long, 14 pads', name_fr = 'Always coussinet extra long, 14 serviettes' where id = 'pos-15797' and name_en is null;
-- pos-15935 | دبل طويل جدا اولويز 14 فوطة
update public.products set name_en = 'Always double extra long, 14 pads', name_fr = 'Always double extra long, 14 serviettes' where id = 'pos-15935' and name_en is null;
-- pos-16187 | الترا كوين اولويز طويل 8 فوطه
update public.products set name_en = 'Always Ultra Queen long, 8 pads', name_fr = 'Always Ultra Queen long, 8 serviettes' where id = 'pos-16187' and name_en is null;
-- pos-16188 | الترا كوين اولويز طويل 7 فوطه
update public.products set name_en = 'Always Ultra Queen long, 7 pads', name_fr = 'Always Ultra Queen long, 7 serviettes' where id = 'pos-16188' and name_en is null;
-- pos-19801 | فوط صحيه فريش دايز عادى 48 ف
update public.products set name_en = 'Freshdays regular sanitary pads, 48 pads', name_fr = 'Serviettes Freshdays classiques, 48 pièces' where id = 'pos-19801' and name_en is null;
-- pos-19858 | فوط صحية 7 فوطة اولويز قطنية
update public.products set name_en = 'Always cotton sanitary pads, 7 pads', name_fr = 'Serviettes Always coton, 7 pièces' where id = 'pos-19858' and name_en is null;
-- pos-2244 | فوط صحية اولويز الترا طويل جدا 7 فوطه 3*1
update public.products set name_en = 'Always Ultra extra long sanitary pads, 7 pads, 3 in 1', name_fr = 'Serviettes Always Ultra extra long, 7 pièces, 3 en 1' where id = 'pos-2244' and name_en is null;
-- pos-2482 | فوط نسائيه كير فرى كبيرة عطر منعش 20 ق
update public.products set name_en = 'Carefree large sanitary pads, fresh scent, 20 pads', name_fr = 'Serviettes Carefree grandes, parfum frais, 20 pièces' where id = 'pos-2482' and name_en is null;
-- pos-3708 | فوط صحية سوفي 16 فوطة بالمسك طويل عرض 2ق
update public.products set name_en = 'Sofy musk sanitary pads, long, 16 pads, 2-pack', name_fr = 'Serviettes Sofy musc, longues, 16 pièces, lot de 2' where id = 'pos-3708' and name_en is null;
-- pos-4270 | فوط صحية برايفت 16 فوطه عادى بالاجنحه
update public.products set name_en = 'Private regular sanitary pads with wings, 16 pads', name_fr = 'Serviettes Private classiques avec ailettes, 16 pièces' where id = 'pos-4270' and name_en is null;
-- pos-4470 | فوط نسائيه كير فرى قطن بلا عطر 20 ق
update public.products set name_en = 'Carefree cotton unscented sanitary pads, 20 pads', name_fr = 'Serviettes Carefree coton sans parfum, 20 pièces' where id = 'pos-4470' and name_en is null;
-- pos-4471 | فوط نسائيه كير فرى عطر منعش 48 ق
update public.products set name_en = 'Carefree fresh scent sanitary pads, 48 pads', name_fr = 'Serviettes Carefree parfum frais, 48 pièces' where id = 'pos-4471' and name_en is null;
-- pos-4474 | فوط نسائيه كير فرى عطر خفيف 48 ق
update public.products set name_en = 'Carefree light scent sanitary pads, 48 pads', name_fr = 'Serviettes Carefree parfum léger, 48 pièces' where id = 'pos-4474' and name_en is null;
-- pos-7125 | فوط صحية كير فرى فردي مغلف 20ق
update public.products set name_en = 'Carefree individually wrapped sanitary pads, 20 pads', name_fr = 'Serviettes Carefree emballées individuellement, 20 pièces' where id = 'pos-7125' and name_en is null;
-- pos-7190 | فوط صحية برايفت 9 فوطه كبير بالاجنحه
update public.products set name_en = 'Private large sanitary pads with wings, 9 pads', name_fr = 'Serviettes Private grandes avec ailettes, 9 pièces' where id = 'pos-7190' and name_en is null;
-- pos-8372 | فوط صحية اولويز ماكسي طويل 8ف
update public.products set name_en = 'Always Maxi long, 8 pads', name_fr = 'Always Maxi long, 8 serviettes' where id = 'pos-8372' and name_en is null;
-- pos-9630 | الترا كوين اولويز كواترو طويل جدا 24 فوطه
update public.products set name_en = 'Always Ultra Queen Quattro extra long, 24 pads', name_fr = 'Always Ultra Queen Quattro extra long, 24 serviettes' where id = 'pos-9630' and name_en is null;
