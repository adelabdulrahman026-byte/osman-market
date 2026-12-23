-- 20270232_product_names_56.sql
--
-- Product names, batch 56: the first 80 unnamed rows of «عناية الأسنان», in id order.
-- The department is read as coalesce(category_override, category_id).
--
-- Same rules as batches 1 to 55. معجون اسنان is toothpaste, فرشاة اسنان a
-- toothbrush, غسول فم a mouthwash, المسواك the miswak brand, مبيض whitening and
-- مكافح التسوس anti-cavity. A discount or saving printed in the till name is
-- price and is not repeated; a free toothbrush or a free top-up is part of what
-- the customer buys and stays in the name.
-- Every statement is guarded with "and name_en is null".
--
-- Safe to re-run.

update public.products set name_en = 'Fox View kids'' toothbrush', name_fr = 'Brosse à dents Fox View enfants' where id = 'pos-11741' and name_en is null;
update public.products set name_en = 'Fox B-Level medium toothbrush', name_fr = 'Brosse à dents Fox B-Level medium' where id = 'pos-11744' and name_en is null;
update public.products set name_en = 'Dabur Red clove and mint toothpaste 100 ml', name_fr = 'Dentifrice Dabur Red clou de girofle et menthe 100 ml' where id = 'pos-12033' and name_en is null;
update public.products set name_en = 'Sensodyne toothpaste 20 ml, blue', name_fr = 'Dentifrice Sensodyne 20 ml, bleu' where id = 'pos-12292' and name_en is null;
update public.products set name_en = 'Sensodyne toothpaste 20 ml, gold', name_fr = 'Dentifrice Sensodyne 20 ml, gold' where id = 'pos-12427' and name_en is null;
update public.products set name_en = 'Fox Comfort soft toothbrush', name_fr = 'Brosse à dents Fox Comfort souple' where id = 'pos-12442' and name_en is null;
update public.products set name_en = 'Close Up red toothpaste 50 ml', name_fr = 'Dentifrice Close Up rouge 50 ml' where id = 'pos-12752' and name_en is null;
update public.products set name_en = 'Close Up green toothpaste 50 ml', name_fr = 'Dentifrice Close Up vert 50 ml' where id = 'pos-12753' and name_en is null;
update public.products set name_en = 'Signal charcoal toothpaste 100 ml + free gift', name_fr = 'Dentifrice Signal charbon 100 ml + cadeau' where id = 'pos-12754' and name_en is null;
update public.products set name_en = 'Sensodyne toothpaste 50 ml', name_fr = 'Dentifrice Sensodyne 50 ml' where id = 'pos-13009' and name_en is null;
update public.products set name_en = 'Smokers toothpaste with charcoal', name_fr = 'Dentifrice Smokers au charbon' where id = 'pos-13015' and name_en is null;
update public.products set name_en = 'El Miswak toothpaste 120 ml', name_fr = 'Dentifrice El Miswak 120 ml' where id = 'pos-13138' and name_en is null;
update public.products set name_en = 'Dabur Herbal whitening toothpaste 140 g + free toothbrush', name_fr = 'Dentifrice blanchissant Dabur Herbal 140 g + brosse offerte' where id = 'pos-13208' and name_en is null;
update public.products set name_en = 'Dabur Herbal mint toothpaste 140 g + free toothbrush', name_fr = 'Dentifrice menthe Dabur Herbal 140 g + brosse offerte' where id = 'pos-13209' and name_en is null;
update public.products set name_en = 'Signal Kids strawberry toothpaste 50 ml', name_fr = 'Dentifrice Signal Kids fraise 50 ml' where id = 'pos-13528' and name_en is null;
update public.products set name_en = 'Signal Kids fruit toothpaste 50 ml', name_fr = 'Dentifrice Signal Kids fruits 50 ml' where id = 'pos-13529' and name_en is null;
update public.products set name_en = 'Fox View hard toothbrush', name_fr = 'Brosse à dents Fox View dure' where id = 'pos-13779' and name_en is null;
update public.products set name_en = 'Dabur Herbal neem toothpaste + free toothbrush', name_fr = 'Dentifrice neem Dabur Herbal + brosse offerte' where id = 'pos-13783' and name_en is null;
update public.products set name_en = 'Dabur Herbal lemon mint toothpaste + free toothbrush', name_fr = 'Dentifrice citron menthe Dabur Herbal + brosse offerte' where id = 'pos-13784' and name_en is null;
update public.products set name_en = 'Bonta kids'' square hair brush', name_fr = 'Brosse à cheveux carrée Bonta enfants' where id = 'pos-13991' and name_en is null;
update public.products set name_en = 'Close Up mint toothpaste 50 ml', name_fr = 'Dentifrice menthe Close Up 50 ml' where id = 'pos-14157' and name_en is null;
update public.products set name_en = 'Fluro Kids berry toothpaste 50 g', name_fr = 'Dentifrice Fluro Kids fruits rouges 50 g' where id = 'pos-14275' and name_en is null;
update public.products set name_en = 'Fluro Kids strawberry toothpaste 50 g', name_fr = 'Dentifrice Fluro Kids fraise 50 g' where id = 'pos-14276' and name_en is null;
update public.products set name_en = 'Signal charcoal toothpaste 100 ml', name_fr = 'Dentifrice Signal charbon 100 ml' where id = 'pos-14497' and name_en is null;
update public.products set name_en = 'Signal clove toothpaste 50 ml', name_fr = 'Dentifrice Signal clou de girofle 50 ml' where id = 'pos-14498' and name_en is null;
update public.products set name_en = 'Signal toothpaste 15 ml + toothbrush', name_fr = 'Dentifrice Signal 15 ml + brosse à dents' where id = 'pos-14924' and name_en is null;
update public.products set name_en = 'El Miswak mint toothpaste 50 ml', name_fr = 'Dentifrice El Miswak menthe 50 ml' where id = 'pos-15024' and name_en is null;
update public.products set name_en = 'Tri Care kids'' mouthwash 250 g, teeth whitening', name_fr = 'Bain de bouche Tri Care enfants 250 g, blanchissant' where id = 'pos-15189' and name_en is null;
update public.products set name_en = 'Kids'' toothbrush', name_fr = 'Brosse à dents enfants' where id = 'pos-15287' and name_en is null;
update public.products set name_en = 'Signal Whitening 100 ml', name_fr = 'Signal Whitening 100 ml' where id = 'pos-15672' and name_en is null;
update public.products set name_en = 'Close Up berry toothpaste 75 ml', name_fr = 'Dentifrice Close Up fruits rouges 75 ml' where id = 'pos-15819' and name_en is null;
update public.products set name_en = 'Close Up lemon toothpaste 75 ml', name_fr = 'Dentifrice Close Up citron 75 ml' where id = 'pos-15820' and name_en is null;
update public.products set name_en = 'Close Up coconut toothpaste 75 ml', name_fr = 'Dentifrice Close Up coco 75 ml' where id = 'pos-15821' and name_en is null;
update public.products set name_en = 'Bonta kids'' square hair brush', name_fr = 'Brosse à cheveux carrée Bonta enfants' where id = 'pos-15900' and name_en is null;
update public.products set name_en = 'Close Up toothpaste 75 ml + free toothbrush', name_fr = 'Dentifrice Close Up 75 ml + brosse offerte' where id = 'pos-16162' and name_en is null;
update public.products set name_en = 'Bonita adults'' hair brush', name_fr = 'Brosse à cheveux Bonita adultes' where id = 'pos-16227' and name_en is null;
update public.products set name_en = 'Sensodyne anti-cavity toothpaste 50 ml', name_fr = 'Dentifrice Sensodyne anti-caries 50 ml' where id = 'pos-16586' and name_en is null;
update public.products set name_en = 'Fox Style soft toothbrush', name_fr = 'Brosse à dents Fox Style souple' where id = 'pos-16587' and name_en is null;
update public.products set name_en = 'Fox Inter Dent soft toothbrush', name_fr = 'Brosse à dents Fox Inter Dent souple' where id = 'pos-16589' and name_en is null;
update public.products set name_en = 'Fox Total Action soft toothbrush', name_fr = 'Brosse à dents Fox Total Action souple' where id = 'pos-16590' and name_en is null;
update public.products set name_en = 'Fox Silver Tongue toothbrush', name_fr = 'Brosse à dents Fox Silver Tongue' where id = 'pos-16591' and name_en is null;
update public.products set name_en = 'Fox Funny Kids toothbrush', name_fr = 'Brosse à dents Fox Funny Kids' where id = 'pos-16592' and name_en is null;
update public.products set name_en = 'Sensodyne sensitivity toothpaste 20 g', name_fr = 'Dentifrice Sensodyne sensibilité 20 g' where id = 'pos-17037' and name_en is null;
update public.products set name_en = 'Back brush with reservoir', name_fr = 'Brosse de dos avec réservoir' where id = 'pos-17047' and name_en is null;
update public.products set name_en = 'Adults'' regular toothbrush', name_fr = 'Brosse à dents adulte classique' where id = 'pos-17050' and name_en is null;
update public.products set name_en = 'Signal toothbrush, 1 piece', name_fr = 'Brosse à dents Signal, 1 pièce' where id = 'pos-17103' and name_en is null;
update public.products set name_en = 'Oral-B 123 toothbrush', name_fr = 'Brosse à dents Oral-B 123' where id = 'pos-17133' and name_en is null;
update public.products set name_en = 'Fox Black and White toothbrush', name_fr = 'Brosse à dents Fox Black and White' where id = 'pos-17151' and name_en is null;
update public.products set name_en = 'DJ Fresh toothpaste 75 ml', name_fr = 'Dentifrice DJ Fresh 75 ml' where id = 'pos-17152' and name_en is null;
update public.products set name_en = 'DJ Fresh clove toothpaste 75 ml', name_fr = 'Dentifrice DJ Fresh clou de girofle 75 ml' where id = 'pos-17153' and name_en is null;
update public.products set name_en = 'DJ Fresh anti-cavity toothpaste 75 ml', name_fr = 'Dentifrice DJ Fresh anti-caries 75 ml' where id = 'pos-17154' and name_en is null;
update public.products set name_en = 'Signal White Now Extra whitening + free toothbrush', name_fr = 'Signal White Now Extra blanchissant + brosse offerte' where id = 'pos-17308' and name_en is null;
update public.products set name_en = 'El Miswak mint toothpaste 120 g', name_fr = 'Dentifrice El Miswak menthe 120 g' where id = 'pos-17713' and name_en is null;
update public.products set name_en = 'Dabur Herbal clove toothpaste + free toothbrush', name_fr = 'Dentifrice clou de girofle Dabur Herbal + brosse offerte' where id = 'pos-17714' and name_en is null;
update public.products set name_en = 'Sensodyne rapid action toothpaste 20 ml', name_fr = 'Dentifrice Sensodyne action rapide 20 ml' where id = 'pos-17730' and name_en is null;
update public.products set name_en = 'Sensodyne green gel toothpaste 20 ml', name_fr = 'Dentifrice Sensodyne gel vert 20 ml' where id = 'pos-17731' and name_en is null;
update public.products set name_en = 'Sensodyne Gold toothpaste 50 ml', name_fr = 'Dentifrice Sensodyne Gold 50 ml' where id = 'pos-17732' and name_en is null;
update public.products set name_en = 'Signal toothpaste 120 ml', name_fr = 'Dentifrice Signal 120 ml' where id = 'pos-18158' and name_en is null;
update public.products set name_en = 'Sensodyne multi-care and whitening toothpaste 20 ml', name_fr = 'Dentifrice Sensodyne multi-soins et blanchissant 20 ml' where id = 'pos-18702' and name_en is null;
update public.products set name_en = 'Sensodyne charcoal toothpaste 100 ml + 20 ml free', name_fr = 'Dentifrice Sensodyne charbon 100 ml + 20 ml gratuits' where id = 'pos-18703' and name_en is null;
update public.products set name_en = 'Signal Complete charcoal toothpaste 100 g', name_fr = 'Dentifrice Signal Complete charbon 100 g' where id = 'pos-18704' and name_en is null;
update public.products set name_en = 'Signal herbal toothpaste 100 g', name_fr = 'Dentifrice Signal aux herbes 100 g' where id = 'pos-18706' and name_en is null;
update public.products set name_en = 'Signal coconut and mint toothpaste 100 g', name_fr = 'Dentifrice Signal coco et menthe 100 g' where id = 'pos-18707' and name_en is null;
update public.products set name_en = 'Signal baking soda toothpaste 100 g', name_fr = 'Dentifrice Signal bicarbonate de soude 100 g' where id = 'pos-18708' and name_en is null;
update public.products set name_en = 'Signal Complete clove toothpaste 100 ml', name_fr = 'Dentifrice Signal Complete clou de girofle 100 ml' where id = 'pos-18709' and name_en is null;
update public.products set name_en = 'Signal Complete clove toothpaste 100 ml', name_fr = 'Dentifrice Signal Complete clou de girofle 100 ml' where id = 'pos-18710' and name_en is null;
update public.products set name_en = 'Signal Kids strawberry toothpaste 50 g', name_fr = 'Dentifrice Signal Kids fraise 50 g' where id = 'pos-18711' and name_en is null;
update public.products set name_en = 'Signal Kids toothpaste 50 g', name_fr = 'Dentifrice Signal Kids 50 g' where id = 'pos-18712' and name_en is null;
update public.products set name_en = 'Signal Complete clove toothpaste 50 ml', name_fr = 'Dentifrice Signal Complete clou de girofle 50 ml' where id = 'pos-18713' and name_en is null;
update public.products set name_en = 'Signal whitening toothpaste 100 g + free toothbrush', name_fr = 'Dentifrice blanchissant Signal 100 g + brosse offerte' where id = 'pos-18714' and name_en is null;
update public.products set name_en = 'Fox Total Action medium toothbrush', name_fr = 'Brosse à dents Fox Total Action medium' where id = 'pos-18719' and name_en is null;
update public.products set name_en = 'Fox Total Action hard toothbrush', name_fr = 'Brosse à dents Fox Total Action dure' where id = 'pos-18720' and name_en is null;
update public.products set name_en = 'Fluro Kids cola toothpaste 50 g', name_fr = 'Dentifrice Fluro Kids cola 50 g' where id = 'pos-18721' and name_en is null;
update public.products set name_en = 'Fox B-Level soft toothbrush', name_fr = 'Brosse à dents Fox B-Level souple' where id = 'pos-18724' and name_en is null;
update public.products set name_en = 'Fox B-Level hard toothbrush', name_fr = 'Brosse à dents Fox B-Level dure' where id = 'pos-18725' and name_en is null;
update public.products set name_en = 'Close Up mint fresh toothpaste 100 ml', name_fr = 'Dentifrice Close Up fraîcheur menthe 100 ml' where id = 'pos-18739' and name_en is null;
update public.products set name_en = 'Close Up red toothpaste 25 ml', name_fr = 'Dentifrice Close Up rouge 25 ml' where id = 'pos-18740' and name_en is null;
update public.products set name_en = 'Close Up green toothpaste 25 ml', name_fr = 'Dentifrice Close Up vert 25 ml' where id = 'pos-18741' and name_en is null;
update public.products set name_en = 'Close Up red toothpaste 50 ml', name_fr = 'Dentifrice Close Up rouge 50 ml' where id = 'pos-18742' and name_en is null;
update public.products set name_en = 'Close Up berry fresh toothpaste 75 ml + free toothbrush', name_fr = 'Dentifrice Close Up fraîcheur fruits rouges 75 ml + brosse offerte' where id = 'pos-18761' and name_en is null;
