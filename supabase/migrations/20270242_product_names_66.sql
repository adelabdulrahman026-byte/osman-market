-- 20270242_product_names_66.sql
--
-- Product names, batch 66: rows 321 to 400 of «غير مصنف», in id order.
-- The department is read as coalesce(category_override, category_id).
--
-- Same rules as batches 1 to 65. A عرض in the till name is a pack deal and
-- stays when it is what the customer buys; a خصم or a price stays out.
-- Every statement is guarded with "and name_en is null".
--
-- Safe to re-run.

update public.products set name_en = 'Zero protein bar strawberry 70 g', name_fr = 'Barre protéinée Zero fraise 70 g' where id = 'pos-20057' and name_en is null;
update public.products set name_en = 'Zero protein bar banana 70 g', name_fr = 'Barre protéinée Zero banane 70 g' where id = 'pos-20058' and name_en is null;
update public.products set name_en = 'Zero protein bar crispy caramel 70 g', name_fr = 'Barre protéinée Zero caramel croustillant 70 g' where id = 'pos-20059' and name_en is null;
update public.products set name_en = 'Zero protein bar Oreo 70 g', name_fr = 'Barre protéinée Zero Oreo 70 g' where id = 'pos-20060' and name_en is null;
update public.products set name_en = 'Good France barbecue 1 kg', name_fr = 'Good France barbecue 1 kg' where id = 'pos-20071' and name_en is null;
update public.products set name_en = 'Bahy regular washing powder 1 kg + 115 g', name_fr = 'Lessive en poudre Bahy normale 1 kg + 115 g' where id = 'pos-20081' and name_en is null;
update public.products set name_en = 'Bahy regular washing powder 1.5 kg + 200 g', name_fr = 'Lessive en poudre Bahy normale 1,5 kg + 200 g' where id = 'pos-20082' and name_en is null;
update public.products set name_en = 'Bahy regular washing powder 2 kg + 300 g', name_fr = 'Lessive en poudre Bahy normale 2 kg + 300 g' where id = 'pos-20083' and name_en is null;
update public.products set name_en = 'Gillette Blue Two Plus razor blades', name_fr = 'Lames de rasoir Gillette Blue Two Plus' where id = 'pos-20093' and name_en is null;
update public.products set name_en = 'Dream custard sachet 50 g', name_fr = 'Sachet de crème pâtissière Dream 50 g' where id = 'pos-20086' and name_en is null;
update public.products set name_en = 'Nice Dent Dolphin kids'' toothbrush', name_fr = 'Brosse à dents enfants Nice Dent Dolphin' where id = 'pos-20097' and name_en is null;
update public.products set name_en = 'Nice Dent Triple medium toothbrush', name_fr = 'Brosse à dents Nice Dent Triple medium' where id = 'pos-20098' and name_en is null;
update public.products set name_en = 'El Dahha bulgur 500 g', name_fr = 'Boulgour El Dahha 500 g' where id = 'pos-201' and name_en is null;
update public.products set name_en = 'Hero clover blossom honey 365 g', name_fr = 'Miel de trèfle Hero 365 g' where id = 'pos-20100' and name_en is null;
update public.products set name_en = 'Relisho vine leaves jar 950 g', name_fr = 'Feuilles de vigne Relisho en pot 950 g' where id = 'pos-20102' and name_en is null;
update public.products set name_en = 'Tiger Chicken Lava', name_fr = 'Tiger Chicken Lava' where id = 'pos-20104' and name_en is null;
update public.products set name_en = 'Obour Land Istanbul feta 500 g', name_fr = 'Feta Istanbul Obour Land 500 g' where id = 'pos-20105' and name_en is null;
update public.products set name_en = 'Milka Triple 90 g', name_fr = 'Milka Triple 90 g' where id = 'pos-20107' and name_en is null;
update public.products set name_en = 'Freska vanilla finger large', name_fr = 'Finger vanille Freska grand' where id = 'pos-20108' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder lavender breeze 1 kg', name_fr = 'Lessive à la main Oxi brise de lavande 1 kg' where id = 'pos-20109' and name_en is null;
update public.products set name_en = 'Sofy Maxi musk sanitary pads, 14 pads', name_fr = 'Serviettes hygiéniques Sofy Maxi musc, 14 serviettes' where id = 'pos-20116' and name_en is null;
update public.products set name_en = 'Ahmad Tea Earl Grey 100 tea bags', name_fr = 'Thé Earl Grey Ahmad Tea 100 sachets' where id = 'pos-20118' and name_en is null;
update public.products set name_en = 'Ahmad Tea green tea with mint 250 g', name_fr = 'Thé vert à la menthe Ahmad Tea 250 g' where id = 'pos-20122' and name_en is null;
update public.products set name_en = 'Ahmad Tea green tea with mint 100 g', name_fr = 'Thé vert à la menthe Ahmad Tea 100 g' where id = 'pos-20123' and name_en is null;
update public.products set name_en = 'Danone Light Greek 120 g', name_fr = 'Grec Danone Light 120 g' where id = 'pos-20124' and name_en is null;
update public.products set name_en = 'Danone Greek peach and pineapple 170 g', name_fr = 'Grec Danone pêche et ananas 170 g' where id = 'pos-20125' and name_en is null;
update public.products set name_en = 'Al Haramain local shrimp 300 g', name_fr = 'Crevettes locales Al Haramain 300 g' where id = 'pos-20126' and name_en is null;
update public.products set name_en = 'Al Haramain whole local squid 400 g', name_fr = 'Calmar local entier Al Haramain 400 g' where id = 'pos-20127' and name_en is null;
update public.products set name_en = 'Al Haramain calamari cones 300 g', name_fr = 'Cônes de calamar Al Haramain 300 g' where id = 'pos-20128' and name_en is null;
update public.products set name_en = 'Al Haramain seafood soup 300 g', name_fr = 'Soupe de fruits de mer Al Haramain 300 g' where id = 'pos-20129' and name_en is null;
update public.products set name_en = 'Al Haramain seafood tagine 300 g', name_fr = 'Tajine de fruits de mer Al Haramain 300 g' where id = 'pos-20130' and name_en is null;
update public.products set name_en = 'Al Haramain basa fish 500 g', name_fr = 'Poisson basa Al Haramain 500 g' where id = 'pos-20131' and name_en is null;
update public.products set name_en = 'Al Haramain red mullet 1 kg', name_fr = 'Rouget Al Haramain 1 kg' where id = 'pos-20132' and name_en is null;
update public.products set name_en = 'Al Haramain mackerel 1 kg', name_fr = 'Maquereau Al Haramain 1 kg' where id = 'pos-20133' and name_en is null;
update public.products set name_en = 'Vanish colour powder 450 g', name_fr = 'Poudre couleur Vanish 450 g' where id = 'pos-20141' and name_en is null;
update public.products set name_en = 'Freska strawberry finger, 12 pieces', name_fr = 'Finger fraise Freska, 12 pièces' where id = 'pos-20144' and name_en is null;
update public.products set name_en = 'Doritos Chicken Dynamite 50 g', name_fr = 'Doritos Chicken Dynamite 50 g' where id = 'pos-20145' and name_en is null;
update public.products set name_en = 'Branch Family croissant, 6 pieces', name_fr = 'Croissant Family Branch, 6 pièces' where id = 'pos-20147' and name_en is null;
update public.products set name_en = 'Branch plain butter croissant', name_fr = 'Croissant nature au beurre Branch' where id = 'pos-20148' and name_en is null;
update public.products set name_en = 'Power Sting 400 ml', name_fr = 'Power Sting 400 ml' where id = 'pos-20151' and name_en is null;
update public.products set name_en = 'Taama cheese slices, 12 pieces', name_fr = 'Tranches de fromage Taama, 12 pièces' where id = 'pos-20154' and name_en is null;
update public.products set name_en = 'Queen rubbish bag rolls 50x55 cm, 30 bags, pack of 3', name_fr = 'Rouleaux sacs poubelle Queen 50x55 cm, 30 sacs, lot de 3' where id = 'pos-20155' and name_en is null;
update public.products set name_en = 'El Dahha lupin 500 g', name_fr = 'Lupin El Dahha 500 g' where id = 'pos-20156' and name_en is null;
update public.products set name_en = 'El Dahha rosemary seasoning 35 g', name_fr = 'Assaisonnement romarin El Dahha 35 g' where id = 'pos-20157' and name_en is null;
update public.products set name_en = 'El Dahha basil seasoning 20 g', name_fr = 'Assaisonnement basilic El Dahha 20 g' where id = 'pos-20158' and name_en is null;
update public.products set name_en = 'Sani butter 1 kg', name_fr = 'Beurre Sani 1 kg' where id = 'pos-20165' and name_en is null;
update public.products set name_en = 'Smoothie pomegranate 200 g', name_fr = 'Smoothie grenade 200 g' where id = 'pos-20169' and name_en is null;
update public.products set name_en = 'Smoothie mango 200 g', name_fr = 'Smoothie mangue 200 g' where id = 'pos-20170' and name_en is null;
update public.products set name_en = 'Smoothie strawberry 200 g', name_fr = 'Smoothie fraise 200 g' where id = 'pos-20171' and name_en is null;
update public.products set name_en = 'Smoothie watermelon 200 g', name_fr = 'Smoothie pastèque 200 g' where id = 'pos-20172' and name_en is null;
update public.products set name_en = 'Cooky Haty kofta 400 g', name_fr = 'Kofta Cooky Haty 400 g' where id = 'pos-20173' and name_en is null;
update public.products set name_en = 'Milka biscuit 100 g', name_fr = 'Milka biscuit 100 g' where id = 'pos-20174' and name_en is null;
update public.products set name_en = 'Milka caramel 100 g', name_fr = 'Milka caramel 100 g' where id = 'pos-20175' and name_en is null;
update public.products set name_en = 'Milka Lu 100 g', name_fr = 'Milka Lu 100 g' where id = 'pos-20178' and name_en is null;
update public.products set name_en = 'Milka white 100 g', name_fr = 'Milka blanc 100 g' where id = 'pos-20179' and name_en is null;
update public.products set name_en = 'Milka Noisette 100 g', name_fr = 'Milka Noisette 100 g' where id = 'pos-20180' and name_en is null;
update public.products set name_en = 'Milka pieces 100 g', name_fr = 'Milka éclats 100 g' where id = 'pos-20182' and name_en is null;
update public.products set name_en = 'Milka cherry 100 g', name_fr = 'Milka cerise 100 g' where id = 'pos-20183' and name_en is null;
update public.products set name_en = 'Milka extra 100 g', name_fr = 'Milka extra 100 g' where id = 'pos-20184' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder spring breeze 1.5 kg + 200 g', name_fr = 'Lessive à la main Oxi brise de printemps 1,5 kg + 200 g' where id = 'pos-20185' and name_en is null;
update public.products set name_en = 'El Taam El Bety jumbo cupcake', name_fr = 'Cupcake jumbo El Taam El Bety' where id = 'pos-20186' and name_en is null;
update public.products set name_en = 'Chilled offer: 3 Kiri plant-based 400 g Milky tubs + 400 g cheddar block + 200 g cheddar sauce pouch', name_fr = 'Offre frais : 3 pots Kiri végétal 400 g Milky + 1 bloc cheddar 400 g + 1 sachet sauce cheddar 200 g' where id = 'pos-20187' and name_en is null;
update public.products set name_en = 'Hero biscuit', name_fr = 'Biscuit Hero' where id = 'pos-20192' and name_en is null;
update public.products set name_en = 'El Pasha crab sticks 400 g', name_fr = 'Bâtonnets de crabe El Pasha 400 g' where id = 'pos-20194' and name_en is null;
update public.products set name_en = 'Rexona V8 roll-on 20 ml', name_fr = 'Roll-on Rexona V8 20 ml' where id = 'pos-20195' and name_en is null;
update public.products set name_en = 'Rickford Mines triangle 100 g', name_fr = 'Rickford Mines triangle 100 g' where id = 'pos-20198' and name_en is null;
update public.products set name_en = 'White Shark double-face loofah', name_fr = 'Fleur de bain White Shark double face' where id = 'pos-20199' and name_en is null;
update public.products set name_en = 'White Shark Margana loofah 2-in-1', name_fr = 'Fleur de bain White Shark Margana 2 en 1' where id = 'pos-20200' and name_en is null;
update public.products set name_en = 'Rich Bake whole wheat dry toast', name_fr = 'Toast sec complet Rich Bake' where id = 'pos-20202' and name_en is null;
update public.products set name_en = 'Atyab shami kibbeh 360 g', name_fr = 'Kibbé chami Atyab 360 g' where id = 'pos-20204' and name_en is null;
update public.products set name_en = 'Atyab vegetable spring rolls 320 g', name_fr = 'Pâtés impériaux aux légumes Atyab 320 g' where id = 'pos-20205' and name_en is null;
update public.products set name_en = 'Atyab pastrami and mozzarella spring rolls 245 g', name_fr = 'Pâtés impériaux pastrami et mozzarella Atyab 245 g' where id = 'pos-20206' and name_en is null;
update public.products set name_en = 'Teddy bear marshmallow lollipop', name_fr = 'Sucette guimauve nounours' where id = 'pos-20213' and name_en is null;
update public.products set name_en = 'Larch molten strawberry cake', name_fr = 'Cake coulant fraise Larch' where id = 'pos-20218' and name_en is null;
update public.products set name_en = 'El Abd maamoul, 1 piece', name_fr = 'Maamoul El Abd, 1 pièce' where id = 'pos-20219' and name_en is null;
update public.products set name_en = 'Damla sour jelly cherry flavour 30 g', name_fr = 'Gelée acidulée Damla cerise 30 g' where id = 'pos-20220' and name_en is null;
update public.products set name_en = 'Damla sour jelly watermelon 30 g', name_fr = 'Gelée acidulée Damla pastèque 30 g' where id = 'pos-20221' and name_en is null;
update public.products set name_en = 'El Arousa tea 25 tea bags', name_fr = 'Thé El Arousa 25 sachets' where id = 'pos-20222' and name_en is null;
update public.products set name_en = 'MiMix sour toffee pineapple', name_fr = 'Toffee acidulé MiMix ananas' where id = 'pos-20227' and name_en is null;
update public.products set name_en = 'MiMix sour toffee berry', name_fr = 'Toffee acidulé MiMix fruits rouges' where id = 'pos-20228' and name_en is null;
