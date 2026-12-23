-- 20270219_product_names_43.sql
--
-- Product names, batch 43: the first 80 unnamed rows of «سناكس», in id order.
-- The department is read as coalesce(category_override, category_id).
--
-- Same rules as batches 1 to 42. The price in the till name («ب 15 ج», «ب 10ج»)
-- is the price column and is not repeated in the name; the flavour stays.
-- Every statement is guarded with "and name_en is null".
--
-- Safe to re-run.

update public.products set name_en = 'Tiger Chips Sticks sour cream', name_fr = 'Sticks Tiger Chips crème acidulée' where id = 'pos-11034' and name_en is null;
update public.products set name_en = 'Chipsy cheese flavour 50 g', name_fr = 'Chipsy saveur fromage 50 g' where id = 'pos-11831' and name_en is null;
update public.products set name_en = 'Twispy baked crisps 60 g', name_fr = 'Crisps cuits Twispy 60 g' where id = 'pos-12746' and name_en is null;
update public.products set name_en = 'Chipsy Heinz burger sauce flavour 95 g', name_fr = 'Chipsy saveur sauce burger Heinz 95 g' where id = 'pos-12764' and name_en is null;
update public.products set name_en = 'Chipsy Crunchy', name_fr = 'Chipsy Crunchy' where id = 'pos-13109' and name_en is null;
update public.products set name_en = 'Big Chips kettle cooked parmesan cheese', name_fr = 'Big Chips kettle cooked fromage parmesan' where id = 'pos-13113' and name_en is null;
update public.products set name_en = 'Chipsy Sabdz Asian chilli 75 g', name_fr = 'Chipsy Sabdz piment asiatique 75 g' where id = 'pos-13187' and name_en is null;
update public.products set name_en = 'Chipsy Forno Greek mix 45 g', name_fr = 'Chipsy Forno mix grec 45 g' where id = 'pos-13883' and name_en is null;
update public.products set name_en = 'Chipsy Kabir El Lamma salt 140 g', name_fr = 'Chipsy Kabir El Lamma sel 140 g' where id = 'pos-14029' and name_en is null;
update public.products set name_en = 'Tiger Chips grilled shrimp', name_fr = 'Tiger Chips crevette grillée' where id = 'pos-14312' and name_en is null;
update public.products set name_en = 'Basma crispy aubergine fingers 400 g', name_fr = 'Doigts d''aubergine croustillants Basma 400 g' where id = 'pos-14332' and name_en is null;
update public.products set name_en = 'Big Chips Pasha tomato 70 g', name_fr = 'Big Chips Pasha tomate 70 g' where id = 'pos-14428' and name_en is null;
update public.products set name_en = 'Chipsy Ro', name_fr = 'Chipsy Ro' where id = 'pos-14650' and name_en is null;
update public.products set name_en = 'Chipsy Ro', name_fr = 'Chipsy Ro' where id = 'pos-14651' and name_en is null;
update public.products set name_en = 'Abu El Walad triangles, 24 pieces', name_fr = 'Triangles Abu El Walad, 24 pièces' where id = 'pos-1579' and name_en is null;
update public.products set name_en = 'Big Chips kettle cooked spicy cheese 95 g', name_fr = 'Big Chips kettle cooked fromage épicé 95 g' where id = 'pos-15893' and name_en is null;
update public.products set name_en = 'Snack & Go 36 g, Bubo with crispy sticks', name_fr = 'Snack & Go 36 g, Bubo aux sticks croustillants' where id = 'pos-16542' and name_en is null;
update public.products set name_en = 'Chipsy Kabir El Lamma chilli and lemon', name_fr = 'Chipsy Kabir El Lamma piment et citron' where id = 'pos-17493' and name_en is null;
update public.products set name_en = 'Chipsy Kabir El Lamma salt', name_fr = 'Chipsy Kabir El Lamma sel' where id = 'pos-17494' and name_en is null;
update public.products set name_en = 'Chipsy Kabir El Lamma salt and vinegar', name_fr = 'Chipsy Kabir El Lamma sel et vinaigre' where id = 'pos-17495' and name_en is null;
update public.products set name_en = 'Chipsy Kabir El Lamma kebab', name_fr = 'Chipsy Kabir El Lamma kebab' where id = 'pos-17496' and name_en is null;
update public.products set name_en = 'Chipsy Kabir El Lamma tomato', name_fr = 'Chipsy Kabir El Lamma tomate' where id = 'pos-17497' and name_en is null;
update public.products set name_en = 'Chipsy Kabir El Lamma meat leaf', name_fr = 'Chipsy Kabir El Lamma feuille de viande' where id = 'pos-17498' and name_en is null;
update public.products set name_en = 'Chipsy Kabir El Lamma Brazilian hot grill', name_fr = 'Chipsy Kabir El Lamma grillade brésilienne piquante' where id = 'pos-17499' and name_en is null;
update public.products set name_en = 'Chipsy Forno Greek mix', name_fr = 'Chipsy Forno mix grec' where id = 'pos-17500' and name_en is null;
update public.products set name_en = 'Chipsy Forno tomato and thyme', name_fr = 'Chipsy Forno tomate et thym' where id = 'pos-17501' and name_en is null;
update public.products set name_en = 'Chipsy salt', name_fr = 'Chipsy sel' where id = 'pos-17506' and name_en is null;
update public.products set name_en = 'Chipsy salt and vinegar', name_fr = 'Chipsy sel et vinaigre' where id = 'pos-17507' and name_en is null;
update public.products set name_en = 'Chipsy chilli and lemon', name_fr = 'Chipsy piment et citron' where id = 'pos-17508' and name_en is null;
update public.products set name_en = 'Chipsy tomato', name_fr = 'Chipsy tomate' where id = 'pos-17509' and name_en is null;
update public.products set name_en = 'Big Chips kettle cooked classic', name_fr = 'Big Chips kettle cooked classique' where id = 'pos-17586' and name_en is null;
update public.products set name_en = 'Big Chips kettle cooked onion steak', name_fr = 'Big Chips kettle cooked steak à l''oignon' where id = 'pos-17587' and name_en is null;
update public.products set name_en = 'Big Chips kettle cooked sour cream and onion', name_fr = 'Big Chips kettle cooked crème acidulée et oignon' where id = 'pos-17589' and name_en is null;
update public.products set name_en = 'Tiger Chips Sticks tomato chilli', name_fr = 'Sticks Tiger Chips tomate piment' where id = 'pos-17595' and name_en is null;
update public.products set name_en = 'Tiger Chips Sticks sea salt and vinegar', name_fr = 'Sticks Tiger Chips sel de mer et vinaigre' where id = 'pos-17596' and name_en is null;
update public.products set name_en = 'Balance Protein sweet chilli crisps 70 g', name_fr = 'Crisps Balance Protein sweet chilli 70 g' where id = 'pos-17598' and name_en is null;
update public.products set name_en = 'Big Chips sweet sauce', name_fr = 'Big Chips sauce douce' where id = 'pos-17600' and name_en is null;
update public.products set name_en = 'Big Chips sweet lemon flavour', name_fr = 'Big Chips saveur citron doux' where id = 'pos-17602' and name_en is null;
update public.products set name_en = 'Big Chips grilled kebab', name_fr = 'Big Chips kebab grillé' where id = 'pos-17604' and name_en is null;
update public.products set name_en = 'Tiger Chips Korean chicken', name_fr = 'Tiger Chips poulet coréen' where id = 'pos-17610' and name_en is null;
update public.products set name_en = 'Big Chips spicy ranch', name_fr = 'Big Chips ranch piquant' where id = 'pos-17611' and name_en is null;
update public.products set name_en = 'Tiger Chips spicy barbecue', name_fr = 'Tiger Chips barbecue piquant' where id = 'pos-17612' and name_en is null;
update public.products set name_en = 'Tiger Chips Max hot', name_fr = 'Tiger Chips Max piquant' where id = 'pos-17613' and name_en is null;
update public.products set name_en = 'Tiger Chips Korean shrimp', name_fr = 'Tiger Chips crevette coréenne' where id = 'pos-17614' and name_en is null;
update public.products set name_en = 'Tiger Chips shrimp', name_fr = 'Tiger Chips crevette' where id = 'pos-17615' and name_en is null;
update public.products set name_en = 'Big Chips Premium kettle cooked seasoned cheese', name_fr = 'Big Chips Premium kettle cooked fromage épicé' where id = 'pos-17641' and name_en is null;
update public.products set name_en = 'Big Chips Premium kettle cooked salt and vinegar', name_fr = 'Big Chips Premium kettle cooked sel et vinaigre' where id = 'pos-17643' and name_en is null;
update public.products set name_en = 'Chipsy chilli and lemon', name_fr = 'Chipsy piment et citron' where id = 'pos-17663' and name_en is null;
update public.products set name_en = 'Chipsy salt and vinegar 60 g', name_fr = 'Chipsy sel et vinaigre 60 g' where id = 'pos-17665' and name_en is null;
update public.products set name_en = 'Chipsy sweet pepper', name_fr = 'Chipsy poivron doux' where id = 'pos-17666' and name_en is null;
update public.products set name_en = 'Chipsy seasoned cheese', name_fr = 'Chipsy fromage épicé' where id = 'pos-17667' and name_en is null;
update public.products set name_en = 'Chipsy charcoal kebab', name_fr = 'Chipsy kebab au charbon' where id = 'pos-17668' and name_en is null;
update public.products set name_en = 'Chipsy Kabir El Lamma seasoned cheese 140 g', name_fr = 'Chipsy Kabir El Lamma fromage épicé 140 g' where id = 'pos-17684' and name_en is null;
update public.products set name_en = 'Chipsy Kabir El Lamma salt and vinegar 140 g', name_fr = 'Chipsy Kabir El Lamma sel et vinaigre 140 g' where id = 'pos-17685' and name_en is null;
update public.products set name_en = 'Chipsy Kabir El Lamma kebab 140 g', name_fr = 'Chipsy Kabir El Lamma kebab 140 g' where id = 'pos-17686' and name_en is null;
update public.products set name_en = 'Chipsy Kabir El Lamma cheese 140 g', name_fr = 'Chipsy Kabir El Lamma fromage 140 g' where id = 'pos-17687' and name_en is null;
update public.products set name_en = 'Chipsy Kabir El Lamma chilli and lemon 140 g', name_fr = 'Chipsy Kabir El Lamma piment et citron 140 g' where id = 'pos-17688' and name_en is null;
update public.products set name_en = 'Chipsy cheese flavour 95 g', name_fr = 'Chipsy saveur fromage 95 g' where id = 'pos-17690' and name_en is null;
update public.products set name_en = 'Chipsy seasoned cheese 95 g', name_fr = 'Chipsy fromage épicé 95 g' where id = 'pos-17691' and name_en is null;
update public.products set name_en = 'Chipsy tomato 95 g', name_fr = 'Chipsy tomate 95 g' where id = 'pos-17692' and name_en is null;
update public.products set name_en = 'Chipsy sweet pepper 95 g', name_fr = 'Chipsy poivron doux 95 g' where id = 'pos-17695' and name_en is null;
update public.products set name_en = 'Chipsy herb chicken 95 g', name_fr = 'Chipsy poulet aux herbes 95 g' where id = 'pos-17696' and name_en is null;
update public.products set name_en = 'Chipsy tomato ketchup 95 g', name_fr = 'Chipsy ketchup tomate 95 g' where id = 'pos-17697' and name_en is null;
update public.products set name_en = 'Chipsy herb chicken 40 g', name_fr = 'Chipsy poulet aux herbes 40 g' where id = 'pos-17698' and name_en is null;
update public.products set name_en = 'Chipsy Wavy lemon and coriander 50 g', name_fr = 'Chipsy Wavy citron et coriandre 50 g' where id = 'pos-17699' and name_en is null;
update public.products set name_en = 'Chipsy Wavy chicken and hot sauce 50 g', name_fr = 'Chipsy Wavy poulet et sauce piquante 50 g' where id = 'pos-17700' and name_en is null;
update public.products set name_en = 'Chipsy kettle cooked honey chicken 50 g', name_fr = 'Chipsy kettle cooked poulet au miel 50 g' where id = 'pos-17701' and name_en is null;
update public.products set name_en = 'Chipsy Wavy ranch with cheese and lemon 50 g', name_fr = 'Chipsy Wavy ranch fromage et citron 50 g' where id = 'pos-17702' and name_en is null;
update public.products set name_en = 'Chipsy Heinz tomato ketchup 50 g', name_fr = 'Chipsy Heinz ketchup tomate 50 g' where id = 'pos-17703' and name_en is null;
update public.products set name_en = 'Chipsy Heinz barbecue sauce 50 g', name_fr = 'Chipsy Heinz sauce barbecue 50 g' where id = 'pos-17704' and name_en is null;
update public.products set name_en = 'Chipsy Heinz burger sauce 50 g', name_fr = 'Chipsy Heinz sauce burger 50 g' where id = 'pos-17705' and name_en is null;
update public.products set name_en = 'Chipsy kettle cooked sour cream 50 g', name_fr = 'Chipsy kettle cooked crème acidulée 50 g' where id = 'pos-17706' and name_en is null;
update public.products set name_en = 'Chipsy kettle cooked pesto parmesan 50 g', name_fr = 'Chipsy kettle cooked pesto parmesan 50 g' where id = 'pos-17707' and name_en is null;
update public.products set name_en = 'Chipsy tomato 40 g', name_fr = 'Chipsy tomate 40 g' where id = 'pos-17712' and name_en is null;
update public.products set name_en = 'Ponky long chips honey barbecue', name_fr = 'Long chips Ponky miel barbecue' where id = 'pos-17827' and name_en is null;
update public.products set name_en = 'Ponky long chips original', name_fr = 'Long chips Ponky original' where id = 'pos-17828' and name_en is null;
update public.products set name_en = 'Ponky long chips cheese', name_fr = 'Long chips Ponky fromage' where id = 'pos-17829' and name_en is null;
update public.products set name_en = 'Ponky long chips onion cream', name_fr = 'Long chips Ponky crème d''oignon' where id = 'pos-17830' and name_en is null;
update public.products set name_en = 'Ponky long chips salt and vinegar', name_fr = 'Long chips Ponky sel et vinaigre' where id = 'pos-17831' and name_en is null;
update public.products set name_en = 'Chipsy Ro chilli lemon', name_fr = 'Chipsy Ro piment citron' where id = 'pos-17849' and name_en is null;
