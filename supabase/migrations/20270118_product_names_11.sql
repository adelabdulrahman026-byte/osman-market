-- 20270118_product_names_11.sql
--
-- Product names, batch 11: the next 80 rows of «غير مصنف», in id order
-- (pos-16406 through pos-16832).
--
-- Same rules as batches 1 to 10: the Arabic name is never touched, sizes keep
-- their unit (جم → g، كجم → kg، مل → ml، لتر → L), a price inside the source
-- name stays in the price column and out of the generated name, brand names
-- stay as the brand writes them, and French writes decimals with a comma.
-- Every statement is guarded with "and name_en is null", so a name the owner
-- corrects by hand is never overwritten by a later batch.
--
-- Safe to re-run.

update public.products set name_en = 'Biscolight oat biscuits, El Shamadan, 4 pieces', name_fr = 'Biscuits à l''avoine Biscolight, El Shamadan, 4 pièces' where id = 'pos-16406' and name_en is null;
update public.products set name_en = 'Sting barley drink 275 ml', name_fr = 'Boisson d''orge Sting 275 ml' where id = 'pos-16425' and name_en is null;
update public.products set name_en = 'Durra barbecue sauce 290 g', name_fr = 'Sauce barbecue Durra 290 g' where id = 'pos-16440' and name_en is null;
update public.products set name_en = 'Durra mustard 275 g', name_fr = 'Moutarde Durra 275 g' where id = 'pos-16441' and name_en is null;
update public.products set name_en = 'Larch molten cake', name_fr = 'Gâteau fondant Larch' where id = 'pos-16449' and name_en is null;
update public.products set name_en = 'Marshmallow 150 g, Marsh Zone, barbecue vanilla', name_fr = 'Guimauve 150 g, Marsh Zone, barbecue vanille' where id = 'pos-16462' and name_en is null;
update public.products set name_en = 'Imami soy sauce 150 ml, Haday dark', name_fr = 'Sauce soja Imami 150 ml, Haday foncée' where id = 'pos-16464' and name_en is null;
update public.products set name_en = 'Imami soy sauce 150 ml, Haday light', name_fr = 'Sauce soja Imami 150 ml, Haday claire' where id = 'pos-16465' and name_en is null;
update public.products set name_en = 'Signal toothbrush, triple clean, 2+1 free', name_fr = 'Brosse à dents Signal, triple propreté, 2+1 offerte' where id = 'pos-16474' and name_en is null;
update public.products set name_en = 'El Karma vegetable dish', name_fr = 'Plat de légumes El Karma' where id = 'pos-16476' and name_en is null;
update public.products set name_en = 'Crispy shrimp, 2-pack, 1 kg', name_fr = 'Crevettes croustillantes, lot de 2, 1 kg' where id = 'pos-16478' and name_en is null;
update public.products set name_en = 'Domty light mozzarella 280 g', name_fr = 'Mozzarella light Domty 280 g' where id = 'pos-16479' and name_en is null;
update public.products set name_en = 'Domty mozzarella with romi mix 280 g', name_fr = 'Mozzarella au mélange romi Domty 280 g' where id = 'pos-16480' and name_en is null;
update public.products set name_en = 'Rauch peach-flavoured drink 250 ml', name_fr = 'Boisson au goût pêche Rauch 250 ml' where id = 'pos-16484' and name_en is null;
update public.products set name_en = 'Rauch red grape-flavoured drink 250 ml', name_fr = 'Boisson au goût raisin rouge Rauch 250 ml' where id = 'pos-16485' and name_en is null;
update public.products set name_en = 'Portion Gold digestive, 2 pieces', name_fr = 'Digestive Portion Gold, 2 pièces' where id = 'pos-16497' and name_en is null;
update public.products set name_en = 'Mafsal box 750 g', name_fr = 'Boîte Mafsal 750 g' where id = 'pos-16499' and name_en is null;
update public.products set name_en = 'Mafsal box, 4 oz', name_fr = 'Boîte Mafsal, 4 oz' where id = 'pos-16501' and name_en is null;
update public.products set name_en = 'Tutti Frutti chewing gum 18 g', name_fr = 'Chewing-gum Tutti Frutti 18 g' where id = 'pos-16503' and name_en is null;
update public.products set name_en = 'Rabbit-shaped lollipop', name_fr = 'Sucette en forme de lapin' where id = 'pos-16505' and name_en is null;
update public.products set name_en = 'Zero protein chocolate 85 g', name_fr = 'Chocolat protéiné Zero 85 g' where id = 'pos-16509' and name_en is null;
update public.products set name_en = 'Abu Auf Choco Belo 100 g', name_fr = 'Choco Belo Abu Auf 100 g' where id = 'pos-16511' and name_en is null;
update public.products set name_en = 'Rich Bake low-carb toast', name_fr = 'Toast Rich Bake faible en glucides' where id = 'pos-16512' and name_en is null;
update public.products set name_en = 'Rich Bake high-protein toast', name_fr = 'Toast Rich Bake riche en protéines' where id = 'pos-16513' and name_en is null;
update public.products set name_en = 'Cooky chicken strips 1 kg, offer', name_fr = 'Aiguillettes de poulet Cooky 1 kg, promo' where id = 'pos-16517' and name_en is null;
update public.products set name_en = 'Add Me buffalo ranch sauce 385 g', name_fr = 'Sauce buffalo ranch Add Me 385 g' where id = 'pos-16523' and name_en is null;
update public.products set name_en = 'Atam Bek rolls', name_fr = 'Roulés Atam Bek' where id = 'pos-16524' and name_en is null;
update public.products set name_en = 'Cadbury Marvellous 16 g', name_fr = 'Marvellous Cadbury 16 g' where id = 'pos-16529' and name_en is null;
update public.products set name_en = 'Osman mortadella', name_fr = 'Mortadelle Osman' where id = 'pos-16532' and name_en is null;
update public.products set name_en = 'Bubbles baby powder 100 g', name_fr = 'Poudre pour bébé Bubbles 100 g' where id = 'pos-16568' and name_en is null;
update public.products set name_en = 'Bubbles baby powder 40 g', name_fr = 'Poudre pour bébé Bubbles 40 g' where id = 'pos-16569' and name_en is null;
update public.products set name_en = 'Dina Farms cheese triangles, 16 pieces', name_fr = 'Fromage en triangles Dina Farms, 16 pièces' where id = 'pos-16598' and name_en is null;
update public.products set name_en = 'Kiri ranch sauce', name_fr = 'Sauce ranch Kiri' where id = 'pos-16599' and name_en is null;
update public.products set name_en = 'Anwar Ali karak tea, plain', name_fr = 'Thé karak Anwar Ali, nature' where id = 'pos-16612' and name_en is null;
update public.products set name_en = 'Anwar Ali karak tea, saffron', name_fr = 'Thé karak Anwar Ali, safran' where id = 'pos-16613' and name_en is null;
update public.products set name_en = 'Anwar Ali karak tea, masala', name_fr = 'Thé karak Anwar Ali, masala' where id = 'pos-16614' and name_en is null;
update public.products set name_en = 'Anwar Ali karak tea, ginger', name_fr = 'Thé karak Anwar Ali, gingembre' where id = 'pos-16616' and name_en is null;
update public.products set name_en = 'Anwar Ali karak tea, cardamom', name_fr = 'Thé karak Anwar Ali, cardamome' where id = 'pos-16617' and name_en is null;
update public.products set name_en = 'Sohagi freekeh 500 g', name_fr = 'Freekeh Sohagi 500 g' where id = 'pos-16625' and name_en is null;
update public.products set name_en = 'Atam Oreo donut cake', name_fr = 'Gâteau donut Oreo Atam' where id = 'pos-16630' and name_en is null;
update public.products set name_en = 'Tic Tac mint 10 g', name_fr = 'Tic Tac menthe 10 g' where id = 'pos-16644' and name_en is null;
update public.products set name_en = 'Tic Tac strong mint 10 g', name_fr = 'Tic Tac menthe forte 10 g' where id = 'pos-16645' and name_en is null;
update public.products set name_en = 'Tic Tac orange 10 g', name_fr = 'Tic Tac orange 10 g' where id = 'pos-16647' and name_en is null;
update public.products set name_en = 'Tic Tac strawberry 10 g', name_fr = 'Tic Tac fraise 10 g' where id = 'pos-16648' and name_en is null;
update public.products set name_en = 'Rich Bake focaccia toast, small', name_fr = 'Toast focaccia Rich Bake, petit' where id = 'pos-16653' and name_en is null;
update public.products set name_en = 'Dream vanilla 4 g', name_fr = 'Vanille Dream 4 g' where id = 'pos-16663' and name_en is null;
update public.products set name_en = 'Almarai samosas 400 g', name_fr = 'Samoussas Almarai 400 g' where id = 'pos-16672' and name_en is null;
update public.products set name_en = 'Rauch apple-flavoured drink 250 ml', name_fr = 'Boisson au goût pomme Rauch 250 ml' where id = 'pos-16676' and name_en is null;
update public.products set name_en = 'Shaheen spiced coffee, medium, 50 g', name_fr = 'Café épicé Shaheen, moyen, 50 g' where id = 'pos-16677' and name_en is null;
update public.products set name_en = 'Farida degreaser spray', name_fr = 'Dégraissant Farida en spray' where id = 'pos-16679' and name_en is null;
update public.products set name_en = 'Airmatic Farida device refill', name_fr = 'Recharge d''appareil Airmatic Farida' where id = 'pos-16680' and name_en is null;
update public.products set name_en = 'Mini Oreo sandwich', name_fr = 'Sandwich mini Oreo' where id = 'pos-16688' and name_en is null;
update public.products set name_en = 'Illeo Korean sauce 400 g', name_fr = 'Sauce coréenne Illeo 400 g' where id = 'pos-16692' and name_en is null;
update public.products set name_en = 'Helw El Sham liquid vanilla 20 g', name_fr = 'Vanille liquide Helw El Sham 20 g' where id = 'pos-16696' and name_en is null;
update public.products set name_en = 'Bonjourno Breki plain light coffee 40 g', name_fr = 'Café nature clair Bonjourno Breki 40 g' where id = 'pos-16699' and name_en is null;
update public.products set name_en = 'Bonjourno Breki plain light coffee 80 g', name_fr = 'Café nature clair Bonjourno Breki 80 g' where id = 'pos-16700' and name_en is null;
update public.products set name_en = 'Fruity mango sachet 10 g', name_fr = 'Mangue Fruity sachet 10 g' where id = 'pos-16704' and name_en is null;
update public.products set name_en = 'El Rashidi sauce, by weight, sachet', name_fr = 'Sauce El Rashidi, au poids, sachet' where id = 'pos-16706' and name_en is null;
update public.products set name_en = 'El Rashidi sauce, by weight, 300 g', name_fr = 'Sauce El Rashidi, au poids, 300 g' where id = 'pos-16707' and name_en is null;
update public.products set name_en = 'Private maxi super sanitary pads, 18 pads, large', name_fr = 'Serviettes hygiéniques Private maxi super, 18, grande taille' where id = 'pos-16716' and name_en is null;
update public.products set name_en = 'Crash silver loofah, 3 pieces', name_fr = 'Fleur de douche argentée Crash, 3 pièces' where id = 'pos-16718' and name_en is null;
update public.products set name_en = 'White Shark smart loofah 2 in 1', name_fr = 'Fleur de douche intelligente White Shark 2 en 1' where id = 'pos-16719' and name_en is null;
update public.products set name_en = 'Home Genie cling film 20 m', name_fr = 'Film étirable Home Genie 20 m' where id = 'pos-16727' and name_en is null;
update public.products set name_en = 'Royal parsley and celery, 12 bunches', name_fr = 'Persil et céleri Royal, 12 bottes' where id = 'pos-16729' and name_en is null;
update public.products set name_en = 'El Arrab light soy sauce 250 ml', name_fr = 'Sauce soja claire El Arrab 250 ml' where id = 'pos-16734' and name_en is null;
update public.products set name_en = 'Original Twist fizzy drink 250 ml', name_fr = 'Boisson gazeuse Original Twist 250 ml' where id = 'pos-16739' and name_en is null;
update public.products set name_en = 'Schweppes red apple 1 L', name_fr = 'Pomme rouge Schweppes 1 L' where id = 'pos-16750' and name_en is null;
update public.products set name_en = 'El Omara figs, wrapped, 300 g', name_fr = 'Figues El Omara emballées 300 g' where id = 'pos-16753' and name_en is null;
update public.products set name_en = 'Trident chewing gum, box of 60 pieces', name_fr = 'Chewing-gum Trident, boîte de 60' where id = 'pos-16761' and name_en is null;
update public.products set name_en = 'Oman liquorice 200 g', name_fr = 'Réglisse Oman 200 g' where id = 'pos-16770' and name_en is null;
update public.products set name_en = 'Forno margherita pizza, round', name_fr = 'Pizza margherita Forno, ronde' where id = 'pos-16771' and name_en is null;
update public.products set name_en = 'Caesar salami salad', name_fr = 'Salade César au salami' where id = 'pos-16773' and name_en is null;
update public.products set name_en = 'Minis Gold digestive, 8 pieces', name_fr = 'Digestive Minis Gold, 8 pièces' where id = 'pos-16799' and name_en is null;
update public.products set name_en = 'Regina lasagna 500 g', name_fr = 'Lasagnes Regina 500 g' where id = 'pos-16809' and name_en is null;
update public.products set name_en = 'Molped comfort and freshness sanitary pads, 40 pads', name_fr = 'Serviettes hygiéniques Molped confort et fraîcheur, 40' where id = 'pos-16818' and name_en is null;
update public.products set name_en = 'Molped ultra thin, 36 pads', name_fr = 'Molped ultra fines, 36' where id = 'pos-16819' and name_en is null;
update public.products set name_en = 'Domty mozzarella 280 g', name_fr = 'Mozzarella Domty 280 g' where id = 'pos-16823' and name_en is null;
update public.products set name_en = 'Helwany roast beef', name_fr = 'Rosbif Helwany' where id = 'pos-16826' and name_en is null;
update public.products set name_en = 'Add Me mustard 400 g', name_fr = 'Moutarde Add Me 400 g' where id = 'pos-16829' and name_en is null;
update public.products set name_en = 'Juhayna carob 1 L', name_fr = 'Caroube Juhayna 1 L' where id = 'pos-16832' and name_en is null;
