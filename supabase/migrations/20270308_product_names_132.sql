-- 20270308_product_names_132.sql
--
-- Product names: the 14 unnamed rows of «بطاطس», in id order, one batch.
--
-- Same rules as the batches before it. Frozen and fresh potatoes for frying, plus two marshmallow/toy rows and one seasoning row that sit here.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-14915 | تتبيلة بطاطس ماجى 6 جم
update public.products set name_en = 'Maggi potato seasoning 6 g', name_fr = 'Assaisonnement pommes de terre Maggi 6 g' where id = 'pos-14915' and name_en is null;
-- pos-17043 | مارشميلو بطاطس فرايز + كاتشب
update public.products set name_en = 'Fries and ketchup marshmallow', name_fr = 'Guimauve frites et ketchup' where id = 'pos-17043' and name_en is null;
-- pos-17067 | بطاطس تجميع سندوتش لعبة
update public.products set name_en = 'Build-a-sandwich potato toy', name_fr = 'Jouet pomme de terre à assembler en sandwich' where id = 'pos-17067' and name_en is null;
-- pos-17917 | بطاطس 2.5 ك دايموند سميكة
update public.products set name_en = 'Diamond thick-cut potatoes 2.5 kg', name_fr = 'Pommes de terre épaisses Diamond 2,5 kg' where id = 'pos-17917' and name_en is null;
-- pos-18340 | بطاطس دايموند 1 ك
update public.products set name_en = 'Diamond potatoes 1 kg', name_fr = 'Pommes de terre Diamond 1 kg' where id = 'pos-18340' and name_en is null;
-- pos-19419 | بطاطس بوم فريت بسمه 2.5 كجم
update public.products set name_en = 'Basma pommes frites potatoes 2.5 kg', name_fr = 'Pommes de terre pommes frites Basma 2,5 kg' where id = 'pos-19419' and name_en is null;
-- pos-19705 | بطاطس السنبله 1 ك
update public.products set name_en = 'El Sanbla potatoes 1 kg', name_fr = 'Pommes de terre El Sanbla 1 kg' where id = 'pos-19705' and name_en is null;
-- pos-19706 | بطاطس السنبله 2.5
update public.products set name_en = 'El Sanbla potatoes 2.5 kg', name_fr = 'Pommes de terre El Sanbla 2,5 kg' where id = 'pos-19706' and name_en is null;
-- pos-19711 | جيلى ياميلا بطاطس 35 جم
update public.products set name_en = 'Yamila potato jelly 35 g', name_fr = 'Gelée pomme de terre Yamila 35 g' where id = 'pos-19711' and name_en is null;
-- pos-20067 | بطاطس ديكسى 2.5 ك
update public.products set name_en = 'Dixy potatoes 2.5 kg', name_fr = 'Pommes de terre Dixy 2,5 kg' where id = 'pos-20067' and name_en is null;
-- pos-20189 | عرض التجميد ( كيس ميكس جين 500 جرام +كيس موزاريلا 200 جرام ميلكى + كيس بطاطس كيلو +كيس اصابع موزارريلا متبلة )
update public.products set name_en = 'Freezer offer: Gene mix 500 g, Milky mozzarella 200 g, potatoes 1 kg and seasoned mozzarella sticks', name_fr = 'Offre congélateur : mix Gene 500 g, mozzarella Milky 200 g, pommes de terre 1 kg et sticks de mozzarella panés' where id = 'pos-20189' and name_en is null;
-- pos-3187 | بطاطس فارم فريتس 2.5 كجم بوم فريت(سميكة)
update public.products set name_en = 'Farm Frites thick-cut pommes frites potatoes 2.5 kg', name_fr = 'Pommes de terre pommes frites épaisses Farm Frites 2,5 kg' where id = 'pos-3187' and name_en is null;
-- pos-3188 | بطاطس سميكة بوم فريت فارم فريتس 1 كجم
update public.products set name_en = 'Farm Frites thick-cut pommes frites potatoes 1 kg', name_fr = 'Pommes de terre pommes frites épaisses Farm Frites 1 kg' where id = 'pos-3188' and name_en is null;
-- pos-8010 | بطاطس بهارات
update public.products set name_en = 'Potato seasoning, by weight', name_fr = 'Assaisonnement pour pommes de terre, au poids' where id = 'pos-8010' and name_en is null;
