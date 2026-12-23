-- 20270243_product_names_67.sql
--
-- Product names, batch 67: rows 401 to 480 of «غير مصنف», in id order.
-- The department is read as coalesce(category_override, category_id).
--
-- Same rules as batches 1 to 66. The عطارة rows at the end are the same loose
-- attar as «أعشاب عثمان», sold by kilo, so the note is the name and the unit
-- stays in the unit column.
-- Every statement is guarded with "and name_en is null".
--
-- Safe to re-run.

update public.products set name_en = 'Loose hot chocolate', name_fr = 'Chocolat chaud en vrac' where id = 'pos-20233' and name_en is null;
update public.products set name_en = 'Farida lemon floor cleaner 2 L', name_fr = 'Nettoyant sols Farida citron 2 L' where id = 'pos-20237' and name_en is null;
update public.products set name_en = 'Arabia plain coffee light 100 g', name_fr = 'Café nature Arabia clair 100 g' where id = 'pos-20239' and name_en is null;
update public.products set name_en = 'Arabia plain coffee 25 g', name_fr = 'Café nature Arabia 25 g' where id = 'pos-20240' and name_en is null;
update public.products set name_en = 'California Gardens barbecue sauce 510 g', name_fr = 'Sauce barbecue California Gardens 510 g' where id = 'pos-20241' and name_en is null;
update public.products set name_en = 'California Gardens ranch sauce 237 ml', name_fr = 'Sauce ranch California Gardens 237 ml' where id = 'pos-20242' and name_en is null;
update public.products set name_en = 'California Gardens thousand island 237 ml', name_fr = 'Sauce thousand island California Gardens 237 ml' where id = 'pos-20245' and name_en is null;
update public.products set name_en = 'Nice Dent hard adults'' toothbrush', name_fr = 'Brosse à dents adulte dure Nice Dent' where id = 'pos-20250' and name_en is null;
update public.products set name_en = 'Schweppes pineapple can 240 ml', name_fr = 'Schweppes ananas canette 240 ml' where id = 'pos-20254' and name_en is null;
update public.products set name_en = 'Rich Bake bran toast 250 g', name_fr = 'Toast au son Rich Bake 250 g' where id = 'pos-20255' and name_en is null;
update public.products set name_en = 'Rich Bake plain toast 250 g', name_fr = 'Toast nature Rich Bake 250 g' where id = 'pos-20256' and name_en is null;
update public.products set name_en = 'Eva Arabian Night body splash 240 ml', name_fr = 'Body splash Eva Arabian Night 240 ml' where id = 'pos-20267' and name_en is null;
update public.products set name_en = 'Advina rose sherbet', name_fr = 'Sorbet rose Advina' where id = 'pos-20273' and name_en is null;
update public.products set name_en = 'Tiger Excellence cheddar paprika', name_fr = 'Tiger Excellence cheddar paprika' where id = 'pos-20275' and name_en is null;
update public.products set name_en = 'Dina Farms orange juice 400 ml', name_fr = 'Jus d''orange Dina Farms 400 ml' where id = 'pos-20283' and name_en is null;
update public.products set name_en = 'Dina Farms mango juice 400 ml', name_fr = 'Jus de mangue Dina Farms 400 ml' where id = 'pos-20284' and name_en is null;
update public.products set name_en = 'Isis Diet mint tea + mug', name_fr = 'Thé menthe Isis Diet + mug' where id = 'pos-20288' and name_en is null;
update public.products set name_en = 'Isis green tea mint 20 sachets', name_fr = 'Thé vert menthe Isis 20 sachets' where id = 'pos-20289' and name_en is null;
update public.products set name_en = 'Hohoz family cinnamon cake', name_fr = 'Cake cannelle familial Hohoz' where id = 'pos-20293' and name_en is null;
update public.products set name_en = 'Helw El Sham dark raw chocolate', name_fr = 'Chocolat noir brut Helw El Sham' where id = 'pos-20299' and name_en is null;
update public.products set name_en = 'Branch pastrami patty', name_fr = 'Feuilleté pastrami Branch' where id = 'pos-20308' and name_en is null;
update public.products set name_en = 'Oxi automatic gel oud 2.5 L', name_fr = 'Gel automatique Oxi oud 2,5 L' where id = 'pos-20312' and name_en is null;
update public.products set name_en = 'El Dahha popcorn 500 g', name_fr = 'Pop-corn El Dahha 500 g' where id = 'pos-204' and name_en is null;
update public.products set name_en = 'Prestis orange bonbon', name_fr = 'Bonbon orange Prestis' where id = 'pos-2049' and name_en is null;
update public.products set name_en = 'Private night sanitary pads, 8 pads', name_fr = 'Serviettes hygiéniques Private nuit, 8 serviettes' where id = 'pos-2439' and name_en is null;
update public.products set name_en = 'Private super sanitary pads, 8 pads', name_fr = 'Serviettes hygiéniques Private super, 8 serviettes' where id = 'pos-2441' and name_en is null;
update public.products set name_en = 'Private economy large sanitary pads, 16 pads', name_fr = 'Serviettes hygiéniques Private éco grand, 16 serviettes' where id = 'pos-2442' and name_en is null;
update public.products set name_en = 'Private regular sanitary pads, 10 pads', name_fr = 'Serviettes hygiéniques Private classiques, 10 serviettes' where id = 'pos-2443' and name_en is null;
update public.products set name_en = 'Private economy sanitary pads, 18 pads', name_fr = 'Serviettes hygiéniques Private éco, 18 serviettes' where id = 'pos-2444' and name_en is null;
update public.products set name_en = 'Sanita night sanitary pads, 7 pads', name_fr = 'Serviettes hygiéniques Sanita nuit, 7 serviettes' where id = 'pos-2445' and name_en is null;
update public.products set name_en = 'Sanita economy night sanitary pads, 14 pads', name_fr = 'Serviettes hygiéniques Sanita nuit éco, 14 serviettes' where id = 'pos-2446' and name_en is null;
update public.products set name_en = 'Johnson''s baby cologne Morning Dew 100 ml', name_fr = 'Eau de Cologne bébé Johnson''s Morning Dew 100 ml' where id = 'pos-2493' and name_en is null;
update public.products set name_en = 'Givrex vine leaves', name_fr = 'Feuilles de vigne Givrex' where id = 'pos-2801' and name_en is null;
update public.products set name_en = 'Energizer D2 battery, black', name_fr = 'Pile Energizer D2, noire' where id = 'pos-2870' and name_en is null;
update public.products set name_en = 'Ever Ready torch, black, 2 pieces, size D', name_fr = 'Lampe Ever Ready, noire, 2 pièces, taille D' where id = 'pos-2871' and name_en is null;
update public.products set name_en = 'Tika Fakka lollipop', name_fr = 'Sucette Tika Fakka' where id = 'pos-2967' and name_en is null;
update public.products set name_en = 'Fakka bonbons and gum', name_fr = 'Bonbons et chewing-gums Fakka' where id = 'pos-2969' and name_en is null;
update public.products set name_en = 'Charcoal sausage for salad', name_fr = 'Saucisse pour salade au charbon' where id = 'pos-2994' and name_en is null;
update public.products set name_en = 'El Abed duck breast', name_fr = 'Magret de canard El Abed' where id = 'pos-3131' and name_en is null;
update public.products set name_en = 'Rich Bake large baladi bread', name_fr = 'Grand pain baladi Rich Bake' where id = 'pos-3349' and name_en is null;
update public.products set name_en = 'Mongini samosas 350 g', name_fr = 'Samoussas Mongini 350 g' where id = 'pos-3471' and name_en is null;
update public.products set name_en = 'BabyJoy compressed nappies size 5, 58 pieces', name_fr = 'Couches BabyJoy compressées taille 5, 58 pièces' where id = 'pos-3706' and name_en is null;
update public.products set name_en = 'BabyJoy compressed nappies size 4, 58 pieces', name_fr = 'Couches BabyJoy compressées taille 4, 58 pièces' where id = 'pos-3707' and name_en is null;
update public.products set name_en = 'Tag El Molouk vanilla sachet', name_fr = 'Vanille Tag El Molouk sachet' where id = 'pos-3725' and name_en is null;
update public.products set name_en = 'Tag El Molouk baking powder sachet', name_fr = 'Levure chimique Tag El Molouk sachet' where id = 'pos-3727' and name_en is null;
update public.products set name_en = 'Fakakis coffee 125 g', name_fr = 'Café Fakakis 125 g' where id = 'pos-3730' and name_en is null;
update public.products set name_en = 'Helw El Sham vanilla sachet', name_fr = 'Vanille Helw El Sham sachet' where id = 'pos-3732' and name_en is null;
update public.products set name_en = 'Dream pancake 440 g', name_fr = 'Pancake Dream 440 g' where id = 'pos-3983' and name_en is null;
update public.products set name_en = 'BabyJoy pants size 4, 58 pieces', name_fr = 'Couches-culottes BabyJoy taille 4, 58 pièces' where id = 'pos-4010' and name_en is null;
update public.products set name_en = 'Rich Bake baladi bran bread', name_fr = 'Pain baladi au son Rich Bake' where id = 'pos-4136' and name_en is null;
update public.products set name_en = 'Ahmed El Sheikh plain coffee light 50 g', name_fr = 'Café nature Ahmed El Sheikh clair 50 g' where id = 'pos-4366' and name_en is null;
update public.products set name_en = 'Carefree daily cotton panty liners, 56 pieces', name_fr = 'Protège-slips Carefree coton quotidien, 56 pièces' where id = 'pos-4476' and name_en is null;
update public.products set name_en = 'Carefree Fresh daily cotton panty liners, 56 pieces', name_fr = 'Protège-slips Carefree coton fraîcheur, 56 pièces' where id = 'pos-4477' and name_en is null;
update public.products set name_en = 'Cotton seed', name_fr = 'Graines de coton' where id = 'pos-454' and name_en is null;
update public.products set name_en = 'Garden cress seed', name_fr = 'Graines de cresson alénois' where id = 'pos-455' and name_en is null;
update public.products set name_en = 'Whole sumac', name_fr = 'Sumac en grains' where id = 'pos-456' and name_en is null;
update public.products set name_en = 'Celery seed', name_fr = 'Graines de céleri' where id = 'pos-457' and name_en is null;
update public.products set name_en = 'Parsley seed', name_fr = 'Graines de persil' where id = 'pos-458' and name_en is null;
update public.products set name_en = 'Harmal seed', name_fr = 'Graines de harmal' where id = 'pos-459' and name_en is null;
update public.products set name_en = 'Quinoa seed', name_fr = 'Graines de quinoa' where id = 'pos-460' and name_en is null;
update public.products set name_en = 'Whole cardamom', name_fr = 'Cardamome en grains' where id = 'pos-461' and name_en is null;
update public.products set name_en = 'Ground garlic', name_fr = 'Ail moulu' where id = 'pos-462' and name_en is null;
update public.products set name_en = 'Ground onion', name_fr = 'Oignon moulu' where id = 'pos-463' and name_en is null;
update public.products set name_en = 'Ground cardamom', name_fr = 'Cardamome moulue' where id = 'pos-464' and name_en is null;
update public.products set name_en = 'Maghat fine', name_fr = 'Maghat fin' where id = 'pos-465' and name_en is null;
update public.products set name_en = 'Halfa bar', name_fr = 'Halfa bar' where id = 'pos-466' and name_en is null;
update public.products set name_en = 'Sidr leaves', name_fr = 'Feuilles de sidr' where id = 'pos-467' and name_en is null;
update public.products set name_en = 'Mastic', name_fr = 'Mastic' where id = 'pos-468' and name_en is null;
update public.products set name_en = 'Alum, whole', name_fr = 'Alun en morceaux' where id = 'pos-469' and name_en is null;
update public.products set name_en = 'Alum, ground', name_fr = 'Alun moulu' where id = 'pos-470' and name_en is null;
update public.products set name_en = 'Fankoush plain', name_fr = 'Fankoush nature' where id = 'pos-471' and name_en is null;
update public.products set name_en = 'Fankoush coloured', name_fr = 'Fankoush coloré' where id = 'pos-472' and name_en is null;
update public.products set name_en = 'Black seed', name_fr = 'Graines de nigelle' where id = 'pos-473' and name_en is null;
update public.products set name_en = 'Caraway', name_fr = 'Carvi' where id = 'pos-474' and name_en is null;
update public.products set name_en = 'Local fenugreek', name_fr = 'Fenugrec local' where id = 'pos-475' and name_en is null;
update public.products set name_en = 'Rosemary', name_fr = 'Romarin' where id = 'pos-476' and name_en is null;
update public.products set name_en = 'Sage', name_fr = 'Sauge' where id = 'pos-477' and name_en is null;
update public.products set name_en = 'Chamomile flowers', name_fr = 'Fleurs de camomille' where id = 'pos-478' and name_en is null;
update public.products set name_en = 'Marjoram', name_fr = 'Marjolaine' where id = 'pos-479' and name_en is null;
update public.products set name_en = 'Safflower grade 1', name_fr = 'Carthame qualité 1' where id = 'pos-480' and name_en is null;
