-- 20270234_product_names_58.sql
--
-- Product names, batch 58: the first 80 unnamed rows of «أعشاب عثمان», in id order.
-- The department is read as coalesce(category_override, category_id).
--
-- Same rules as batches 1 to 57. These are the loose attar rows sold by weight,
-- so the note comes first and the weight second, in the same order as the till.
-- ناعم is ground and حصي is whole. A طبق in unit2_label is the dish the scoop is
-- weighed into and stays data.
-- Every statement is guarded with "and name_en is null".
--
-- Safe to re-run.

update public.products set name_en = 'Ground breadcrumbs', name_fr = 'Chapelure moulue' where id = 'pos-4728' and name_en is null;
update public.products set name_en = 'Bitter lupin', name_fr = 'Lupin amer' where id = 'pos-4805' and name_en is null;
update public.products set name_en = 'Egyptian raisins', name_fr = 'Raisins secs égyptiens' where id = 'pos-5647' and name_en is null;
update public.products set name_en = 'Vanilla bottle', name_fr = 'Flacon de vanille' where id = 'pos-7379' and name_en is null;
update public.products set name_en = 'Yellow corn flour', name_fr = 'Farine de maïs jaune' where id = 'pos-7398' and name_en is null;
update public.products set name_en = 'Yansoun Star anise 50 g', name_fr = 'Anis étoilé Yansoun 50 g' where id = 'pos-7595' and name_en is null;
update public.products set name_en = 'Sidr leaves 125 g', name_fr = 'Feuilles de sidr 125 g' where id = 'pos-7598' and name_en is null;
update public.products set name_en = 'Guava leaves 250 g', name_fr = 'Feuilles de goyave 250 g' where id = 'pos-7600' and name_en is null;
update public.products set name_en = 'Mint 125 g', name_fr = 'Menthe 125 g' where id = 'pos-7601' and name_en is null;
update public.products set name_en = 'Starch 500 g', name_fr = 'Fécule 500 g' where id = 'pos-7603' and name_en is null;
update public.products set name_en = 'Upper Egyptian molokhia 250 g', name_fr = 'Mloukhia saïdie 250 g' where id = 'pos-7604' and name_en is null;
update public.products set name_en = 'Melissa 50 g', name_fr = 'Mélisse 50 g' where id = 'pos-7605' and name_en is null;
update public.products set name_en = 'Lemon salt 125 g', name_fr = 'Sel citronné 125 g' where id = 'pos-7606' and name_en is null;
update public.products set name_en = 'Almond nuts 125 g', name_fr = 'Amandes 125 g' where id = 'pos-7607' and name_en is null;
update public.products set name_en = 'Sahlab nuts 125 g', name_fr = 'Fruits secs pour sahlab 125 g' where id = 'pos-7608' and name_en is null;
update public.products set name_en = 'Mixed flavour enhancers 125 g', name_fr = 'Exhausteurs de goût mélangés 125 g' where id = 'pos-7610' and name_en is null;
update public.products set name_en = 'Maghat fine 125 g', name_fr = 'Maghat fin 125 g' where id = 'pos-7611' and name_en is null;
update public.products set name_en = 'Mastic 5 g', name_fr = 'Mastic 5 g' where id = 'pos-7612' and name_en is null;
update public.products set name_en = 'Sage 125 g', name_fr = 'Sauge 125 g' where id = 'pos-7613' and name_en is null;
update public.products set name_en = 'Local black-eyed beans 500 g', name_fr = 'Cornilles locales 500 g' where id = 'pos-7616' and name_en is null;
update public.products set name_en = 'Singaporean milk powder 125 g', name_fr = 'Lait en poudre de Singapour 125 g' where id = 'pos-7617' and name_en is null;
update public.products set name_en = 'Ground cumin 100 g', name_fr = 'Cumin moulu 100 g' where id = 'pos-7619' and name_en is null;
update public.products set name_en = 'Indian whole cumin 100 g', name_fr = 'Cumin en grains indien 100 g' where id = 'pos-7620' and name_en is null;
update public.products set name_en = 'Local whole coriander 125 g', name_fr = 'Coriandre en grains locale 125 g' where id = 'pos-7622' and name_en is null;
update public.products set name_en = 'Raw chantilly cream 125 g', name_fr = 'Crème chantilly brute 125 g' where id = 'pos-7623' and name_en is null;
update public.products set name_en = 'Ground turmeric 125 g', name_fr = 'Curcuma moulu 125 g' where id = 'pos-7624' and name_en is null;
update public.products set name_en = 'Hibiscus 125 g', name_fr = 'Hibiscus 125 g' where id = 'pos-7625' and name_en is null;
update public.products set name_en = 'Crispy 250 g', name_fr = 'Crispy 250 g' where id = 'pos-7626' and name_en is null;
update public.products set name_en = 'Caraway 250 g', name_fr = 'Carvi 250 g' where id = 'pos-7628' and name_en is null;
update public.products set name_en = 'Raw cocoa 125 g', name_fr = 'Cacao brut 125 g' where id = 'pos-7630' and name_en is null;
update public.products set name_en = 'Indian curry 125 g', name_fr = 'Curry indien 125 g' where id = 'pos-7631' and name_en is null;
update public.products set name_en = 'Pomegranate peel 125 g', name_fr = 'Écorce de grenade 125 g' where id = 'pos-7632' and name_en is null;
update public.products set name_en = 'Ground cinnamon 125 g', name_fr = 'Cannelle moulue 125 g' where id = 'pos-7635' and name_en is null;
update public.products set name_en = 'Cinnamon sticks 100 g', name_fr = 'Bâtons de cannelle 100 g' where id = 'pos-7636' and name_en is null;
update public.products set name_en = 'Vegeta hot 250 g', name_fr = 'Vegeta fort 250 g' where id = 'pos-7637' and name_en is null;
update public.products set name_en = 'Vegeta mild 250 g', name_fr = 'Vegeta doux 250 g' where id = 'pos-7638' and name_en is null;
update public.products set name_en = 'Soy beans 250 g', name_fr = 'Fèves de soja 250 g' where id = 'pos-7640' and name_en is null;
update public.products set name_en = 'Local fava beans 500 g', name_fr = 'Fèves locales 500 g' where id = 'pos-7641' and name_en is null;
update public.products set name_en = 'Fankoush plain 500 g', name_fr = 'Fankoush nature 500 g' where id = 'pos-7642' and name_en is null;
update public.products set name_en = 'Fankoush coloured 500 g', name_fr = 'Fankoush coloré 500 g' where id = 'pos-7643' and name_en is null;
update public.products set name_en = 'Ground black pepper 100 g', name_fr = 'Poivre noir moulu 100 g' where id = 'pos-7644' and name_en is null;
update public.products set name_en = 'Whole black pepper 100 g', name_fr = 'Poivre noir en grains 100 g' where id = 'pos-7645' and name_en is null;
update public.products set name_en = 'Flaris 250 g', name_fr = 'Flaris 250 g' where id = 'pos-7648' and name_en is null;
update public.products set name_en = 'Green freekeh 250 g', name_fr = 'Freekeh vert 250 g' where id = 'pos-7649' and name_en is null;
update public.products set name_en = 'Liquid vanilla bottle', name_fr = 'Flacon de vanille liquide' where id = 'pos-7650' and name_en is null;
update public.products set name_en = 'Raw vanilla powder 20 g', name_fr = 'Vanille en poudre brute 20 g' where id = 'pos-7651' and name_en is null;
update public.products set name_en = 'Coloured vermicelli 250 g', name_fr = 'Vermicelles colorés 250 g' where id = 'pos-7654' and name_en is null;
update public.products set name_en = 'Belila wheat 500 g', name_fr = 'Blé pour bélila 500 g' where id = 'pos-7655' and name_en is null;
update public.products set name_en = 'Safflower grade 2, 125 g', name_fr = 'Carthame qualité 2, 125 g' where id = 'pos-7656' and name_en is null;
update public.products set name_en = 'Safflower grade 1, 50 g', name_fr = 'Carthame qualité 1, 50 g' where id = 'pos-7657' and name_en is null;
update public.products set name_en = 'Liquorice root 125 g', name_fr = 'Réglisse 125 g' where id = 'pos-7658' and name_en is null;
update public.products set name_en = 'Yellow lentils 500 g', name_fr = 'Lentilles jaunes 500 g' where id = 'pos-7660' and name_en is null;
update public.products set name_en = 'Aloe 50 g', name_fr = 'Aloès 50 g' where id = 'pos-7661' and name_en is null;
update public.products set name_en = 'Raw white chocolate 125 g', name_fr = 'Chocolat blanc brut 125 g' where id = 'pos-7663' and name_en is null;
update public.products set name_en = 'Chia seeds 100 g', name_fr = 'Graines de chia 100 g' where id = 'pos-7664' and name_en is null;
update public.products set name_en = 'Whole oats 500 g', name_fr = 'Avoine en grains 500 g' where id = 'pos-7665' and name_en is null;
update public.products set name_en = 'Barley 500 g', name_fr = 'Orge 500 g' where id = 'pos-7667' and name_en is null;
update public.products set name_en = 'Alum, whole 125 g', name_fr = 'Alun en morceaux 125 g' where id = 'pos-7684' and name_en is null;
update public.products set name_en = 'White sesame 250 g', name_fr = 'Sésame blanc 250 g' where id = 'pos-7690' and name_en is null;
update public.products set name_en = 'Wild thyme 125 g', name_fr = 'Thym sauvage 125 g' where id = 'pos-7697' and name_en is null;
update public.products set name_en = 'Chamomile flowers 100 g', name_fr = 'Fleurs de camomille 100 g' where id = 'pos-7698' and name_en is null;
update public.products set name_en = 'Rhubarb 100 g', name_fr = 'Rhubarbe 100 g' where id = 'pos-7700' and name_en is null;
update public.products set name_en = 'Popcorn corn 500 g', name_fr = 'Maïs à pop-corn 500 g' where id = 'pos-7701' and name_en is null;
update public.products set name_en = 'Rose petals 100 g', name_fr = 'Pétales de rose 100 g' where id = 'pos-7702' and name_en is null;
update public.products set name_en = 'Dankar 250 g', name_fr = 'Dankar 250 g' where id = 'pos-7703' and name_en is null;
update public.products set name_en = 'Ground galangal 100 g', name_fr = 'Galanga moulu 100 g' where id = 'pos-7711' and name_en is null;
update public.products set name_en = 'Halfa bar 250 g', name_fr = 'Halfa bar 250 g' where id = 'pos-7714' and name_en is null;
update public.products set name_en = 'Seasoned fenugreek 250 g', name_fr = 'Fenugrec épicé 250 g' where id = 'pos-7715' and name_en is null;
update public.products set name_en = 'Ground fenugreek 250 g', name_fr = 'Fenugrec moulu 250 g' where id = 'pos-7716' and name_en is null;
update public.products set name_en = 'Harmal seed 125 g', name_fr = 'Graines de harmal 125 g' where id = 'pos-7718' and name_en is null;
update public.products set name_en = 'Whole cardamom 30 g', name_fr = 'Cardamome en grains 30 g' where id = 'pos-7721' and name_en is null;
update public.products set name_en = 'Habbash maghat 250 g', name_fr = 'Habbash maghat 250 g' where id = 'pos-7723' and name_en is null;
update public.products set name_en = 'Garden cress seeds 250 g', name_fr = 'Graines de cresson alénois 250 g' where id = 'pos-7724' and name_en is null;
update public.products set name_en = 'Gelatin 100 g', name_fr = 'Gélatine 100 g' where id = 'pos-7728' and name_en is null;
update public.products set name_en = 'Fine coconut 125 g', name_fr = 'Noix de coco fine 125 g' where id = 'pos-7731' and name_en is null;
update public.products set name_en = 'Coarse coconut 125 g', name_fr = 'Noix de coco concassée 125 g' where id = 'pos-7732' and name_en is null;
update public.products set name_en = 'Whole ginger 100 g', name_fr = 'Gingembre en morceaux 100 g' where id = 'pos-7734' and name_en is null;
update public.products set name_en = 'Ground garlic 125 g', name_fr = 'Ail moulu 125 g' where id = 'pos-7735' and name_en is null;
update public.products set name_en = 'Linden leaves 30 g', name_fr = 'Feuilles de tilleul 30 g' where id = 'pos-7736' and name_en is null;
update public.products set name_en = 'Green coffee beans 100 g', name_fr = 'Café vert en grains 100 g' where id = 'pos-7739' and name_en is null;
