-- 20270226_product_names_50.sql
--
-- Product names, batch 50: rows 81 to 160 of «ورقيات وأكياس», in id order.
-- The department is read as coalesce(category_override, category_id).
--
-- Same rules as batches 1 to 49. Sizes are written as width x height in cm,
-- and the كجم / نص كيلو / ربع كيلو weights are kept as the pack weight.
-- Every statement is guarded with "and name_en is null".
--
-- Safe to re-run.

update public.products set name_en = 'Sella sandwich bags 150 bags', name_fr = 'Sacs sandwich Sella 150 sacs' where id = 'pos-18360' and name_en is null;
update public.products set name_en = 'Sella sandwich bags 125 bags', name_fr = 'Sacs sandwich Sella 125 sacs' where id = 'pos-18361' and name_en is null;
update public.products set name_en = 'Sella large oven bags 43x60 cm', name_fr = 'Sacs four Sella grands 43x60 cm' where id = 'pos-18363' and name_en is null;
update public.products set name_en = 'El Shorouk rubbish bags 70x90 cm, 1 kg', name_fr = 'Sacs poubelle El Shorouk 70x90 cm, 1 kg' where id = 'pos-18387' and name_en is null;
update public.products set name_en = 'Bubbles White toilet tissue 2 rolls', name_fr = 'Papier toilette Bubbles White 2 rouleaux' where id = 'pos-18402' and name_en is null;
update public.products set name_en = 'Zeina tissues 700 sheets', name_fr = 'Mouchoirs Zeina 700 feuilles' where id = 'pos-18484' and name_en is null;
update public.products set name_en = 'Zeina kitchen roll XXL', name_fr = 'Rouleau essuie-tout Zeina XXL' where id = 'pos-18485' and name_en is null;
update public.products set name_en = 'Bubbles White toilet tissue 6 rolls', name_fr = 'Papier toilette Bubbles White 6 rouleaux' where id = 'pos-18621' and name_en is null;
update public.products set name_en = 'Fine Deluxe toilet tissue 12 rolls', name_fr = 'Papier toilette Fine Deluxe 12 rouleaux' where id = 'pos-18639' and name_en is null;
update public.products set name_en = 'El Shorouk foil 20 m', name_fr = 'Papier aluminium El Shorouk 20 m' where id = 'pos-18656' and name_en is null;
update public.products set name_en = 'El Shorouk foil 10 m', name_fr = 'Papier aluminium El Shorouk 10 m' where id = 'pos-18657' and name_en is null;
update public.products set name_en = 'El Shorouk rubbish bags 70x90 cm, half kilo', name_fr = 'Sacs poubelle El Shorouk 70x90 cm, demi-kilo' where id = 'pos-18662' and name_en is null;
update public.products set name_en = 'El Shorouk rubbish bags 60x70 cm, 1 kg', name_fr = 'Sacs poubelle El Shorouk 60x70 cm, 1 kg' where id = 'pos-18663' and name_en is null;
update public.products set name_en = 'Mr Foil 8 m', name_fr = 'Papier aluminium Mr Foil 8 m' where id = 'pos-18893' and name_en is null;
update public.products set name_en = 'Fine Prestige pull-out tissues 500 sheets', name_fr = 'Mouchoirs Fine Prestige à tirer 500 feuilles' where id = 'pos-18937' and name_en is null;
update public.products set name_en = 'Queen oven bags 25x38 cm, 5 bags', name_fr = 'Sacs four Queen 25x38 cm, 5 sacs' where id = 'pos-19012' and name_en is null;
update public.products set name_en = 'El Shorouk rubbish bags 60x70 cm, half kilo', name_fr = 'Sacs poubelle El Shorouk 60x70 cm, demi-kilo' where id = 'pos-19126' and name_en is null;
update public.products set name_en = 'Sella fridge bags 25x40 cm, 60 bags', name_fr = 'Sacs congélation Sella 25x40 cm, 60 sacs' where id = 'pos-19200' and name_en is null;
update public.products set name_en = 'Sella fridge bags 90x110 cm, 18 covers', name_fr = 'Sacs congélation Sella 90x110 cm, 18 housses' where id = 'pos-19203' and name_en is null;
update public.products set name_en = 'El Shorouk fridge bag roll 25x40 cm', name_fr = 'Rouleau sacs congélation El Shorouk 25x40 cm' where id = 'pos-19421' and name_en is null;
update public.products set name_en = 'White oud wet pocket tissues', name_fr = 'Mouchoirs de poche humides White oud' where id = 'pos-19563' and name_en is null;
update public.products set name_en = 'Fine Smart toilet tissue 12 rolls', name_fr = 'Papier toilette Fine Smart 12 rouleaux' where id = 'pos-19674' and name_en is null;
update public.products set name_en = 'El Shorouk rubbish bags 90x120 cm, 1 kg', name_fr = 'Sacs poubelle El Shorouk 90x120 cm, 1 kg' where id = 'pos-19725' and name_en is null;
update public.products set name_en = 'El Shorouk rubbish bags 50x55 cm, quarter kilo', name_fr = 'Sacs poubelle El Shorouk 50x55 cm, quart de kilo' where id = 'pos-19726' and name_en is null;
update public.products set name_en = 'Zeina toilet tissue, 24 rolls', name_fr = 'Papier toilette Zeina, 24 rouleaux' where id = 'pos-19780' and name_en is null;
update public.products set name_en = 'Zeina toilet tissue, 6 rolls', name_fr = 'Papier toilette Zeina, 6 rouleaux' where id = 'pos-19781' and name_en is null;
update public.products set name_en = 'Sanita foil 10 m', name_fr = 'Papier aluminium Sanita 10 m' where id = 'pos-19798' and name_en is null;
update public.products set name_en = 'White Chef kitchen towels 2 rolls', name_fr = 'Essuie-tout White Chef 2 rouleaux' where id = 'pos-2009' and name_en is null;
update public.products set name_en = 'El Shorouk fridge bag roll 20x35 cm', name_fr = 'Rouleau sacs congélation El Shorouk 20x35 cm' where id = 'pos-20101' and name_en is null;
update public.products set name_en = 'Sanita foil 5 m', name_fr = 'Papier aluminium Sanita 5 m' where id = 'pos-20274' and name_en is null;
update public.products set name_en = 'Zeina pull-out tissues 500 sheets apple, pack of 3', name_fr = 'Mouchoirs Zeina à tirer 500 feuilles pomme, lot de 3' where id = 'pos-20287' and name_en is null;
update public.products set name_en = 'White pocket tissues', name_fr = 'Mouchoirs de poche White' where id = 'pos-20310' and name_en is null;
update public.products set name_en = 'Fine kitchen towels 2-in-1', name_fr = 'Essuie-tout Fine 2 en 1' where id = 'pos-2151' and name_en is null;
update public.products set name_en = 'Sanita maxi roll XL tissues', name_fr = 'Mouchoirs Sanita maxi rouleau XL' where id = 'pos-2455' and name_en is null;
update public.products set name_en = 'Zeina Ramadan kitchen towels', name_fr = 'Essuie-tout Zeina Ramadan' where id = 'pos-3674' and name_en is null;
update public.products set name_en = 'Zeina compressed toilet tissue, 2 rolls', name_fr = 'Papier toilette compressé Zeina, 2 rouleaux' where id = 'pos-3682' and name_en is null;
update public.products set name_en = 'Zeina Extra kitchen towels, 2 rolls', name_fr = 'Essuie-tout Zeina Extra, 2 rouleaux' where id = 'pos-3700' and name_en is null;
update public.products set name_en = 'Zeina tissues 100 sheets, pack of 5', name_fr = 'Mouchoirs Zeina 100 feuilles, lot de 5' where id = 'pos-3701' and name_en is null;
update public.products set name_en = 'Zeina pocket tissues', name_fr = 'Mouchoirs de poche Zeina' where id = 'pos-4004' and name_en is null;
update public.products set name_en = 'Zeina large multi-purpose roll 500 g', name_fr = 'Rouleau multi-usages Zeina grand 500 g' where id = 'pos-4007' and name_en is null;
update public.products set name_en = 'Zeina XL jumbo multi-purpose roll', name_fr = 'Rouleau multi-usages Zeina XL jumbo' where id = 'pos-4008' and name_en is null;
update public.products set name_en = 'Queen sandwich bag roll 20x32 cm, 60 bags', name_fr = 'Rouleau sacs sandwich Queen 20x32 cm, 60 sacs' where id = 'pos-6472' and name_en is null;
update public.products set name_en = 'Queen fridge bag roll 25x40 cm, 50 bags', name_fr = 'Rouleau sacs congélation Queen 25x40 cm, 50 sacs' where id = 'pos-6473' and name_en is null;
update public.products set name_en = 'Queen fridge bags 20x35 cm, 45 bags', name_fr = 'Sacs congélation Queen 20x35 cm, 45 sacs' where id = 'pos-6474' and name_en is null;
update public.products set name_en = 'Queen fridge bags 25x40 cm, 45 bags', name_fr = 'Sacs congélation Queen 25x40 cm, 45 sacs' where id = 'pos-6475' and name_en is null;
update public.products set name_en = 'Queen oven bags 25x38 cm, 5 small bags', name_fr = 'Sacs four Queen 25x38 cm, 5 petits sacs' where id = 'pos-6476' and name_en is null;
update public.products set name_en = 'Queen oven bags 36x43 cm, 3 medium bags', name_fr = 'Sacs four Queen 36x43 cm, 3 sacs moyens' where id = 'pos-6477' and name_en is null;
update public.products set name_en = 'Queen oven bags 43x60 cm, 2 large bags', name_fr = 'Sacs four Queen 43x60 cm, 2 grands sacs' where id = 'pos-6478' and name_en is null;
update public.products set name_en = 'Queen easy-seal bags 18x20 cm, 20 bags', name_fr = 'Sacs à fermeture facile Queen 18x20 cm, 20 sacs' where id = 'pos-6479' and name_en is null;
update public.products set name_en = 'Queen foil 40 cm x 6 m', name_fr = 'Papier aluminium Queen 40 cm x 6 m' where id = 'pos-6480' and name_en is null;
update public.products set name_en = 'Queen foil 40 cm x 20 m', name_fr = 'Papier aluminium Queen 40 cm x 20 m' where id = 'pos-6481' and name_en is null;
update public.products set name_en = 'Queen sandwich bag roll 20x35 cm, 130 bags', name_fr = 'Rouleau sacs sandwich Queen 20x35 cm, 130 sacs' where id = 'pos-6485' and name_en is null;
update public.products set name_en = 'Queen fridge bag roll 25x40 cm, 100 bags', name_fr = 'Rouleau sacs congélation Queen 25x40 cm, 100 sacs' where id = 'pos-6486' and name_en is null;
update public.products set name_en = 'Queen table covers 90x110 cm, 30 covers', name_fr = 'Nappes Queen 90x110 cm, 30 nappes' where id = 'pos-6487' and name_en is null;
update public.products set name_en = 'Queen bin bag roll 50x55 cm, 18 bags', name_fr = 'Rouleau sacs poubelle Queen 50x55 cm, 18 sacs' where id = 'pos-6488' and name_en is null;
update public.products set name_en = 'Queen table covers 90x110 cm, 18 covers', name_fr = 'Nappes Queen 90x110 cm, 18 nappes' where id = 'pos-6489' and name_en is null;
update public.products set name_en = 'Queen rubbish bag roll 70x90 cm, 1 kg, original', name_fr = 'Rouleau sacs poubelle Queen 70x90 cm, 1 kg, original' where id = 'pos-6490' and name_en is null;
update public.products set name_en = 'Queen rubbish bag roll 90x120 cm, 20 bags', name_fr = 'Rouleau sacs poubelle Queen 90x120 cm, 20 sacs' where id = 'pos-6491' and name_en is null;
update public.products set name_en = 'Queen rubbish bag roll 80x110 cm, 1 kg', name_fr = 'Rouleau sacs poubelle Queen 80x110 cm, 1 kg' where id = 'pos-6492' and name_en is null;
update public.products set name_en = 'Queen rubbish bag roll 70x90 cm, half kilo, blue, original', name_fr = 'Rouleau sacs poubelle Queen 70x90 cm, demi-kilo, bleu, original' where id = 'pos-6500' and name_en is null;
update public.products set name_en = 'Fine kitchen drying towels 2 rolls', name_fr = 'Essuie-tout Fine séchage 2 rouleaux' where id = 'pos-6636' and name_en is null;
update public.products set name_en = 'White Shark stainless steel scouring pad, 1 piece', name_fr = 'Tampon à récurer inox White Shark, 1 pièce' where id = 'pos-6961' and name_en is null;
update public.products set name_en = 'Queen rubbish bag roll 60x70 cm, 1 kg, original', name_fr = 'Rouleau sacs poubelle Queen 60x70 cm, 1 kg, original' where id = 'pos-7081' and name_en is null;
update public.products set name_en = 'Queen rubbish bag roll 60x70 cm, half kilo, original', name_fr = 'Rouleau sacs poubelle Queen 60x70 cm, demi-kilo, original' where id = 'pos-7082' and name_en is null;
update public.products set name_en = 'Queen table covers 110x110 cm, 22 covers', name_fr = 'Nappes Queen 110x110 cm, 22 nappes' where id = 'pos-7971' and name_en is null;
update public.products set name_en = 'Fine kitchen towels, 6 rolls', name_fr = 'Essuie-tout Fine, 6 rouleaux' where id = 'pos-7986' and name_en is null;
update public.products set name_en = 'Zeina kitchen roll 2 rolls', name_fr = 'Rouleau essuie-tout Zeina 2 rouleaux' where id = 'pos-8003' and name_en is null;
update public.products set name_en = 'Zeina Trio kitchen roll, 2 rolls', name_fr = 'Rouleau essuie-tout Zeina Trio, 2 rouleaux' where id = 'pos-8013' and name_en is null;
update public.products set name_en = 'Queen monthly rubbish bag roll 70x90 cm, 31 bags, 1 kg', name_fr = 'Rouleau sacs poubelle Queen mensuel 70x90 cm, 31 sacs, 1 kg' where id = 'pos-8139' and name_en is null;
update public.products set name_en = 'Queen table cover roll 110x110 cm, 1 kg', name_fr = 'Rouleau nappes Queen 110x110 cm, 1 kg' where id = 'pos-8140' and name_en is null;
update public.products set name_en = 'Queen aluminium foil 40 cm x 10 m', name_fr = 'Papier aluminium Queen 40 cm x 10 m' where id = 'pos-8141' and name_en is null;
update public.products set name_en = 'Queen table cover roll XXL 130x180 cm', name_fr = 'Rouleau nappes Queen XXL 130x180 cm' where id = 'pos-8357' and name_en is null;
update public.products set name_en = 'Queen food wrap paper small 30 cm, 160 g', name_fr = 'Papier alimentaire Queen petit 30 cm, 160 g' where id = 'pos-8359' and name_en is null;
update public.products set name_en = 'Queen food wrap paper large 40 cm', name_fr = 'Papier alimentaire Queen grand 40 cm' where id = 'pos-8360' and name_en is null;
update public.products set name_en = 'Queen easy-seal bags 27x30 cm, 15 bags', name_fr = 'Sacs à fermeture facile Queen 27x30 cm, 15 sacs' where id = 'pos-8361' and name_en is null;
update public.products set name_en = 'Queen cling film 30 cm x 20 m', name_fr = 'Film étirable Queen 30 cm x 20 m' where id = 'pos-8867' and name_en is null;
update public.products set name_en = 'Queen cling film 40 cm x 20 m', name_fr = 'Film étirable Queen 40 cm x 20 m' where id = 'pos-8868' and name_en is null;
update public.products set name_en = 'Queen monthly rubbish bag roll 60x70 cm, 31 bags', name_fr = 'Rouleau sacs poubelle Queen mensuel 60x70 cm, 31 sacs' where id = 'pos-9154' and name_en is null;
update public.products set name_en = 'Queen small rubbish bags 50x55 cm, 30 bags', name_fr = 'Sacs poubelle Queen petits 50x55 cm, 30 sacs' where id = 'pos-9155' and name_en is null;
update public.products set name_en = 'Queen foil 40 cm x 18 m', name_fr = 'Papier aluminium Queen 40 cm x 18 m' where id = 'pos-9477' and name_en is null;
