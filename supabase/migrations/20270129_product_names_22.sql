-- 20270129_product_names_22.sql
--
-- Product names, batch 22: the next 80 unnamed rows of «عناية الشعر»,
-- in id order, pos-18181 through pos-18935.
--
-- Same rules as batches 1 to 21: the Arabic name is never touched, sizes keep
-- their unit, a price inside the source name stays in the price column while a
-- discount stays in the name, brand names stay as the brand writes them, and
-- French writes decimals with a comma. Every statement is guarded with
-- "and name_en is null", so a hand correction is never overwritten.
--
-- Safe to re-run.

update public.products set name_en = 'Tresemmé shampoo + conditioner', name_fr = 'Shampooing Tresemmé + après-shampooing' where id = 'pos-18181' and name_en is null;
update public.products set name_en = 'L''Oréal Elvive repairing shampoo for long damaged hair 400 ml', name_fr = 'Shampooing réparateur L''Oréal Elvive cheveux longs abîmés 400 ml' where id = 'pos-18239' and name_en is null;
update public.products set name_en = 'L''Oréal Elvive strengthening shampoo 400 ml', name_fr = 'Shampooing fortifiant L''Oréal Elvive 400 ml' where id = 'pos-18242' and name_en is null;
update public.products set name_en = 'Vatika garlic shampoo 180 ml', name_fr = 'Shampooing Vatika à l''ail 180 ml' where id = 'pos-1836' and name_en is null;
update public.products set name_en = 'Johnson''s No More Tangles kids conditioner 200 ml', name_fr = 'Après-shampooing enfant Johnson''s sans nœuds 200 ml' where id = 'pos-18436' and name_en is null;
update public.products set name_en = 'Johnson''s No More Tangles kids shampoo 200 ml', name_fr = 'Shampooing enfant Johnson''s sans nœuds 200 ml' where id = 'pos-18437' and name_en is null;
update public.products set name_en = 'Sparkle caffeine shampoo 350 ml', name_fr = 'Shampooing Sparkle caféine 350 ml' where id = 'pos-18526' and name_en is null;
update public.products set name_en = 'Blue Line garlic shampoo 1000 ml', name_fr = 'Shampooing Blue Line à l''ail 1000 ml' where id = 'pos-18564' and name_en is null;
update public.products set name_en = 'Blue Line henna shampoo 1000 ml', name_fr = 'Shampooing Blue Line henné 1000 ml' where id = 'pos-18565' and name_en is null;
update public.products set name_en = 'Blue Line marrow shampoo 1000 ml', name_fr = 'Shampooing Blue Line moelle 1000 ml' where id = 'pos-18566' and name_en is null;
update public.products set name_en = 'Blue Line herbs shampoo 1000 ml', name_fr = 'Shampooing Blue Line aux herbes 1000 ml' where id = 'pos-18567' and name_en is null;
update public.products set name_en = 'Blue Line avocado oil shampoo 1000 ml', name_fr = 'Shampooing Blue Line huile d''avocat 1000 ml' where id = 'pos-18568' and name_en is null;
update public.products set name_en = 'Blue Line wheat germ oil shampoo 1000 ml', name_fr = 'Shampooing Blue Line huile de germe de blé 1000 ml' where id = 'pos-18569' and name_en is null;
update public.products set name_en = 'Clear softness and shine shampoo 180 ml', name_fr = 'Shampooing Clear douceur et brillance 180 ml' where id = 'pos-18655' and name_en is null;
update public.products set name_en = 'Tresemmé frizz control shampoo 600 ml', name_fr = 'Shampooing Tresemmé contrôle des frisottis 600 ml' where id = 'pos-18782' and name_en is null;
update public.products set name_en = 'Tresemmé frizz control shampoo 400 ml', name_fr = 'Shampooing Tresemmé contrôle des frisottis 400 ml' where id = 'pos-18783' and name_en is null;
update public.products set name_en = 'Tresemmé moisture-locking shampoo 600 ml', name_fr = 'Shampooing Tresemmé hydratation 600 ml' where id = 'pos-18784' and name_en is null;
update public.products set name_en = 'Tresemmé nourish and renew conditioner 600 ml', name_fr = 'Après-shampooing Tresemmé nourrir et renouveler 600 ml' where id = 'pos-18785' and name_en is null;
update public.products set name_en = 'Tresemmé conditioner, helps repair 7 types of damaged hair, 400 ml', name_fr = 'Après-shampooing Tresemmé, aide à réparer 7 types de cheveux abîmés, 400 ml' where id = 'pos-18786' and name_en is null;
update public.products set name_en = 'Tresemmé conditioner, 0% colourants, 400 ml', name_fr = 'Après-shampooing Tresemmé, 0% colorants, 400 ml' where id = 'pos-18787' and name_en is null;
update public.products set name_en = 'Sunsilk thick and long shampoo 600 ml', name_fr = 'Shampooing Sunsilk épais et longs 600 ml' where id = 'pos-18788' and name_en is null;
update public.products set name_en = 'Sunsilk thick and long shampoo 180 ml', name_fr = 'Shampooing Sunsilk épais et longs 180 ml' where id = 'pos-18789' and name_en is null;
update public.products set name_en = 'Sunsilk strength and shine shampoo 180 ml', name_fr = 'Shampooing Sunsilk force et brillance 180 ml' where id = 'pos-18790' and name_en is null;
update public.products set name_en = 'Sunsilk the solution for hair fall shampoo 350 ml', name_fr = 'Shampooing Sunsilk, la solution contre la chute 350 ml' where id = 'pos-18791' and name_en is null;
update public.products set name_en = 'Sunsilk magical shine for black hair shampoo 90 ml', name_fr = 'Shampooing Sunsilk brillance magique cheveux noirs 90 ml' where id = 'pos-18792' and name_en is null;
update public.products set name_en = 'Sunsilk magical shine for black hair shampoo 600 ml', name_fr = 'Shampooing Sunsilk brillance magique cheveux noirs 600 ml' where id = 'pos-18793' and name_en is null;
update public.products set name_en = 'Sunsilk black hair shine shampoo 350 ml', name_fr = 'Shampooing Sunsilk brillance cheveux noirs 350 ml' where id = 'pos-18794' and name_en is null;
update public.products set name_en = 'Sunsilk black hair shine conditioner 350 ml', name_fr = 'Après-shampooing Sunsilk brillance cheveux noirs 350 ml' where id = 'pos-18795' and name_en is null;
update public.products set name_en = 'Clear men anti-hairfall shampoo 360 ml', name_fr = 'Shampooing Clear homme anti-chute 360 ml' where id = 'pos-18796' and name_en is null;
update public.products set name_en = 'Clear men deep clean shampoo 600 ml', name_fr = 'Shampooing Clear homme nettoyage profond 600 ml' where id = 'pos-18797' and name_en is null;
update public.products set name_en = 'Clear men refreshing menthol shampoo 360 ml', name_fr = 'Shampooing Clear homme menthol rafraîchissant 360 ml' where id = 'pos-18798' and name_en is null;
update public.products set name_en = 'Sunsilk thick and long conditioner 350 ml', name_fr = 'Après-shampooing Sunsilk épais et longs 350 ml' where id = 'pos-18799' and name_en is null;
update public.products set name_en = 'Elvive nourishing oils shampoo 200 ml', name_fr = 'Shampooing Elvive huiles nourrissantes 200 ml' where id = 'pos-18807' and name_en is null;
update public.products set name_en = 'Elvive shampoo 200 ml, for long and curly hair', name_fr = 'Shampooing Elvive 200 ml, cheveux longs et bouclés' where id = 'pos-18808' and name_en is null;
update public.products set name_en = 'Elvive shampoo 200 ml, for long damaged hair', name_fr = 'Shampooing Elvive 200 ml, cheveux longs abîmés' where id = 'pos-18809' and name_en is null;
update public.products set name_en = 'Elvive shampoo 200 ml, for very dry hair', name_fr = 'Shampooing Elvive 200 ml, cheveux très secs' where id = 'pos-18810' and name_en is null;
update public.products set name_en = 'Elvive shampoo 200 ml, for damaged hair', name_fr = 'Shampooing Elvive 200 ml, cheveux abîmés' where id = 'pos-18811' and name_en is null;
update public.products set name_en = 'Eva hair oil 170 ml, aloe vera and argan oil', name_fr = 'Huile capillaire Eva 170 ml, aloès et huile d''argan' where id = 'pos-18812' and name_en is null;
update public.products set name_en = 'Eva hair oil 170 ml, aloe vera extract', name_fr = 'Huile capillaire Eva 170 ml, extrait d''aloès' where id = 'pos-18813' and name_en is null;
update public.products set name_en = 'Eva hair oil 85 ml, aloe vera and argan oil, 10% off', name_fr = 'Huile capillaire Eva 85 ml, aloès et huile d''argan, -10%' where id = 'pos-18814' and name_en is null;
update public.products set name_en = 'Eva hair oil 85 ml, aloe vera', name_fr = 'Huile capillaire Eva 85 ml, aloès' where id = 'pos-18815' and name_en is null;
update public.products set name_en = 'Eva Reasy coconut shampoo 350 ml', name_fr = 'Shampooing Eva Reasy coco 350 ml' where id = 'pos-18817' and name_en is null;
update public.products set name_en = 'Pantene conditioner 180 ml, reduces hair fall', name_fr = 'Après-shampooing Pantene 180 ml, réduit la chute' where id = 'pos-18818' and name_en is null;
update public.products set name_en = 'Bubana argan oil shampoo 400 ml', name_fr = 'Shampooing Bubana huile d''argan 400 ml' where id = 'pos-18820' and name_en is null;
update public.products set name_en = 'Bubana black garlic oil shampoo 400 ml', name_fr = 'Shampooing Bubana huile d''ail noir 400 ml' where id = 'pos-18821' and name_en is null;
update public.products set name_en = 'Head & Shoulders daily care shampoo 200 ml, for normal hair', name_fr = 'Shampooing Head & Shoulders soin quotidien 200 ml, cheveux normaux' where id = 'pos-18824' and name_en is null;
update public.products set name_en = 'Head & Shoulders silky smooth shampoo 200 ml', name_fr = 'Shampooing Head & Shoulders soyeux 200 ml' where id = 'pos-18825' and name_en is null;
update public.products set name_en = 'Head & Shoulders refreshing mint shampoo 200 ml', name_fr = 'Shampooing Head & Shoulders menthe rafraîchissante 200 ml' where id = 'pos-18827' and name_en is null;
update public.products set name_en = 'Head & Shoulders charcoal shampoo 200 ml', name_fr = 'Shampooing Head & Shoulders charbon 200 ml' where id = 'pos-18830' and name_en is null;
update public.products set name_en = 'Head & Shoulders charcoal shampoo 400 ml', name_fr = 'Shampooing Head & Shoulders charbon 400 ml' where id = 'pos-18834' and name_en is null;
update public.products set name_en = 'Head & Shoulders refreshing mint shampoo 400 ml', name_fr = 'Shampooing Head & Shoulders menthe rafraîchissante 400 ml' where id = 'pos-18835' and name_en is null;
update public.products set name_en = 'Head & Shoulders refreshing menthol shampoo 400 ml', name_fr = 'Shampooing Head & Shoulders menthol rafraîchissant 400 ml' where id = 'pos-18836' and name_en is null;
update public.products set name_en = 'Head & Shoulders daily care shampoo 400 ml, for normal hair', name_fr = 'Shampooing Head & Shoulders soin quotidien 400 ml, cheveux normaux' where id = 'pos-18838' and name_en is null;
update public.products set name_en = 'Head & Shoulders silky smooth shampoo 400 ml', name_fr = 'Shampooing Head & Shoulders soyeux 400 ml' where id = 'pos-18840' and name_en is null;
update public.products set name_en = 'Eva marshmallow scent shampoo 350 ml', name_fr = 'Shampooing Eva parfum guimauve 350 ml' where id = 'pos-18864' and name_en is null;
update public.products set name_en = 'Eva berry scent shampoo 350 ml', name_fr = 'Shampooing Eva parfum fruits rouges 350 ml' where id = 'pos-18865' and name_en is null;
update public.products set name_en = 'Tresemmé curly hair conditioner 250 ml', name_fr = 'Après-shampooing Tresemmé cheveux bouclés 250 ml' where id = 'pos-18910' and name_en is null;
update public.products set name_en = 'Dove daily care shampoo 350 ml', name_fr = 'Shampooing Dove soin quotidien 350 ml' where id = 'pos-18911' and name_en is null;
update public.products set name_en = 'Dove intensive repair shampoo 350 ml', name_fr = 'Shampooing Dove réparation intense 350 ml' where id = 'pos-18912' and name_en is null;
update public.products set name_en = 'Dove nourishing oils shampoo 600 ml', name_fr = 'Shampooing Dove huiles nourrissantes 600 ml' where id = 'pos-18913' and name_en is null;
update public.products set name_en = 'Dove anti-hairfall shampoo 600 ml', name_fr = 'Shampooing Dove anti-chute 600 ml' where id = 'pos-18914' and name_en is null;
update public.products set name_en = 'Dove nourishing oils shampoo 600 ml', name_fr = 'Shampooing Dove huiles nourrissantes 600 ml' where id = 'pos-18915' and name_en is null;
update public.products set name_en = 'Dove anti-hairfall shampoo 600 ml, 17.5 EGP off', name_fr = 'Shampooing Dove anti-chute 600 ml, 17,5 EGP de remise' where id = 'pos-18916' and name_en is null;
update public.products set name_en = 'Dove daily care shampoo 600 ml', name_fr = 'Shampooing Dove soin quotidien 600 ml' where id = 'pos-18917' and name_en is null;
update public.products set name_en = 'Dove strong hair routine shampoo 600 ml', name_fr = 'Shampooing Dove routine cheveux forts 600 ml' where id = 'pos-18918' and name_en is null;
update public.products set name_en = 'Dove intensive repair shampoo 600 ml, 17.5 EGP off', name_fr = 'Shampooing Dove réparation intense 600 ml, 17,5 EGP de remise' where id = 'pos-18919' and name_en is null;
update public.products set name_en = 'Dove thick hair shampoo 600 ml, rosemary extract', name_fr = 'Shampooing Dove cheveux épais 600 ml, extrait de romarin' where id = 'pos-18920' and name_en is null;
update public.products set name_en = 'Dove damage care routine shampoo 400 ml, coconut', name_fr = 'Shampooing Dove routine soin des dommages 400 ml, coco' where id = 'pos-18921' and name_en is null;
update public.products set name_en = 'Dove daily care shampoo 180 ml', name_fr = 'Shampooing Dove soin quotidien 180 ml' where id = 'pos-18922' and name_en is null;
update public.products set name_en = 'Dove intensive repair shampoo 180 ml', name_fr = 'Shampooing Dove réparation intense 180 ml' where id = 'pos-18923' and name_en is null;
update public.products set name_en = 'Dove nourishing oils shampoo 180 ml', name_fr = 'Shampooing Dove huiles nourrissantes 180 ml' where id = 'pos-18924' and name_en is null;
update public.products set name_en = 'Dove intensive repair shampoo 180 ml, 6 EGP off', name_fr = 'Shampooing Dove réparation intense 180 ml, 6 EGP de remise' where id = 'pos-18925' and name_en is null;
update public.products set name_en = 'Dove anti-hairfall shampoo 180 ml', name_fr = 'Shampooing Dove anti-chute 180 ml' where id = 'pos-18926' and name_en is null;
update public.products set name_en = 'Dove daily care shampoo 180 ml, 6 EGP off', name_fr = 'Shampooing Dove soin quotidien 180 ml, 6 EGP de remise' where id = 'pos-18928' and name_en is null;
update public.products set name_en = 'Dove nourishing oils shampoo 180 ml', name_fr = 'Shampooing Dove huiles nourrissantes 180 ml' where id = 'pos-18929' and name_en is null;
update public.products set name_en = 'Dove thick hair shampoo 400 ml, rosemary extract', name_fr = 'Shampooing Dove cheveux épais 400 ml, extrait de romarin' where id = 'pos-18930' and name_en is null;
update public.products set name_en = 'Herbal argan shampoo 600 ml', name_fr = 'Shampooing Herbal argan 600 ml' where id = 'pos-18932' and name_en is null;
update public.products set name_en = 'Herbal keratin shampoo 600 ml', name_fr = 'Shampooing Herbal kératine 600 ml' where id = 'pos-18933' and name_en is null;
update public.products set name_en = 'Herbal shampoo for dry hair 600 ml, shea butter', name_fr = 'Shampooing Herbal cheveux secs 600 ml, beurre de karité' where id = 'pos-18934' and name_en is null;
update public.products set name_en = 'Herbal shampoo 600 ml, marrow extract', name_fr = 'Shampooing Herbal 600 ml, extrait de moelle' where id = 'pos-18935' and name_en is null;
