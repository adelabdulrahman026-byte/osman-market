-- 20270209_product_names_33.sql
--
-- Product names, batch 33: the first 80 unnamed rows of «جبن» (cheese),
-- in id order, pos-11311 through pos-17147.
--
-- Same rules as batches 1 to 32: the Arabic name is never touched, sizes keep
-- their unit, brand names stay as the brand writes them, a price inside the
-- source name stays in the price column, and French writes decimals with a
-- comma. Every statement is guarded with "and name_en is null", so a hand
-- correction is never overwritten.
--
-- Safe to re-run.

update public.products set name_en = 'Imported Dutch red cheese', name_fr = 'Fromage hollandais importé rouge' where id = 'pos-11311' and name_en is null;
update public.products set name_en = 'Ta''ma cheese triangles, 8 pieces', name_fr = 'Triangles de fromage Ta''ma, 8 pièces' where id = 'pos-1157' and name_en is null;
update public.products set name_en = 'Kiri La Vache triangles, 8 pieces, original', name_fr = 'Triangles Kiri La Vache, 8 pièces, original' where id = 'pos-11643' and name_en is null;
update public.products set name_en = 'Fun Day Stix cheese 40 g', name_fr = 'Stix Fun Day fromage 40 g' where id = 'pos-12040' and name_en is null;
update public.products set name_en = 'Obour Land olive cheese 250 g', name_fr = 'Fromage aux olives Obour Land 250 g' where id = 'pos-12472' and name_en is null;
update public.products set name_en = 'Obour Land olive cheese 500 g', name_fr = 'Fromage aux olives Obour Land 500 g' where id = 'pos-12473' and name_en is null;
update public.products set name_en = 'Obour Land feta with romi flavour 250 g', name_fr = 'Feta saveur romi Obour Land 250 g' where id = 'pos-12476' and name_en is null;
update public.products set name_en = 'Obour Land feta with romi flavour 500 g', name_fr = 'Feta saveur romi Obour Land 500 g' where id = 'pos-12478' and name_en is null;
update public.products set name_en = 'Obour Land white cheese with pastirma flavour 500 g', name_fr = 'Fromage blanc saveur pastirma Obour Land 500 g' where id = 'pos-12713' and name_en is null;
update public.products set name_en = 'Shahiya light-salt cheese, by weight', name_fr = 'Fromage peu salé Shahiya, au poids' where id = 'pos-12786' and name_en is null;
update public.products set name_en = 'El Asdekaa cheddar cheese spread 270 g', name_fr = 'Tartinable cheddar El Asdekaa 270 g' where id = 'pos-13220' and name_en is null;
update public.products set name_en = 'El Asdekaa cream cheese spread 270 g', name_fr = 'Tartinable crème El Asdekaa 270 g' where id = 'pos-13222' and name_en is null;
update public.products set name_en = 'Dina Farms soft white cheese 500 g, with olives', name_fr = 'Fromage blanc mou Dina Farms 500 g, aux olives' where id = 'pos-13235' and name_en is null;
update public.products set name_en = 'Puffs Cheetos pepperoni and cheese', name_fr = 'Puffs Cheetos pepperoni et fromage' where id = 'pos-13434' and name_en is null;
update public.products set name_en = 'Almarai cream cheese, 6 pieces', name_fr = 'Fromage à la crème Almarai, 6 pièces' where id = 'pos-13818' and name_en is null;
update public.products set name_en = 'Almarai cream cheese, 12 pieces', name_fr = 'Fromage à la crème Almarai, 12 pièces' where id = 'pos-13819' and name_en is null;
update public.products set name_en = 'Almarai cream cheese 500 g', name_fr = 'Fromage à la crème Almarai 500 g' where id = 'pos-13820' and name_en is null;
update public.products set name_en = 'Almarai cream cheese 200 g', name_fr = 'Fromage à la crème Almarai 200 g' where id = 'pos-13821' and name_en is null;
update public.products set name_en = 'Gawda Egyptian cheese, by weight', name_fr = 'Fromage égyptien Gawda, au poids' where id = 'pos-13928' and name_en is null;
update public.products set name_en = 'Milcana cheese triangles, 8 pieces', name_fr = 'Triangles de fromage Milcana, 8 pièces' where id = 'pos-13997' and name_en is null;
update public.products set name_en = 'Almarai feta cheese 500 g', name_fr = 'Feta Almarai 500 g' where id = 'pos-14078' and name_en is null;
update public.products set name_en = 'Almarai romi feta cheese 500 g', name_fr = 'Feta romi Almarai 500 g' where id = 'pos-14079' and name_en is null;
update public.products set name_en = 'Almarai cheddar feta cheese 500 g', name_fr = 'Feta cheddar Almarai 500 g' where id = 'pos-14080' and name_en is null;
update public.products set name_en = 'Jaguar Puffs sweet cheese', name_fr = 'Jaguar Puffs fromage doux' where id = 'pos-14314' and name_en is null;
update public.products set name_en = 'El Asdekaa cream cheese spread 500 g', name_fr = 'Tartinable crème El Asdekaa 500 g' where id = 'pos-14434' and name_en is null;
update public.products set name_en = 'El Asdekaa cheddar cheese spread 500 g', name_fr = 'Tartinable cheddar El Asdekaa 500 g' where id = 'pos-14435' and name_en is null;
update public.products set name_en = 'Avanti cheddar cheese, all flavours, by weight', name_fr = 'Fromage cheddar Avanti, tous parfums, au poids' where id = 'pos-14437' and name_en is null;
update public.products set name_en = 'Yobo Less natural cream cheese 225 g', name_fr = 'Fromage frais nature Yobo Less 225 g' where id = 'pos-14471' and name_en is null;
update public.products set name_en = 'Abu El Walad cheese spread 100 g', name_fr = 'Tartinable Abu El Walad 100 g' where id = 'pos-14599' and name_en is null;
update public.products set name_en = 'Theo spread sandwich 320 g, parmesan and garlic cheese', name_fr = 'Sandwich à tartiner Theo 320 g, fromage parmesan et ail' where id = 'pos-14827' and name_en is null;
update public.products set name_en = 'Theo spread sandwich 320 g, jalapeño cheese', name_fr = 'Sandwich à tartiner Theo 320 g, fromage jalapeño' where id = 'pos-14828' and name_en is null;
update public.products set name_en = 'Theo spread sandwich 320 g, cheese mix', name_fr = 'Sandwich à tartiner Theo 320 g, mix de fromages' where id = 'pos-14829' and name_en is null;
update public.products set name_en = 'Badry cheese samosas, 10 pieces', name_fr = 'Samoussas au fromage Badry, 10 pièces' where id = 'pos-14998' and name_en is null;
update public.products set name_en = 'Avanti natural feta cheese 450 g, Atam', name_fr = 'Feta nature Avanti 450 g, Atam' where id = 'pos-15451' and name_en is null;
update public.products set name_en = 'Almarai feta cheese with olives 250 g', name_fr = 'Feta aux olives Almarai 250 g' where id = 'pos-15501' and name_en is null;
update public.products set name_en = 'Almarai feta cheese with olives 500 g', name_fr = 'Feta aux olives Almarai 500 g' where id = 'pos-15502' and name_en is null;
update public.products set name_en = 'Kiri cream cheese squares, 8 pieces', name_fr = 'Carrés de fromage à la crème Kiri, 8 pièces' where id = 'pos-1563' and name_en is null;
update public.products set name_en = 'Kiri cream cheese squares, 12 pieces', name_fr = 'Carrés de fromage à la crème Kiri, 12 pièces' where id = 'pos-1564' and name_en is null;
update public.products set name_en = 'Kiri cream cheese squares, 24 pieces', name_fr = 'Carrés de fromage à la crème Kiri, 24 pièces' where id = 'pos-1565' and name_en is null;
update public.products set name_en = 'Kiri La Vache labneh 150 g', name_fr = 'Labneh Kiri La Vache 150 g' where id = 'pos-1569' and name_en is null;
update public.products set name_en = 'Kiri La Vache spread 150 g', name_fr = 'Tartinable Kiri La Vache 150 g' where id = 'pos-1570' and name_en is null;
update public.products set name_en = 'Doritos nacho cheese 80 g', name_fr = 'Doritos nacho fromage 80 g' where id = 'pos-15807' and name_en is null;
update public.products set name_en = 'Abu El Walad triangles, 16 pieces', name_fr = 'Triangles Abu El Walad, 16 pièces' where id = 'pos-1582' and name_en is null;
update public.products set name_en = 'Yobo Less natural cream cheese with paprika 225 g', name_fr = 'Fromage frais nature Yobo Less au paprika 225 g' where id = 'pos-15838' and name_en is null;
update public.products set name_en = 'Kiri cream cheese squares, 4 pieces', name_fr = 'Carrés de fromage à la crème Kiri, 4 pièces' where id = 'pos-1584' and name_en is null;
update public.products set name_en = 'Kiri labneh 350 g', name_fr = 'Labneh Kiri 350 g' where id = 'pos-1585' and name_en is null;
update public.products set name_en = 'Almarai feta cheese 1 kg', name_fr = 'Feta Almarai 1 kg' where id = 'pos-15855' and name_en is null;
update public.products set name_en = 'Kiri La Vache spread 350 g', name_fr = 'Tartinable Kiri La Vache 350 g' where id = 'pos-1586' and name_en is null;
update public.products set name_en = 'Tiger Excellence smoked cheese', name_fr = 'Tiger Excellence fromage fumé' where id = 'pos-15894' and name_en is null;
update public.products set name_en = 'Kiri La Vache classic triangles, 16 pieces', name_fr = 'Triangles Kiri La Vache classiques, 16 pièces' where id = 'pos-1593' and name_en is null;
update public.products set name_en = 'Kiri La Vache classic triangles, 8 pieces', name_fr = 'Triangles Kiri La Vache classiques, 8 pièces' where id = 'pos-1594' and name_en is null;
update public.products set name_en = 'Kiri La Vache classic, 24 pieces', name_fr = 'Kiri La Vache classique, 24 pièces' where id = 'pos-1595' and name_en is null;
update public.products set name_en = 'Turkish cheddar cheese, by weight', name_fr = 'Fromage cheddar turc, au poids' where id = 'pos-15955' and name_en is null;
update public.products set name_en = 'Labnita cheese triangles, 8 pieces', name_fr = 'Triangles de fromage Labnita, 8 pièces' where id = 'pos-16005' and name_en is null;
update public.products set name_en = 'Kiri cheese squares, 6 pieces, 20% off', name_fr = 'Carrés de fromage Kiri, 6 pièces, -20%' where id = 'pos-16044' and name_en is null;
update public.products set name_en = 'Almarai cheese triangles, 8 pieces', name_fr = 'Triangles de fromage Almarai, 8 pièces' where id = 'pos-16300' and name_en is null;
update public.products set name_en = 'Almarai natural white cheese 500 g, plastic pack', name_fr = 'Fromage blanc nature Almarai 500 g, sachet plastique' where id = 'pos-16422' and name_en is null;
update public.products set name_en = 'Almarai natural white cheese 500 g, plastic pack, Istambouli', name_fr = 'Fromage blanc nature Almarai 500 g, sachet plastique, Istambouli' where id = 'pos-16491' and name_en is null;
update public.products set name_en = 'Almarai Bramley cheese 450 g, plastic pack', name_fr = 'Fromage Bramley Almarai 450 g, sachet plastique' where id = 'pos-16498' and name_en is null;
update public.products set name_en = 'President processed cream cup 240 g', name_fr = 'Fromage fondu President crème 240 g' where id = 'pos-1667' and name_en is null;
update public.products set name_en = 'President processed cheddar cup 240 g', name_fr = 'Fromage fondu President cheddar 240 g' where id = 'pos-1668' and name_en is null;
update public.products set name_en = 'Dina Farms Edam cheese slices 200 g', name_fr = 'Tranches de fromage Edam Dina Farms 200 g' where id = 'pos-16741' and name_en is null;
update public.products set name_en = 'Abu El Walad cheese spread sachet', name_fr = 'Tartinable Abu El Walad sachet' where id = 'pos-16743' and name_en is null;
update public.products set name_en = 'Abu El Walad cheddar cheese spread 100 g', name_fr = 'Tartinable cheddar Abu El Walad 100 g' where id = 'pos-16744' and name_en is null;
update public.products set name_en = 'Almarai feta cheese 125 g', name_fr = 'Feta Almarai 125 g' where id = 'pos-16790' and name_en is null;
update public.products set name_en = 'Almarai romi feta cheese 125 g', name_fr = 'Feta romi Almarai 125 g' where id = 'pos-16791' and name_en is null;
update public.products set name_en = 'Great Foods cheese samosas, 8 pieces', name_fr = 'Samoussas au fromage Great Foods, 8 pièces' where id = 'pos-16827' and name_en is null;
update public.products set name_en = 'Golden cheese mix 400 g', name_fr = 'Mix de fromages Golden 400 g' where id = 'pos-16874' and name_en is null;
update public.products set name_en = 'Golden cheddar cream cheese 500 g', name_fr = 'Fromage à la crème cheddar Golden 500 g' where id = 'pos-16876' and name_en is null;
update public.products set name_en = 'Golden cream cheese 275 g, cream or cheddar', name_fr = 'Fromage à la crème Golden 275 g, crème ou cheddar' where id = 'pos-16877' and name_en is null;
update public.products set name_en = 'Abu El Walad cheese spread 300 g', name_fr = 'Tartinable Abu El Walad 300 g' where id = 'pos-16907' and name_en is null;
update public.products set name_en = 'Kiri La Vache Istambouli cheese 450 g', name_fr = 'Fromage Istambouli Kiri La Vache 450 g' where id = 'pos-16914' and name_en is null;
update public.products set name_en = 'Kiri La Vache Bramley cheese 450 g', name_fr = 'Fromage Bramley Kiri La Vache 450 g' where id = 'pos-16915' and name_en is null;
update public.products set name_en = 'Kiri La Vache feta cheese 450 g', name_fr = 'Feta Kiri La Vache 450 g' where id = 'pos-16916' and name_en is null;
update public.products set name_en = 'President triangles, 8 pieces', name_fr = 'Triangles President, 8 pièces' where id = 'pos-1693' and name_en is null;
update public.products set name_en = 'Yobo Less onion cream cheese 225 g', name_fr = 'Fromage à la crème à l''oignon Yobo Less 225 g' where id = 'pos-16961' and name_en is null;
update public.products set name_en = 'Kiri La Vache cheddar flavour triangles, 8 pieces', name_fr = 'Triangles Kiri La Vache saveur cheddar, 8 pièces' where id = 'pos-17086' and name_en is null;
update public.products set name_en = 'Y J cheese pate 100 g', name_fr = 'Pâté Y J fromage 100 g' where id = 'pos-17097' and name_en is null;
update public.products set name_en = 'Almarai Flemish feta cheese 500 g', name_fr = 'Feta flamande Almarai 500 g' where id = 'pos-17146' and name_en is null;
update public.products set name_en = 'Almarai Flemish feta cheese 250 g', name_fr = 'Feta flamande Almarai 250 g' where id = 'pos-17147' and name_en is null;
