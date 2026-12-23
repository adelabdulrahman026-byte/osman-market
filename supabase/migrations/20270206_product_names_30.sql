-- 20270206_product_names_30.sql
--
-- Product names, batch 30: the next 80 unnamed rows of «قسم الشيكولاتة»,
-- in id order, pos-15970 through pos-17674.
--
-- Same rules as batches 1 to 29: the Arabic name is never touched, sizes keep
-- their unit, brand names stay as the brand writes them, and French writes
-- decimals with a comma. Every statement is guarded with "and name_en is
-- null", so a hand correction is never overwritten.
--
-- Safe to re-run.

update public.products set name_en = 'Smash chocolate pound cake 40 g', name_fr = 'Pound cake Smash chocolat 40 g' where id = 'pos-15970' and name_en is null;
update public.products set name_en = 'Carden pistachio chocolate 300 g', name_fr = 'Chocolat Carden pistache 300 g' where id = 'pos-15984' and name_en is null;
update public.products set name_en = 'Carden hazelnut chocolate with biscuit pieces 300 g', name_fr = 'Chocolat Carden noisette et éclats de biscuit 300 g' where id = 'pos-15986' and name_en is null;
update public.products set name_en = 'Carden chocolate with coconut cream and biscuit pieces 300 g', name_fr = 'Chocolat Carden crème coco et éclats de biscuit 300 g' where id = 'pos-15988' and name_en is null;
update public.products set name_en = 'Carden chocolate with coffee cream 300 g', name_fr = 'Chocolat Carden crème café 300 g' where id = 'pos-15989' and name_en is null;
update public.products set name_en = 'Carden chocolate with milk cream 300 g', name_fr = 'Chocolat Carden crème de lait 300 g' where id = 'pos-15991' and name_en is null;
update public.products set name_en = 'Carden chocolate with cinnamon cream 300 g', name_fr = 'Chocolat Carden crème de cannelle 300 g' where id = 'pos-15993' and name_en is null;
update public.products set name_en = 'Molto Mini King 124 g, chocolate and hazelnut', name_fr = 'Molto Mini King 124 g, chocolat et noisette' where id = 'pos-16063' and name_en is null;
update public.products set name_en = 'Rista Pop pistachio chocolate 50 g', name_fr = 'Chocolat Pop pistache Rista 50 g' where id = 'pos-16083' and name_en is null;
update public.products set name_en = 'Mars chocolate 40 g', name_fr = 'Chocolat Mars 40 g' where id = 'pos-16093' and name_en is null;
update public.products set name_en = 'Corona chocolate drink rich in iron 120 g', name_fr = 'Boisson chocolatée riche en fer Corona 120 g' where id = 'pos-16108' and name_en is null;
update public.products set name_en = 'Corona chocolate drink for stronger bones 120 g', name_fr = 'Boisson chocolatée pour des os plus forts Corona 120 g' where id = 'pos-16109' and name_en is null;
update public.products set name_en = 'Corona chocolate drink with immunity boost 120 g', name_fr = 'Boisson chocolatée stimulant l''immunité Corona 120 g' where id = 'pos-16110' and name_en is null;
update public.products set name_en = 'Danette chocolate 85 g, offer', name_fr = 'Chocolat Danette 85 g, offre' where id = 'pos-16123' and name_en is null;
update public.products set name_en = 'Cadbury Bubbly chocolate 24 g', name_fr = 'Chocolat Cadbury Bubbly 24 g' where id = 'pos-16126' and name_en is null;
update public.products set name_en = 'Bobo sticks 23 g, white chocolate', name_fr = 'Sticks Bobo 23 g, chocolat blanc' where id = 'pos-16158' and name_en is null;
update public.products set name_en = 'Kit Kat dark, 2 fingers', name_fr = 'Kit Kat noir, 2 doigts' where id = 'pos-16198' and name_en is null;
update public.products set name_en = 'Cadbury chocolate 6.5 g', name_fr = 'Chocolat Cadbury 6,5 g' where id = 'pos-16208' and name_en is null;
update public.products set name_en = 'Carden hazelnut chocolate 900 g', name_fr = 'Chocolat Carden noisette 900 g' where id = 'pos-16303' and name_en is null;
update public.products set name_en = 'New Cream chocolate spread 600 g', name_fr = 'Pâte à tartiner chocolat New Cream 600 g' where id = 'pos-16329' and name_en is null;
update public.products set name_en = 'Onero chocolate cookies, 2 pieces', name_fr = 'Cookies chocolat Onero, 2 pièces' where id = 'pos-16358' and name_en is null;
update public.products set name_en = 'Onero chocolate family cookies, 9 pieces', name_fr = 'Cookies chocolat Onero familial, 9 pièces' where id = 'pos-16360' and name_en is null;
update public.products set name_en = 'Belaban chocolate spread 500 g', name_fr = 'Pâte à tartiner chocolat Belaban 500 g' where id = 'pos-16429' and name_en is null;
update public.products set name_en = 'Onero white chocolate cookie, single piece', name_fr = 'Cookie chocolat blanc Onero, une pièce' where id = 'pos-16525' and name_en is null;
update public.products set name_en = 'Cadbury Ramadan bar chocolate 35 g', name_fr = 'Chocolat Cadbury Ramadan bar 35 g' where id = 'pos-16641' and name_en is null;
update public.products set name_en = 'Galaxy milk chocolate 30 g', name_fr = 'Chocolat Galaxy au lait 30 g' where id = 'pos-16642' and name_en is null;
update public.products set name_en = 'Galaxy caramel chocolate 34 g', name_fr = 'Chocolat Galaxy caramel 34 g' where id = 'pos-16643' and name_en is null;
update public.products set name_en = 'Kit Kat Chunky pistachio and kunafa 41 g', name_fr = 'Kit Kat Chunky pistache et kunafa 41 g' where id = 'pos-16730' and name_en is null;
update public.products set name_en = 'Belaban chocolate spread 180 g', name_fr = 'Pâte à tartiner chocolat Belaban 180 g' where id = 'pos-16758' and name_en is null;
update public.products set name_en = 'Cadbury C A Bubbly plain chocolate 40 g', name_fr = 'Chocolat Cadbury C A Bubbly nature 40 g' where id = 'pos-1677' and name_en is null;
update public.products set name_en = 'Jaguar chocolate rose', name_fr = 'Rose chocolat Jaguar' where id = 'pos-16804' and name_en is null;
update public.products set name_en = 'Belaban chocolate spread 80 g', name_fr = 'Pâte à tartiner chocolat Belaban 80 g' where id = 'pos-16814' and name_en is null;
update public.products set name_en = 'Groovy smooth medium chocolate', name_fr = 'Chocolat Groovy moyen doux' where id = 'pos-16849' and name_en is null;
update public.products set name_en = 'Corona dark coffee medium chocolate', name_fr = 'Chocolat Corona noir café moyen' where id = 'pos-16850' and name_en is null;
update public.products set name_en = 'Corona milk hazelnut chocolate, medium', name_fr = 'Chocolat au lait noisette Corona, moyen' where id = 'pos-16851' and name_en is null;
update public.products set name_en = 'Cadbury CDM caramel chocolate 40 g', name_fr = 'Chocolat Cadbury CDM caramel 40 g' where id = 'pos-1686' and name_en is null;
update public.products set name_en = 'Cadbury hazelnut chocolate 11 g', name_fr = 'Chocolat noisette Cadbury 11 g' where id = 'pos-16889' and name_en is null;
update public.products set name_en = 'Cadbury CDM Marvellous jelly chocolate 38 g', name_fr = 'Chocolat Cadbury CDM Marvellous gelée 38 g' where id = 'pos-1690' and name_en is null;
update public.products set name_en = 'Milka caramel chocolate 55 g', name_fr = 'Chocolat Milka caramel 55 g' where id = 'pos-16902' and name_en is null;
update public.products set name_en = 'Milka Oreo chocolate 55 g', name_fr = 'Chocolat Milka Oreo 55 g' where id = 'pos-16903' and name_en is null;
update public.products set name_en = 'Cadbury CDM plain chocolate 90 g', name_fr = 'Chocolat Cadbury CDM nature 90 g' where id = 'pos-1696' and name_en is null;
update public.products set name_en = 'Galaxy cookies chocolate 36 g', name_fr = 'Chocolat Galaxy cookies 36 g' where id = 'pos-16965' and name_en is null;
update public.products set name_en = 'Galaxy strawberry chocolate 36 g', name_fr = 'Chocolat Galaxy fraise 36 g' where id = 'pos-16966' and name_en is null;
update public.products set name_en = 'Cadbury CDM hazelnut chocolate, large, 90 g', name_fr = 'Chocolat Cadbury CDM noisette, grand, 90 g' where id = 'pos-1697' and name_en is null;
update public.products set name_en = 'More chocolate peanuts', name_fr = 'Cacahuètes chocolat More' where id = 'pos-16973' and name_en is null;
update public.products set name_en = 'Corona Alpine milk stevia chocolate', name_fr = 'Chocolat au lait Alpine stévia Corona' where id = 'pos-16979' and name_en is null;
update public.products set name_en = 'Corona dark chocolate 62%', name_fr = 'Chocolat noir Corona 62%' where id = 'pos-16981' and name_en is null;
update public.products set name_en = 'Galaxy Mini hazelnut 162 g', name_fr = 'Galaxy Mini noisette 162 g' where id = 'pos-17009' and name_en is null;
update public.products set name_en = 'Galaxy Mini milk 162 g', name_fr = 'Galaxy Mini lait 162 g' where id = 'pos-17010' and name_en is null;
update public.products set name_en = 'Cadbury Flake chocolate 28 g', name_fr = 'Chocolat Cadbury Flake 28 g' where id = 'pos-1702' and name_en is null;
update public.products set name_en = 'Palette hair colour 3/65, dark chocolate', name_fr = 'Coloration Palette 3/65, chocolat foncé' where id = 'pos-17029' and name_en is null;
update public.products set name_en = 'Delights cake bar, chocolate', name_fr = 'Barre cake Delights, chocolat' where id = 'pos-17042' and name_en is null;
update public.products set name_en = 'Reese''s Stick chocolate 42 g', name_fr = 'Chocolat Reese''s Stick 42 g' where id = 'pos-17058' and name_en is null;
update public.products set name_en = 'Labubu Deep Melt chocolate 90 g', name_fr = 'Chocolat Labubu Deep Melt 90 g' where id = 'pos-17062' and name_en is null;
update public.products set name_en = 'Reese''s imported chocolate 43 g', name_fr = 'Chocolat Reese''s importé 43 g' where id = 'pos-17063' and name_en is null;
update public.products set name_en = 'Carden biscuit with hazelnut chocolate', name_fr = 'Biscuit Carden au chocolat noisette' where id = 'pos-17082' and name_en is null;
update public.products set name_en = 'Carden cookies biscuit', name_fr = 'Biscuit Carden cookies' where id = 'pos-17083' and name_en is null;
update public.products set name_en = 'Galaxy Crispy chocolate 9 g', name_fr = 'Chocolat Galaxy Crispy 9 g' where id = 'pos-17256' and name_en is null;
update public.products set name_en = 'Galaxy fruit chocolate 30 g', name_fr = 'Chocolat Galaxy fruits 30 g' where id = 'pos-17257' and name_en is null;
update public.products set name_en = 'Healthy Meal chocolate gluten-free wafer 150 g', name_fr = 'Gaufre sans gluten Healthy Meal chocolat 150 g' where id = 'pos-17283' and name_en is null;
update public.products set name_en = 'Belaban hazelnut chocolate spread 180 g', name_fr = 'Pâte à tartiner chocolat noisette Belaban 180 g' where id = 'pos-17299' and name_en is null;
update public.products set name_en = 'Belaban Lotus chocolate spread 180 g', name_fr = 'Pâte à tartiner chocolat Lotus Belaban 180 g' where id = 'pos-17300' and name_en is null;
update public.products set name_en = 'Belaban pistachio chocolate spread 180 g', name_fr = 'Pâte à tartiner chocolat pistache Belaban 180 g' where id = 'pos-17301' and name_en is null;
update public.products set name_en = 'Cadbury plain chocolate 16 g', name_fr = 'Chocolat Cadbury nature 16 g' where id = 'pos-17344' and name_en is null;
update public.products set name_en = 'Cadbury pink chocolate 16 g', name_fr = 'Chocolat Cadbury rose 16 g' where id = 'pos-17345' and name_en is null;
update public.products set name_en = 'Friday Fretchy chocolate stick', name_fr = 'Stick chocolat Friday Fretchy' where id = 'pos-17348' and name_en is null;
update public.products set name_en = 'Branch premium chocolate pate', name_fr = 'Pâté premium Branch chocolat' where id = 'pos-17478' and name_en is null;
update public.products set name_en = 'Branch jumbo croissant, hazelnut chocolate', name_fr = 'Croissant géant Branch, chocolat noisette' where id = 'pos-17479' and name_en is null;
update public.products set name_en = 'Branch premium hazelnut chocolate pate', name_fr = 'Pâté premium Branch chocolat noisette' where id = 'pos-17480' and name_en is null;
update public.products set name_en = 'Branch jumbo chocolate croissant', name_fr = 'Croissant géant Branch chocolat' where id = 'pos-17481' and name_en is null;
update public.products set name_en = 'Kit Kat Chunky 19 g', name_fr = 'Kit Kat Chunky 19 g' where id = 'pos-17484' and name_en is null;
update public.products set name_en = 'Kit Kat Chunky strawberry 41 g', name_fr = 'Kit Kat Chunky fraise 41 g' where id = 'pos-17485' and name_en is null;
update public.products set name_en = 'Kit Kat Chunky mango 41 g', name_fr = 'Kit Kat Chunky mangue 41 g' where id = 'pos-17486' and name_en is null;
update public.products set name_en = 'Abu Auf protein bar 70 g, chocolate brownie', name_fr = 'Barre protéinée Abu Auf 70 g, brownie chocolat' where id = 'pos-17536' and name_en is null;
update public.products set name_en = 'El Abd chocolate cookies, 6 pieces', name_fr = 'Cookies chocolat El Abd, 6 pièces' where id = 'pos-17574' and name_en is null;
update public.products set name_en = 'Jaguar milk chocolate rose', name_fr = 'Rose chocolat au lait Jaguar' where id = 'pos-17616' and name_en is null;
update public.products set name_en = 'Cadbury Dairy Milk plain chocolate 6 g', name_fr = 'Chocolat Cadbury Dairy Milk nature 6 g' where id = 'pos-17654' and name_en is null;
update public.products set name_en = 'Magnum 78 g, Molto hazelnut chocolate', name_fr = 'Magnum 78 g, Molto chocolat noisette' where id = 'pos-17670' and name_en is null;
update public.products set name_en = 'Mini Magnum Molto chocolate and hazelnut 78 g', name_fr = 'Mini Magnum Molto chocolat et noisette 78 g' where id = 'pos-17672' and name_en is null;
update public.products set name_en = 'Mini Magnum 78 g, Molto mix chocolate and cream', name_fr = 'Mini Magnum 78 g, Molto mix chocolat et crème' where id = 'pos-17674' and name_en is null;
