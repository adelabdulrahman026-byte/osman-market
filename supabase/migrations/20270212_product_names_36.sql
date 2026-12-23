-- 20270212_product_names_36.sql
--
-- Product names, batch 36: the last 32 unnamed rows of «جبن», in id order,
-- pos-4949 through pos-9703. With batches 33 to 35 that closes the department:
-- 272 rows in the live list tonight.
--
-- Same rules as batches 1 to 35: the Arabic name is never touched, sizes keep
-- their unit, brand names stay as the brand writes them, and the English reads
-- as a natural name where the till writes it type-first. Every statement is
-- guarded with "and name_en is null", so a hand correction is never
-- overwritten.
--
-- Safe to re-run.

update public.products set name_en = 'Domty Plus pastirma feta 500 g', name_fr = 'Feta pastirma Domty Plus 500 g' where id = 'pos-4949' and name_en is null;
update public.products set name_en = 'Obour Land feta 500 g', name_fr = 'Feta Obour Land 500 g' where id = 'pos-5005' and name_en is null;
update public.products set name_en = 'Obour Land feta 250 g', name_fr = 'Feta Obour Land 250 g' where id = 'pos-5006' and name_en is null;
update public.products set name_en = 'Domty cheddar feta 500 g', name_fr = 'Feta cheddar Domty 500 g' where id = 'pos-5518' and name_en is null;
update public.products set name_en = 'El Asdekaa natural mozzarella 900 g', name_fr = 'Mozzarella naturelle El Asdekaa 900 g' where id = 'pos-6288' and name_en is null;
update public.products set name_en = 'Domty fino bread, plain', name_fr = 'Pain fino Domty, nature' where id = 'pos-6555' and name_en is null;
update public.products set name_en = 'Cheese mix 125 g', name_fr = 'Mix de fromages 125 g' where id = 'pos-7483' and name_en is null;
update public.products set name_en = 'Loose mozzarella 125 g', name_fr = 'Mozzarella en vrac 125 g' where id = 'pos-7484' and name_en is null;
update public.products set name_en = 'Chocolate, by weight, 200 g', name_fr = 'Chocolat au poids 200 g' where id = 'pos-7494' and name_en is null;
update public.products set name_en = 'Rotana New Zealand butter 100 g', name_fr = 'Beurre néo-zélandais Rotana 100 g' where id = 'pos-7504' and name_en is null;
update public.products set name_en = 'Domty light-salt cheese 250 g', name_fr = 'Fromage peu salé Domty 250 g' where id = 'pos-7511' and name_en is null;
update public.products set name_en = 'Cottage cheese 250 g', name_fr = 'Fromage blanc 250 g' where id = 'pos-7527' and name_en is null;
update public.products set name_en = 'Rickford cheese 125 g', name_fr = 'Fromage Rickford 125 g' where id = 'pos-7528' and name_en is null;
update public.products set name_en = 'Aged cheese, dry, 250 g', name_fr = 'Fromage affiné, sec, 250 g' where id = 'pos-7531' and name_en is null;
update public.products set name_en = 'Kiri cheese 250 g', name_fr = 'Fromage Kiri 250 g' where id = 'pos-7535' and name_en is null;
update public.products set name_en = 'Romi cheese, medium, 125 g', name_fr = 'Fromage romi, moyen, 125 g' where id = 'pos-7537' and name_en is null;
update public.products set name_en = 'Romi cheese, aged, 125 g', name_fr = 'Fromage romi, affiné, 125 g' where id = 'pos-7538' and name_en is null;
update public.products set name_en = 'Romi cheese with bottarga 125 g', name_fr = 'Fromage romi à la boutargue 125 g' where id = 'pos-7539' and name_en is null;
update public.products set name_en = 'Imported Dutch red cheese 125 g', name_fr = 'Fromage hollandais importé rouge 125 g' where id = 'pos-7540' and name_en is null;
update public.products set name_en = 'El Asdekaa light-salt cheese 250 g', name_fr = 'Fromage peu salé El Asdekaa 250 g' where id = 'pos-7555' and name_en is null;
update public.products set name_en = 'Avanti smoked cheddar 125 g', name_fr = 'Cheddar fumé Avanti 125 g' where id = 'pos-7558' and name_en is null;
update public.products set name_en = 'El Asdekaa natural mozzarella 200 g', name_fr = 'Mozzarella naturelle El Asdekaa 200 g' where id = 'pos-8215' and name_en is null;
update public.products set name_en = 'Rhodes Flemish cheese 250 g', name_fr = 'Fromage flamand Rhodes 250 g' where id = 'pos-8531' and name_en is null;
update public.products set name_en = 'Rhodes Flemish cheese 500 g', name_fr = 'Fromage flamand Rhodes 500 g' where id = 'pos-8532' and name_en is null;
update public.products set name_en = 'Avanti romi cheddar 125 g', name_fr = 'Cheddar romi Avanti 125 g' where id = 'pos-8584' and name_en is null;
update public.products set name_en = 'Avanti smoked pepper cheddar 125 g', name_fr = 'Cheddar fumé au poivre Avanti 125 g' where id = 'pos-8585' and name_en is null;
update public.products set name_en = 'Domty creamy pastirma cheese 220 g', name_fr = 'Fromage crémeux pastirma Domty 220 g' where id = 'pos-9118' and name_en is null;
update public.products set name_en = 'Domty creamy burger cheese 220 g', name_fr = 'Fromage crémeux burger Domty 220 g' where id = 'pos-9119' and name_en is null;
update public.products set name_en = 'El Atibba natural mozzarella 200 g', name_fr = 'Mozzarella naturelle El Atibba 200 g' where id = 'pos-9261' and name_en is null;
update public.products set name_en = 'El Atibba natural mozzarella 500 g', name_fr = 'Mozzarella naturelle El Atibba 500 g' where id = 'pos-9262' and name_en is null;
update public.products set name_en = 'El Atibba natural mozzarella 1 kg', name_fr = 'Mozzarella naturelle El Atibba 1 kg' where id = 'pos-9263' and name_en is null;
update public.products set name_en = 'Milky mozzarella 200 g', name_fr = 'Mozzarella Milky 200 g' where id = 'pos-9703' and name_en is null;
