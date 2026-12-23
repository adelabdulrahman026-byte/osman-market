-- 20270109_product_names_4.sql
--
-- Product names, batch 4: the next 80 rows of «غير مصنف», in id order
-- (pos-12125 through pos-12916).
--
-- Same rules as batches 1 to 3: the Arabic name is never touched, sizes keep
-- their unit (جم → g، كجم → kg، مل → ml، لتر → L), a price inside the source
-- name stays in the price column and out of the generated name, brand names
-- stay as the brand writes them, and French writes decimals with a comma.
-- Every statement is guarded with "and name_en is null", so a name the owner
-- corrects by hand is never overwritten by a later batch.
--
-- Safe to re-run.

update public.products set name_en = 'Haday dark soy sauce 150 ml', name_fr = 'Sauce soja foncée Haday 150 ml' where id = 'pos-12125' and name_en is null;
update public.products set name_en = 'Cooky plain luncheon meat', name_fr = 'Charcuterie de volaille Cooky nature' where id = 'pos-12138' and name_en is null;
update public.products set name_en = 'El Badawy halawa bar 18 g', name_fr = 'Barre halva El Badawy 18 g' where id = 'pos-12151' and name_en is null;
update public.products set name_en = 'Cooky chicken wings 700 g', name_fr = 'Ailes de poulet Cooky 700 g' where id = 'pos-1219' and name_en is null;
update public.products set name_en = 'Dexy Mills sauce 250 g', name_fr = 'Sauce Dexy Mills 250 g' where id = 'pos-12205' and name_en is null;
update public.products set name_en = 'Bahi hand-wash powder 1.5 kg', name_fr = 'Lessive main Bahi 1,5 kg' where id = 'pos-12208' and name_en is null;
update public.products set name_en = 'Bahi hand-wash powder 1 kg', name_fr = 'Lessive main Bahi 1 kg' where id = 'pos-12210' and name_en is null;
update public.products set name_en = 'Royal caraway tea, 20 bags', name_fr = 'Infusion de carvi Royal, 20 sachets' where id = 'pos-12222' and name_en is null;
update public.products set name_en = 'Royal ginger and cinnamon tea, 20 bags', name_fr = 'Infusion gingembre et cannelle Royal, 20 sachets' where id = 'pos-12223' and name_en is null;
update public.products set name_en = 'Elio cheesy sauce 200 g', name_fr = 'Sauce fromagère Elio 200 g' where id = 'pos-12259' and name_en is null;
update public.products set name_en = 'Toffel marshmallow, heart shape', name_fr = 'Guimauve Toffel, forme cœur' where id = 'pos-12268' and name_en is null;
update public.products set name_en = 'Toffel marshmallow, dinosaur', name_fr = 'Guimauve Toffel, dinosaure' where id = 'pos-12270' and name_en is null;
update public.products set name_en = 'Tifa corn flakes 75 g, assorted flavours', name_fr = 'Corn flakes Tifa 75 g, saveurs assorties' where id = 'pos-12272' and name_en is null;
update public.products set name_en = 'Hatlo mango waffle cone 100 g', name_fr = 'Cône gaufré mangue Hatlo 100 g' where id = 'pos-12273' and name_en is null;
update public.products set name_en = 'Cooky hot dog, 30 pieces, 1 kg', name_fr = 'Hot dog Cooky, 30 pièces, 1 kg' where id = 'pos-1229' and name_en is null;
update public.products set name_en = 'Flamingo women''s razors, 3 foldable blades', name_fr = 'Lames de rasoir femme Flamingo, 3 lames pliantes' where id = 'pos-12290' and name_en is null;
update public.products set name_en = 'Molped maxi sanitary pads, 40 pads', name_fr = 'Serviettes hygiéniques Molped maxi, 40' where id = 'pos-12335' and name_en is null;
update public.products set name_en = 'Molped ultra thin sanitary pads, 16 pads', name_fr = 'Serviettes hygiéniques Molped ultra fines, 16' where id = 'pos-12336' and name_en is null;
update public.products set name_en = 'Molped super thin sanitary pads, 14 pads', name_fr = 'Serviettes hygiéniques Molped très fines, 14' where id = 'pos-12337' and name_en is null;
update public.products set name_en = 'Miza breaded fillet 1 kg', name_fr = 'Filet pané Miza 1 kg' where id = 'pos-12345' and name_en is null;
update public.products set name_en = 'Miza strips 1 kg', name_fr = 'Aiguillettes Miza 1 kg' where id = 'pos-12346' and name_en is null;
update public.products set name_en = 'Miza spicy strips 1 kg', name_fr = 'Aiguillettes Miza épicées 1 kg' where id = 'pos-12347' and name_en is null;
update public.products set name_en = 'Mini Katakito, single piece', name_fr = 'Mini Katakito, une pièce' where id = 'pos-12355' and name_en is null;
update public.products set name_en = 'Nido sachet 25 g', name_fr = 'Sachet Nido 25 g' where id = 'pos-12384' and name_en is null;
update public.products set name_en = 'Dark Digestive portion, 2 pieces', name_fr = 'Portion Dark Digestive, 2 pièces' where id = 'pos-1239' and name_en is null;
update public.products set name_en = 'Awesome Passion spray 120 ml', name_fr = 'Spray Awesome Passion 120 ml' where id = 'pos-12422' and name_en is null;
update public.products set name_en = 'Monk green hair wax 150 g, rocket', name_fr = 'Cire coiffante Monk verte 150 g, roquette' where id = 'pos-12432' and name_en is null;
update public.products set name_en = 'Imported children''s nail clippers, assorted shapes', name_fr = 'Coupe-ongles enfant importés, formes assorties' where id = 'pos-12437' and name_en is null;
update public.products set name_en = 'All-metal nail file', name_fr = 'Lime à ongles tout métal' where id = 'pos-12438' and name_en is null;
update public.products set name_en = 'Large metal nail clippers', name_fr = 'Coupe-ongles métal grand' where id = 'pos-12440' and name_en is null;
update public.products set name_en = 'Milk Digestive portion, 2 pieces', name_fr = 'Portion Milk Digestive, 2 pièces' where id = 'pos-1245' and name_en is null;
update public.products set name_en = 'Double Deer juice 275 ml, assorted flavours', name_fr = 'Jus Double Deer 275 ml, saveurs assorties' where id = 'pos-12462' and name_en is null;
update public.products set name_en = 'Relisho pomegranate molasses 200 ml', name_fr = 'Mélasse de grenade Relisho 200 ml' where id = 'pos-12466' and name_en is null;
update public.products set name_en = 'Oat Digestive portion, 2 pieces', name_fr = 'Portion Oat Digestive, 2 pièces' where id = 'pos-1247' and name_en is null;
update public.products set name_en = 'El Malika rings 400 g', name_fr = 'Anneaux El Malika 400 g' where id = 'pos-12470' and name_en is null;
update public.products set name_en = 'Obour Land cheddar flavour 250 g', name_fr = 'Obour Land saveur cheddar 250 g' where id = 'pos-12477' and name_en is null;
update public.products set name_en = 'Obour Land cheddar flavour 500 g', name_fr = 'Obour Land saveur cheddar 500 g' where id = 'pos-12479' and name_en is null;
update public.products set name_en = 'Obour Land flemish flavour 250 g', name_fr = 'Obour Land saveur flamande 250 g' where id = 'pos-12480' and name_en is null;
update public.products set name_en = 'Obour Land flemish flavour 500 g', name_fr = 'Obour Land saveur flamande 500 g' where id = 'pos-12481' and name_en is null;
update public.products set name_en = 'Best Leader spicy strips 1 kg', name_fr = 'Aiguillettes épicées Best Leader 1 kg' where id = 'pos-12489' and name_en is null;
update public.products set name_en = 'Leader plain luncheon meat', name_fr = 'Charcuterie Leader nature' where id = 'pos-12490' and name_en is null;
update public.products set name_en = 'Helwani shish tawook 400 g', name_fr = 'Chich taouk Helwani 400 g' where id = 'pos-12500' and name_en is null;
update public.products set name_en = 'Dexy Mills smoky fire sauce', name_fr = 'Sauce smoky fire Dexy Mills' where id = 'pos-12502' and name_en is null;
update public.products set name_en = 'El Sunbula okra zero', name_fr = 'Gombos El Sunbula zéro' where id = 'pos-12512' and name_en is null;
update public.products set name_en = 'Abu Auf instant coffee 3 in 1, sachet', name_fr = 'Café instantané Abu Auf 3 en 1, sachet' where id = 'pos-12525' and name_en is null;
update public.products set name_en = 'Abu Auf hot chocolate 150 g', name_fr = 'Chocolat chaud Abu Auf 150 g' where id = 'pos-12528' and name_en is null;
update public.products set name_en = 'Red Bull energy drink, berry', name_fr = 'Boisson énergisante Red Bull, fruits rouges' where id = 'pos-12576' and name_en is null;
update public.products set name_en = 'Schweppes lemon mint 1.97 L', name_fr = 'Schweppes citron menthe 1,97 L' where id = 'pos-12582' and name_en is null;
update public.products set name_en = 'Shaheen coffee mix 2 in 1', name_fr = 'Mélange café Shaheen 2 en 1' where id = 'pos-12597' and name_en is null;
update public.products set name_en = 'Dove spray 150 ml, original', name_fr = 'Spray Dove 150 ml, original' where id = 'pos-12624' and name_en is null;
update public.products set name_en = 'Abu El Sayed herring roe, super', name_fr = 'Œufs de hareng Abu El Sayed, super' where id = 'pos-12637' and name_en is null;
update public.products set name_en = 'Fun Day pizza sticks 40 g', name_fr = 'Bâtonnets pizza Fun Day 40 g' where id = 'pos-12642' and name_en is null;
update public.products set name_en = 'Shaheen special coffee, plain light 200 g', name_fr = 'Café Shaheen spécial, nature clair 200 g' where id = 'pos-12663' and name_en is null;
-- pos-12664 is «بن محوج», spiced coffee, not roasted; this line also corrects the value
-- if an earlier run of this file already wrote the wrong translation.
update public.products set name_en = 'Shaheen spiced coffee 50 g', name_fr = 'Café épicé Shaheen 50 g' where id = 'pos-12664' and (name_en is null or name_en = 'Shaheen roasted coffee 50 g');
update public.products set name_en = 'Delancy corn flakes drops 250 g', name_fr = 'Corn flakes Delancy drops 250 g' where id = 'pos-12685' and name_en is null;
update public.products set name_en = 'Delancy plain corn flakes 250 g', name_fr = 'Corn flakes Delancy nature 250 g' where id = 'pos-12687' and name_en is null;
update public.products set name_en = 'Dina Farms triangles, 8 pieces', name_fr = 'Triangles Dina Farms, 8 pièces' where id = 'pos-12697' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder 50 g', name_fr = 'Lessive main Oxi 50 g' where id = 'pos-12711' and name_en is null;
update public.products set name_en = 'Rich Bake baladi bread, 4 pieces', name_fr = 'Pain baladi Rich Bake, 4 pièces' where id = 'pos-12722' and name_en is null;
update public.products set name_en = 'Mountain Dew 320 ml', name_fr = 'Mountain Dew 320 ml' where id = 'pos-12739' and name_en is null;
update public.products set name_en = 'Fayrouz apple 330 ml', name_fr = 'Fayrouz pomme 330 ml' where id = 'pos-12741' and name_en is null;
update public.products set name_en = 'El Tahrir fenugreek drink 1 L', name_fr = 'Boisson au fenugrec El Tahrir 1 L' where id = 'pos-12747' and name_en is null;
update public.products set name_en = 'Queen garbage bags 60x70 cm, on a roll', name_fr = 'Sacs poubelle Queen 60x70 cm, en rouleau' where id = 'pos-12780' and name_en is null;
update public.products set name_en = 'El Zaem lupin beans 500 g', name_fr = 'Lupins El Zaem 500 g' where id = 'pos-12795' and name_en is null;
update public.products set name_en = 'Chefy Mix burger seasoning 50 g', name_fr = 'Mélange pour burger Chefy Mix 50 g' where id = 'pos-12811' and name_en is null;
update public.products set name_en = 'Elio buttermilk ranch sauce 400 g', name_fr = 'Sauce ranch buttermilk Elio 400 g' where id = 'pos-12821' and name_en is null;
update public.products set name_en = 'Quaker oats 500 g', name_fr = 'Flocons d''avoine Quaker 500 g' where id = 'pos-12824' and name_en is null;
update public.products set name_en = 'Ulker Digestive wheat plain, 2+1', name_fr = 'Digestive blé nature Ulker, 2+1' where id = 'pos-12825' and name_en is null;
update public.products set name_en = 'Ulker oat Digestive milk portion, 2 pieces', name_fr = 'Digestive avoine Ulker portion lait, 2 pièces' where id = 'pos-12826' and name_en is null;
update public.products set name_en = 'Basma crushed tomatoes 400 g', name_fr = 'Tomates concassées Basma 400 g' where id = 'pos-12840' and name_en is null;
update public.products set name_en = 'El Fath mortadella 500 g', name_fr = 'Mortadelle El Fath 500 g' where id = 'pos-12849' and name_en is null;
update public.products set name_en = 'Todo cupcake, assorted flavours', name_fr = 'Cupcake Todo, saveurs assorties' where id = 'pos-12861' and name_en is null;
update public.products set name_en = 'Emirati shrimp 40/60, 400 g', name_fr = 'Crevettes émiraties 40/60, 400 g' where id = 'pos-12866' and name_en is null;
update public.products set name_en = 'Speed drain cleaner 300 g', name_fr = 'Déboucheur Speed 300 g' where id = 'pos-12883' and name_en is null;
update public.products set name_en = 'Royal clove tea, 20 bags', name_fr = 'Thé aux clous de girofle Royal, 20 sachets' where id = 'pos-12898' and name_en is null;
update public.products set name_en = 'Royal mint tea, 20 bags', name_fr = 'Thé à la menthe Royal, 20 sachets' where id = 'pos-12899' and name_en is null;
update public.products set name_en = 'Royal berry tea, 20 bags', name_fr = 'Thé aux fruits rouges Royal, 20 sachets' where id = 'pos-12901' and name_en is null;
update public.products set name_en = 'Bonjorno coffee mix 2 in 1, 170 g', name_fr = 'Mélange café Bonjorno 2 en 1, 170 g' where id = 'pos-12906' and name_en is null;
update public.products set name_en = 'Bonjorno cappuccino double shot, 18 g sachet', name_fr = 'Cappuccino Bonjorno double shot, sachet 18 g' where id = 'pos-12907' and name_en is null;
update public.products set name_en = 'Sila food wrapping paper roll 40x250', name_fr = 'Rouleau papier alimentaire Sila 40x250' where id = 'pos-12916' and name_en is null;

select kind, total, with_english, with_french from public.name_translation_counts();
