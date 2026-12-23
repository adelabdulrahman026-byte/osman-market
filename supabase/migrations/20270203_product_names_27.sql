-- 20270203_product_names_27.sql
--
-- Product names, batch 27: the next 80 unnamed rows of «عناية الجسم»,
-- in id order, pos-18391 through pos-19470.
--
-- Same rules as batches 1 to 26: the Arabic name is never touched, sizes keep
-- their unit, a price inside the source name stays in the price column while a
-- discount stays in the name, brand names stay as the brand writes them, and
-- French writes decimals with a comma. Every statement is guarded with
-- "and name_en is null", so a hand correction is never overwritten.
--
-- Safe to re-run.

update public.products set name_en = 'Juhayna vanilla pudding 60 g', name_fr = 'Flan Juhayna vanille 60 g' where id = 'pos-18391' and name_en is null;
update public.products set name_en = 'Rich Bake chocolate cream sandwich', name_fr = 'Sandwich Rich Bake à la crème de chocolat' where id = 'pos-18429' and name_en is null;
update public.products set name_en = 'Oxi automatic gel 900 g', name_fr = 'Gel automatique Oxi 900 g' where id = 'pos-18461' and name_en is null;
update public.products set name_en = 'Oxi lavender automatic gel 4 kg', name_fr = 'Gel automatique Oxi lavande 4 kg' where id = 'pos-18463' and name_en is null;
update public.products set name_en = 'Ahmed Hassanein plate, nut goulash squares', name_fr = 'Assiette Ahmed Hassanein, goulash aux fruits secs en carrés' where id = 'pos-18523' and name_en is null;
update public.products set name_en = 'Ahmed Hassanein plate, goulash cigars', name_fr = 'Assiette Ahmed Hassanein, goulash cigares' where id = 'pos-18524' and name_en is null;
update public.products set name_en = 'Super Glo El Saroukh adhesive', name_fr = 'Super Glo El Saroukh colle' where id = 'pos-18538' and name_en is null;
update public.products set name_en = 'Vatika cream bath 225 g, aloe vera', name_fr = 'Bain de crème Vatika 225 g, aloe vera' where id = 'pos-18542' and name_en is null;
update public.products set name_en = 'Vatika cream bath 225 g, mink', name_fr = 'Bain de crème Vatika 225 g, mink' where id = 'pos-18543' and name_en is null;
update public.products set name_en = 'Vatika cream bath 225 g, argan', name_fr = 'Bain de crème Vatika 225 g, argan' where id = 'pos-18544' and name_en is null;
update public.products set name_en = 'Vatika cream bath 225 g, rocket', name_fr = 'Bain de crème Vatika 225 g, roquette' where id = 'pos-18545' and name_en is null;
update public.products set name_en = 'Vatika cream bath 225 g, wheat germ', name_fr = 'Bain de crème Vatika 225 g, germe de blé' where id = 'pos-18546' and name_en is null;
update public.products set name_en = 'Vatika cream bath 225 g, garlic', name_fr = 'Bain de crème Vatika 225 g, ail' where id = 'pos-18547' and name_en is null;
update public.products set name_en = 'Vatika cream bath 225 g, black seed', name_fr = 'Bain de crème Vatika 225 g, nigelle' where id = 'pos-18548' and name_en is null;
update public.products set name_en = 'Vatika cream bath 225 g, honey and castor', name_fr = 'Bain de crème Vatika 225 g, miel et ricin' where id = 'pos-18549' and name_en is null;
update public.products set name_en = 'Enchanter Charming perfume body lotion 250 g', name_fr = 'Lotion corporelle parfumée Enchanter Charming 250 g' where id = 'pos-18580' and name_en is null;
update public.products set name_en = 'Collagra sunscreen + gel cream 200 ml', name_fr = 'Écran solaire + crème gel Collagra 200 ml' where id = 'pos-18588' and name_en is null;
update public.products set name_en = 'Abu Auf peas and corn vegetables 40 g', name_fr = 'Légumes pois et maïs Abu Auf 40 g' where id = 'pos-18630' and name_en is null;
update public.products set name_en = 'Danette chocolate pudding 55 g', name_fr = 'Flan Danette chocolat 55 g' where id = 'pos-18819' and name_en is null;
update public.products set name_en = 'Herbal cream bath 600 ml, shea butter', name_fr = 'Bain de crème Herbal 600 ml, beurre de karité' where id = 'pos-18849' and name_en is null;
update public.products set name_en = 'Herbal cream bath 600 ml, keratin', name_fr = 'Bain de crème Herbal 600 ml, kératine' where id = 'pos-18850' and name_en is null;
update public.products set name_en = 'Herbal cream bath 600 ml, argan oil', name_fr = 'Bain de crème Herbal 600 ml, huile d''argan' where id = 'pos-18852' and name_en is null;
update public.products set name_en = 'Herbal cream bath 600 ml, marrow extract', name_fr = 'Bain de crème Herbal 600 ml, extrait de moelle' where id = 'pos-18853' and name_en is null;
update public.products set name_en = 'Eva cream bath 250 ml, aloe and silk proteins', name_fr = 'Bain de crème Eva 250 ml, aloès et protéines de soie' where id = 'pos-18860' and name_en is null;
update public.products set name_en = 'Eva cream bath 250 ml, aloe and argan', name_fr = 'Bain de crème Eva 250 ml, aloès et argan' where id = 'pos-18861' and name_en is null;
update public.products set name_en = 'Eva cream bath 250 ml, aloe', name_fr = 'Bain de crème Eva 250 ml, aloès' where id = 'pos-18862' and name_en is null;
update public.products set name_en = 'Eva cream bath 250 ml, aloe and yoghurt proteins', name_fr = 'Bain de crème Eva 250 ml, aloès et protéines de yaourt' where id = 'pos-18863' and name_en is null;
update public.products set name_en = 'Herbal cream bath 600 ml, black seed', name_fr = 'Bain de crème Herbal 600 ml, nigelle' where id = 'pos-18904' and name_en is null;
update public.products set name_en = 'Sky gel cream 250 g', name_fr = 'Crème gel Sky 250 g' where id = 'pos-18931' and name_en is null;
update public.products set name_en = 'Danette chocolate pudding 55 g', name_fr = 'Flan Danette chocolat 55 g' where id = 'pos-18948' and name_en is null;
update public.products set name_en = 'Sunsilk Shiny hair cream 200 ml', name_fr = 'Crème capillaire Sunsilk Shiny 200 ml' where id = 'pos-18958' and name_en is null;
update public.products set name_en = 'Sunsilk Soft hair cream 200 ml, 20% off', name_fr = 'Crème capillaire Sunsilk Soft 200 ml, -20%' where id = 'pos-18959' and name_en is null;
update public.products set name_en = 'Sunsilk hair cream 200 ml, for curly hair', name_fr = 'Crème capillaire Sunsilk 200 ml, cheveux bouclés' where id = 'pos-18960' and name_en is null;
update public.products set name_en = 'Vatika hair styling cream 190 ml, black seed', name_fr = 'Crème coiffante Vatika 190 ml, nigelle' where id = 'pos-18979' and name_en is null;
update public.products set name_en = 'Vatika hair styling cream 190 ml, shea butter', name_fr = 'Crème coiffante Vatika 190 ml, beurre de karité' where id = 'pos-18980' and name_en is null;
update public.products set name_en = 'Vatika hair styling cream 190 ml, coconut, for hair density', name_fr = 'Crème coiffante Vatika 190 ml, coco, densité des cheveux' where id = 'pos-18981' and name_en is null;
update public.products set name_en = 'Vatika hair styling cream 190 ml, mink oil', name_fr = 'Crème coiffante Vatika 190 ml, huile de mink' where id = 'pos-18982' and name_en is null;
update public.products set name_en = 'Vatika hair styling cream 190 ml, rocket, 10% off', name_fr = 'Crème coiffante Vatika 190 ml, roquette, -10%' where id = 'pos-18983' and name_en is null;
update public.products set name_en = 'Vatika hair styling cream 190 ml, almond oil and henna', name_fr = 'Crème coiffante Vatika 190 ml, huile d''amande et henné' where id = 'pos-18984' and name_en is null;
update public.products set name_en = 'Vatika hair styling cream 190 ml, argan oil', name_fr = 'Crème coiffante Vatika 190 ml, huile d''argan' where id = 'pos-18985' and name_en is null;
update public.products set name_en = 'Vatika hair styling cream 190 ml, lemon and tea tree', name_fr = 'Crème coiffante Vatika 190 ml, citron et arbre à thé' where id = 'pos-18986' and name_en is null;
update public.products set name_en = 'Vatika hair styling cream 190 ml, olive and aloe', name_fr = 'Crème coiffante Vatika 190 ml, olive et aloès' where id = 'pos-18987' and name_en is null;
update public.products set name_en = 'Fiancée gel cream 125 ml, triple power, purple', name_fr = 'Crème gel Fiancée 125 ml, triple force, violet' where id = 'pos-18999' and name_en is null;
update public.products set name_en = 'Fiancée gel cream 125 ml, anti-dandruff, green', name_fr = 'Crème gel Fiancée 125 ml, antipelliculaire, vert' where id = 'pos-19000' and name_en is null;
update public.products set name_en = 'Fiancée 2-in-1 gel cream 125 ml, with vitamin', name_fr = 'Crème gel Fiancée 2 en 1 125 ml, à la vitamine' where id = 'pos-19008' and name_en is null;
update public.products set name_en = 'Fiancée gel cream 125 ml, extra moisture', name_fr = 'Crème gel Fiancée 125 ml, hydratation renforcée' where id = 'pos-19009' and name_en is null;
update public.products set name_en = 'Nivea moisturising cream 60 ml, blue, 30% off', name_fr = 'Crème hydratante Nivea 60 ml, bleu, -30%' where id = 'pos-19010' and name_en is null;
update public.products set name_en = 'Pantene moisturising care oil replacement 360 ml', name_fr = 'Substitut d''huile Pantene soin hydratant 360 ml' where id = 'pos-19017' and name_en is null;
update public.products set name_en = 'Vatika hair styling cream 190 ml, henna and almond', name_fr = 'Crème coiffante Vatika 190 ml, henné et amande' where id = 'pos-19029' and name_en is null;
update public.products set name_en = 'Eva Reasy lotion 375 ml, marshmallow scent', name_fr = 'Lotion Eva Reasy 375 ml, parfum guimauve' where id = 'pos-19061' and name_en is null;
update public.products set name_en = 'Eva Reasy lotion 375 ml, berry scent, for normal skin', name_fr = 'Lotion Eva Reasy 375 ml, parfum fruits rouges, peaux normales' where id = 'pos-19062' and name_en is null;
update public.products set name_en = 'Dove shea cream hand wash 500 ml', name_fr = 'Savon pour les mains Dove crème de karité 500 ml' where id = 'pos-19086' and name_en is null;
update public.products set name_en = 'Diva glycerin softness hand wash 500 ml', name_fr = 'Savon pour les mains Diva douceur de glycérine 500 ml' where id = 'pos-19097' and name_en is null;
update public.products set name_en = 'Vaseline original moisture jelly 250 ml', name_fr = 'Gelée hydratante Vaseline originale 250 ml' where id = 'pos-19109' and name_en is null;
update public.products set name_en = 'Vaseline kids moisture jelly 250 ml, non-allergenic', name_fr = 'Gelée hydratante Vaseline enfant 250 ml, hypoallergénique' where id = 'pos-19110' and name_en is null;
update public.products set name_en = 'Vaseline cocoa moisture jelly 250 ml', name_fr = 'Gelée hydratante Vaseline cacao 250 ml' where id = 'pos-19111' and name_en is null;
update public.products set name_en = 'Vaseline cocoa glow lotion 200 ml', name_fr = 'Lotion Vaseline éclat cacao 200 ml' where id = 'pos-19112' and name_en is null;
update public.products set name_en = 'Vaseline essential care lotion 200 ml', name_fr = 'Lotion Vaseline soin essentiel 200 ml' where id = 'pos-19113' and name_en is null;
update public.products set name_en = 'Vaseline essential care lotion, 10% off', name_fr = 'Lotion Vaseline soin essentiel, -10%' where id = 'pos-19114' and name_en is null;
update public.products set name_en = 'Vaseline essential care lotion 400 ml, 15% off', name_fr = 'Lotion Vaseline soin essentiel 400 ml, -15%' where id = 'pos-19115' and name_en is null;
update public.products set name_en = 'Vaseline Essential lotion 400 ml', name_fr = 'Lotion Vaseline Essential 400 ml' where id = 'pos-19116' and name_en is null;
update public.products set name_en = 'Vaseline soothing aloe lotion 400 ml, 15% off', name_fr = 'Lotion Vaseline aloès apaisante 400 ml, -15%' where id = 'pos-19117' and name_en is null;
update public.products set name_en = 'Vaseline original moisture jelly 50 ml', name_fr = 'Gelée hydratante Vaseline originale 50 ml' where id = 'pos-19198' and name_en is null;
update public.products set name_en = 'Vaseline original moisture jelly 100 ml', name_fr = 'Gelée hydratante Vaseline originale 100 ml' where id = 'pos-19199' and name_en is null;
update public.products set name_en = 'Dove beauty cream 150 ml, deep moisturising for the skin', name_fr = 'Crème de beauté Dove 150 ml, hydratation profonde de la peau' where id = 'pos-19245' and name_en is null;
update public.products set name_en = 'Dove beauty cream 150 ml, 15% off', name_fr = 'Crème de beauté Dove 150 ml, -15%' where id = 'pos-19246' and name_en is null;
update public.products set name_en = 'Vaseline 200 g, reduces dark spots', name_fr = 'Vaseline 200 g, réduit les taches' where id = 'pos-19257' and name_en is null;
update public.products set name_en = 'Fair & Lovely Advanced Multi Vitamin cream 18 g', name_fr = 'Crème Fair & Lovely Advanced Multi Vitamin 18 g' where id = 'pos-19259' and name_en is null;
update public.products set name_en = 'Fair & Lovely Glow & Lovely cream 40 g', name_fr = 'Crème Fair & Lovely Glow & Lovely 40 g' where id = 'pos-19260' and name_en is null;
update public.products set name_en = 'Oxi automatic gel 4 L', name_fr = 'Gel automatique Oxi 4 L' where id = 'pos-19338' and name_en is null;
update public.products set name_en = 'V7 creamy soda 300 ml', name_fr = 'Soda crémeuse V7 300 ml' where id = 'pos-19348' and name_en is null;
update public.products set name_en = 'Fargello Danish pastry', name_fr = 'Viennoiserie danoise Fargello' where id = 'pos-19356' and name_en is null;
update public.products set name_en = 'Johnson''s Intense face and body cream 200 ml', name_fr = 'Crème visage et corps Johnson''s Intense 200 ml' where id = 'pos-19375' and name_en is null;
update public.products set name_en = 'Twinkies strawberry cream, family size', name_fr = 'Twinkies crème fraise, format familial' where id = 'pos-19424' and name_en is null;
update public.products set name_en = 'Twinkies cream, family size', name_fr = 'Twinkies crème, format familial' where id = 'pos-19425' and name_en is null;
update public.products set name_en = 'Pringles barbecue 165 g', name_fr = 'Pringles barbecue 165 g' where id = 'pos-19460' and name_en is null;
update public.products set name_en = 'Pringles paprika 165 g', name_fr = 'Pringles paprika 165 g' where id = 'pos-19462' and name_en is null;
update public.products set name_en = 'Pringles hot and spicy 165 g', name_fr = 'Pringles hot and spicy 165 g' where id = 'pos-19465' and name_en is null;
update public.products set name_en = 'Pringles paprika 40 g', name_fr = 'Pringles paprika 40 g' where id = 'pos-19469' and name_en is null;
update public.products set name_en = 'Pringles barbecue 40 g', name_fr = 'Pringles barbecue 40 g' where id = 'pos-19470' and name_en is null;
