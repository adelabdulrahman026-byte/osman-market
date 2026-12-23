-- 20270131_product_names_24.sql
--
-- Product names, batch 24: the last 77 unnamed rows of «عناية الشعر»,
-- in id order, pos-19828 through pos-9973. With batches 21 to 23 that closes
-- the department: 317 rows.
--
-- Same rules as batches 1 to 23: the Arabic name is never touched, sizes keep
-- their unit, a price inside the source name stays in the price column while a
-- discount stays in the name, brand names stay as the brand writes them, and
-- French writes decimals with a comma. Every statement is guarded with
-- "and name_en is null", so a hand correction is never overwritten.
--
-- Safe to re-run.

update public.products set name_en = 'L''Oréal Elvive shampoo for hair prone to falling 200 ml', name_fr = 'Shampooing L''Oréal Elvive cheveux sujets à la chute 200 ml' where id = 'pos-19828' and name_en is null;
update public.products set name_en = 'Herbal coconut shampoo 400 ml', name_fr = 'Shampooing Herbal coco 400 ml' where id = 'pos-19834' and name_en is null;
update public.products set name_en = 'Herbal moringa oil shampoo 400 ml', name_fr = 'Shampooing Herbal huile de moringa 400 ml' where id = 'pos-19835' and name_en is null;
update public.products set name_en = 'Herbal argan oil shampoo 400 ml', name_fr = 'Shampooing Herbal huile d''argan 400 ml' where id = 'pos-19836' and name_en is null;
update public.products set name_en = 'Vatika rosemary hair oil 90 ml', name_fr = 'Huile capillaire Vatika romarin 90 ml' where id = 'pos-19838' and name_en is null;
update public.products set name_en = 'Vatika mink hair oil 90 ml', name_fr = 'Huile capillaire Vatika mink 90 ml' where id = 'pos-19839' and name_en is null;
update public.products set name_en = 'Vatika coconut hair oil 90 ml', name_fr = 'Huile capillaire Vatika coco 90 ml' where id = 'pos-19840' and name_en is null;
update public.products set name_en = 'Vatika aloe hair oil 90 ml', name_fr = 'Huile capillaire Vatika aloès 90 ml' where id = 'pos-19841' and name_en is null;
update public.products set name_en = 'Vatika argan hair oil 90 ml', name_fr = 'Huile capillaire Vatika argan 90 ml' where id = 'pos-19842' and name_en is null;
update public.products set name_en = 'Vatika black seed hair oil 90 ml', name_fr = 'Huile capillaire Vatika nigelle 90 ml' where id = 'pos-19843' and name_en is null;
update public.products set name_en = 'Vatika aloe vera hair oil 90 ml', name_fr = 'Huile capillaire Vatika aloe vera 90 ml' where id = 'pos-19844' and name_en is null;
update public.products set name_en = 'Vatika rocket hair oil 90 ml', name_fr = 'Huile capillaire Vatika roquette 90 ml' where id = 'pos-19845' and name_en is null;
update public.products set name_en = 'Vatika almond hair oil 90 ml', name_fr = 'Huile capillaire Vatika amande 90 ml' where id = 'pos-19846' and name_en is null;
update public.products set name_en = 'Sunsilk strength and shine conditioner 350 ml', name_fr = 'Après-shampooing Sunsilk force et brillance 350 ml' where id = 'pos-19911' and name_en is null;
update public.products set name_en = 'Sunsilk strength and shine shampoo 350 ml', name_fr = 'Shampooing Sunsilk force et brillance 350 ml' where id = 'pos-19912' and name_en is null;
update public.products set name_en = 'Sunsilk coconut conditioner 350 ml', name_fr = 'Après-shampooing Sunsilk coco 350 ml' where id = 'pos-19913' and name_en is null;
update public.products set name_en = 'Sunsilk coconut shampoo 350 ml', name_fr = 'Shampooing Sunsilk coco 350 ml' where id = 'pos-19914' and name_en is null;
update public.products set name_en = 'Sunsilk hair fall conditioner 350 ml', name_fr = 'Après-shampooing Sunsilk chute des cheveux 350 ml' where id = 'pos-19915' and name_en is null;
update public.products set name_en = 'Sunsilk anti-hairfall shampoo 350 ml', name_fr = 'Shampooing Sunsilk anti-chute 350 ml' where id = 'pos-19916' and name_en is null;
update public.products set name_en = 'Sunsilk instant repair conditioner 350 ml', name_fr = 'Après-shampooing Sunsilk réparation instantanée 350 ml' where id = 'pos-19917' and name_en is null;
update public.products set name_en = 'Sunsilk instant repair shampoo 350 ml', name_fr = 'Shampooing Sunsilk réparation instantanée 350 ml' where id = 'pos-19918' and name_en is null;
update public.products set name_en = 'Sunsilk silky softness conditioner 350 ml', name_fr = 'Après-shampooing Sunsilk douceur soyeuse 350 ml' where id = 'pos-19919' and name_en is null;
update public.products set name_en = 'Sunsilk silky softness shampoo 350 ml', name_fr = 'Shampooing Sunsilk douceur soyeuse 350 ml' where id = 'pos-19920' and name_en is null;
update public.products set name_en = 'Sunsilk thick and long conditioner 350 ml', name_fr = 'Après-shampooing Sunsilk épais et longs 350 ml' where id = 'pos-19921' and name_en is null;
update public.products set name_en = 'Clear men refreshing menthol shampoo 600 ml', name_fr = 'Shampooing Clear homme menthol rafraîchissant 600 ml' where id = 'pos-19974' and name_en is null;
update public.products set name_en = 'Sunsilk black hair shine shampoo 180 ml', name_fr = 'Shampooing Sunsilk brillance cheveux noirs 180 ml' where id = 'pos-19975' and name_en is null;
update public.products set name_en = 'Sunsilk coconut moisture shampoo 350 ml', name_fr = 'Shampooing Sunsilk hydratation coco 350 ml' where id = 'pos-19976' and name_en is null;
update public.products set name_en = 'Sunsilk instant repair shampoo 180 ml', name_fr = 'Shampooing Sunsilk réparation instantanée 180 ml' where id = 'pos-19977' and name_en is null;
update public.products set name_en = 'Sunsilk instant repair shampoo 350 ml', name_fr = 'Shampooing Sunsilk réparation instantanée 350 ml' where id = 'pos-19978' and name_en is null;
update public.products set name_en = 'Sunsilk strength and shine shampoo 350 ml', name_fr = 'Shampooing Sunsilk force et brillance 350 ml' where id = 'pos-19979' and name_en is null;
update public.products set name_en = 'Sunsilk silky softness shampoo 180 ml', name_fr = 'Shampooing Sunsilk douceur soyeuse 180 ml' where id = 'pos-19980' and name_en is null;
update public.products set name_en = 'Sunsilk thick and long shampoo 350 ml', name_fr = 'Shampooing Sunsilk épais et longs 350 ml' where id = 'pos-19981' and name_en is null;
update public.products set name_en = 'Elvive shampoo 200 ml, purple', name_fr = 'Shampooing Elvive 200 ml, violet' where id = 'pos-20257' and name_en is null;
update public.products set name_en = 'Elvive hyaluronic acid shampoo 200 ml', name_fr = 'Shampooing Elvive acide hyaluronique 200 ml' where id = 'pos-20258' and name_en is null;
update public.products set name_en = 'Elvive repairing shampoo 200 ml, white', name_fr = 'Shampooing réparateur Elvive 200 ml, blanc' where id = 'pos-20259' and name_en is null;
update public.products set name_en = 'Elvive shampoo 200 ml, orange texture', name_fr = 'Shampooing Elvive 200 ml, texture orange' where id = 'pos-20260' and name_en is null;
update public.products set name_en = 'Elvive nourishing silicone-free shampoo 200 ml', name_fr = 'Shampooing Elvive nourrissant sans silicone 200 ml' where id = 'pos-20261' and name_en is null;
update public.products set name_en = 'Elvive repairing shampoo 400 ml, white', name_fr = 'Shampooing réparateur Elvive 400 ml, blanc' where id = 'pos-20262' and name_en is null;
update public.products set name_en = 'Elvive shampoo 400 ml, orange texture', name_fr = 'Shampooing Elvive 400 ml, texture orange' where id = 'pos-20263' and name_en is null;
update public.products set name_en = 'Elvive shampoo 400 ml, purple', name_fr = 'Shampooing Elvive 400 ml, violet' where id = 'pos-20264' and name_en is null;
update public.products set name_en = 'Elvive offer, shampoo 400 ml + conditioner 200 ml', name_fr = 'Offre Elvive, shampooing 400 ml + après-shampooing 200 ml' where id = 'pos-20265' and name_en is null;
update public.products set name_en = 'Eva aloe and Moroccan argan oil shampoo 230 ml', name_fr = 'Shampooing Eva aloès et huile d''argan marocaine 230 ml' where id = 'pos-20268' and name_en is null;
update public.products set name_en = 'Dabur Amla sulphate-free kids shampoo 200 ml', name_fr = 'Shampooing enfant Dabur Amla sans sulfates 200 ml' where id = 'pos-20269' and name_en is null;
update public.products set name_en = 'Head & Shoulders anti-itch scalp care shampoo 200 ml', name_fr = 'Shampooing Head & Shoulders soin anti-démangeaisons 200 ml' where id = 'pos-2259' and name_en is null;
update public.products set name_en = 'Pantene royal care for damage shampoo 200 ml', name_fr = 'Shampooing Pantene soin royal 200 ml' where id = 'pos-2277' and name_en is null;
update public.products set name_en = 'Pantene conditioner 360 ml, anti-hairfall', name_fr = 'Après-shampooing Pantene 360 ml, anti-chute' where id = 'pos-2285' and name_en is null;
update public.products set name_en = 'Johnson''s Gold kids shampoo 100 ml', name_fr = 'Shampooing enfant Johnson''s Gold 100 ml' where id = 'pos-2414' and name_en is null;
update public.products set name_en = 'Johnson''s kids shampoo 200 ml', name_fr = 'Shampooing enfant Johnson''s 200 ml' where id = 'pos-2415' and name_en is null;
update public.products set name_en = 'Johnson''s kids shampoo 500 ml', name_fr = 'Shampooing enfant Johnson''s 500 ml' where id = 'pos-2416' and name_en is null;
update public.products set name_en = 'Johnson''s bedtime shampoo 200 ml', name_fr = 'Shampooing Johnson''s avant le coucher 200 ml' where id = 'pos-2418' and name_en is null;
update public.products set name_en = 'Clear women 2-in-1 anti-hairfall shampoo 180 ml', name_fr = 'Shampooing Clear femme 2 en 1 anti-chute 180 ml' where id = 'pos-2505' and name_en is null;
update public.products set name_en = 'Dove intensive repair conditioner 350 ml', name_fr = 'Après-shampooing Dove réparation intense 350 ml' where id = 'pos-314' and name_en is null;
update public.products set name_en = 'Sunsilk 2-in-1 shampoo 600 ml, assorted', name_fr = 'Shampooing Sunsilk 2 en 1 600 ml, assortis' where id = 'pos-318' and name_en is null;
update public.products set name_en = 'Pantene royal care for damage shampoo 400 ml', name_fr = 'Shampooing Pantene soin royal 400 ml' where id = 'pos-3567' and name_en is null;
update public.products set name_en = 'Sunsilk shampoo 1 L, different scents', name_fr = 'Shampooing Sunsilk 1 L, parfums variés' where id = 'pos-4178' and name_en is null;
update public.products set name_en = 'Sunsilk shine shampoo 180 ml, assorted', name_fr = 'Shampooing Sunsilk brillance 180 ml, assortis' where id = 'pos-5128' and name_en is null;
update public.products set name_en = 'Dove anti-hairfall shampoo 600 ml', name_fr = 'Shampooing Dove anti-chute 600 ml' where id = 'pos-5357' and name_en is null;
update public.products set name_en = 'Sunsilk black hair shine shampoo 350 ml, 20% off', name_fr = 'Shampooing Sunsilk brillance cheveux noirs 350 ml, -20%' where id = 'pos-5531' and name_en is null;
update public.products set name_en = 'Clear anti-dandruff and hair fall shampoo 600 ml, 25 EGP off', name_fr = 'Shampooing Clear antipelliculaire et anti-chute 600 ml, 25 EGP de remise' where id = 'pos-6807' and name_en is null;
update public.products set name_en = 'Palmer''s coconut hair cream 50 g', name_fr = 'Crème capillaire Palmer''s coco 50 g' where id = 'pos-6830' and name_en is null;
update public.products set name_en = 'Palmer''s nourishing hair cream 50 g', name_fr = 'Crème capillaire Palmer''s nourrissante 50 g' where id = 'pos-6831' and name_en is null;
update public.products set name_en = 'Palmer''s bergamot hair cream 50 g', name_fr = 'Crème capillaire Palmer''s bergamote 50 g' where id = 'pos-6833' and name_en is null;
update public.products set name_en = 'Head & Shoulders silky smooth shampoo 400 ml', name_fr = 'Shampooing Head & Shoulders soyeux 400 ml' where id = 'pos-7671' and name_en is null;
update public.products set name_en = 'Johnson''s kids conditioner 300 ml', name_fr = 'Après-shampooing enfant Johnson''s 300 ml' where id = 'pos-8038' and name_en is null;
update public.products set name_en = 'Hair oil mixture', name_fr = 'Huile capillaire composée' where id = 'pos-8485' and name_en is null;
update public.products set name_en = 'Dove intensive repair shampoo 1 L, discount', name_fr = 'Shampooing Dove réparation intense 1 L, remise' where id = 'pos-8888' and name_en is null;
update public.products set name_en = 'Pantene oil replacement 275 ml, silky smooth', name_fr = 'Substitut d''huile Pantene 275 ml, soyeux' where id = 'pos-8928' and name_en is null;
update public.products set name_en = 'Fiancée 2-in-1 gel cream 225 ml, extra moisture', name_fr = 'Crème gel Fiancée 2 en 1 225 ml, hydratation renforcée' where id = 'pos-8955' and name_en is null;
update public.products set name_en = 'Vatika hair cream bath 225 g, olive oil, almond and henna', name_fr = 'Bain de crème Vatika 225 g, huile d''olive, amande et henné' where id = 'pos-9162' and name_en is null;
update public.products set name_en = 'Vatika black seed shampoo 360 ml', name_fr = 'Shampooing Vatika nigelle 360 ml' where id = 'pos-9164' and name_en is null;
update public.products set name_en = 'Vatika natural henna, black, 10 g', name_fr = 'Henné naturel Vatika, noir, 10 g' where id = 'pos-9167' and name_en is null;
update public.products set name_en = 'Dabur Amla kids nourishing hair oil 100 ml', name_fr = 'Huile capillaire nourrissante enfant Dabur Amla 100 ml' where id = 'pos-9170' and name_en is null;
update public.products set name_en = 'Dove beauty cream 75 ml', name_fr = 'Crème de beauté Dove 75 ml' where id = 'pos-9177' and name_en is null;
update public.products set name_en = 'Elvive shampoo 400 ml, assorted', name_fr = 'Shampooing Elvive 400 ml, assortis' where id = 'pos-9345' and name_en is null;
update public.products set name_en = 'Dove daily care conditioner 350 ml', name_fr = 'Après-shampooing Dove soin quotidien 350 ml' where id = 'pos-9953' and name_en is null;
update public.products set name_en = 'Dove anti-hairfall conditioner 350 ml', name_fr = 'Après-shampooing Dove anti-chute 350 ml' where id = 'pos-9957' and name_en is null;
update public.products set name_en = 'Dove nourishing oils shampoo 1 L', name_fr = 'Shampooing Dove huiles nourrissantes 1 L' where id = 'pos-9973' and name_en is null;
