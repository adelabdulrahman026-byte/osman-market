-- 20270119_product_names_12.sql
--
-- Product names, batch 12: the next 80 rows of «غير مصنف», in id order
-- (pos-16834 through pos-17148).
--
-- Same rules as batches 1 to 11: the Arabic name is never touched, sizes keep
-- their unit, a price inside the source name stays in the price column and out
-- of the generated name, brand names stay as the brand writes them, and French
-- writes decimals with a comma. Every statement is guarded with
-- "and name_en is null", so a hand correction is never overwritten.
--
-- Safe to re-run.

update public.products set name_en = 'Cooky whole chicken 1100/1200 g', name_fr = 'Poulet entier Cooky 1100/1200 g' where id = 'pos-16834' and name_en is null;
update public.products set name_en = 'Travio pizza bases 750 g', name_fr = 'Bases à pizza Travio 750 g' where id = 'pos-16839' and name_en is null;
update public.products set name_en = 'Avova hand wash 500 ml', name_fr = 'Savon pour les mains Avova 500 ml' where id = 'pos-16854' and name_en is null;
update public.products set name_en = 'Yashmak hair removal strips 100 g', name_fr = 'Bandes d''épilation Yashmak 100 g' where id = 'pos-16855' and name_en is null;
update public.products set name_en = 'Avova body splash 55 ml, vanilla and coconut', name_fr = 'Body splash Avova 55 ml, vanille et coco' where id = 'pos-16858' and name_en is null;
update public.products set name_en = 'Avova body splash 250 ml, floral', name_fr = 'Body splash Avova 250 ml, floral' where id = 'pos-16859' and name_en is null;
update public.products set name_en = 'Golden natural mozzarella 1 kg', name_fr = 'Mozzarella naturelle Golden 1 kg' where id = 'pos-16871' and name_en is null;
update public.products set name_en = 'Golden semi-natural mozzarella 1 kg', name_fr = 'Mozzarella semi-naturelle Golden 1 kg' where id = 'pos-16872' and name_en is null;
update public.products set name_en = 'Golden natural mozzarella (gold) 1 kg', name_fr = 'Mozzarella naturelle Golden (or) 1 kg' where id = 'pos-16873' and name_en is null;
update public.products set name_en = 'Mirinda orange extra fizz 2.43 L', name_fr = 'Orange extra fizz Mirinda 2,43 L' where id = 'pos-16885' and name_en is null;
update public.products set name_en = 'Cadbury Choco Rolls, 2 pieces', name_fr = 'Choco Rolls Cadbury, 2 pièces' where id = 'pos-16890' and name_en is null;
update public.products set name_en = 'Durra hot sauce 175 g', name_fr = 'Sauce piquante Durra 175 g' where id = 'pos-16891' and name_en is null;
update public.products set name_en = 'Cadbury Twirl 43 g', name_fr = 'Twirl Cadbury 43 g' where id = 'pos-16904' and name_en is null;
update public.products set name_en = 'Milka Ahoy flakes 90 g', name_fr = 'Éclats Ahoy Milka 90 g' where id = 'pos-16905' and name_en is null;
update public.products set name_en = 'Bahy washing powder, regular, 410 g', name_fr = 'Lessive ordinaire Bahy 410 g' where id = 'pos-16909' and name_en is null;
update public.products set name_en = 'Bahy hand-wash powder 310 g', name_fr = 'Lessive à la main Bahy 310 g' where id = 'pos-16913' and name_en is null;
update public.products set name_en = 'Kiri spread 150 g, offer', name_fr = 'Tartinable Kiri 150 g, promo' where id = 'pos-16919' and name_en is null;
update public.products set name_en = 'Rich Bake crispy breadcrumbs 150 g', name_fr = 'Chapelure croustillante Rich Bake 150 g' where id = 'pos-16920' and name_en is null;
update public.products set name_en = 'Kiri 8 pieces, 20% off', name_fr = 'Kiri 8 pièces, -20%' where id = 'pos-16922' and name_en is null;
update public.products set name_en = 'Makkah mango', name_fr = 'Mangue Makkah' where id = 'pos-16940' and name_en is null;
update public.products set name_en = 'Makkah lemon and mint', name_fr = 'Citron menthe Makkah' where id = 'pos-16944' and name_en is null;
update public.products set name_en = 'Forno puff pastry roll, single piece', name_fr = 'Roulé de pâte feuilletée Forno, une pièce' where id = 'pos-16948' and name_en is null;
update public.products set name_en = 'Bonjourno Breki plain coffee, medium, 80 g', name_fr = 'Café nature Bonjourno Breki, moyen, 80 g' where id = 'pos-16959' and name_en is null;
update public.products set name_en = 'So Sweet kunafa, four seasons', name_fr = 'Kunafa So Sweet, quatre saisons' where id = 'pos-16963' and name_en is null;
update public.products set name_en = 'El Shamadan ghost lollipop, yellow', name_fr = 'Sucette fantôme El Shamadan, jaune' where id = 'pos-16969' and name_en is null;
update public.products set name_en = 'Three Chefs cold strips 1 kg', name_fr = 'Aiguillettes froides Three Chefs 1 kg' where id = 'pos-16972' and name_en is null;
update public.products set name_en = 'Ahmad Tea breakfast, 100 tea bags + 28 free', name_fr = 'Thé petit-déjeuner Ahmad Tea, 100 sachets + 28 offerts' where id = 'pos-16975' and name_en is null;
update public.products set name_en = 'Ahmad Tea Earl Grey, 100 tea bags + 28 free', name_fr = 'Thé Earl Grey Ahmad Tea, 100 sachets + 28 offerts' where id = 'pos-16976' and name_en is null;
update public.products set name_en = 'Esbrox multi-use degreaser 1 L', name_fr = 'Dégraissant multi-usage Esbrox 1 L' where id = 'pos-16983' and name_en is null;
update public.products set name_en = 'Helw El Sham vanilla custard 300 g', name_fr = 'Crème pâtissière vanille Helw El Sham 300 g' where id = 'pos-16989' and name_en is null;
update public.products set name_en = '7Up extra fizz', name_fr = '7Up extra fizz' where id = 'pos-16990' and name_en is null;
update public.products set name_en = 'Pepsi can 335 ml, offer', name_fr = 'Pepsi canette 335 ml, promo' where id = 'pos-16991' and name_en is null;
update public.products set name_en = '7Up can 335 ml, offer', name_fr = '7Up canette 335 ml, promo' where id = 'pos-16992' and name_en is null;
update public.products set name_en = 'Sting barley drink 250 ml', name_fr = 'Boisson d''orge Sting 250 ml' where id = 'pos-16994' and name_en is null;
update public.products set name_en = 'Mandolin 50 g', name_fr = 'Mandoline 50 g' where id = 'pos-16999' and name_en is null;
update public.products set name_en = 'X spray 150 ml, premium', name_fr = 'Spray X 150 ml, premium' where id = 'pos-17000' and name_en is null;
update public.products set name_en = 'Isis green tea, 20 tea bags', name_fr = 'Thé vert Isis, 20 sachets' where id = 'pos-17004' and name_en is null;
update public.products set name_en = 'Scotch mint bag', name_fr = 'Sachet de menthe Scotch' where id = 'pos-17006' and name_en is null;
update public.products set name_en = 'El Samman karak tea, Atam', name_fr = 'Thé karak El Samman, Atam' where id = 'pos-17011' and name_en is null;
update public.products set name_en = 'Nescafé Gardien Guatemala 95 g', name_fr = 'Nescafé Gardien Guatemala 95 g' where id = 'pos-17014' and name_en is null;
update public.products set name_en = 'Nescafé Gardien Colombia 95 g', name_fr = 'Nescafé Gardien Colombia 95 g' where id = 'pos-17015' and name_en is null;
update public.products set name_en = 'Red Bull Zero energy drink 250 ml', name_fr = 'Boisson énergisante Red Bull Zero 250 ml' where id = 'pos-17022' and name_en is null;
update public.products set name_en = 'Gold Alex vine leaves jar 900 g', name_fr = 'Feuilles de vigne Gold Alex en bocal 900 g' where id = 'pos-17023' and name_en is null;
update public.products set name_en = 'Theo sweet corn 400 g', name_fr = 'Maïs doux Theo 400 g' where id = 'pos-17024' and name_en is null;
update public.products set name_en = 'Lurpak butter 100 g', name_fr = 'Beurre Lurpak 100 g' where id = 'pos-17027' and name_en is null;
update public.products set name_en = 'Palette hair colour 4/60, medium glossy brown', name_fr = 'Coloration Palette 4/60, brun brillant moyen' where id = 'pos-17030' and name_en is null;
update public.products set name_en = 'Palette hair colour 5/0, light brown', name_fr = 'Coloration Palette 5/0, brun clair' where id = 'pos-17031' and name_en is null;
update public.products set name_en = 'Palette hair colour 9/0, very light blonde', name_fr = 'Coloration Palette 9/0, blond très clair' where id = 'pos-17033' and name_en is null;
update public.products set name_en = 'Palette hair colour 8/1, ash light blonde', name_fr = 'Coloration Palette 8/1, blond clair cendré' where id = 'pos-17034' and name_en is null;
update public.products set name_en = 'Palette hair colour 1/0, black', name_fr = 'Coloration Palette 1/0, noir' where id = 'pos-17035' and name_en is null;
update public.products set name_en = 'Opal hand wash refill 500 ml', name_fr = 'Recharge savon pour les mains Opal 500 ml' where id = 'pos-17036' and name_en is null;
update public.products set name_en = 'Metal nail file with plastic handle', name_fr = 'Lime à ongles en métal avec manche en plastique' where id = 'pos-17040' and name_en is null;
update public.products set name_en = 'El Sunbula kunafa 400 g', name_fr = 'Kunafa El Sunbula 400 g' where id = 'pos-17041' and name_en is null;
update public.products set name_en = 'My Way Power degreaser 480 g', name_fr = 'Dégraissant Power My Way 480 g' where id = 'pos-17048' and name_en is null;
update public.products set name_en = 'Plastic cotton buds, 200 sticks', name_fr = 'Coton-tiges en plastique, 200' where id = 'pos-17049' and name_en is null;
update public.products set name_en = 'Pepsi Diet can 355 ml, offer', name_fr = 'Pepsi Diet canette 355 ml, promo' where id = 'pos-17051' and name_en is null;
update public.products set name_en = 'Chupa Tennis chewing gum, 4 pieces', name_fr = 'Chewing-gum Chupa Tennis, 4 pièces' where id = 'pos-17054' and name_en is null;
update public.products set name_en = 'Candy Joy cracker toy 16 g', name_fr = 'Cracker jouet Candy Joy 16 g' where id = 'pos-17056' and name_en is null;
update public.products set name_en = 'Fashion chain candy 25 g', name_fr = 'Bonbon chaîne Fashion 25 g' where id = 'pos-17057' and name_en is null;
update public.products set name_en = 'Atam assorted crunchy', name_fr = 'Assortiment croustillant Atam' where id = 'pos-17065' and name_en is null;
update public.products set name_en = 'Large toy train with sound and light', name_fr = 'Grand train jouet avec son et lumière' where id = 'pos-17068' and name_en is null;
update public.products set name_en = 'Small toy train', name_fr = 'Petit train jouet' where id = 'pos-17069' and name_en is null;
update public.products set name_en = 'Transforming racing car toy', name_fr = 'Voiture de course transformable jouet' where id = 'pos-17070' and name_en is null;
update public.products set name_en = 'Baby car toy', name_fr = 'Voiture bébé jouet' where id = 'pos-17071' and name_en is null;
update public.products set name_en = 'Toy football boot and ball', name_fr = 'Chaussure de foot et ballon jouets' where id = 'pos-17072' and name_en is null;
update public.products set name_en = 'Labubu tin car toy', name_fr = 'Voiture Labubu en boîte jouet' where id = 'pos-17073' and name_en is null;
update public.products set name_en = 'Shish skewers', name_fr = 'Piques à brochettes' where id = 'pos-17074' and name_en is null;
update public.products set name_en = 'Avengers toy car', name_fr = 'Voiture jouet Avengers' where id = 'pos-17075' and name_en is null;
update public.products set name_en = 'Avengers Mario toy car', name_fr = 'Voiture jouet Avengers Mario' where id = 'pos-17077' and name_en is null;
update public.products set name_en = 'Kellogg''s spicy vegetable snacks 110 g', name_fr = 'Snacks légumes épicés Kellogg''s 110 g' where id = 'pos-17088' and name_en is null;
update public.products set name_en = 'Kellogg''s fried noodles 85 g', name_fr = 'Nouilles frites Kellogg''s 85 g' where id = 'pos-17090' and name_en is null;
update public.products set name_en = 'Odo toilet spray 100 ml, amber and vanilla', name_fr = 'Spray toilettes Odo 100 ml, ambre et vanille' where id = 'pos-17095' and name_en is null;
update public.products set name_en = 'Shoman vine leaves jar 1 kg', name_fr = 'Feuilles de vigne Shoman en bocal 1 kg' where id = 'pos-17096' and name_en is null;
update public.products set name_en = 'Listerine Tartar Control 250 ml, 25% off', name_fr = 'Listerine Tartar Control 250 ml, -25%' where id = 'pos-17118' and name_en is null;
update public.products set name_en = 'Super Dulce', name_fr = 'Super Dulce' where id = 'pos-17120' and name_en is null;
update public.products set name_en = 'Domty sesame kaiser bread, 4 pieces', name_fr = 'Pain kaiser au sésame Domty, 4 pièces' where id = 'pos-17122' and name_en is null;
update public.products set name_en = 'Ahmad Tea green tea, 100 tea bags + 28 free', name_fr = 'Thé vert Ahmad Tea, 100 sachets + 28 offerts' where id = 'pos-17134' and name_en is null;
update public.products set name_en = 'Molped sanitary pads, 16 pads, extra long', name_fr = 'Serviettes hygiéniques Molped, 16, très longues' where id = 'pos-17135' and name_en is null;
update public.products set name_en = 'McVitie''s Joy coconut parfait, 6 pieces', name_fr = 'Parfait coco McVitie''s Joy, 6 pièces' where id = 'pos-17145' and name_en is null;
update public.products set name_en = 'Isis ginger, 20 tea bags', name_fr = 'Gingembre Isis, 20 sachets' where id = 'pos-17148' and name_en is null;
