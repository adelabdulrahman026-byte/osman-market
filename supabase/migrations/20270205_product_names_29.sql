-- 20270205_product_names_29.sql
--
-- Product names, batch 29: the first 80 unnamed rows of «قسم الشيكولاتة»,
-- in id order, pos-10668 through pos-15939.
--
-- Same rules as batches 1 to 28: the Arabic name is never touched, sizes keep
-- their unit, brand names stay as the brand writes them, and French writes
-- decimals with a comma. Every statement is guarded with "and name_en is
-- null", so a hand correction is never overwritten.
--
-- Safe to re-run.

update public.products set name_en = 'Dream Wonder hazelnut chocolate 250 g', name_fr = 'Chocolat Wonder noisette Dream 250 g' where id = 'pos-10668' and name_en is null;
update public.products set name_en = 'Corona dark stevia chocolate 55%', name_fr = 'Chocolat noir stévia Corona 55%' where id = 'pos-10772' and name_en is null;
update public.products set name_en = 'Corona dark hazelnut chocolate 55 g', name_fr = 'Chocolat noir noisette Corona 55 g' where id = 'pos-10773' and name_en is null;
update public.products set name_en = 'Corona dark almond chocolate 55 g', name_fr = 'Chocolat noir amande Corona 55 g' where id = 'pos-10774' and name_en is null;
update public.products set name_en = 'Kit Kat 4 fingers, plain', name_fr = 'Kit Kat 4 doigts, nature' where id = 'pos-10920' and name_en is null;
update public.products set name_en = 'Kit Kat 4 fingers, dark', name_fr = 'Kit Kat 4 doigts, noir' where id = 'pos-10921' and name_en is null;
update public.products set name_en = 'Abu Auf popcorn, caramel and chocolate flavour', name_fr = 'Popcorn Abu Auf, saveur caramel et chocolat' where id = 'pos-11399' and name_en is null;
update public.products set name_en = 'Fitness bar, chocolate', name_fr = 'Barre Fitness, chocolat' where id = 'pos-11701' and name_en is null;
update public.products set name_en = 'Corona dark chocolate 72%', name_fr = 'Chocolat noir Corona 72%' where id = 'pos-11804' and name_en is null;
update public.products set name_en = 'Break Even dark espresso chocolate 90 g', name_fr = 'Chocolat Break Even noir espresso 90 g' where id = 'pos-11994' and name_en is null;
update public.products set name_en = 'Cadbury Double Chocolate 22.5 g', name_fr = 'Cadbury Double Chocolate 22,5 g' where id = 'pos-12024' and name_en is null;
update public.products set name_en = 'Hatlow Conez chocolate wafer 100 g', name_fr = 'Gaufre Conez Hatlow chocolat 100 g' where id = 'pos-12274' and name_en is null;
update public.products set name_en = 'Nutzeila hazelnut cream chocolate 1 kg', name_fr = 'Chocolat à la crème de noisette Nutzeila 1 kg' where id = 'pos-12277' and name_en is null;
update public.products set name_en = 'Galaxy Mini 12.5 g', name_fr = 'Galaxy Mini 12,5 g' where id = 'pos-12420' and name_en is null;
update public.products set name_en = 'Corona stevia milk chocolate 55 g', name_fr = 'Chocolat au lait stévia Corona 55 g' where id = 'pos-12515' and name_en is null;
update public.products set name_en = 'Corona salted almond chocolate 55 g', name_fr = 'Chocolat amande salée Corona 55 g' where id = 'pos-12516' and name_en is null;
update public.products set name_en = 'Dream Wonder hazelnut chocolate 1 kg', name_fr = 'Chocolat Wonder noisette Dream 1 kg' where id = 'pos-12575' and name_en is null;
update public.products set name_en = 'Snickers chocolate 18 g', name_fr = 'Chocolat Snickers 18 g' where id = 'pos-12599' and name_en is null;
update public.products set name_en = 'El Shamadan Tibo Mini chocolate, single piece', name_fr = 'Chocolat Tibo Mini El Shamadan, une pièce' where id = 'pos-12867' and name_en is null;
update public.products set name_en = 'Cadbury hazelnut chocolate 30 g', name_fr = 'Chocolat noisette Cadbury 30 g' where id = 'pos-13147' and name_en is null;
update public.products set name_en = 'Cadbury almond and raisin chocolate 30 g', name_fr = 'Chocolat amande et raisin Cadbury 30 g' where id = 'pos-13148' and name_en is null;
update public.products set name_en = 'Cadbury hazelnut chocolate 50 g', name_fr = 'Chocolat noisette Cadbury 50 g' where id = 'pos-13150' and name_en is null;
update public.products set name_en = 'Molto Double X 40 g, hazelnut chocolate', name_fr = 'Molto Double X 40 g, chocolat noisette' where id = 'pos-13283' and name_en is null;
update public.products set name_en = 'Moro chocolate 45 g', name_fr = 'Chocolat Moro 45 g' where id = 'pos-13566' and name_en is null;
update public.products set name_en = 'Bounty double coconut chocolate 57 g', name_fr = 'Chocolat Bounty double coco 57 g' where id = 'pos-1366' and name_en is null;
update public.products set name_en = 'Flutes chocolate fingers 45 g', name_fr = 'Chocolat Flutes doigts 45 g' where id = 'pos-1368' and name_en is null;
update public.products set name_en = 'Flutes chocolate, 2 pieces, 22.5 g', name_fr = 'Chocolat Flutes, 2 pièces, 22,5 g' where id = 'pos-1369' and name_en is null;
update public.products set name_en = 'Galaxy hazelnut chocolate 36 g', name_fr = 'Chocolat Galaxy noisette 36 g' where id = 'pos-1371' and name_en is null;
update public.products set name_en = 'M&M''s chocolate 45 g', name_fr = 'Chocolat M&M''s 45 g' where id = 'pos-1374' and name_en is null;
update public.products set name_en = 'M&M''s peanut chocolate 45 g', name_fr = 'Chocolat M&M''s cacahuète 45 g' where id = 'pos-1375' and name_en is null;
update public.products set name_en = 'Skittles wild berry 38 g', name_fr = 'Skittles fruits rouges 38 g' where id = 'pos-1378' and name_en is null;
update public.products set name_en = 'Skittles sour 38 g', name_fr = 'Skittles acidulés 38 g' where id = 'pos-1379' and name_en is null;
update public.products set name_en = 'Galaxy dark chocolate 33 g', name_fr = 'Chocolat Galaxy noir 33 g' where id = 'pos-1381' and name_en is null;
update public.products set name_en = 'Flutes chocolate fingers 11.25 g', name_fr = 'Chocolat Flutes doigts 11,25 g' where id = 'pos-1382' and name_en is null;
update public.products set name_en = 'Galaxy milk chocolate 80 g', name_fr = 'Chocolat Galaxy au lait 80 g' where id = 'pos-1384' and name_en is null;
update public.products set name_en = 'Maltesers chocolate 37 g', name_fr = 'Chocolat Maltesers 37 g' where id = 'pos-1385' and name_en is null;
update public.products set name_en = 'Skittles fruit 38 g', name_fr = 'Skittles fruits 38 g' where id = 'pos-1386' and name_en is null;
update public.products set name_en = 'Kinder Raffaello, 3 pieces', name_fr = 'Kinder Raffaello, 3 pièces' where id = 'pos-1390' and name_en is null;
update public.products set name_en = 'Kinder Country chocolate', name_fr = 'Chocolat Kinder Country' where id = 'pos-1392' and name_en is null;
update public.products set name_en = 'Kinder chocolate, 4 fingers', name_fr = 'Chocolat Kinder, 4 doigts' where id = 'pos-1393' and name_en is null;
update public.products set name_en = 'Kinder chocolate, 8 fingers', name_fr = 'Chocolat Kinder, 8 doigts' where id = 'pos-1394' and name_en is null;
update public.products set name_en = 'Kinder Bueno chocolate 43 g', name_fr = 'Chocolat Kinder Bueno 43 g' where id = 'pos-1395' and name_en is null;
update public.products set name_en = 'Kinder Maxi chocolate', name_fr = 'Chocolat Kinder Maxi' where id = 'pos-1396' and name_en is null;
update public.products set name_en = 'Kinder Joy chocolate, for boys', name_fr = 'Chocolat Kinder Joy, pour garçons' where id = 'pos-1397' and name_en is null;
update public.products set name_en = 'Kinder Joy chocolate, for girls', name_fr = 'Chocolat Kinder Joy, pour filles' where id = 'pos-1398' and name_en is null;
update public.products set name_en = 'Nutella Go chocolate 52 g', name_fr = 'Chocolat Nutella Go 52 g' where id = 'pos-1399' and name_en is null;
update public.products set name_en = 'Nutella chocolate 350 g', name_fr = 'Chocolat Nutella 350 g' where id = 'pos-1401' and name_en is null;
update public.products set name_en = 'Onero Choco Lava chocolate', name_fr = 'Choco Lava Onero chocolat' where id = 'pos-14163' and name_en is null;
update public.products set name_en = 'Fitness bar, chocolate and banana', name_fr = 'Barre Fitness, chocolat et banane' where id = 'pos-14165' and name_en is null;
update public.products set name_en = 'Twix single chocolate 25 g', name_fr = 'Chocolat Twix single 25 g' where id = 'pos-1431' and name_en is null;
update public.products set name_en = 'Galaxy Crispy chocolate 30 g', name_fr = 'Chocolat Galaxy Crispy 30 g' where id = 'pos-1432' and name_en is null;
update public.products set name_en = 'Atam Ali Bar chocolate 80 g', name_fr = 'Chocolat Ali Bar Atam 80 g' where id = 'pos-14384' and name_en is null;
update public.products set name_en = 'YJ chocolate filled bread', name_fr = 'Pain fourré au chocolat YJ' where id = 'pos-14466' and name_en is null;
update public.products set name_en = 'Nutzeila hazelnut cream chocolate 300 g', name_fr = 'Chocolat à la crème de noisette Nutzeila 300 g' where id = 'pos-14487' and name_en is null;
update public.products set name_en = 'Corona Extra medium chocolate', name_fr = 'Chocolat Corona Extra moyen' where id = 'pos-14685' and name_en is null;
update public.products set name_en = 'New Cream chocolate 200 g', name_fr = 'Chocolat New Cream 200 g' where id = 'pos-14718' and name_en is null;
update public.products set name_en = 'New Cream chocolate 400 g', name_fr = 'Chocolat New Cream 400 g' where id = 'pos-14719' and name_en is null;
update public.products set name_en = 'Cadbury chocolate 35 g', name_fr = 'Chocolat Cadbury 35 g' where id = 'pos-14721' and name_en is null;
update public.products set name_en = 'Raz mini chocolate cupcake', name_fr = 'Mini cupcake Raz chocolat' where id = 'pos-14722' and name_en is null;
update public.products set name_en = 'Kit Kat Mini, 2 fingers', name_fr = 'Kit Kat Mini, 2 doigts' where id = 'pos-14799' and name_en is null;
update public.products set name_en = 'Nutella chocolate 15 g', name_fr = 'Chocolat Nutella 15 g' where id = 'pos-14986' and name_en is null;
update public.products set name_en = 'Reese''s peanut chocolate', name_fr = 'Chocolat Reese''s cacahuète' where id = 'pos-15067' and name_en is null;
update public.products set name_en = 'Cadbury Oreo chocolate 16 g', name_fr = 'Chocolat Cadbury Oreo 16 g' where id = 'pos-15103' and name_en is null;
update public.products set name_en = 'Corona milk hazelnut chocolate, large', name_fr = 'Chocolat au lait noisette Corona, grand' where id = 'pos-15253' and name_en is null;
update public.products set name_en = 'Corona milk chocolate, large', name_fr = 'Chocolat au lait Corona, grand' where id = 'pos-15255' and name_en is null;
update public.products set name_en = 'New Cream chocolate 1 kg', name_fr = 'Chocolat New Cream 1 kg' where id = 'pos-15275' and name_en is null;
update public.products set name_en = 'Milka milk chocolate 98 g', name_fr = 'Chocolat au lait Milka 98 g' where id = 'pos-15317' and name_en is null;
update public.products set name_en = 'Milka Bubbly chocolate 90 g', name_fr = 'Chocolat Milka Bubbly 90 g' where id = 'pos-15318' and name_en is null;
update public.products set name_en = 'Milka Whole Nut 85 g', name_fr = 'Chocolat Milka Whole Nut 85 g' where id = 'pos-15319' and name_en is null;
update public.products set name_en = 'Raz Big Bites chocolate cupcake', name_fr = 'Cupcake Raz Big Bites chocolat' where id = 'pos-15369' and name_en is null;
update public.products set name_en = 'Twinkies super chocolate', name_fr = 'Twinkies super chocolat' where id = 'pos-15373' and name_en is null;
update public.products set name_en = 'Abu Auf maamoul box, 12 pieces, white chocolate', name_fr = 'Boîte maamoul Abu Auf, 12 pièces, chocolat blanc' where id = 'pos-15495' and name_en is null;
update public.products set name_en = 'Abu Auf maamoul box, 12 pieces, brown chocolate', name_fr = 'Boîte maamoul Abu Auf, 12 pièces, chocolat brun' where id = 'pos-15496' and name_en is null;
update public.products set name_en = 'Snickers chocolate 23 g', name_fr = 'Chocolat Snickers 23 g' where id = 'pos-15644' and name_en is null;
update public.products set name_en = 'El Rashidi El Mizan chocolate halawa spread 150 g', name_fr = 'Halawa au chocolat à tartiner El Rashidi El Mizan 150 g' where id = 'pos-15689' and name_en is null;
update public.products set name_en = 'Dream Wonder hazelnut chocolate 600 g', name_fr = 'Chocolat Wonder noisette Dream 600 g' where id = 'pos-15740' and name_en is null;
update public.products set name_en = 'Milka caramel chocolate 95 g', name_fr = 'Chocolat Milka caramel 95 g' where id = 'pos-15852' and name_en is null;
update public.products set name_en = 'Milka Oreo chocolate 90 g', name_fr = 'Chocolat Milka Oreo 90 g' where id = 'pos-15853' and name_en is null;
update public.products set name_en = 'Nutella chocolate 180 g', name_fr = 'Chocolat Nutella 180 g' where id = 'pos-15920' and name_en is null;
update public.products set name_en = 'Y J chocolate pate', name_fr = 'Pâté Y J chocolat' where id = 'pos-15939' and name_en is null;
