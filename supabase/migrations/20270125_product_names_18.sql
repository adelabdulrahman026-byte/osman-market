-- 20270125_product_names_18.sql
--
-- Product names, batch 18: the next 80 rows of «غير مصنف», in id order
-- (pos-18362 through pos-18604).
--
-- Same rules as batches 1 to 17: the Arabic name is never touched, sizes keep
-- their unit, a price inside the source name stays in the price column and out
-- of the generated name, brand names stay as the brand writes them, and French
-- writes decimals with a comma. Every statement is guarded with
-- "and name_en is null", so a hand correction is never overwritten.
--
-- Safe to re-run.

update public.products set name_en = 'Sella table cover, 18 covers, 90x110', name_fr = 'Nappe Sella, 18 nappes, 90x110' where id = 'pos-18362' and name_en is null;
update public.products set name_en = 'Lador degreaser 1 L, orange', name_fr = 'Dégraissant Lador 1 L, orange' where id = 'pos-18364' and name_en is null;
update public.products set name_en = 'Lador degreaser 1 L, lavender', name_fr = 'Dégraissant Lador 1 L, lavande' where id = 'pos-18365' and name_en is null;
update public.products set name_en = 'Hermann barbecue sauce 340 ml', name_fr = 'Sauce barbecue Hermann 340 ml' where id = 'pos-18371' and name_en is null;
update public.products set name_en = 'Hermann Italian dressing 237 g', name_fr = 'Vinaigrette italienne Hermann 237 g' where id = 'pos-18373' and name_en is null;
update public.products set name_en = 'Hermann hot sauce 473 g', name_fr = 'Sauce piquante Hermann 473 g' where id = 'pos-18374' and name_en is null;
update public.products set name_en = 'Hermann hot sauce 88 ml', name_fr = 'Sauce piquante Hermann 88 ml' where id = 'pos-18375' and name_en is null;
update public.products set name_en = 'Hermann Thousand Island sauce 237 ml', name_fr = 'Sauce mille îles Hermann 237 ml' where id = 'pos-18378' and name_en is null;
update public.products set name_en = 'Hermann mustard 300 g', name_fr = 'Moutarde Hermann 300 g' where id = 'pos-18382' and name_en is null;
update public.products set name_en = 'Hermann barbecue sauce 237 g', name_fr = 'Sauce barbecue Hermann 237 g' where id = 'pos-18383' and name_en is null;
update public.products set name_en = 'Schweppes pineapple can 320 ml', name_fr = 'Ananas Schweppes canette 320 ml' where id = 'pos-18399' and name_en is null;
update public.products set name_en = 'Schweppes mandarin can 320 ml', name_fr = 'Mandarine Schweppes canette 320 ml' where id = 'pos-18400' and name_en is null;
update public.products set name_en = 'Schweppes pomegranate can 320 ml', name_fr = 'Grenade Schweppes canette 320 ml' where id = 'pos-18401' and name_en is null;
update public.products set name_en = 'Bounty coconut 25 g, 5-piece offer', name_fr = 'Coco Bounty 25 g, offre 5 pièces' where id = 'pos-18410' and name_en is null;
update public.products set name_en = 'El Karma Alphonso mango', name_fr = 'Mangue Alphonso El Karma' where id = 'pos-18411' and name_en is null;
update public.products set name_en = 'Extra mint chewing gum, single piece', name_fr = 'Chewing-gum Extra menthe, une pièce' where id = 'pos-18419' and name_en is null;
update public.products set name_en = 'Ultra Finish tablets, 45 tablets', name_fr = 'Pastilles Ultra Finish, 45' where id = 'pos-18425' and name_en is null;
update public.products set name_en = 'Gorilla Ultimate energy drink 250 ml, watermelon', name_fr = 'Boisson énergisante Gorilla Ultimate 250 ml, pastèque' where id = 'pos-18431' and name_en is null;
update public.products set name_en = 'Gorilla Ultimate energy drink 250 ml, mango coconut', name_fr = 'Boisson énergisante Gorilla Ultimate 250 ml, mangue coco' where id = 'pos-18432' and name_en is null;
update public.products set name_en = 'Timys Sweet Flex 25 g', name_fr = 'Sweet Flex Timys 25 g' where id = 'pos-18434' and name_en is null;
update public.products set name_en = 'Brix stain remover 30 g', name_fr = 'Détachant Brix 30 g' where id = 'pos-18439' and name_en is null;
update public.products set name_en = 'Brix stain remover 500 g', name_fr = 'Détachant Brix 500 g' where id = 'pos-18441' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder 3 kg, spring breeze', name_fr = 'Lessive à la main Oxi 3 kg, brise de printemps' where id = 'pos-18442' and name_en is null;
update public.products set name_en = 'Oxi dishwashing liquid 2.5 L', name_fr = 'Liquide vaisselle Oxi 2,5 L' where id = 'pos-18444' and name_en is null;
update public.products set name_en = 'Oxi automatic washing powder 5 kg, lavender breeze', name_fr = 'Lessive automatique Oxi 5 kg, brise de lavande' where id = 'pos-18445' and name_en is null;
update public.products set name_en = 'Helwany chicken pizza 400 g', name_fr = 'Pizza au poulet Helwany 400 g' where id = 'pos-18446' and name_en is null;
update public.products set name_en = 'X Cookies spray 150 ml', name_fr = 'Spray X Cookies 150 ml' where id = 'pos-18447' and name_en is null;
update public.products set name_en = 'High Pro Greek strawberry 200 g', name_fr = 'High Pro Greek fraise 200 g' where id = 'pos-18448' and name_en is null;
update public.products set name_en = 'Trident watermelon, 60 pieces', name_fr = 'Trident pastèque, 60 pièces' where id = 'pos-18449' and name_en is null;
update public.products set name_en = 'Trident strawberry, 60 pieces', name_fr = 'Trident fraise, 60 pièces' where id = 'pos-18450' and name_en is null;
update public.products set name_en = 'Cadbury Choco Rolls 11 g', name_fr = 'Choco Rolls Cadbury 11 g' where id = 'pos-18451' and name_en is null;
update public.products set name_en = 'El Samman karak tea sachet, cardamom and saffron', name_fr = 'Thé karak El Samman sachet, cardamome et safran' where id = 'pos-18454' and name_en is null;
update public.products set name_en = 'Schweppes strawberry 1 L', name_fr = 'Fraises Schweppes 1 L' where id = 'pos-18457' and name_en is null;
update public.products set name_en = 'El Ameed plain coffee, light, 200 g', name_fr = 'Café nature El Ameed, clair, 200 g' where id = 'pos-18458' and name_en is null;
update public.products set name_en = 'El Ameed plain coffee, medium, 200 g', name_fr = 'Café nature El Ameed, moyen, 200 g' where id = 'pos-18459' and name_en is null;
update public.products set name_en = 'Molped maxi compressed long sanitary pads with musk, 18 pads', name_fr = 'Serviettes hygiéniques Molped maxi compressées longues au musc, 18' where id = 'pos-18460' and name_en is null;
update public.products set name_en = 'Gorilla Ultimate energy drink 250 ml, plain', name_fr = 'Boisson énergisante Gorilla Ultimate 250 ml, nature' where id = 'pos-18462' and name_en is null;
update public.products set name_en = 'El Karma Shahd', name_fr = 'Shahd El Karma' where id = 'pos-18464' and name_en is null;
update public.products set name_en = 'Extra mint chewing gum 14 g', name_fr = 'Chewing-gum Extra menthe 14 g' where id = 'pos-18466' and name_en is null;
update public.products set name_en = 'Extra green mint chewing gum 14 g', name_fr = 'Chewing-gum Extra menthe verte 14 g' where id = 'pos-18467' and name_en is null;
update public.products set name_en = 'Frita fried chips 40 g, jalapeño', name_fr = 'Chips frites Frita 40 g, jalapeño' where id = 'pos-18468' and name_en is null;
update public.products set name_en = 'Chicken Grill Fire, 2-pack, about 1 kg', name_fr = 'Chicken Grill Fire, lot de 2, environ 1 kg' where id = 'pos-18481' and name_en is null;
update public.products set name_en = 'Baby Joy size 6, 64 pieces', name_fr = 'Baby Joy taille 6, 64 pièces' where id = 'pos-18483' and name_en is null;
update public.products set name_en = 'Atyab El Marah nuggets 400 g', name_fr = 'Nuggets El Marah Atyab 400 g' where id = 'pos-18486' and name_en is null;
update public.products set name_en = 'Pepsi Jeep can 285 ml', name_fr = 'Pepsi Jeep canette 285 ml' where id = 'pos-18488' and name_en is null;
update public.products set name_en = 'Dixy Mills Thousand Island sauce 250 g', name_fr = 'Sauce mille îles Dixy Mills 250 g' where id = 'pos-18489' and name_en is null;
update public.products set name_en = 'McVitie''s oats, 9 pieces', name_fr = 'Avoine McVitie''s, 9 pièces' where id = 'pos-18492' and name_en is null;
update public.products set name_en = 'Bahy automatic washing powder 2.5 kg, flower breeze', name_fr = 'Lessive automatique Bahy 2,5 kg, brise florale' where id = 'pos-18498' and name_en is null;
update public.products set name_en = 'Douche flower breeze hand wash 450 ml', name_fr = 'Savon pour les mains Douche brise florale 450 ml' where id = 'pos-18499' and name_en is null;
update public.products set name_en = 'El Shamadan mini tibu, single piece', name_fr = 'Mini tibu El Shamadan, une pièce' where id = 'pos-18502' and name_en is null;
update public.products set name_en = 'Peanuts 45 g, Jonats tomato and basil flavour', name_fr = 'Cacahuètes 45 g, saveur Jonats tomate et basilic' where id = 'pos-18504' and name_en is null;
update public.products set name_en = 'Peanuts 45 g, Jonats barbecue sauce flavour', name_fr = 'Cacahuètes 45 g, saveur Jonats sauce barbecue' where id = 'pos-18506' and name_en is null;
update public.products set name_en = 'Sella mixed nuts bag 20 g', name_fr = 'Sachet de fruits secs Sella 20 g' where id = 'pos-18508' and name_en is null;
update public.products set name_en = 'Ahmed Hassanein plate, plain basbousa', name_fr = 'Assiette Ahmed Hassanein, basbousa nature' where id = 'pos-18516' and name_en is null;
update public.products set name_en = 'Ahmed Hassanein plate, basbousa with nuts', name_fr = 'Assiette Ahmed Hassanein, basbousa aux fruits secs' where id = 'pos-18517' and name_en is null;
update public.products set name_en = 'Ahmed Hassanein plate, kunafa with Nutella', name_fr = 'Assiette Ahmed Hassanein, kunafa au Nutella' where id = 'pos-18518' and name_en is null;
update public.products set name_en = 'Ahmed Hassanein plate, baghasha with nuts', name_fr = 'Assiette Ahmed Hassanein, baghasha aux fruits secs' where id = 'pos-18519' and name_en is null;
update public.products set name_en = 'Ahmed Hassanein plate, kunafa with nuts', name_fr = 'Assiette Ahmed Hassanein, kunafa aux fruits secs' where id = 'pos-18520' and name_en is null;
update public.products set name_en = 'Ahmed Hassanein plate, kunafa cigar', name_fr = 'Assiette Ahmed Hassanein, kunafa cigare' where id = 'pos-18521' and name_en is null;
update public.products set name_en = 'Ahmed Hassanein plate, kunafa borma', name_fr = 'Assiette Ahmed Hassanein, kunafa borma' where id = 'pos-18525' and name_en is null;
update public.products set name_en = '7x1 Citrus degreaser 600 ml, lavender', name_fr = 'Dégraissant 7x1 Citrus 600 ml, lavande' where id = 'pos-18527' and name_en is null;
update public.products set name_en = '7x1 Citrus degreaser 600 ml, orange', name_fr = 'Dégraissant 7x1 Citrus 600 ml, orange' where id = 'pos-18528' and name_en is null;
update public.products set name_en = '7x1 Citrus degreaser 600 ml, lemon', name_fr = 'Dégraissant 7x1 Citrus 600 ml, citron' where id = 'pos-18529' and name_en is null;
update public.products set name_en = 'Settle black shoe polish sponge', name_fr = 'Éponge à chaussures Settle noire' where id = 'pos-18550' and name_en is null;
update public.products set name_en = 'Settle clear shoe polish sponge', name_fr = 'Éponge à chaussures Settle incolore' where id = 'pos-18551' and name_en is null;
update public.products set name_en = 'Settle black liquid shoe polish 80 ml', name_fr = 'Cirage liquide Settle noir 80 ml' where id = 'pos-18552' and name_en is null;
update public.products set name_en = 'Hafsa sweet corn 400 g', name_fr = 'Maïs doux Hafsa 400 g' where id = 'pos-18573' and name_en is null;
update public.products set name_en = 'Extra strawberry chewing gum, single piece', name_fr = 'Chewing-gum Extra fraise, une pièce' where id = 'pos-18575' and name_en is null;
update public.products set name_en = 'Snickers Extreme 40 g', name_fr = 'Snickers Extreme 40 g' where id = 'pos-18576' and name_en is null;
update public.products set name_en = 'Snickers minis 150 g, 15 pieces', name_fr = 'Snickers minis 150 g, 15 pièces' where id = 'pos-18578' and name_en is null;
update public.products set name_en = 'Ahmed Hassanein mishbak', name_fr = 'Michbak Ahmed Hassanein' where id = 'pos-18579' and name_en is null;
update public.products set name_en = 'Delancy Bran Flex 250 g', name_fr = 'Bran Flex Delancy 250 g' where id = 'pos-18593' and name_en is null;
update public.products set name_en = 'Delancy Fruit 250 g', name_fr = 'Fruit Delancy 250 g' where id = 'pos-18594' and name_en is null;
update public.products set name_en = 'Delancy Coco Rice 250 g', name_fr = 'Coco Rice Delancy 250 g' where id = 'pos-18596' and name_en is null;
update public.products set name_en = 'Delancy corn flakes 30 g', name_fr = 'Corn flakes Delancy 30 g' where id = 'pos-18597' and name_en is null;
update public.products set name_en = 'Delancy Coco Shells 30 g', name_fr = 'Coco Shells Delancy 30 g' where id = 'pos-18598' and name_en is null;
update public.products set name_en = 'Delancy Coco Rice 30 g', name_fr = 'Coco Rice Delancy 30 g' where id = 'pos-18599' and name_en is null;
update public.products set name_en = 'Delancy Fruit 30 g', name_fr = 'Fruit Delancy 30 g' where id = 'pos-18600' and name_en is null;
update public.products set name_en = 'Doritos hot lemon 80 g', name_fr = 'Doritos piquant citron 80 g' where id = 'pos-18602' and name_en is null;
update public.products set name_en = 'Cheetos Puff Pops chilli', name_fr = 'Cheetos Puff Pops piment' where id = 'pos-18604' and name_en is null;
