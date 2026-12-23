-- 20270121_product_names_14.sql
--
-- Product names, batch 14: the next 80 rows of «غير مصنف», in id order
-- (pos-17343 through pos-17626).
--
-- Same rules as batches 1 to 13: the Arabic name is never touched, sizes keep
-- their unit, a price inside the source name stays in the price column and out
-- of the generated name, brand names stay as the brand writes them, and French
-- writes decimals with a comma. Every statement is guarded with
-- "and name_en is null", so a hand correction is never overwritten.
--
-- Safe to re-run.

update public.products set name_en = 'El Sanabel El Zahabeya brown toast', name_fr = 'Toast complet El Sanabel El Zahabeya' where id = 'pos-17343' and name_en is null;
update public.products set name_en = 'Royal Friday steak', name_fr = 'Steak Royal Friday' where id = 'pos-17347' and name_en is null;
update public.products set name_en = 'Ben Suleiman plain coffee, light, 250 g', name_fr = 'Café nature Ben Suleiman, clair, 250 g' where id = 'pos-17349' and name_en is null;
update public.products set name_en = 'Ben Suleiman plain coffee, medium, 250 g', name_fr = 'Café nature Ben Suleiman, moyen, 250 g' where id = 'pos-17350' and name_en is null;
update public.products set name_en = 'So Sweet Heba cake, large', name_fr = 'Gâteau Heba So Sweet, grand' where id = 'pos-17352' and name_en is null;
update public.products set name_en = 'Twix Twin 46 g', name_fr = 'Twix Twin 46 g' where id = 'pos-17356' and name_en is null;
update public.products set name_en = 'Rich Bake whole wheat and barley bread, 5 pieces', name_fr = 'Pain blé complet et orge Rich Bake, 5 pièces' where id = 'pos-17360' and name_en is null;
update public.products set name_en = 'Rich Bake whole wheat and oats bread, 5 pieces', name_fr = 'Pain blé complet et avoine Rich Bake, 5 pièces' where id = 'pos-17361' and name_en is null;
update public.products set name_en = 'Isis ginseng, 15 tea bags', name_fr = 'Ginseng Isis, 15 sachets' where id = 'pos-17365' and name_en is null;
update public.products set name_en = 'Isis karak tea, 15 tea bags', name_fr = 'Thé karak Isis, 15 sachets' where id = 'pos-17366' and name_en is null;
update public.products set name_en = 'Isis matcha tea, 15 tea bags', name_fr = 'Thé matcha Isis, 15 sachets' where id = 'pos-17367' and name_en is null;
update public.products set name_en = 'Isis fig and chicory, 20 tea bags', name_fr = 'Figue et chicorée Isis, 20 sachets' where id = 'pos-17368' and name_en is null;
update public.products set name_en = 'Isis plain coffee, light, 200 g', name_fr = 'Café nature Isis, clair, 200 g' where id = 'pos-17369' and name_en is null;
update public.products set name_en = 'Isis apple cinnamon, 20 tea bags', name_fr = 'Cannelle pomme Isis, 20 sachets' where id = 'pos-17370' and name_en is null;
update public.products set name_en = 'Bon Bon bag, 20 pieces, Fun Day lemon and mint', name_fr = 'Sachet Bon Bon, 20 pièces, Fun Day citron menthe' where id = 'pos-17371' and name_en is null;
update public.products set name_en = 'Famos barley drink 300 ml', name_fr = 'Boisson d''orge Famos 300 ml' where id = 'pos-17379' and name_en is null;
update public.products set name_en = 'Molped Fresh thin, 60 pads', name_fr = 'Molped Fresh fines, 60' where id = 'pos-17382' and name_en is null;
update public.products set name_en = 'Molped Fresh natural, 60 pads', name_fr = 'Molped Fresh naturelles, 60' where id = 'pos-17383' and name_en is null;
update public.products set name_en = 'Kirox crawling insect killer 500 ml + flying insect killer, special offer', name_fr = 'Anti-insectes rampants Kirox 500 ml + anti-insectes volants, offre spéciale' where id = 'pos-17386' and name_en is null;
update public.products set name_en = 'Zak Gold spray 25 ml', name_fr = 'Spray Zak Gold 25 ml' where id = 'pos-17392' and name_en is null;
update public.products set name_en = 'Zak Gentle Man spray 175 ml', name_fr = 'Spray Zak Gentle Man 175 ml' where id = 'pos-17394' and name_en is null;
update public.products set name_en = 'Marshmallow Hatlow, large', name_fr = 'Guimauve Hatlow, grande' where id = 'pos-17395' and name_en is null;
update public.products set name_en = 'Tiva corn flakes 20 g, Atam', name_fr = 'Corn flakes Tiva 20 g, Atam' where id = 'pos-17398' and name_en is null;
update public.products set name_en = 'Schweppes peach can 240 ml', name_fr = 'Pêche Schweppes canette 240 ml' where id = 'pos-17401' and name_en is null;
update public.products set name_en = 'Mirinda orange can 355 ml', name_fr = 'Orange Mirinda canette 355 ml' where id = 'pos-17402' and name_en is null;
update public.products set name_en = 'Mr Muscle toilet cleaner 500 ml', name_fr = 'Nettoyant toilettes Mr Muscle 500 ml' where id = 'pos-17405' and name_en is null;
update public.products set name_en = 'Mousa barley drink 275 ml, apple', name_fr = 'Boisson d''orge Mousa 275 ml, pomme' where id = 'pos-17413' and name_en is null;
update public.products set name_en = 'Mousa barley drink 275 ml, red berry', name_fr = 'Boisson d''orge Mousa 275 ml, fruits rouges' where id = 'pos-17414' and name_en is null;
update public.products set name_en = 'Mousa barley drink 275 ml, pomegranate', name_fr = 'Boisson d''orge Mousa 275 ml, grenade' where id = 'pos-17415' and name_en is null;
update public.products set name_en = 'Mousa barley drink 275 ml, peach', name_fr = 'Boisson d''orge Mousa 275 ml, pêche' where id = 'pos-17416' and name_en is null;
update public.products set name_en = 'Mousa barley drink 275 ml, lemon and mint', name_fr = 'Boisson d''orge Mousa 275 ml, citron menthe' where id = 'pos-17417' and name_en is null;
update public.products set name_en = 'Mousa barley drink 275 ml, pineapple', name_fr = 'Boisson d''orge Mousa 275 ml, ananas' where id = 'pos-17418' and name_en is null;
update public.products set name_en = 'Mousa barley drink 275 ml, strawberry', name_fr = 'Boisson d''orge Mousa 275 ml, fraise' where id = 'pos-17419' and name_en is null;
update public.products set name_en = 'Mousa barley drink 275 ml, iced berry', name_fr = 'Boisson d''orge Mousa 275 ml, baies glacées' where id = 'pos-17420' and name_en is null;
update public.products set name_en = 'Dubila basil seed drink 290 ml, orange', name_fr = 'Boisson aux graines de basilic Dubila 290 ml, orange' where id = 'pos-17421' and name_en is null;
update public.products set name_en = 'Ahmad Tea Classic Selection, 20 tea bags', name_fr = 'Sélection classique Ahmad Tea, 20 sachets' where id = 'pos-17432' and name_en is null;
update public.products set name_en = 'Domty fino bread, bran', name_fr = 'Pain fino Domty, son' where id = 'pos-17438' and name_en is null;
update public.products set name_en = 'Helwany luncheon meat 250 g, plain', name_fr = 'Luncheon Helwany 250 g, nature' where id = 'pos-17440' and name_en is null;
update public.products set name_en = 'Care Dr. Clean hand wash 200 ml', name_fr = 'Savon pour les mains Care Dr. Clean 200 ml' where id = 'pos-17441' and name_en is null;
update public.products set name_en = 'Care Dr. Clean hand wash 450 ml', name_fr = 'Savon pour les mains Care Dr. Clean 450 ml' where id = 'pos-17442' and name_en is null;
update public.products set name_en = 'Maxil degreaser 700 ml, spray', name_fr = 'Dégraissant Maxil 700 ml, spray' where id = 'pos-17453' and name_en is null;
update public.products set name_en = 'Diva Ultra Clean hand wash 480 ml', name_fr = 'Savon pour les mains Diva Ultra Clean 480 ml' where id = 'pos-17454' and name_en is null;
update public.products set name_en = 'Maxil degreaser 700 ml, lavender spray', name_fr = 'Dégraissant Maxil 700 ml, spray lavande' where id = 'pos-17455' and name_en is null;
update public.products set name_en = 'Diva Ultra Fresh hand wash 480 ml', name_fr = 'Savon pour les mains Diva Ultra Fresh 480 ml' where id = 'pos-17457' and name_en is null;
update public.products set name_en = 'Helwany Lamma spicy breaded pane 1 kg', name_fr = 'Pané épicé Lamma Helwany 1 kg' where id = 'pos-17462' and name_en is null;
update public.products set name_en = 'El Raheeq El Makhtoum vine leaves 950 g', name_fr = 'Feuilles de vigne El Raheeq El Makhtoum 950 g' where id = 'pos-17464' and name_en is null;
update public.products set name_en = 'El Amir mint, 8 tea bags', name_fr = 'Menthe El Amir, 8 sachets' where id = 'pos-17466' and name_en is null;
update public.products set name_en = 'Domty pate, Istambouli feta', name_fr = 'Pâté Domty, feta Istambouli' where id = 'pos-17470' and name_en is null;
update public.products set name_en = 'Domty pate, smoked romi', name_fr = 'Pâté Domty, romi fumé' where id = 'pos-17477' and name_en is null;
update public.products set name_en = 'Milky natural 200 g', name_fr = 'Milky nature 200 g' where id = 'pos-17487' and name_en is null;
update public.products set name_en = 'Vixelon square frying paper 20 cm', name_fr = 'Papier de friture carré Vixelon 20 cm' where id = 'pos-17488' and name_en is null;
update public.products set name_en = 'Queen food cling film 40 cm x 100 m', name_fr = 'Film étirable alimentaire Queen 40 cm x 100 m' where id = 'pos-17489' and name_en is null;
update public.products set name_en = 'Queen butter paper (wrapping roll) 30 cm x 100 m', name_fr = 'Papier beurre Queen (rouleau d''emballage) 30 cm x 100 m' where id = 'pos-17491' and name_en is null;
update public.products set name_en = 'Doritos hot lemon', name_fr = 'Doritos citron piquant' where id = 'pos-17503' and name_en is null;
update public.products set name_en = 'Doritos smoked barbecue', name_fr = 'Doritos barbecue fumé' where id = 'pos-17504' and name_en is null;
update public.products set name_en = 'Doritos hot', name_fr = 'Doritos piquant' where id = 'pos-17505' and name_en is null;
update public.products set name_en = 'Puffs Cheetos hot', name_fr = 'Puffs Cheetos piquant' where id = 'pos-17510' and name_en is null;
update public.products set name_en = 'Sun Bites tomato', name_fr = 'Sun Bites tomate' where id = 'pos-17511' and name_en is null;
update public.products set name_en = 'Forno Greek mix', name_fr = 'Forno mélange grec' where id = 'pos-17513' and name_en is null;
update public.products set name_en = 'Douche Move hand wash 450 ml', name_fr = 'Savon pour les mains Douche Move 450 ml' where id = 'pos-17521' and name_en is null;
update public.products set name_en = 'Abu Auf protein bar 70 g, cranberry and coconut', name_fr = 'Barre protéinée Abu Auf 70 g, cranberry et coco' where id = 'pos-17537' and name_en is null;
update public.products set name_en = 'Lita lemon and mint 60 ml', name_fr = 'Lita citron menthe 60 ml' where id = 'pos-17539' and name_en is null;
update public.products set name_en = 'Lita ice pops 60 ml, strawberry', name_fr = 'Glaces à l''eau Lita 60 ml, fraise' where id = 'pos-17540' and name_en is null;
update public.products set name_en = 'Squeeze stick 60 ml, lemon and mint', name_fr = 'Stick à presser 60 ml, citron menthe' where id = 'pos-17551' and name_en is null;
update public.products set name_en = 'Squeeze stick 60 ml, berry lemonade', name_fr = 'Stick à presser 60 ml, limonade aux fruits rouges' where id = 'pos-17552' and name_en is null;
update public.products set name_en = 'Friday Mazag lemon and mint', name_fr = 'Mazag Friday citron menthe' where id = 'pos-17568' and name_en is null;
update public.products set name_en = 'El Abd chocolate cookies, 2 pieces', name_fr = 'Cookies chocolat El Abd, 2 pièces' where id = 'pos-17572' and name_en is null;
update public.products set name_en = 'El Karma apricots', name_fr = 'Abricots El Karma' where id = 'pos-17578' and name_en is null;
update public.products set name_en = 'Tiger Excellence chilli ranch', name_fr = 'Chilli ranch Tiger Excellence' where id = 'pos-17588' and name_en is null;
update public.products set name_en = 'Tiger Excellence sweet chilli', name_fr = 'Sweet chilli Tiger Excellence' where id = 'pos-17591' and name_en is null;
update public.products set name_en = 'Tiger Excellence parmesan truffle', name_fr = 'Parmesan truffe Tiger Excellence' where id = 'pos-17592' and name_en is null;
update public.products set name_en = 'Jaguar Prime sweet corn flavour', name_fr = 'Jaguar Prime saveur maïs doux' where id = 'pos-17593' and name_en is null;
update public.products set name_en = 'Balance Protein Puffs 70 g, sweet corn flavour', name_fr = 'Balance Protein Puffs 70 g, saveur maïs doux' where id = 'pos-17599' and name_en is null;
update public.products set name_en = 'Tiger mix cheese', name_fr = 'Tiger fromage mixte' where id = 'pos-17601' and name_en is null;
update public.products set name_en = 'Tiger kebab', name_fr = 'Tiger kebab' where id = 'pos-17605' and name_en is null;
update public.products set name_en = 'Tiger tomato', name_fr = 'Tiger tomate' where id = 'pos-17606' and name_en is null;
update public.products set name_en = 'Tiger chicken ranch', name_fr = 'Tiger chicken ranch' where id = 'pos-17609' and name_en is null;
update public.products set name_en = 'Choco Gen Pop toy gun lollipop', name_fr = 'Sucette pistolet jouet Choco Gen Pop' where id = 'pos-17624' and name_en is null;
update public.products set name_en = 'Zed bubble gum machine toy', name_fr = 'Machine à chewing-gum jouet Zed' where id = 'pos-17625' and name_en is null;
update public.products set name_en = 'Yubi Jamy Cakes 28 g', name_fr = 'Jamy Cakes Yubi 28 g' where id = 'pos-17626' and name_en is null;
