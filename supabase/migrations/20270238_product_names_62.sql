-- 20270238_product_names_62.sql
--
-- Product names, batch 62: the first 80 unnamed rows of «غير مصنف», in id order.
-- The department is read as coalesce(category_override, category_id).
--
-- Same rules as batches 1 to 61. A saving printed in the till name (خصم, وفر)
-- is price and is not repeated; a free kilo or a pack of 6 stays.
-- Every statement is guarded with "and name_en is null".
--
-- Safe to re-run.

update public.products set name_en = 'Eau de toilette spray 100 ml, assorted scents', name_fr = 'Eau de toilette spray 100 ml, parfums assortis' where id = 'pos-19222' and name_en is null;
update public.products set name_en = 'Eau de toilette spray 100 ml, assorted scents', name_fr = 'Eau de toilette spray 100 ml, parfums assortis' where id = 'pos-19223' and name_en is null;
update public.products set name_en = 'Eau de toilette spray 100 ml, musk and vanilla', name_fr = 'Eau de toilette spray 100 ml, musc et vanille' where id = 'pos-19224' and name_en is null;
update public.products set name_en = 'Eau de toilette spray 100 ml, women''s jasmine', name_fr = 'Eau de toilette spray 100 ml, jasmin femme' where id = 'pos-19225' and name_en is null;
update public.products set name_en = 'Eau de toilette spray 100 ml, peach scent', name_fr = 'Eau de toilette spray 100 ml, parfum pêche' where id = 'pos-19226' and name_en is null;
update public.products set name_en = 'Eva Mystic Orchid body splash 240 ml', name_fr = 'Body splash Eva Mystic Orchid 240 ml' where id = 'pos-19227' and name_en is null;
update public.products set name_en = 'Eva Scents body splash 240 ml', name_fr = 'Body splash Eva Scents 240 ml' where id = 'pos-19228' and name_en is null;
update public.products set name_en = 'Eva In the Cloud body splash 240 ml', name_fr = 'Body splash Eva In the Cloud 240 ml' where id = 'pos-19229' and name_en is null;
update public.products set name_en = 'Schweppes strawberry can 240 ml', name_fr = 'Schweppes fraise canette 240 ml' where id = 'pos-19232' and name_en is null;
update public.products set name_en = 'Zac eau de parfum spray 25 ml', name_fr = 'Spray eau de parfum Zac 25 ml' where id = 'pos-19250' and name_en is null;
update public.products set name_en = 'Zac spray 25 ml', name_fr = 'Spray Zac 25 ml' where id = 'pos-19251' and name_en is null;
update public.products set name_en = 'Zac Warrior spray 25 ml', name_fr = 'Spray Zac Warrior 25 ml' where id = 'pos-19253' and name_en is null;
update public.products set name_en = 'Zorro bath loofah', name_fr = 'Fleur de bain Zorro' where id = 'pos-19254' and name_en is null;
update public.products set name_en = 'Reto sweet corn 400 g', name_fr = 'Maïs doux Reto 400 g' where id = 'pos-19262' and name_en is null;
update public.products set name_en = 'Hatlow strawberry sour 13 g', name_fr = 'Sour fraise Hatlow 13 g' where id = 'pos-19265' and name_en is null;
update public.products set name_en = 'Puck cream 160 g', name_fr = 'Crème Puck 160 g' where id = 'pos-19268' and name_en is null;
update public.products set name_en = 'Domty whole wheat toast', name_fr = 'Toast complet Domty' where id = 'pos-19269' and name_en is null;
update public.products set name_en = 'Bahy regular washing powder 105 g', name_fr = 'Lessive en poudre Bahy normale 105 g' where id = 'pos-19282' and name_en is null;
update public.products set name_en = 'Bahy automatic washing powder, flower breeze 4.5 kg', name_fr = 'Lessive automatique Bahy, brise de fleurs 4,5 kg' where id = 'pos-19288' and name_en is null;
update public.products set name_en = 'Rich Bake taboon bread with chia seeds', name_fr = 'Pain taboun aux graines de chia Rich Bake' where id = 'pos-19308' and name_en is null;
update public.products set name_en = 'Cooky clear paneer cheese 1 kg', name_fr = 'Fromage paneer Cooky 1 kg' where id = 'pos-19314' and name_en is null;
update public.products set name_en = 'Asia rose sherbet 835 g', name_fr = 'Sorbet rose Asia 835 g' where id = 'pos-19315' and name_en is null;
update public.products set name_en = 'Ditto Cool Wave spray', name_fr = 'Spray Ditto Cool Wave' where id = 'pos-19316' and name_en is null;
update public.products set name_en = 'Ditto Black Tom 200 ml', name_fr = 'Ditto Black Tom 200 ml' where id = 'pos-19317' and name_en is null;
update public.products set name_en = 'Call Extreme spray 150 ml', name_fr = 'Spray Call Extreme 150 ml' where id = 'pos-19318' and name_en is null;
update public.products set name_en = 'Call Extreme roll-on 50 ml', name_fr = 'Roll-on Call Extreme 50 ml' where id = 'pos-19319' and name_en is null;
update public.products set name_en = 'Lemon Finish classic powder 1 kg', name_fr = 'Poudre classique Lemon Finish 1 kg' where id = 'pos-19323' and name_en is null;
update public.products set name_en = 'Obour Land Gold natural 500 g', name_fr = 'Obour Land Gold nature 500 g' where id = 'pos-19324' and name_en is null;
update public.products set name_en = 'Obour Land Gold natural 250 g', name_fr = 'Obour Land Gold nature 250 g' where id = 'pos-19325' and name_en is null;
update public.products set name_en = 'Ahmad Tea Breakfast 10 sachets', name_fr = 'Thé Breakfast Ahmad Tea 10 sachets' where id = 'pos-19327' and name_en is null;
update public.products set name_en = 'Ahmad Tea London Blend 10 sachets', name_fr = 'Thé London Blend Ahmad Tea 10 sachets' where id = 'pos-19328' and name_en is null;
update public.products set name_en = 'Damla sour jelly grape flavour 30 g', name_fr = 'Gelée acidulée Damla raisin 30 g' where id = 'pos-19335' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder 260 g', name_fr = 'Lessive à la main Oxi 260 g' where id = 'pos-19337' and name_en is null;
update public.products set name_en = 'Oxi automatic washing powder 4 kg + 1 kg free', name_fr = 'Lessive automatique Oxi 4 kg + 1 kg gratuits' where id = 'pos-19339' and name_en is null;
update public.products set name_en = 'Rich Bake sesame Vienna bread, 2 pieces', name_fr = 'Pain viennois au sésame Rich Bake, 2 pièces' where id = 'pos-19342' and name_en is null;
update public.products set name_en = 'Rich Bake baladi bread with bran and sourdough', name_fr = 'Pain baladi au son et levain Rich Bake' where id = 'pos-19343' and name_en is null;
update public.products set name_en = 'Dove hand wash 500 ml with aloe and refreshing cucumber', name_fr = 'Savon mains Dove 500 ml aloe et concombre frais' where id = 'pos-19347' and name_en is null;
update public.products set name_en = 'Covti fine tea 250 g', name_fr = 'Thé fin Covti 250 g' where id = 'pos-19350' and name_en is null;
update public.products set name_en = 'Covti fine tea 40 g', name_fr = 'Thé fin Covti 40 g' where id = 'pos-19351' and name_en is null;
update public.products set name_en = 'Covti fine tea 100 g', name_fr = 'Thé fin Covti 100 g' where id = 'pos-19352' and name_en is null;
update public.products set name_en = 'Tafarih fine tea 40 g', name_fr = 'Thé fin Tafarih 40 g' where id = 'pos-19353' and name_en is null;
update public.products set name_en = 'Tafarih fine tea 100 g', name_fr = 'Thé fin Tafarih 100 g' where id = 'pos-19354' and name_en is null;
update public.products set name_en = 'Tafarih fine tea 250 g', name_fr = 'Thé fin Tafarih 250 g' where id = 'pos-19355' and name_en is null;
update public.products set name_en = 'Domty mozzarella block', name_fr = 'Mozzarella en bloc Domty' where id = 'pos-19357' and name_en is null;
update public.products set name_en = 'Rexona Invisible spray 150 ml', name_fr = 'Spray Rexona Invisible 150 ml' where id = 'pos-19358' and name_en is null;
update public.products set name_en = 'Diva Ultra Nourish hand wash 500 ml', name_fr = 'Savon mains Diva Ultra Nourish 500 ml' where id = 'pos-19359' and name_en is null;
update public.products set name_en = 'Carefree Fresh individually wrapped, 20 pieces', name_fr = 'Carefree Fresh emballés individuellement, 20 pièces' where id = 'pos-19376' and name_en is null;
update public.products set name_en = 'Branch patty 105 g barbecue flavour', name_fr = 'Feuilleté Branch 105 g saveur barbecue' where id = 'pos-19377' and name_en is null;
update public.products set name_en = 'Branch patty 105 g parmesan flavour', name_fr = 'Feuilleté Branch 105 g saveur parmesan' where id = 'pos-19379' and name_en is null;
update public.products set name_en = 'Branch patty 105 g turkey flavour', name_fr = 'Feuilleté Branch 105 g saveur dinde' where id = 'pos-19380' and name_en is null;
update public.products set name_en = 'Rexona Bamboo 20 ml', name_fr = 'Rexona Bamboo 20 ml' where id = 'pos-19388' and name_en is null;
update public.products set name_en = 'Dove pomegranate spray 150 ml', name_fr = 'Spray Dove grenade 150 ml' where id = 'pos-19390' and name_en is null;
update public.products set name_en = 'Dove even tone spray 150 ml', name_fr = 'Spray Dove teint uniforme 150 ml' where id = 'pos-19391' and name_en is null;
update public.products set name_en = 'Dove cucumber spray 150 ml', name_fr = 'Spray Dove concombre 150 ml' where id = 'pos-19392' and name_en is null;
update public.products set name_en = 'Sofy Ultra with musk, 16 pads', name_fr = 'Sofy Ultra au musc, 16 serviettes' where id = 'pos-19398' and name_en is null;
update public.products set name_en = 'El Hag Arafa plain coffee medium 50 g', name_fr = 'Café nature El Hag Arafa moyen 50 g' where id = 'pos-19403' and name_en is null;
update public.products set name_en = 'El Hag Arafa plain coffee light 50 g', name_fr = 'Café nature El Hag Arafa clair 50 g' where id = 'pos-19404' and name_en is null;
update public.products set name_en = 'El Hag Arafa plain coffee light 100 g', name_fr = 'Café nature El Hag Arafa clair 100 g' where id = 'pos-19405' and name_en is null;
update public.products set name_en = 'El Hag Arafa plain coffee light 200 g', name_fr = 'Café nature El Hag Arafa clair 200 g' where id = 'pos-19406' and name_en is null;
update public.products set name_en = 'El Hag Arafa plain coffee light 200 g tin', name_fr = 'Café nature El Hag Arafa clair 200 g boîte métal' where id = 'pos-19407' and name_en is null;
update public.products set name_en = 'El Hag Arafa plain coffee medium 200 g tin', name_fr = 'Café nature El Hag Arafa moyen 200 g boîte métal' where id = 'pos-19408' and name_en is null;
update public.products set name_en = 'El Hag Arafa plain coffee medium 200 g', name_fr = 'Café nature El Hag Arafa moyen 200 g' where id = 'pos-19409' and name_en is null;
update public.products set name_en = 'El Hag Arafa plain coffee light 200 g', name_fr = 'Café nature El Hag Arafa clair 200 g' where id = 'pos-19410' and name_en is null;
update public.products set name_en = 'Rich Bake Fino whole wheat Vienna', name_fr = 'Pain viennois complet Fino Rich Bake' where id = 'pos-19411' and name_en is null;
update public.products set name_en = 'Rich Bake taboon bread with barley', name_fr = 'Pain taboun à l''orge Rich Bake' where id = 'pos-19412' and name_en is null;
update public.products set name_en = 'Fury mango energy drink 250 ml', name_fr = 'Boisson énergisante mangue Fury 250 ml' where id = 'pos-19415' and name_en is null;
update public.products set name_en = 'El Shorouk cling film 20 m', name_fr = 'Film étirable El Shorouk 20 m' where id = 'pos-19420' and name_en is null;
update public.products set name_en = 'El Fayoumi crab sticks 250 g', name_fr = 'Bâtonnets de crabe El Fayoumi 250 g' where id = 'pos-19423' and name_en is null;
update public.products set name_en = 'Alweez daily use carton, 20 pieces', name_fr = 'Alweez usage quotidien carton, 20 pièces' where id = 'pos-19426' and name_en is null;
update public.products set name_en = 'Jaguar Crunch cheese balls 40 g', name_fr = 'Boules au fromage Jaguar Crunch 40 g' where id = 'pos-19430' and name_en is null;
update public.products set name_en = 'Flamenco Mexican chilli', name_fr = 'Piment mexicain Flamenco' where id = 'pos-19435' and name_en is null;
update public.products set name_en = 'Breadway baladi bread with sourdough, 5 pieces', name_fr = 'Pain baladi au levain Breadway, 5 pièces' where id = 'pos-19440' and name_en is null;
update public.products set name_en = 'Kretz Protein Travel pretzel 55-65 g', name_fr = 'Bretzel Protein Travel Kretz 55-65 g' where id = 'pos-19441' and name_en is null;
update public.products set name_en = 'Kretz Protein pretzel chilli and lemon 55-65 g', name_fr = 'Bretzel Protein Kretz piment et citron 55-65 g' where id = 'pos-19442' and name_en is null;
update public.products set name_en = 'Class A stroop waffle caramel 240 g', name_fr = 'Gaufre stroop Class A caramel 240 g' where id = 'pos-19445' and name_en is null;
update public.products set name_en = 'Class A stroop waffle coffee and caramel 240 g', name_fr = 'Gaufre stroop Class A café et caramel 240 g' where id = 'pos-19449' and name_en is null;
update public.products set name_en = 'Branch square whole wheat toast', name_fr = 'Toast complet carré Branch' where id = 'pos-19451' and name_en is null;
update public.products set name_en = 'Oxi lavender washing powder 3 kg', name_fr = 'Lessive Oxi lavande 3 kg' where id = 'pos-19454' and name_en is null;
update public.products set name_en = 'Toot Twist fizzy drink 250 ml', name_fr = 'Boisson gazeuse Toot Twist 250 ml' where id = 'pos-19455' and name_en is null;
update public.products set name_en = 'Molto croissant with sesame and black seed', name_fr = 'Croissant Molto au sésame et nigelle' where id = 'pos-19457' and name_en is null;
