-- 20270127_product_names_20.sql
--
-- Product names, batch 20: the next 80 rows of «غير مصنف», in id order
-- (pos-18847 through pos-19221).
--
-- Same rules as batches 1 to 19: the Arabic name is never touched, sizes keep
-- their unit, a price inside the source name stays in the price column and out
-- of the generated name, brand names stay as the brand writes them, and French
-- writes decimals with a comma. Every statement is guarded with
-- "and name_en is null", so a hand correction is never overwritten.
--
-- Safe to re-run.

update public.products set name_en = 'Nivea spray 150 ml, Deep Dark Wood', name_fr = 'Spray Nivea 150 ml, Deep Dark Wood' where id = 'pos-18847' and name_en is null;
update public.products set name_en = 'Nivea spray 150 ml, women Derma Control', name_fr = 'Spray Nivea 150 ml, femme Derma Control' where id = 'pos-18848' and name_en is null;
update public.products set name_en = 'Nivea spray 150 ml, women Natural Radiance', name_fr = 'Spray Nivea 150 ml, femme Natural Radiance' where id = 'pos-18851' and name_en is null;
update public.products set name_en = 'Eva Foot menthol foot powder 50 g', name_fr = 'Poudre pour les pieds Eva Foot menthol 50 g' where id = 'pos-18866' and name_en is null;
update public.products set name_en = 'Mink hair wax, coconut, 125 ml', name_fr = 'Cire coiffante Mink, coco, 125 ml' where id = 'pos-18867' and name_en is null;
update public.products set name_en = 'Mood Tahiti hand wash 500 ml', name_fr = 'Savon pour les mains Mood Tahiti 500 ml' where id = 'pos-18871' and name_en is null;
update public.products set name_en = 'Mood Cairo hand wash 500 ml', name_fr = 'Savon pour les mains Mood Cairo 500 ml' where id = 'pos-18873' and name_en is null;
update public.products set name_en = 'Mood Latino hand wash 500 ml', name_fr = 'Savon pour les mains Mood Latino 500 ml' where id = 'pos-18874' and name_en is null;
update public.products set name_en = 'Candy Love spray 150 ml, women', name_fr = 'Spray Candy Love 150 ml, femme' where id = 'pos-18890' and name_en is null;
update public.products set name_en = 'Candy Romantic spray 150 ml, women', name_fr = 'Spray Candy Romantic 150 ml, femme' where id = 'pos-18891' and name_en is null;
update public.products set name_en = 'Candy Sport spray 150 ml, men', name_fr = 'Spray Candy Sport 150 ml, homme' where id = 'pos-18892' and name_en is null;
update public.products set name_en = 'Candy Sexy spray 150 ml, women', name_fr = 'Spray Candy Sexy 150 ml, femme' where id = 'pos-18894' and name_en is null;
update public.products set name_en = 'Candy Fancy Girl spray 150 ml, women', name_fr = 'Spray Candy Fancy Girl 150 ml, femme' where id = 'pos-18895' and name_en is null;
update public.products set name_en = 'First bin bags 1 kg', name_fr = 'Sacs poubelle First 1 kg' where id = 'pos-18896' and name_en is null;
update public.products set name_en = 'First bin bags, half kilo', name_fr = 'Sacs poubelle First, un demi-kilo' where id = 'pos-18897' and name_en is null;
update public.products set name_en = 'Candy Cool spray 150 ml, men', name_fr = 'Spray Candy Cool 150 ml, homme' where id = 'pos-18898' and name_en is null;
update public.products set name_en = 'Candy King spray 150 ml, men', name_fr = 'Spray Candy King 150 ml, homme' where id = 'pos-18899' and name_en is null;
update public.products set name_en = 'Candy Night spray 150 ml, women', name_fr = 'Spray Candy Night 150 ml, femme' where id = 'pos-18900' and name_en is null;
update public.products set name_en = 'Ninja Fenik 500 ml', name_fr = 'Ninja Fenik 500 ml' where id = 'pos-18901' and name_en is null;
update public.products set name_en = 'Crystal tape, 60 rolls', name_fr = 'Ruban adhésif Crystal, 60 rouleaux' where id = 'pos-18902' and name_en is null;
update public.products set name_en = 'Crystal tape, 100 rolls', name_fr = 'Ruban adhésif Crystal, 100 rouleaux' where id = 'pos-18903' and name_en is null;
update public.products set name_en = 'Mawsim assorted sweets', name_fr = 'Pâtisseries assorties Mawsim' where id = 'pos-18909' and name_en is null;
update public.products set name_en = 'Pepsi Diet El Hadaba glass bottle 300 ml', name_fr = 'Pepsi Diet El Hadaba bouteille en verre 300 ml' where id = 'pos-18944' and name_en is null;
update public.products set name_en = 'Sofy Ultra with musk, 14 pads', name_fr = 'Sofy Ultra au musc, 14' where id = 'pos-18945' and name_en is null;
update public.products set name_en = 'Sofy maxi thick with musk, 7 pads', name_fr = 'Sofy maxi épaisses au musc, 7' where id = 'pos-18946' and name_en is null;
update public.products set name_en = 'Lador degreaser, oud', name_fr = 'Dégraissant Lador, oud' where id = 'pos-18954' and name_en is null;
update public.products set name_en = 'Sella sandwich bags, 70 bags, 20x35', name_fr = 'Sachets sandwich Sella, 70, 20x35' where id = 'pos-18955' and name_en is null;
update public.products set name_en = 'Sella fridge bags 25x40', name_fr = 'Sachets congélation Sella 25x40' where id = 'pos-18956' and name_en is null;
update public.products set name_en = 'Flamenco Mix Grill', name_fr = 'Flamenco Mix Grill' where id = 'pos-18957' and name_en is null;
update public.products set name_en = 'El Nahar crab sticks 250 g', name_fr = 'Bâtonnets de crabe El Nahar 250 g' where id = 'pos-19013' and name_en is null;
update public.products set name_en = 'Milky mozzarella 200 g', name_fr = 'Mozzarella Milky 200 g' where id = 'pos-19014' and name_en is null;
update public.products set name_en = 'Milky natural mozzarella, half kilo', name_fr = 'Mozzarella naturelle Milky, un demi-kilo' where id = 'pos-19015' and name_en is null;
update public.products set name_en = 'El Asdekaa natural mozzarella 300 g', name_fr = 'Mozzarella naturelle El Asdekaa 300 g' where id = 'pos-19016' and name_en is null;
update public.products set name_en = 'El Doha cloves, whole, 40 g', name_fr = 'Clous de girofle entiers El Doha 40 g' where id = 'pos-19032' and name_en is null;
update public.products set name_en = 'Kay oats with strawberry 300 g', name_fr = 'Avoine Kay à la fraise 300 g' where id = 'pos-19035' and name_en is null;
update public.products set name_en = 'Kay oats with apple 300 g', name_fr = 'Avoine Kay à la pomme 300 g' where id = 'pos-19036' and name_en is null;
update public.products set name_en = 'Kay oats with chocolate 300 g', name_fr = 'Avoine Kay au chocolat 300 g' where id = 'pos-19037' and name_en is null;
update public.products set name_en = 'Schweppes lemon and mint 320 ml', name_fr = 'Citron menthe Schweppes 320 ml' where id = 'pos-19043' and name_en is null;
update public.products set name_en = 'Molped family sanitary pads, 40 pads, extra long', name_fr = 'Serviettes hygiéniques Molped familiales, 40, très longues' where id = 'pos-19044' and name_en is null;
update public.products set name_en = 'Aya El Saidi triangles, 16 pieces', name_fr = 'Triangles Aya El Saidi, 16 pièces' where id = 'pos-19048' and name_en is null;
update public.products set name_en = 'Avova hand wash 500 ml', name_fr = 'Savon pour les mains Avova 500 ml' where id = 'pos-19073' and name_en is null;
update public.products set name_en = 'Dove lotus flower hand wash 500 ml', name_fr = 'Savon pour les mains Dove fleur de lotus 500 ml' where id = 'pos-19083' and name_en is null;
update public.products set name_en = 'Dove lotus flower hand wash 500 ml, save 12 EGP', name_fr = 'Savon pour les mains Dove fleur de lotus 500 ml, 12 EGP d''économie' where id = 'pos-19084' and name_en is null;
update public.products set name_en = 'Dove avocado flower hand wash 500 ml', name_fr = 'Savon pour les mains Dove fleur d''avocat 500 ml' where id = 'pos-19085' and name_en is null;
update public.products set name_en = 'Diva hand wash 480 ml, candy scent', name_fr = 'Savon pour les mains Diva 480 ml, parfum bonbon' where id = 'pos-19094' and name_en is null;
update public.products set name_en = 'Diva hand wash 480 ml, chewing gum scent', name_fr = 'Savon pour les mains Diva 480 ml, parfum chewing-gum' where id = 'pos-19095' and name_en is null;
update public.products set name_en = 'Diva Ultra Relax hand wash 500 ml', name_fr = 'Savon pour les mains Diva Ultra Relax 500 ml' where id = 'pos-19096' and name_en is null;
update public.products set name_en = 'Diva Ultra Nature hand wash 500 ml', name_fr = 'Savon pour les mains Diva Ultra Nature 500 ml' where id = 'pos-19098' and name_en is null;
update public.products set name_en = 'Diva Ultra Guard hand wash 500 ml', name_fr = 'Savon pour les mains Diva Ultra Guard 500 ml' where id = 'pos-19099' and name_en is null;
update public.products set name_en = 'Rose Queen hand soap 500 ml', name_fr = 'Savon pour les mains Rose Queen 500 ml' where id = 'pos-19100' and name_en is null;
update public.products set name_en = 'Rose Queen hand soap 500 ml', name_fr = 'Savon pour les mains Rose Queen 500 ml' where id = 'pos-19101' and name_en is null;
update public.products set name_en = 'Citrus Move hand wash 500 ml', name_fr = 'Savon pour les mains Citrus Move 500 ml' where id = 'pos-19102' and name_en is null;
update public.products set name_en = 'Citrus hand wash 500 ml', name_fr = 'Savon pour les mains agrumes 500 ml' where id = 'pos-19103' and name_en is null;
update public.products set name_en = 'Blue citrus hand wash 500 ml', name_fr = 'Savon pour les mains agrumes bleu 500 ml' where id = 'pos-19104' and name_en is null;
update public.products set name_en = 'Farida hand wash 520 ml, berry', name_fr = 'Savon pour les mains Farida 520 ml, fruits rouges' where id = 'pos-19119' and name_en is null;
update public.products set name_en = 'Farida hand wash 520 ml, green valley', name_fr = 'Savon pour les mains Farida 520 ml, vallée verte' where id = 'pos-19120' and name_en is null;
update public.products set name_en = 'Farida hand wash 520 ml, coconut', name_fr = 'Savon pour les mains Farida 520 ml, coco' where id = 'pos-19121' and name_en is null;
update public.products set name_en = 'Coleslaw salad', name_fr = 'Salade coleslaw' where id = 'pos-19127' and name_en is null;
update public.products set name_en = 'Timys Honey Pops 25 g', name_fr = 'Honey Pops Timys 25 g' where id = 'pos-19139' and name_en is null;
update public.products set name_en = 'Durra ketchup and mustard offer 410 g', name_fr = 'Offre ketchup et moutarde Durra 410 g' where id = 'pos-19142' and name_en is null;
update public.products set name_en = 'Lux hand wash 500 ml, velvet jasmine', name_fr = 'Savon pour les mains Lux 500 ml, jasmin velouté' where id = 'pos-19155' and name_en is null;
update public.products set name_en = 'Lux hand wash 500 ml, rose purity', name_fr = 'Savon pour les mains Lux 500 ml, pureté de rose' where id = 'pos-19157' and name_en is null;
update public.products set name_en = 'Lux hand wash 500 ml, orchid flower magic', name_fr = 'Savon pour les mains Lux 500 ml, magie fleur d''orchidée' where id = 'pos-19158' and name_en is null;
update public.products set name_en = 'Lux velvet jasmine hand wash 500 ml, 15% off', name_fr = 'Savon pour les mains Lux jasmin velouté 500 ml, -15%' where id = 'pos-19159' and name_en is null;
update public.products set name_en = 'Lux orchid flower magic hand wash 500 ml, 15% off', name_fr = 'Savon pour les mains Lux magie fleur d''orchidée 500 ml, -15%' where id = 'pos-19160' and name_en is null;
update public.products set name_en = 'Lux soft rose hand wash 500 ml', name_fr = 'Savon pour les mains Lux rose douce 500 ml' where id = 'pos-19161' and name_en is null;
update public.products set name_en = 'Lux jasmine hand wash 500 ml', name_fr = 'Savon pour les mains Lux jasmin 500 ml' where id = 'pos-19162' and name_en is null;
update public.products set name_en = 'Lux mint purity hand wash 500 ml', name_fr = 'Savon pour les mains Lux pureté de menthe 500 ml' where id = 'pos-19163' and name_en is null;
update public.products set name_en = 'Lux mint purity hand wash 500 ml, 15% off', name_fr = 'Savon pour les mains Lux pureté de menthe 500 ml, -15%' where id = 'pos-19164' and name_en is null;
update public.products set name_en = 'Lux soft rose hand wash 500 ml, 15% off', name_fr = 'Savon pour les mains Lux rose douce 500 ml, -15%' where id = 'pos-19165' and name_en is null;
update public.products set name_en = '7Up mojito 355 ml', name_fr = 'Mojito 7Up 355 ml' where id = 'pos-19186' and name_en is null;
update public.products set name_en = 'Dove spray 150 ml, even skin tone', name_fr = 'Spray Dove 150 ml, teint uniforme' where id = 'pos-19188' and name_en is null;
update public.products set name_en = 'Helwany Lamma strips 1 kg, spicy', name_fr = 'Aiguillettes Lamma Helwany 1 kg, épicées' where id = 'pos-19194' and name_en is null;
update public.products set name_en = 'Sella bin bag roll 60x70 cm, 1 kg', name_fr = 'Rouleau de sacs poubelle Sella 60x70 cm, 1 kg' where id = 'pos-19201' and name_en is null;
update public.products set name_en = 'Sella bin bag roll 70x90 cm, 1 kg', name_fr = 'Rouleau de sacs poubelle Sella 70x90 cm, 1 kg' where id = 'pos-19202' and name_en is null;
update public.products set name_en = 'Shaheen espresso classic', name_fr = 'Espresso classique Shaheen' where id = 'pos-19204' and name_en is null;
update public.products set name_en = 'Avova body splash 55 ml, passion fruit', name_fr = 'Body splash Avova 55 ml, fruit de la passion' where id = 'pos-19218' and name_en is null;
update public.products set name_en = 'Avova body splash 55 ml, cherry blossom', name_fr = 'Body splash Avova 55 ml, fleur de cerisier' where id = 'pos-19219' and name_en is null;
update public.products set name_en = 'Avova body splash 55 ml, floral', name_fr = 'Body splash Avova 55 ml, floral' where id = 'pos-19220' and name_en is null;
update public.products set name_en = 'Lovely royal oud mokhamaria 50 g', name_fr = 'Mokhamaria oud royal Lovely 50 g' where id = 'pos-19221' and name_en is null;
