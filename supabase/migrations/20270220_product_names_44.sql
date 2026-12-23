-- 20270220_product_names_44.sql
--
-- Product names, batch 44: rows 81 to 160 of «سناكس», in id order.
-- The department is read as coalesce(category_override, category_id).
--
-- Same rules as batches 1 to 43. The price in the till name is the price
-- column and is not repeated; the flavour and the size stay.
-- Every statement is guarded with "and name_en is null".
--
-- Safe to re-run.

update public.products set name_en = 'Chipsy Ro sweet barbecue', name_fr = 'Chipsy Ro barbecue doux' where id = 'pos-17850' and name_en is null;
update public.products set name_en = 'Chipsy Ro cucumber yoghurt', name_fr = 'Chipsy Ro yaourt concombre' where id = 'pos-17851' and name_en is null;
update public.products set name_en = 'Chipsy Ro butter and spices', name_fr = 'Chipsy Ro beurre et épices' where id = 'pos-17852' and name_en is null;
update public.products set name_en = 'Chipsy Ro tomato and basil', name_fr = 'Chipsy Ro tomate et basilic' where id = 'pos-17853' and name_en is null;
update public.products set name_en = 'Chipsy Ro herbs', name_fr = 'Chipsy Ro herbes' where id = 'pos-17854' and name_en is null;
update public.products set name_en = 'Big Chips Canal salt and vinegar 45 g', name_fr = 'Big Chips Canal sel et vinaigre 45 g' where id = 'pos-17934' and name_en is null;
update public.products set name_en = 'Big Chips kettle cooked 45 g', name_fr = 'Big Chips kettle cooked 45 g' where id = 'pos-17935' and name_en is null;
update public.products set name_en = 'Big Chips kettle cooked spicy cheese 45 g', name_fr = 'Big Chips kettle cooked fromage épicé 45 g' where id = 'pos-17936' and name_en is null;
update public.products set name_en = 'Big Chips salt and vinegar 70 g', name_fr = 'Big Chips sel et vinaigre 70 g' where id = 'pos-17937' and name_en is null;
update public.products set name_en = 'Big Chips sweet chilli 70 g', name_fr = 'Big Chips piment doux 70 g' where id = 'pos-17938' and name_en is null;
update public.products set name_en = 'Big Chips seasoned cheese 70 g', name_fr = 'Big Chips fromage épicé 70 g' where id = 'pos-17939' and name_en is null;
update public.products set name_en = 'Big Chips oriental sausage 70 g', name_fr = 'Big Chips saucisse orientale 70 g' where id = 'pos-17940' and name_en is null;
update public.products set name_en = 'Big Chips Pasha chilli and lemon 70 g', name_fr = 'Big Chips Pasha piment et citron 70 g' where id = 'pos-17941' and name_en is null;
update public.products set name_en = 'Big Chips Pasha sweet pepper 70 g', name_fr = 'Big Chips Pasha poivron doux 70 g' where id = 'pos-17942' and name_en is null;
update public.products set name_en = 'Big Chips Pasha seasoned cheese 70 g', name_fr = 'Big Chips Pasha fromage épicé 70 g' where id = 'pos-17943' and name_en is null;
update public.products set name_en = 'Chipsy Sabdz Asian chilli 75 g', name_fr = 'Chipsy Sabdz piment asiatique 75 g' where id = 'pos-17965' and name_en is null;
update public.products set name_en = 'Chipsy Sabdz oriental grills flavour 42 g', name_fr = 'Chipsy Sabdz saveur grillades orientales 42 g' where id = 'pos-17967' and name_en is null;
update public.products set name_en = 'Chipsy Sabdz sea salt flavour 75 g', name_fr = 'Chipsy Sabdz saveur sel marin 75 g' where id = 'pos-17971' and name_en is null;
update public.products set name_en = 'Chipsy Sabdz sea salt 75 g', name_fr = 'Chipsy Sabdz sel marin 75 g' where id = 'pos-17983' and name_en is null;
update public.products set name_en = 'Chipsy Sabdz lemon flavour 75 g', name_fr = 'Chipsy Sabdz saveur citron 75 g' where id = 'pos-17984' and name_en is null;
update public.products set name_en = 'Chipsy Sabdz prime ribs 75 g', name_fr = 'Chipsy Sabdz prime ribs 75 g' where id = 'pos-17985' and name_en is null;
update public.products set name_en = 'Chipsy Sabdz cheese twist 75 g', name_fr = 'Chipsy Sabdz twist fromage 75 g' where id = 'pos-17986' and name_en is null;
update public.products set name_en = 'Chipsy Sabdz cheese truffle 75 g', name_fr = 'Chipsy Sabdz truffe fromage 75 g' where id = 'pos-17987' and name_en is null;
update public.products set name_en = 'Chipsy Sabdz tomato bruschetta 75 g', name_fr = 'Chipsy Sabdz bruschetta tomate 75 g' where id = 'pos-17988' and name_en is null;
update public.products set name_en = 'Chipsy Sabdz sour cream and onion 75 g', name_fr = 'Chipsy Sabdz crème acidulée et oignon 75 g' where id = 'pos-17989' and name_en is null;
update public.products set name_en = 'Chipsy Sabdz vinegar and watermelon 75 g', name_fr = 'Chipsy Sabdz vinaigre et pastèque 75 g' where id = 'pos-17990' and name_en is null;
update public.products set name_en = 'Chipsy Forno hot pepper and cheese 45 g', name_fr = 'Chipsy Forno piment fort et fromage 45 g' where id = 'pos-17993' and name_en is null;
update public.products set name_en = 'Chipsy Forno French cheese 45 g', name_fr = 'Chipsy Forno fromage français 45 g' where id = 'pos-17994' and name_en is null;
update public.products set name_en = 'Chipsy Forno French cheese 45 g', name_fr = 'Chipsy Forno fromage français 45 g' where id = 'pos-17995' and name_en is null;
update public.products set name_en = 'Chipsy Forno tomato and basil 45 g', name_fr = 'Chipsy Forno tomate et basilic 45 g' where id = 'pos-17996' and name_en is null;
update public.products set name_en = 'Chipsy Forno sweet pepper and cheese 45 g', name_fr = 'Chipsy Forno poivron doux et fromage 45 g' where id = 'pos-17997' and name_en is null;
update public.products set name_en = 'Chipsy Tiger Excellence tomato and creamy cheese 95 g', name_fr = 'Chipsy Tiger Excellence tomate et fromage crémeux 95 g' where id = 'pos-18024' and name_en is null;
update public.products set name_en = 'Chipsy Tiger Excellence jalapeño ketchup 95 g', name_fr = 'Chipsy Tiger Excellence ketchup jalapeño 95 g' where id = 'pos-18025' and name_en is null;
update public.products set name_en = 'Chipsy Tiger Excellence smoked salmon 95 g', name_fr = 'Chipsy Tiger Excellence saumon fumé 95 g' where id = 'pos-18026' and name_en is null;
update public.products set name_en = 'Chipsy Tiger Excellence sweet lemon 65 g', name_fr = 'Chipsy Tiger Excellence citron doux 65 g' where id = 'pos-18045' and name_en is null;
update public.products set name_en = 'Chipsy Ro kettle cooked sweet chilli 48 g', name_fr = 'Chipsy Ro kettle cooked piment doux 48 g' where id = 'pos-18069' and name_en is null;
update public.products set name_en = 'Chipsy Ro kettle cooked sour cream and onion 48 g', name_fr = 'Chipsy Ro kettle cooked crème acidulée et oignon 48 g' where id = 'pos-18070' and name_en is null;
update public.products set name_en = 'Chipsy Ro kettle cooked salt and vinegar 48 g', name_fr = 'Chipsy Ro kettle cooked sel et vinaigre 48 g' where id = 'pos-18071' and name_en is null;
update public.products set name_en = 'Chipsy Ro kettle cooked with jalapeño 48 g', name_fr = 'Chipsy Ro kettle cooked au jalapeño 48 g' where id = 'pos-18072' and name_en is null;
update public.products set name_en = 'Chipsy Ro kettle cooked with sweet lemon 48 g', name_fr = 'Chipsy Ro kettle cooked au citron doux 48 g' where id = 'pos-18073' and name_en is null;
update public.products set name_en = 'Chipsy Ro kettle cooked with wasabi 48 g', name_fr = 'Chipsy Ro kettle cooked au wasabi 48 g' where id = 'pos-18074' and name_en is null;
update public.products set name_en = 'Chipsy Ro kettle cooked On Fire 48 g', name_fr = 'Chipsy Ro kettle cooked On Fire 48 g' where id = 'pos-18075' and name_en is null;
update public.products set name_en = 'Chipsy Ro kettle cooked cheese flavour 48 g', name_fr = 'Chipsy Ro kettle cooked saveur fromage 48 g' where id = 'pos-18076' and name_en is null;
update public.products set name_en = 'Chipsy Argentine steak and sauce', name_fr = 'Chipsy steak et sauce argentine' where id = 'pos-18235' and name_en is null;
update public.products set name_en = 'Big Chips seasoned cheese 70 g', name_fr = 'Big Chips fromage épicé 70 g' where id = 'pos-18644' and name_en is null;
update public.products set name_en = 'Big Chips sour cream 70 g', name_fr = 'Big Chips crème acidulée 70 g' where id = 'pos-18645' and name_en is null;
update public.products set name_en = 'Big Chips ketchup 70 g', name_fr = 'Big Chips ketchup 70 g' where id = 'pos-18646' and name_en is null;
update public.products set name_en = 'Big Chips Himalayan salt', name_fr = 'Big Chips sel de l''Himalaya' where id = 'pos-18648' and name_en is null;
update public.products set name_en = 'Big Chips red cheese', name_fr = 'Big Chips fromage rouge' where id = 'pos-18649' and name_en is null;
update public.products set name_en = 'Bingo Chips barbecue flavour 40 g', name_fr = 'Bingo Chips saveur barbecue 40 g' where id = 'pos-18664' and name_en is null;
update public.products set name_en = 'Bingo Chips tomato flavour 40 g', name_fr = 'Bingo Chips saveur tomate 40 g' where id = 'pos-18665' and name_en is null;
update public.products set name_en = 'Bingo Chips spicy chicken flavour 40 g', name_fr = 'Bingo Chips saveur poulet épicé 40 g' where id = 'pos-18666' and name_en is null;
update public.products set name_en = 'Bingo Chips lemon and hot pepper flavour 40 g', name_fr = 'Bingo Chips saveur citron et piment fort 40 g' where id = 'pos-18667' and name_en is null;
update public.products set name_en = 'Bingo Chips original flavour 40 g', name_fr = 'Bingo Chips saveur originale 40 g' where id = 'pos-18668' and name_en is null;
update public.products set name_en = 'Bingo Chips salt and vinegar flavour 40 g', name_fr = 'Bingo Chips saveur sel et vinaigre 40 g' where id = 'pos-18669' and name_en is null;
update public.products set name_en = 'Bingo Chips sour cream flavour 40 g', name_fr = 'Bingo Chips saveur crème acidulée 40 g' where id = 'pos-18670' and name_en is null;
update public.products set name_en = 'Chipsy Wavy chicken with hot sauce', name_fr = 'Chipsy Wavy poulet sauce piquante' where id = 'pos-19024' and name_en is null;
update public.products set name_en = 'Chipsy Wavy ranch with cheese and a lemon kick', name_fr = 'Chipsy Wavy ranch fromage et pointe de citron' where id = 'pos-19025' and name_en is null;
update public.products set name_en = 'Chipsy Ro pickled cucumber flavour', name_fr = 'Chipsy Ro saveur concombre mariné' where id = 'pos-19045' and name_en is null;
update public.products set name_en = 'Chipsy Ro meat with onion', name_fr = 'Chipsy Ro viande aux oignons' where id = 'pos-19046' and name_en is null;
update public.products set name_en = 'Big Chips fiery lemon', name_fr = 'Big Chips citron enflammé' where id = 'pos-19195' and name_en is null;
update public.products set name_en = 'Chipsy Wavy lemon coriander', name_fr = 'Chipsy Wavy citron coriandre' where id = 'pos-19290' and name_en is null;
update public.products set name_en = 'Chipsy Forno French cheese', name_fr = 'Chipsy Forno fromage français' where id = 'pos-19291' and name_en is null;
update public.products set name_en = 'Chipsy Crunchy chicken', name_fr = 'Chipsy Crunchy poulet' where id = 'pos-19292' and name_en is null;
update public.products set name_en = 'Chipsy Crunchy sausage', name_fr = 'Chipsy Crunchy saucisse' where id = 'pos-19293' and name_en is null;
update public.products set name_en = 'Chipsy Sabdz sea salt flavour 100 g', name_fr = 'Chipsy Sabdz saveur sel marin 100 g' where id = 'pos-19371' and name_en is null;
update public.products set name_en = 'Big Chips kettle cooked Heat Wave 60 g', name_fr = 'Big Chips kettle cooked Heat Wave 60 g' where id = 'pos-19429' and name_en is null;
update public.products set name_en = 'Chipsy Ro salt', name_fr = 'Chipsy Ro sel' where id = 'pos-19728' and name_en is null;
update public.products set name_en = 'Chipsy Ro sweet chilli', name_fr = 'Chipsy Ro piment doux' where id = 'pos-19729' and name_en is null;
update public.products set name_en = 'Chipsy Ro salt and vinegar', name_fr = 'Chipsy Ro sel et vinaigre' where id = 'pos-19730' and name_en is null;
update public.products set name_en = 'Jaguar Veggie Chips soft salt', name_fr = 'Jaguar Veggie Chips sel doux' where id = 'pos-19772' and name_en is null;
update public.products set name_en = 'Jaguar Veggie Chips sour cream', name_fr = 'Jaguar Veggie Chips crème acidulée' where id = 'pos-19773' and name_en is null;
update public.products set name_en = 'Jaguar Veggie Chips vegetables', name_fr = 'Jaguar Veggie Chips légumes' where id = 'pos-19774' and name_en is null;
update public.products set name_en = 'Chipsy Wavy beef fajita', name_fr = 'Chipsy Wavy fajita bœuf' where id = 'pos-19902' and name_en is null;
update public.products set name_en = 'Chipsy Wavy Italian tomato', name_fr = 'Chipsy Wavy tomate italienne' where id = 'pos-19903' and name_en is null;
update public.products set name_en = 'Chipsy Wavy smoked cheese', name_fr = 'Chipsy Wavy fromage fumé' where id = 'pos-19904' and name_en is null;
update public.products set name_en = 'Long Chips sriracha mayonnaise 75 g', name_fr = 'Long Chips mayonnaise sriracha 75 g' where id = 'pos-19935' and name_en is null;
update public.products set name_en = 'Long Chips sweet and sour 75 g', name_fr = 'Long Chips aigre-doux 75 g' where id = 'pos-19936' and name_en is null;
update public.products set name_en = 'Chipsy Wavy beef fajita', name_fr = 'Chipsy Wavy fajita bœuf' where id = 'pos-19999' and name_en is null;
update public.products set name_en = 'Chipsy Wavy sweet pepper', name_fr = 'Chipsy Wavy poivron doux' where id = 'pos-20000' and name_en is null;
