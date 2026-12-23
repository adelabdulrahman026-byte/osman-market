-- 20270120_product_names_13.sql
--
-- Product names, batch 13: the next 80 rows of «غير مصنف», in id order
-- (pos-17149 through pos-17341).
--
-- Same rules as batches 1 to 12: the Arabic name is never touched, sizes keep
-- their unit, a price inside the source name stays in the price column and out
-- of the generated name, brand names stay as the brand writes them, and French
-- writes decimals with a comma. Every statement is guarded with
-- "and name_en is null", so a hand correction is never overwritten.
--
-- Safe to re-run.

update public.products set name_en = 'Isis pure green tea, 20 tea bags', name_fr = 'Thé vert pur Isis, 20 sachets' where id = 'pos-17149' and name_en is null;
update public.products set name_en = 'Style kids toothbrush', name_fr = 'Brosse à dents Style enfants' where id = 'pos-17150' and name_en is null;
update public.products set name_en = 'So Sweet kunafa, Four Seasons', name_fr = 'Kunafa So Sweet, Four Seasons' where id = 'pos-17158' and name_en is null;
update public.products set name_en = 'Cooky spicy strips 1 kg', name_fr = 'Aiguillettes épicées Cooky 1 kg' where id = 'pos-17161' and name_en is null;
update public.products set name_en = 'Add Me arrabbiata spicy sauce 375 g', name_fr = 'Sauce arrabbiata épicée Add Me 375 g' where id = 'pos-17162' and name_en is null;
update public.products set name_en = 'Add Me sauce sachet 35 g', name_fr = 'Sauce Add Me sachet 35 g' where id = 'pos-17163' and name_en is null;
update public.products set name_en = 'Reto peach compote 820 g', name_fr = 'Compote de pêche Reto 820 g' where id = 'pos-17164' and name_en is null;
update public.products set name_en = 'Chiclets green chewing gum, large', name_fr = 'Chewing-gum Chiclets vert, grand' where id = 'pos-1717' and name_en is null;
update public.products set name_en = 'Vixelon frying paper 20 cm', name_fr = 'Papier de friture Vixelon 20 cm' where id = 'pos-17173' and name_en is null;
update public.products set name_en = 'Vixelon square frying paper 16 cm', name_fr = 'Papier de friture carré Vixelon 16 cm' where id = 'pos-17174' and name_en is null;
update public.products set name_en = 'Vixelon round frying paper 16 cm', name_fr = 'Papier de friture rond Vixelon 16 cm' where id = 'pos-17175' and name_en is null;
update public.products set name_en = 'Choco Boom bag 15 g', name_fr = 'Sachet Choco Boom 15 g' where id = 'pos-17179' and name_en is null;
update public.products set name_en = 'Chiclets strawberry chewing gum, large', name_fr = 'Chewing-gum Chiclets fraise, grand' where id = 'pos-1718' and name_en is null;
update public.products set name_en = 'El Doha ground cinnamon 65 g', name_fr = 'Cannelle moulue El Doha 65 g' where id = 'pos-17181' and name_en is null;
update public.products set name_en = 'El Doha dried garlic 60 g', name_fr = 'Ail séché El Doha 60 g' where id = 'pos-17182' and name_en is null;
update public.products set name_en = 'El Doha dried onion 60 g', name_fr = 'Oignon séché El Doha 60 g' where id = 'pos-17183' and name_en is null;
update public.products set name_en = 'Ben Suleiman plain coffee, light, 125 g', name_fr = 'Café nature Ben Suleiman, clair, 125 g' where id = 'pos-17191' and name_en is null;
update public.products set name_en = 'Ben Suleiman plain coffee, medium, 125 g', name_fr = 'Café nature Ben Suleiman, moyen, 125 g' where id = 'pos-17192' and name_en is null;
update public.products set name_en = 'Ben Suleiman plain coffee, light, 50 g', name_fr = 'Café nature Ben Suleiman, clair, 50 g' where id = 'pos-17193' and name_en is null;
update public.products set name_en = 'Ben Suleiman special plain coffee, medium, 200 g', name_fr = 'Café nature spécial Ben Suleiman, moyen, 200 g' where id = 'pos-17194' and name_en is null;
update public.products set name_en = 'Ben Suleiman plain coffee, medium, 20 g', name_fr = 'Café nature Ben Suleiman, moyen, 20 g' where id = 'pos-17195' and name_en is null;
update public.products set name_en = 'Ben Suleiman plain coffee, light, 20 g', name_fr = 'Café nature Ben Suleiman, clair, 20 g' where id = 'pos-17196' and name_en is null;
update public.products set name_en = 'El Matbakh oven pasta 400 g', name_fr = 'Pâtes pour four El Matbakh 400 g' where id = 'pos-17197' and name_en is null;
update public.products set name_en = 'El Matbakh ring pasta 400 g', name_fr = 'Pâtes anneaux El Matbakh 400 g' where id = 'pos-17198' and name_en is null;
update public.products set name_en = 'El Matbakh mermaria pasta 400 g', name_fr = 'Pâtes mermaria El Matbakh 400 g' where id = 'pos-17199' and name_en is null;
update public.products set name_en = 'El Matbakh spaghetti 400 g', name_fr = 'Spaghetti El Matbakh 400 g' where id = 'pos-17201' and name_en is null;
update public.products set name_en = 'El Matbakh vermicelli 400 g', name_fr = 'Vermicelles El Matbakh 400 g' where id = 'pos-17202' and name_en is null;
update public.products set name_en = 'El Matbakh orzo 400 g', name_fr = 'Orzo El Matbakh 400 g' where id = 'pos-17204' and name_en is null;
update public.products set name_en = 'Friska square', name_fr = 'Friska carré' where id = 'pos-17207' and name_en is null;
update public.products set name_en = 'Ahmed Hassanein plate, Zainab fingers', name_fr = 'Assiette Ahmed Hassanein, doigts de Zainab' where id = 'pos-17209' and name_en is null;
update public.products set name_en = 'Ahmed Hassanein plate, shaklama', name_fr = 'Assiette Ahmed Hassanein, chaklama' where id = 'pos-17210' and name_en is null;
update public.products set name_en = 'Ahmed Hassanein plate, oriental mix', name_fr = 'Assiette Ahmed Hassanein, assortiment oriental' where id = 'pos-17212' and name_en is null;
update public.products set name_en = 'Ahmed Hassanein plate, stuffed harissa', name_fr = 'Assiette Ahmed Hassanein, harissa farcie' where id = 'pos-17213' and name_en is null;
update public.products set name_en = 'Ahmed Hassanein plate, plain harissa', name_fr = 'Assiette Ahmed Hassanein, harissa nature' where id = 'pos-17214' and name_en is null;
update public.products set name_en = 'Royal diet tea, 25 tea bags', name_fr = 'Thé minceur Royal, 25 sachets' where id = 'pos-17218' and name_en is null;
update public.products set name_en = 'Royal diet tea, 50 tea bags', name_fr = 'Thé minceur Royal, 50 sachets' where id = 'pos-17219' and name_en is null;
update public.products set name_en = 'Osmani plain coffee, light, 200 g', name_fr = 'Café nature Osmani, clair, 200 g' where id = 'pos-17220' and name_en is null;
update public.products set name_en = 'Osmani plain coffee, medium, 200 g', name_fr = 'Café nature Osmani, moyen, 200 g' where id = 'pos-17221' and name_en is null;
update public.products set name_en = 'Double Friska', name_fr = 'Double Friska' where id = 'pos-17222' and name_en is null;
update public.products set name_en = 'Sella bin bag roll 1 kg, 70x90', name_fr = 'Rouleau de sacs poubelle Sella 1 kg, 70x90' where id = 'pos-17225' and name_en is null;
update public.products set name_en = 'Dubila couscous 400 g', name_fr = 'Couscous Dubila 400 g' where id = 'pos-17233' and name_en is null;
update public.products set name_en = 'Dubila tahini 420 g, squeeze', name_fr = 'Tahini Dubila 420 g, à presser' where id = 'pos-17234' and name_en is null;
update public.products set name_en = 'Dubila tahini 200 g, squeeze', name_fr = 'Tahini Dubila 200 g, à presser' where id = 'pos-17235' and name_en is null;
update public.products set name_en = 'Domty feta with cream, plastic pack, 500 g', name_fr = 'Feta à la crème Domty, sachet plastique, 500 g' where id = 'pos-17246' and name_en is null;
update public.products set name_en = 'Friday mango duo', name_fr = 'Duo mangue Friday' where id = 'pos-17250' and name_en is null;
update public.products set name_en = 'Hero biscuit, 1 piece', name_fr = 'Biscuit Hero, 1 pièce' where id = 'pos-17254' and name_en is null;
update public.products set name_en = 'Double Friday chocolate', name_fr = 'Double Friday chocolat' where id = 'pos-17258' and name_en is null;
update public.products set name_en = 'Pepsi glass bottle 250 ml', name_fr = 'Pepsi bouteille en verre 250 ml' where id = 'pos-17266' and name_en is null;
update public.products set name_en = 'Mirinda apple 2.5 L', name_fr = 'Pomme Mirinda 2,5 L' where id = 'pos-17268' and name_en is null;
update public.products set name_en = 'Aya El Saidi processed cheddar 450 g', name_fr = 'Cheddar fondu Aya El Saidi 450 g' where id = 'pos-17270' and name_en is null;
update public.products set name_en = 'Aya El Saidi processed Kiri 400 g', name_fr = 'Kiri fondu Aya El Saidi 400 g' where id = 'pos-17272' and name_en is null;
update public.products set name_en = 'El Taam Betty brownies', name_fr = 'Brownies El Taam Betty' where id = 'pos-17275' and name_en is null;
update public.products set name_en = 'El Taam Betty cupcake, small', name_fr = 'Cupcake El Taam Betty, petit' where id = 'pos-17276' and name_en is null;
update public.products set name_en = 'El Taam Betty doughnut / Sweet Bowl / jumbo cupcake', name_fr = 'Donut El Taam Betty / Sweet Bowl / cupcake géant' where id = 'pos-17277' and name_en is null;
update public.products set name_en = 'Lel Entag bran', name_fr = 'Son Lel Entag' where id = 'pos-17296' and name_en is null;
update public.products set name_en = 'Schweppes mandarin 2 L', name_fr = 'Mandarine Schweppes 2 L' where id = 'pos-17298' and name_en is null;
update public.products set name_en = 'Signal Complete charcoal 50 ml', name_fr = 'Signal Complete charbon 50 ml' where id = 'pos-17302' and name_en is null;
update public.products set name_en = 'Dubila Alesha Atam 330 ml', name_fr = 'Alesha Dubila Atam 330 ml' where id = 'pos-17303' and name_en is null;
update public.products set name_en = 'Family latte', name_fr = 'Latte familial' where id = 'pos-17304' and name_en is null;
update public.products set name_en = 'Ultra Finish tablets, 25 tablets, offer', name_fr = 'Pastilles Ultra Finish, 25, promo' where id = 'pos-17305' and name_en is null;
update public.products set name_en = 'Signal White Now whitening + free brush', name_fr = 'Signal White Now blanchissant + brosse offerte' where id = 'pos-17307' and name_en is null;
update public.products set name_en = 'Domty premium mozzarella 280 g', name_fr = 'Mozzarella premium Domty 280 g' where id = 'pos-17310' and name_en is null;
update public.products set name_en = 'Dango strawberry 72 g', name_fr = 'Fraise Dango 72 g' where id = 'pos-17311' and name_en is null;
update public.products set name_en = 'Atyab chicken shish 400 g', name_fr = 'Chich taouk Atyab 400 g' where id = 'pos-17313' and name_en is null;
update public.products set name_en = 'Atyab fried meal, 12 pieces, yellow bag', name_fr = 'Pané frit Atyab, 12 pièces, sachet jaune' where id = 'pos-17314' and name_en is null;
update public.products set name_en = 'Torto cookies 30 g', name_fr = 'Cookies Torto 30 g' where id = 'pos-17316' and name_en is null;
update public.products set name_en = 'Torto vanilla cookies 30 g', name_fr = 'Cookies vanille Torto 30 g' where id = 'pos-17317' and name_en is null;
update public.products set name_en = 'Bakamaya yeast 125 g', name_fr = 'Levure Bakamaya 125 g' where id = 'pos-17318' and name_en is null;
update public.products set name_en = 'Sting Power 275 ml', name_fr = 'Sting Power 275 ml' where id = 'pos-17320' and name_en is null;
update public.products set name_en = 'Seafood cocktail', name_fr = 'Cocktail de fruits de mer' where id = 'pos-17321' and name_en is null;
update public.products set name_en = 'Gardenio mustard 300 g', name_fr = 'Moutarde Gardenio 300 g' where id = 'pos-17328' and name_en is null;
update public.products set name_en = 'Gardenio hot sauce 105 g', name_fr = 'Sauce piquante Gardenio 105 g' where id = 'pos-17330' and name_en is null;
update public.products set name_en = 'Gardenio barbecue 310 g', name_fr = 'Barbecue Gardenio 310 g' where id = 'pos-17331' and name_en is null;
update public.products set name_en = 'Domty high-protein toast', name_fr = 'Toast riche en protéines Domty' where id = 'pos-17334' and name_en is null;
update public.products set name_en = 'Ahmed Hassanein namoura', name_fr = 'Namoura Ahmed Hassanein' where id = 'pos-17335' and name_en is null;
update public.products set name_en = 'Ahmed Hassanein ramoush el sett', name_fr = 'Ramoush el sett Ahmed Hassanein' where id = 'pos-17336' and name_en is null;
update public.products set name_en = 'Mines cheddar with basil, caramel or Ain Gamal', name_fr = 'Cheddar Mines basilic, caramel ou Aïn Gamal' where id = 'pos-17337' and name_en is null;
update public.products set name_en = 'Illeo hickory barbecue 400 ml', name_fr = 'Barbecue hickory Illeo 400 ml' where id = 'pos-17339' and name_en is null;
update public.products set name_en = 'Illeo sweet chilli 200 ml', name_fr = 'Sweet chilli Illeo 200 ml' where id = 'pos-17340' and name_en is null;
update public.products set name_en = 'Illeo Korean bulmat 200 ml', name_fr = 'Bulmat coréen Illeo 200 ml' where id = 'pos-17341' and name_en is null;
