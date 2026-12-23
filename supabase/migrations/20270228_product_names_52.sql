-- 20270228_product_names_52.sql
--
-- Product names, batch 52: the first 80 unnamed rows of «البان», in id order.
-- The department is read as coalesce(category_override, category_id).
--
-- Same rules as batches 1 to 51. لبن is milk, لبنة is labneh, لبن بودرة and
-- حليب مجفف are milk powder, حليب مكثف condensed milk, حليب مبخر evaporated
-- milk, and مشروب لبن جوز هند a coconut milk drink. Sizes are written in the
-- unit the till uses, in litres or ml.
-- Every statement is guarded with "and name_en is null".
--
-- Safe to re-run.

update public.products set name_en = 'Juhayna lactose-free skimmed milk 1 L', name_fr = 'Lait écrémé sans lactose Juhayna 1 L' where id = 'pos-10471' and name_en is null;
update public.products set name_en = 'Dina Farms labneh 250 g', name_fr = 'Labneh Dina Farms 250 g' where id = 'pos-10513' and name_en is null;
update public.products set name_en = 'Theo coconut milk drink strawberry flavour', name_fr = 'Boisson lait de coco Theo saveur fraise' where id = 'pos-11731' and name_en is null;
update public.products set name_en = 'Almarai Treats milk and banana 200 ml', name_fr = 'Lait et banane Treats Almarai 200 ml' where id = 'pos-11793' and name_en is null;
update public.products set name_en = 'Nido milk powder 100 g', name_fr = 'Lait en poudre Nido 100 g' where id = 'pos-12383' and name_en is null;
update public.products set name_en = 'Obour Land full-fat milk 1 L', name_fr = 'Lait entier Obour Land 1 L' where id = 'pos-12475' and name_en is null;
update public.products set name_en = 'Miro milk powder 400 g', name_fr = 'Lait en poudre Miro 400 g' where id = 'pos-12856' and name_en is null;
update public.products set name_en = 'Lamar full-fat milk 1 L', name_fr = 'Lait entier Lamar 1 L' where id = 'pos-1293' and name_en is null;
update public.products set name_en = 'Lamar skimmed milk 1 L', name_fr = 'Lait écrémé Lamar 1 L' where id = 'pos-1294' and name_en is null;
update public.products set name_en = 'Lamar semi-skimmed milk 1 L', name_fr = 'Lait demi-écrémé Lamar 1 L' where id = 'pos-1295' and name_en is null;
update public.products set name_en = 'Lamar chocolate milk 200 ml', name_fr = 'Lait au chocolat Lamar 200 ml' where id = 'pos-1298' and name_en is null;
update public.products set name_en = 'Nido milk powder 225 g', name_fr = 'Lait en poudre Nido 225 g' where id = 'pos-13406' and name_en is null;
update public.products set name_en = 'Chocolate milk with hazelnut cream and cocoa', name_fr = 'Lait chocolaté crème de noisette et cacao' where id = 'pos-14406' and name_en is null;
update public.products set name_en = 'Domty milk toast', name_fr = 'Toast au lait Domty' where id = 'pos-14567' and name_en is null;
update public.products set name_en = 'Juhayna labneh 250 g', name_fr = 'Labneh Juhayna 250 g' where id = 'pos-14683' and name_en is null;
update public.products set name_en = 'Juhayna labneh 500 g', name_fr = 'Labneh Juhayna 500 g' where id = 'pos-14703' and name_en is null;
update public.products set name_en = 'Lamar almond milk 1 L', name_fr = 'Lait d''amande Lamar 1 L' where id = 'pos-14790' and name_en is null;
update public.products set name_en = 'Lamar coconut milk 1 L', name_fr = 'Lait de coco Lamar 1 L' where id = 'pos-14791' and name_en is null;
update public.products set name_en = 'Lamar lactose-free full-fat milk 1 L', name_fr = 'Lait entier sans lactose Lamar 1 L' where id = 'pos-14793' and name_en is null;
update public.products set name_en = 'Lamar lactose-free skimmed milk 1 L', name_fr = 'Lait écrémé sans lactose Lamar 1 L' where id = 'pos-14794' and name_en is null;
update public.products set name_en = 'Abu Auf protein bar hazelnut 40 g', name_fr = 'Barre protéinée Abu Auf noisette 40 g' where id = 'pos-14904' and name_en is null;
update public.products set name_en = 'Almarai Barista full-fat milk 1 L', name_fr = 'Lait entier Barista Almarai 1 L' where id = 'pos-15348' and name_en is null;
update public.products set name_en = 'Chokies 8 pieces chocolate milk', name_fr = 'Chokies 8 pièces lait chocolaté' where id = 'pos-15742' and name_en is null;
update public.products set name_en = 'McVitie''s Joy hazelnut fudge 6 pieces', name_fr = 'Fudge noisette McVitie''s Joy 6 pièces' where id = 'pos-15836' and name_en is null;
update public.products set name_en = 'Almarai full-fat milk 1 L carton, new design', name_fr = 'Lait entier Almarai 1 L carton, nouveau design' where id = 'pos-15978' and name_en is null;
update public.products set name_en = 'Nido milk powder 500 g', name_fr = 'Lait en poudre Nido 500 g' where id = 'pos-16056' and name_en is null;
update public.products set name_en = 'Sanabel Diet labneh', name_fr = 'Labneh Sanabel Diet' where id = 'pos-16059' and name_en is null;
update public.products set name_en = 'Almarai condensed milk 397 g', name_fr = 'Lait concentré Almarai 397 g' where id = 'pos-16104' and name_en is null;
update public.products set name_en = 'Juhayna zero-fat milk 1 L', name_fr = 'Lait zéro matière grasse Juhayna 1 L' where id = 'pos-16405' and name_en is null;
update public.products set name_en = 'Egyptian labneh', name_fr = 'Labneh égyptien' where id = 'pos-16421' and name_en is null;
update public.products set name_en = 'Chokies 2 pieces 40 g chocolate milk', name_fr = 'Chokies 2 pièces 40 g lait chocolaté' where id = 'pos-16428' and name_en is null;
update public.products set name_en = 'El Karma Lebanese apple', name_fr = 'Pomme libanaise El Karma' where id = 'pos-16477' and name_en is null;
update public.products set name_en = 'Almarai labneh 250 g', name_fr = 'Labneh Almarai 250 g' where id = 'pos-16554' and name_en is null;
update public.products set name_en = 'Miro full-fat milk powder 700 g', name_fr = 'Lait en poudre entier Miro 700 g' where id = 'pos-16654' and name_en is null;
update public.products set name_en = 'Miro full-fat milk powder 250 g', name_fr = 'Lait en poudre entier Miro 250 g' where id = 'pos-16655' and name_en is null;
update public.products set name_en = 'Miro full-fat milk powder 100 g', name_fr = 'Lait en poudre entier Miro 100 g' where id = 'pos-16656' and name_en is null;
update public.products set name_en = 'Miro full-fat milk powder 15 g sachet', name_fr = 'Lait en poudre entier Miro sachet 15 g' where id = 'pos-16657' and name_en is null;
update public.products set name_en = 'Miro skimmed milk powder 250 g', name_fr = 'Lait en poudre écrémé Miro 250 g' where id = 'pos-16658' and name_en is null;
update public.products set name_en = 'Cookies with Lotus milk spread', name_fr = 'Cookies au lait Lotus' where id = 'pos-16675' and name_en is null;
update public.products set name_en = 'Pistachio spread with milk 180 g', name_fr = 'Pâte de pistache au lait 180 g' where id = 'pos-16756' and name_en is null;
update public.products set name_en = 'Kiri zaatar labneh 300 g', name_fr = 'Labneh zaatar Kiri 300 g' where id = 'pos-16917' and name_en is null;
update public.products set name_en = 'Camina milk', name_fr = 'Lait Camina' where id = 'pos-16996' and name_en is null;
update public.products set name_en = 'Kiri Turkish labneh 150 g', name_fr = 'Labneh turc Kiri 150 g' where id = 'pos-17084' and name_en is null;
update public.products set name_en = 'Kiri Turkish labneh 300 g', name_fr = 'Labneh turc Kiri 300 g' where id = 'pos-17085' and name_en is null;
update public.products set name_en = 'Bony full-fat condensed milk 395 g', name_fr = 'Lait concentré entier Bony 395 g' where id = 'pos-17094' and name_en is null;
update public.products set name_en = 'Juhayna labneh 500 g sun-dried tomato and basil', name_fr = 'Labneh Juhayna 500 g tomate séchée et basilic' where id = 'pos-17239' and name_en is null;
update public.products set name_en = 'Juhayna labneh 500 g olive and thyme', name_fr = 'Labneh Juhayna 500 g olive et thym' where id = 'pos-17240' and name_en is null;
update public.products set name_en = 'Juhayna labneh 250 g Kalamata olive and thyme', name_fr = 'Labneh Juhayna 250 g olive Kalamata et thym' where id = 'pos-17241' and name_en is null;
update public.products set name_en = 'Juhayna labneh 250 g sun-dried tomato and basil', name_fr = 'Labneh Juhayna 250 g tomate séchée et basilic' where id = 'pos-17242' and name_en is null;
update public.products set name_en = 'Almarai full-fat lactose-free milk 1 L', name_fr = 'Lait entier sans lactose Almarai 1 L' where id = 'pos-17273' and name_en is null;
update public.products set name_en = 'Juhayna lactose-free milk 3% fat', name_fr = 'Lait sans lactose Juhayna 3 % de matière grasse' where id = 'pos-17278' and name_en is null;
update public.products set name_en = 'Labenita milk 450 ml', name_fr = 'Lait Labenita 450 ml' where id = 'pos-17358' and name_en is null;
update public.products set name_en = 'Labenita sterilised full-fat milk 1 L', name_fr = 'Lait entier stérilisé Labenita 1 L' where id = 'pos-17373' and name_en is null;
update public.products set name_en = 'Theo coconut milk drink chocolate 290 ml', name_fr = 'Boisson lait de coco Theo chocolat 290 ml' where id = 'pos-17407' and name_en is null;
update public.products set name_en = 'Theo coconut milk drink mango 290 ml', name_fr = 'Boisson lait de coco Theo mangue 290 ml' where id = 'pos-17408' and name_en is null;
update public.products set name_en = 'Theo coconut milk drink pistachio 290 ml', name_fr = 'Boisson lait de coco Theo pistache 290 ml' where id = 'pos-17409' and name_en is null;
update public.products set name_en = 'Theo coconut milk drink white peach 290 ml', name_fr = 'Boisson lait de coco Theo pêche blanche 290 ml' where id = 'pos-17410' and name_en is null;
update public.products set name_en = 'Theo coconut milk drink cantaloupe 290 ml', name_fr = 'Boisson lait de coco Theo melon cantaloup 290 ml' where id = 'pos-17411' and name_en is null;
update public.products set name_en = 'Theo coconut milk drink plain 290 ml', name_fr = 'Boisson lait de coco Theo nature 290 ml' where id = 'pos-17412' and name_en is null;
update public.products set name_en = 'Stroop waffle with milk and honey 30 g', name_fr = 'Gaufre stroop au lait et miel 30 g' where id = 'pos-17798' and name_en is null;
update public.products set name_en = 'Freska block, 1 piece, hazelnut', name_fr = 'Bloc Freska, 1 pièce, noisette' where id = 'pos-17800' and name_en is null;
update public.products set name_en = 'Theo coconut milk drink with coconut pieces 290 ml', name_fr = 'Boisson lait de coco Theo avec morceaux de coco 290 ml' where id = 'pos-17847' and name_en is null;
update public.products set name_en = 'Avanti full-fat milk powder 300 g', name_fr = 'Lait en poudre entier Avanti 300 g' where id = 'pos-17876' and name_en is null;
update public.products set name_en = 'Nido milk powder 25 g', name_fr = 'Lait en poudre Nido 25 g' where id = 'pos-17911' and name_en is null;
update public.products set name_en = 'Lamar skimmed milk 200 ml', name_fr = 'Lait écrémé Lamar 200 ml' where id = 'pos-18090' and name_en is null;
update public.products set name_en = 'Chokies 2 pieces 40 g vanilla milk', name_fr = 'Chokies 2 pièces 40 g lait vanille' where id = 'pos-18296' and name_en is null;
update public.products set name_en = 'Chokies 8 pieces vanilla milk', name_fr = 'Chokies 8 pièces lait vanille' where id = 'pos-18416' and name_en is null;
update public.products set name_en = 'Abu Qaws evaporated milk 160 g', name_fr = 'Lait évaporé Abu Qaws 160 g' where id = 'pos-18487' and name_en is null;
update public.products set name_en = 'Kiri zaatar labneh 150 g', name_fr = 'Labneh zaatar Kiri 150 g' where id = 'pos-18692' and name_en is null;
update public.products set name_en = 'Juhayna full-fat milk 1 L', name_fr = 'Lait entier Juhayna 1 L' where id = 'pos-1873' and name_en is null;
update public.products set name_en = 'Juhayna full-fat milk 1.5 L', name_fr = 'Lait entier Juhayna 1,5 L' where id = 'pos-1874' and name_en is null;
update public.products set name_en = 'Juhayna skimmed milk 1 L', name_fr = 'Lait écrémé Juhayna 1 L' where id = 'pos-1875' and name_en is null;
update public.products set name_en = 'Dango strawberry milk 190 g', name_fr = 'Lait fraise Dango 190 g' where id = 'pos-18949' and name_en is null;
update public.products set name_en = 'Rizi Light coconut milk 400 g', name_fr = 'Lait de coco Rizi Light 400 g' where id = 'pos-19038' and name_en is null;
update public.products set name_en = 'Rizi coconut milk 400 g', name_fr = 'Lait de coco Rizi 400 g' where id = 'pos-19039' and name_en is null;
update public.products set name_en = 'Rizi creamy coconut milk 400 g', name_fr = 'Lait de coco Rizi crémeux 400 g' where id = 'pos-19040' and name_en is null;
update public.products set name_en = 'Bekheira full-fat milk 1 L', name_fr = 'Lait entier Bekheira 1 L' where id = 'pos-1908' and name_en is null;
update public.products set name_en = 'Bekheira full-fat milk 500 ml', name_fr = 'Lait entier Bekheira 500 ml' where id = 'pos-1909' and name_en is null;
update public.products set name_en = 'Farida North Coast hand wash 520 ml (Labani)', name_fr = 'Savon mains Farida North Coast 520 ml (Labani)' where id = 'pos-19118' and name_en is null;
update public.products set name_en = 'Bopana milk and collagen mask 250 g', name_fr = 'Masque lait et collagène Bopana 250 g' where id = 'pos-19237' and name_en is null;
