-- 20270128_product_names_21.sql
--
-- Product names, batch 21. This batch starts the department-by-department
-- order: the 80 biggest unnamed rows of «عناية الشعر» (hair care), in id order,
-- pos-11152 through pos-18179.
--
-- Same rules as batches 1 to 20: the Arabic name is never touched, sizes keep
-- their unit, a price inside the source name stays in the price column while a
-- discount stays in the name, brand names stay as the brand writes them, and
-- French writes decimals with a comma. Every statement is guarded with
-- "and name_en is null", so a hand correction is never overwritten.
--
-- Safe to re-run.

update public.products set name_en = 'Pandoline shampoo 65 ml', name_fr = 'Shampooing Pandoline 65 ml' where id = 'pos-11152' and name_en is null;
update public.products set name_en = 'Pandoline shampoo 450 ml', name_fr = 'Shampooing Pandoline 450 ml' where id = 'pos-11153' and name_en is null;
update public.products set name_en = 'Clear men shampoo 900 ml, menthol, 15 EGP off', name_fr = 'Shampooing Clear homme 900 ml, menthol, 15 EGP de remise' where id = 'pos-11267' and name_en is null;
update public.products set name_en = 'Clear women shampoo 900 ml, softness and shine, 30 EGP off', name_fr = 'Shampooing Clear femme 900 ml, douceur et brillance, 30 EGP de remise' where id = 'pos-11268' and name_en is null;
update public.products set name_en = 'Fiancée hair gel cream 125 ml, honey, yellow', name_fr = 'Crème gel Fiancée 125 ml, miel, jaune' where id = 'pos-118' and name_en is null;
update public.products set name_en = 'Johnson''s Gold shampoo 750 ml', name_fr = 'Shampooing Johnson''s Gold 750 ml' where id = 'pos-11918' and name_en is null;
update public.products set name_en = 'Dove shampoo 400 ml, avocado oil', name_fr = 'Shampooing Dove 400 ml, huile d''avocat' where id = 'pos-12098' and name_en is null;
update public.products set name_en = 'Dove conditioner 350 ml, avocado oil', name_fr = 'Après-shampooing Dove 350 ml, huile d''avocat' where id = 'pos-12632' and name_en is null;
update public.products set name_en = 'Dove lavender density conditioner 350 ml, for fine hair', name_fr = 'Après-shampooing Dove densité lavande 350 ml, cheveux fins' where id = 'pos-12633' and name_en is null;
update public.products set name_en = 'Sparkle kids shampoo 350 ml', name_fr = 'Shampooing enfant Sparkle 350 ml' where id = 'pos-13204' and name_en is null;
update public.products set name_en = 'Fiancée 2-in-1 gel cream 225 ml, extra protection', name_fr = 'Crème gel Fiancée 2 en 1 225 ml, protection renforcée' where id = 'pos-133' and name_en is null;
update public.products set name_en = 'Mink conditioner 400 ml', name_fr = 'Après-shampooing Mink 400 ml' where id = 'pos-13395' and name_en is null;
update public.products set name_en = 'Herbal shampoo 600 ml, jojoba oil', name_fr = 'Shampooing Herbal 600 ml, huile de jojoba' where id = 'pos-13547' and name_en is null;
update public.products set name_en = 'Dove nourishing oils conditioner 350 ml', name_fr = 'Après-shampooing Dove huiles nourrissantes 350 ml' where id = 'pos-13689' and name_en is null;
update public.products set name_en = 'Bubana hair conditioner 400 ml', name_fr = 'Après-shampooing Bubana 400 ml' where id = 'pos-13720' and name_en is null;
update public.products set name_en = 'Eva hair oil 170 ml, aloe vera and olive', name_fr = 'Huile capillaire Eva 170 ml, aloès et olive' where id = 'pos-13773' and name_en is null;
update public.products set name_en = 'Eva hair oil 85 ml, aloe vera', name_fr = 'Huile capillaire Eva 85 ml, aloès' where id = 'pos-13774' and name_en is null;
update public.products set name_en = 'Herbal mixed shampoo 600 ml', name_fr = 'Shampooing Herbal mélangé 600 ml' where id = 'pos-13782' and name_en is null;
update public.products set name_en = 'Dove Intensive Repair shampoo 400 ml, 17.56 EGP off', name_fr = 'Shampooing Dove réparation intense 400 ml, 17,56 EGP de remise' where id = 'pos-13878' and name_en is null;
update public.products set name_en = 'Imami shampoo 200 ml', name_fr = 'Shampooing Imami 200 ml' where id = 'pos-13977' and name_en is null;
update public.products set name_en = 'Eva Reasy shampoo 350 ml, mocha scent', name_fr = 'Shampooing Eva Reasy 350 ml, parfum moka' where id = 'pos-13986' and name_en is null;
update public.products set name_en = 'Fiancée 2-in-1 cream 225 ml, triple power', name_fr = 'Crème Fiancée 2 en 1 225 ml, triple force' where id = 'pos-143' and name_en is null;
update public.products set name_en = 'Dove intensive repair shampoo 350 ml', name_fr = 'Shampooing Dove réparation intense 350 ml' where id = 'pos-14500' and name_en is null;
update public.products set name_en = 'Fiancée 2-in-1 cream 225 ml, anti-dandruff', name_fr = 'Crème Fiancée 2 en 1 225 ml, antipelliculaire' where id = 'pos-147' and name_en is null;
update public.products set name_en = 'Fiancée 2-in-1 cream 225 ml, honey', name_fr = 'Crème Fiancée 2 en 1 225 ml, miel' where id = 'pos-148' and name_en is null;
update public.products set name_en = 'Relisho balsamic vinegar 325 ml', name_fr = 'Vinaigre balsamique Relisho 325 ml' where id = 'pos-14854' and name_en is null;
update public.products set name_en = 'Clear coffee extract shampoo 180 ml', name_fr = 'Shampooing Clear à l''extrait de café 180 ml' where id = 'pos-14918' and name_en is null;
update public.products set name_en = 'Clear men anti-hairfall shampoo 360 ml, save 15 EGP', name_fr = 'Shampooing Clear homme anti-chute 360 ml, 15 EGP d''économie' where id = 'pos-14919' and name_en is null;
update public.products set name_en = 'Joy shampoo 350 g, assorted', name_fr = 'Shampooing Joy 350 g, assortis' where id = 'pos-15151' and name_en is null;
update public.products set name_en = 'Elvive conditioner 200 ml', name_fr = 'Après-shampooing Elvive 200 ml' where id = 'pos-15413' and name_en is null;
update public.products set name_en = 'Sunsilk shampoo 350 ml + conditioner 170 ml', name_fr = 'Shampooing Sunsilk 350 ml + après-shampooing 170 ml' where id = 'pos-15489' and name_en is null;
update public.products set name_en = 'Dabur Amla kids hair oil 180 ml', name_fr = 'Huile capillaire enfant Dabur Amla 180 ml' where id = 'pos-15641' and name_en is null;
update public.products set name_en = 'Dove shampoo 350 ml, for curly hair', name_fr = 'Shampooing Dove 350 ml, cheveux bouclés' where id = 'pos-15675' and name_en is null;
update public.products set name_en = 'Elvive shampoo 200 ml, for hair prone to falling', name_fr = 'Shampooing Elvive 200 ml, cheveux sujets à la chute' where id = 'pos-15886' and name_en is null;
update public.products set name_en = 'Pandoline shampoo 250 ml', name_fr = 'Shampooing Pandoline 250 ml' where id = 'pos-16223' and name_en is null;
update public.products set name_en = 'Clear shampoo 90 ml', name_fr = 'Shampooing Clear 90 ml' where id = 'pos-16415' and name_en is null;
update public.products set name_en = 'Eva Aloe shampoo 230 ml, aloe and argan', name_fr = 'Shampooing Eva Aloe 230 ml, aloès et argan' where id = 'pos-16557' and name_en is null;
update public.products set name_en = 'Elvive glycolic shampoo 200 ml', name_fr = 'Shampooing Elvive glycolique 200 ml' where id = 'pos-16558' and name_en is null;
update public.products set name_en = 'Elvive Hyaluron shampoo 200 ml, grey', name_fr = 'Shampooing Elvive Hyaluron 200 ml, gris' where id = 'pos-16559' and name_en is null;
update public.products set name_en = 'Elvive conditioner 200 ml, Dream Orange', name_fr = 'Après-shampooing Elvive 200 ml, Dream Orange' where id = 'pos-16563' and name_en is null;
update public.products set name_en = 'Sanosan camomile shampoo 200 ml', name_fr = 'Shampooing Sanosan camomille 200 ml' where id = 'pos-16577' and name_en is null;
update public.products set name_en = 'Sanosan shampoo and shower 400 ml', name_fr = 'Shampooing et gel douche Sanosan 400 ml' where id = 'pos-16578' and name_en is null;
update public.products set name_en = 'Vatika olive oil hair oil 90 ml', name_fr = 'Huile capillaire Vatika olive 90 ml' where id = 'pos-16597' and name_en is null;
update public.products set name_en = 'Tresemmé shampoo 600 ml', name_fr = 'Shampooing Tresemmé 600 ml' where id = 'pos-16899' and name_en is null;
update public.products set name_en = 'Tresemmé vitality and shine conditioner 250 ml', name_fr = 'Après-shampooing Tresemmé vitalité et brillance 250 ml' where id = 'pos-16900' and name_en is null;
update public.products set name_en = 'Sanosan shampoo 200 ml', name_fr = 'Shampooing Sanosan 200 ml' where id = 'pos-17098' and name_en is null;
update public.products set name_en = 'Bubana coconut shampoo 400 ml', name_fr = 'Shampooing Bubana coco 400 ml' where id = 'pos-17101' and name_en is null;
update public.products set name_en = 'Dove anti-breakage conditioner 350 g', name_fr = 'Après-shampooing Dove anti-casse 350 g' where id = 'pos-17105' and name_en is null;
update public.products set name_en = 'Pantene silky smooth conditioner 180 ml', name_fr = 'Après-shampooing Pantene soyeux 180 ml' where id = 'pos-17132' and name_en is null;
update public.products set name_en = 'Happynes kids shampoo and conditioner 200 ml', name_fr = 'Shampooing et après-shampooing enfant Happynes 200 ml' where id = 'pos-17387' and name_en is null;
update public.products set name_en = 'Nono kids shampoo 100 ml', name_fr = 'Shampooing enfant Nono 100 ml' where id = 'pos-17391' and name_en is null;
update public.products set name_en = 'El Raheeq El Makhtoum balsamic vinegar 275 ml', name_fr = 'Vinaigre balsamique El Raheeq El Makhtoum 275 ml' where id = 'pos-17709' and name_en is null;
update public.products set name_en = 'Sparkle shampoo 400 ml, for dry hair', name_fr = 'Shampooing Sparkle 400 ml, cheveux secs' where id = 'pos-17725' and name_en is null;
update public.products set name_en = 'Vatika shampoo 350 ml, black shine', name_fr = 'Shampooing Vatika 350 ml, noir brillant' where id = 'pos-17726' and name_en is null;
update public.products set name_en = 'Eva E keratin shampoo 230 ml, hair repair', name_fr = 'Shampooing kératine Eva E 230 ml, réparation' where id = 'pos-17728' and name_en is null;
update public.products set name_en = 'Eva E keratin conditioner 230 ml, hair repair', name_fr = 'Après-shampooing kératine Eva E 230 ml, réparation' where id = 'pos-17729' and name_en is null;
update public.products set name_en = 'Vatika hair cream 125 g, for hard-to-style hair', name_fr = 'Crème capillaire Vatika 125 g, cheveux difficiles à coiffer' where id = 'pos-1798' and name_en is null;
update public.products set name_en = 'Dove daily care shampoo 600 ml', name_fr = 'Shampooing Dove soin quotidien 600 ml' where id = 'pos-18111' and name_en is null;
update public.products set name_en = 'Dove anti-hairfall shampoo 600 ml', name_fr = 'Shampooing Dove anti-chute 600 ml' where id = 'pos-18112' and name_en is null;
update public.products set name_en = 'Dove nourishing oils shampoo 350 ml, 15 EGP off', name_fr = 'Shampooing Dove huiles nourrissantes 350 ml, 15 EGP de remise' where id = 'pos-18113' and name_en is null;
update public.products set name_en = 'Dove intensive repair shampoo 600 ml', name_fr = 'Shampooing Dove réparation intense 600 ml' where id = 'pos-18114' and name_en is null;
update public.products set name_en = 'Dove strong hair routine shampoo 350 ml, 15 EGP off', name_fr = 'Shampooing Dove routine cheveux forts 350 ml, 15 EGP de remise' where id = 'pos-18115' and name_en is null;
update public.products set name_en = 'Dove daily care shampoo 600 ml, 17.5 EGP off', name_fr = 'Shampooing Dove soin quotidien 600 ml, 17,5 EGP de remise' where id = 'pos-18116' and name_en is null;
update public.products set name_en = 'Dove nourishing oils shampoo 350 ml, 15 EGP off', name_fr = 'Shampooing Dove huiles nourrissantes 350 ml, 15 EGP de remise' where id = 'pos-18117' and name_en is null;
update public.products set name_en = 'Pantene silky smooth shampoo 400 ml', name_fr = 'Shampooing Pantene soyeux 400 ml' where id = 'pos-18142' and name_en is null;
update public.products set name_en = 'Pantene anti-hairfall shampoo 400 ml', name_fr = 'Shampooing Pantene anti-chute 400 ml' where id = 'pos-18143' and name_en is null;
update public.products set name_en = 'Pantene silky smooth conditioner 360 ml', name_fr = 'Après-shampooing Pantene soyeux 360 ml' where id = 'pos-18145' and name_en is null;
update public.products set name_en = 'Pantene royal care for damage conditioner 360 g', name_fr = 'Après-shampooing Pantene soin royal 360 g' where id = 'pos-18146' and name_en is null;
update public.products set name_en = 'Pantene silky smooth shampoo 200 ml', name_fr = 'Shampooing Pantene soyeux 200 ml' where id = 'pos-18147' and name_en is null;
update public.products set name_en = 'Pantene healthy and clean shampoo 200 ml', name_fr = 'Shampooing Pantene sain et propre 200 ml' where id = 'pos-18148' and name_en is null;
update public.products set name_en = 'Clear shampoo 900 ml, refreshing menthol', name_fr = 'Shampooing Clear 900 ml, menthol rafraîchissant' where id = 'pos-18167' and name_en is null;
update public.products set name_en = 'Clear anti-hairfall shampoo 600 ml', name_fr = 'Shampooing Clear anti-chute 600 ml' where id = 'pos-18168' and name_en is null;
update public.products set name_en = 'Dove dry hair nourishing shampoo 350 g', name_fr = 'Shampooing Dove cheveux secs nourrissant 350 g' where id = 'pos-18170' and name_en is null;
update public.products set name_en = 'Dove anti-hairfall shampoo 350 ml', name_fr = 'Shampooing Dove anti-chute 350 ml' where id = 'pos-18171' and name_en is null;
update public.products set name_en = 'Dove nourishing oils shampoo 350 g', name_fr = 'Shampooing Dove huiles nourrissantes 350 g' where id = 'pos-18172' and name_en is null;
update public.products set name_en = 'Dove intensive repair shampoo 350 g', name_fr = 'Shampooing Dove réparation intense 350 g' where id = 'pos-18173' and name_en is null;
update public.products set name_en = 'Sunsilk coconut shampoo 600 ml', name_fr = 'Shampooing Sunsilk coco 600 ml' where id = 'pos-18174' and name_en is null;
update public.products set name_en = 'Sunsilk shampoo offer, shampoo + conditioner', name_fr = 'Offre Sunsilk, shampooing + après-shampooing' where id = 'pos-18176' and name_en is null;
update public.products set name_en = 'Sunsilk shampoo + conditioner', name_fr = 'Shampooing Sunsilk + après-shampooing' where id = 'pos-18178' and name_en is null;
update public.products set name_en = 'Tresemmé shampoo + conditioner', name_fr = 'Shampooing Tresemmé + après-shampooing' where id = 'pos-18179' and name_en is null;
