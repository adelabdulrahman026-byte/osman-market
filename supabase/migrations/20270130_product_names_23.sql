-- 20270130_product_names_23.sql
--
-- Product names, batch 23: the next 80 unnamed rows of «عناية الشعر»,
-- in id order, pos-18938 through pos-19827.
--
-- Same rules as batches 1 to 22: the Arabic name is never touched, sizes keep
-- their unit, a price inside the source name stays in the price column while a
-- discount stays in the name, brand names stay as the brand writes them, and
-- French writes decimals with a comma. Every statement is guarded with
-- "and name_en is null", so a hand correction is never overwritten.
--
-- Safe to re-run.

update public.products set name_en = 'Sunsilk thick and long shampoo 350 ml, 20% off', name_fr = 'Shampooing Sunsilk épais et longs 350 ml, -20%' where id = 'pos-18938' and name_en is null;
update public.products set name_en = 'Sunsilk instant repair for damaged hair shampoo 350 ml, 20% off', name_fr = 'Shampooing Sunsilk réparation instantanée cheveux abîmés 350 ml, -20%' where id = 'pos-18939' and name_en is null;
update public.products set name_en = 'Sunsilk thick and long shampoo 350 ml', name_fr = 'Shampooing Sunsilk épais et longs 350 ml' where id = 'pos-18940' and name_en is null;
update public.products set name_en = 'Sunsilk coconut shampoo 600 ml, 20% off', name_fr = 'Shampooing Sunsilk coco 600 ml, -20%' where id = 'pos-18941' and name_en is null;
update public.products set name_en = 'Sunsilk hair fall solution shampoo 600 ml', name_fr = 'Shampooing Sunsilk solution contre la chute 600 ml' where id = 'pos-18942' and name_en is null;
update public.products set name_en = 'Sunsilk instant repair for damaged hair shampoo 180 ml', name_fr = 'Shampooing Sunsilk réparation instantanée cheveux abîmés 180 ml' where id = 'pos-18943' and name_en is null;
update public.products set name_en = 'Sunsilk black hair shine shampoo 180 ml, 20% off', name_fr = 'Shampooing Sunsilk brillance cheveux noirs 180 ml, -20%' where id = 'pos-18947' and name_en is null;
update public.products set name_en = 'Vatika almond and honey shampoo 360 ml', name_fr = 'Shampooing Vatika amande et miel 360 ml' where id = 'pos-18961' and name_en is null;
update public.products set name_en = 'Vatika refreshing lemon shampoo 350 ml', name_fr = 'Shampooing Vatika citron rafraîchissant 350 ml' where id = 'pos-18962' and name_en is null;
update public.products set name_en = 'Vatika rocket and olive shampoo 350 ml', name_fr = 'Shampooing Vatika roquette et olive 350 ml' where id = 'pos-18963' and name_en is null;
update public.products set name_en = 'Vatika anti-breakage argan shampoo 360 ml', name_fr = 'Shampooing Vatika anti-casse argan 360 ml' where id = 'pos-18964' and name_en is null;
update public.products set name_en = 'Vatika coconut shampoo 360 ml', name_fr = 'Shampooing Vatika coco 360 ml' where id = 'pos-18965' and name_en is null;
update public.products set name_en = 'Vatika olive oil and henna shampoo 360 ml', name_fr = 'Shampooing Vatika huile d''olive et henné 360 ml' where id = 'pos-18966' and name_en is null;
update public.products set name_en = 'Vatika aloe vera shampoo 360 ml', name_fr = 'Shampooing Vatika aloès 360 ml' where id = 'pos-18967' and name_en is null;
update public.products set name_en = 'Vatika honey shampoo 360 ml', name_fr = 'Shampooing Vatika miel 360 ml' where id = 'pos-18968' and name_en is null;
update public.products set name_en = 'Vatika hair growth shampoo 360 ml', name_fr = 'Shampooing Vatika pousse des cheveux 360 ml' where id = 'pos-18969' and name_en is null;
update public.products set name_en = 'Vatika coconut shampoo 180 ml, for hair density', name_fr = 'Shampooing Vatika coco 180 ml, densité des cheveux' where id = 'pos-18971' and name_en is null;
update public.products set name_en = 'Vatika lemon and yoghurt shampoo 180 ml, anti-dandruff', name_fr = 'Shampooing Vatika citron et yaourt 180 ml, antipelliculaire' where id = 'pos-18972' and name_en is null;
update public.products set name_en = 'Vatika rocket shampoo 180 ml, 15% off', name_fr = 'Shampooing Vatika roquette 180 ml, -15%' where id = 'pos-18973' and name_en is null;
update public.products set name_en = 'Vatika argan shampoo 180 ml', name_fr = 'Shampooing Vatika argan 180 ml' where id = 'pos-18974' and name_en is null;
update public.products set name_en = 'Vatika olive oil and henna shampoo 180 ml', name_fr = 'Shampooing Vatika huile d''olive et henné 180 ml' where id = 'pos-18975' and name_en is null;
update public.products set name_en = 'Vatika almond and honey shampoo 180 ml', name_fr = 'Shampooing Vatika amande et miel 180 ml' where id = 'pos-18976' and name_en is null;
update public.products set name_en = 'Vatika egg and honey shampoo 180 ml', name_fr = 'Shampooing Vatika œuf et miel 180 ml' where id = 'pos-18977' and name_en is null;
update public.products set name_en = 'Vatika aloe vera and rocket shampoo 180 ml', name_fr = 'Shampooing Vatika aloès et roquette 180 ml' where id = 'pos-18978' and name_en is null;
update public.products set name_en = 'Clear shampoo 180 ml', name_fr = 'Shampooing Clear 180 ml' where id = 'pos-18988' and name_en is null;
update public.products set name_en = 'Clear deep clean shampoo 180 ml', name_fr = 'Shampooing Clear nettoyage profond 180 ml' where id = 'pos-18989' and name_en is null;
update public.products set name_en = 'Clear deep moisture shampoo 180 ml, save 10 EGP', name_fr = 'Shampooing Clear hydratation profonde 180 ml, 10 EGP d''économie' where id = 'pos-18990' and name_en is null;
update public.products set name_en = 'Clear women shampoo 180 ml, against dandruff and hair fall', name_fr = 'Shampooing Clear femme 180 ml, antipelliculaire et anti-chute' where id = 'pos-18991' and name_en is null;
update public.products set name_en = 'Clear women anti-hairfall shampoo 180 ml, ginger roots', name_fr = 'Shampooing Clear femme anti-chute 180 ml, racines de gingembre' where id = 'pos-18992' and name_en is null;
update public.products set name_en = 'Clear shampoo 180 ml', name_fr = 'Shampooing Clear 180 ml' where id = 'pos-18993' and name_en is null;
update public.products set name_en = 'Clear shampoo 180 ml', name_fr = 'Shampooing Clear 180 ml' where id = 'pos-18994' and name_en is null;
update public.products set name_en = 'Clear charcoal and mint shampoo 180 ml', name_fr = 'Shampooing Clear charbon et menthe 180 ml' where id = 'pos-18995' and name_en is null;
update public.products set name_en = 'Clear charcoal shampoo 180 ml, save 10 EGP', name_fr = 'Shampooing Clear charbon 180 ml, 10 EGP d''économie' where id = 'pos-18996' and name_en is null;
update public.products set name_en = 'Clear refreshing and active shampoo 180 ml', name_fr = 'Shampooing Clear fraîcheur et vitalité 180 ml' where id = 'pos-18997' and name_en is null;
update public.products set name_en = 'Clear women softness and shine shampoo 180 ml', name_fr = 'Shampooing Clear femme douceur et brillance 180 ml' where id = 'pos-18998' and name_en is null;
update public.products set name_en = 'Clear men shampoo 600 ml, save 25 EGP', name_fr = 'Shampooing Clear homme 600 ml, 25 EGP d''économie' where id = 'pos-19001' and name_en is null;
update public.products set name_en = 'Clear deep clean shampoo 600 ml', name_fr = 'Shampooing Clear nettoyage profond 600 ml' where id = 'pos-19002' and name_en is null;
update public.products set name_en = 'Clear women anti-hairfall shampoo 600 ml', name_fr = 'Shampooing Clear femme anti-chute 600 ml' where id = 'pos-19003' and name_en is null;
update public.products set name_en = 'Clear deep clean shampoo 600 ml, special offer', name_fr = 'Shampooing Clear nettoyage profond 600 ml, offre spéciale' where id = 'pos-19004' and name_en is null;
update public.products set name_en = 'Clear coffee extract shampoo 600 ml', name_fr = 'Shampooing Clear extrait de café 600 ml' where id = 'pos-19005' and name_en is null;
update public.products set name_en = 'Clear women softness and shine shampoo 600 ml', name_fr = 'Shampooing Clear femme douceur et brillance 600 ml' where id = 'pos-19006' and name_en is null;
update public.products set name_en = 'Clear anti-hairfall shampoo 600 ml, ginger', name_fr = 'Shampooing Clear anti-chute 600 ml, gingembre' where id = 'pos-19007' and name_en is null;
update public.products set name_en = 'Clear women softness and shine shampoo 900 ml, save 15 EGP', name_fr = 'Shampooing Clear femme douceur et brillance 900 ml, 15 EGP d''économie' where id = 'pos-19011' and name_en is null;
update public.products set name_en = 'Clear anti-dandruff and hair fall shampoo 600 ml', name_fr = 'Shampooing Clear antipelliculaire et anti-chute 600 ml' where id = 'pos-19018' and name_en is null;
update public.products set name_en = 'Clear women anti-hairfall shampoo 360 ml, save 15 EGP', name_fr = 'Shampooing Clear femme anti-chute 360 ml, 15 EGP d''économie' where id = 'pos-19019' and name_en is null;
update public.products set name_en = 'Clear women anti-hairfall shampoo 360 ml', name_fr = 'Shampooing Clear femme anti-chute 360 ml' where id = 'pos-19020' and name_en is null;
update public.products set name_en = 'Sunsilk thick and long shampoo 180 ml, 20% off', name_fr = 'Shampooing Sunsilk épais et longs 180 ml, -20%' where id = 'pos-19021' and name_en is null;
update public.products set name_en = 'Vatika black seed shampoo 180 ml', name_fr = 'Shampooing Vatika nigelle 180 ml' where id = 'pos-19023' and name_en is null;
update public.products set name_en = 'Bubana garlic oil shampoo 400 ml, anti-hairfall', name_fr = 'Shampooing Bubana huile d''ail 400 ml, anti-chute' where id = 'pos-19026' and name_en is null;
update public.products set name_en = 'Bubana hair conditioner 400 ml, argan oil', name_fr = 'Après-shampooing Bubana 400 ml, huile d''argan' where id = 'pos-19027' and name_en is null;
update public.products set name_en = 'Pantene anti-hairfall shampoo 180 ml', name_fr = 'Shampooing Pantene anti-chute 180 ml' where id = 'pos-19028' and name_en is null;
update public.products set name_en = 'Clear refreshing menthol shampoo 180 ml', name_fr = 'Shampooing Clear menthol rafraîchissant 180 ml' where id = 'pos-19033' and name_en is null;
update public.products set name_en = 'Clear anti-hairfall shampoo 180 ml', name_fr = 'Shampooing Clear anti-chute 180 ml' where id = 'pos-19034' and name_en is null;
update public.products set name_en = 'Head & Shoulders icy fresh shampoo 400 ml', name_fr = 'Shampooing Head & Shoulders fraîcheur glaciale 400 ml' where id = 'pos-19187' and name_en is null;
update public.products set name_en = 'Sunsilk shampoo 360 ml + conditioner', name_fr = 'Shampooing Sunsilk 360 ml + après-shampooing' where id = 'pos-19395' and name_en is null;
update public.products set name_en = 'Sunsilk black shampoo 1 L', name_fr = 'Shampooing Sunsilk noir 1 L' where id = 'pos-19396' and name_en is null;
update public.products set name_en = 'Sunsilk shampoo 360 ml + conditioner', name_fr = 'Shampooing Sunsilk 360 ml + après-shampooing' where id = 'pos-19397' and name_en is null;
update public.products set name_en = 'Sunsilk black shampoo 600 ml', name_fr = 'Shampooing Sunsilk noir 600 ml' where id = 'pos-19399' and name_en is null;
update public.products set name_en = 'Sunsilk black hair shampoo 350 ml + conditioner', name_fr = 'Shampooing Sunsilk cheveux noirs 350 ml + après-shampooing' where id = 'pos-19400' and name_en is null;
update public.products set name_en = 'Sunsilk strength and shine shampoo 1 L', name_fr = 'Shampooing Sunsilk force et brillance 1 L' where id = 'pos-19401' and name_en is null;
update public.products set name_en = 'Vatika anti-dandruff shampoo 180 ml', name_fr = 'Shampooing Vatika antipelliculaire 180 ml' where id = 'pos-19636' and name_en is null;
update public.products set name_en = 'Vatika black shampoo 180 ml', name_fr = 'Shampooing Vatika noir 180 ml' where id = 'pos-19637' and name_en is null;
update public.products set name_en = 'Vatika rosemary shampoo 180 ml', name_fr = 'Shampooing Vatika romarin 180 ml' where id = 'pos-19638' and name_en is null;
update public.products set name_en = 'Vatika rosemary shampoo 360 ml', name_fr = 'Shampooing Vatika romarin 360 ml' where id = 'pos-19639' and name_en is null;
update public.products set name_en = 'Johnson''s No More Tangles spray conditioner 200 ml', name_fr = 'Après-shampooing Johnson''s sans nœuds en spray 200 ml' where id = 'pos-19649' and name_en is null;
update public.products set name_en = 'Johnson''s shiny drops spray conditioner 200 ml', name_fr = 'Après-shampooing Johnson''s spray gouttes brillantes 200 ml' where id = 'pos-19656' and name_en is null;
update public.products set name_en = 'Johnson''s shampoo and conditioner 300 ml', name_fr = 'Shampooing et après-shampooing Johnson''s 300 ml' where id = 'pos-19677' and name_en is null;
update public.products set name_en = 'Johnson''s curly hair shampoo 500 ml', name_fr = 'Shampooing Johnson''s cheveux bouclés 500 ml' where id = 'pos-19678' and name_en is null;
update public.products set name_en = 'Johnson''s curly hair conditioner 500 ml, shea butter', name_fr = 'Après-shampooing Johnson''s cheveux bouclés 500 ml, beurre de karité' where id = 'pos-19679' and name_en is null;
update public.products set name_en = 'Clear active clean shampoo 900 ml', name_fr = 'Shampooing Clear nettoyage actif 900 ml' where id = 'pos-19694' and name_en is null;
update public.products set name_en = 'Clear deep clean shampoo 360 ml', name_fr = 'Shampooing Clear nettoyage profond 360 ml' where id = 'pos-19695' and name_en is null;
update public.products set name_en = 'Clear deep clean shampoo 600 ml', name_fr = 'Shampooing Clear nettoyage profond 600 ml' where id = 'pos-19696' and name_en is null;
update public.products set name_en = 'Clear women softness and shine shampoo 360 ml', name_fr = 'Shampooing Clear femme douceur et brillance 360 ml' where id = 'pos-19697' and name_en is null;
update public.products set name_en = 'Sunsilk strength and shine shampoo 600 ml', name_fr = 'Shampooing Sunsilk force et brillance 600 ml' where id = 'pos-19698' and name_en is null;
update public.products set name_en = 'Sunsilk strength and shine shampoo 360 ml, offer', name_fr = 'Shampooing Sunsilk force et brillance 360 ml, offre' where id = 'pos-19699' and name_en is null;
update public.products set name_en = 'Sunsilk silky soft shampoo 600 ml', name_fr = 'Shampooing Sunsilk douceur soyeuse 600 ml' where id = 'pos-19700' and name_en is null;
update public.products set name_en = 'L''Oréal Elvive glycolic acid shampoo 400 ml', name_fr = 'Shampooing L''Oréal Elvive acide glycolique 400 ml' where id = 'pos-19824' and name_en is null;
update public.products set name_en = 'L''Oréal Elvive salicylic and hyaluronic acid shampoo 400 ml', name_fr = 'Shampooing L''Oréal Elvive acide salicylique et hyaluronique 400 ml' where id = 'pos-19825' and name_en is null;
update public.products set name_en = 'L''Oréal Elvive hyaluronic shampoo 200 ml', name_fr = 'Shampooing L''Oréal Elvive hyaluronique 200 ml' where id = 'pos-19826' and name_en is null;
update public.products set name_en = 'L''Oréal Elvive glycolic acid shampoo 200 ml', name_fr = 'Shampooing L''Oréal Elvive acide glycolique 200 ml' where id = 'pos-19827' and name_en is null;
