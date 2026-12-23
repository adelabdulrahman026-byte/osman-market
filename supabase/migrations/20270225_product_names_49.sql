-- 20270225_product_names_49.sql
--
-- Product names, batch 49: the first 80 unnamed rows of «ورقيات وأكياس», in id order.
-- The department is read as coalesce(category_override, category_id).
--
-- Same rules as batches 1 to 48. مناديل مطبخ is kitchen towel, مناديل تواليت
-- is toilet tissue, a بكرة or رول is a roll, طبقتين or 3 طبقات is the ply, and
-- عرض 3 قطع is a pack of 3. The pack word in unit2_label stays data.
-- Every statement is guarded with "and name_en is null".
--
-- Safe to re-run.

update public.products set name_en = 'White wet wipes mosquito repellent 40 wipes', name_fr = 'Lingettes humides White anti-moustiques 40 lingettes' where id = 'pos-10637' and name_en is null;
update public.products set name_en = 'White shoe wet wipes 20 wipes', name_fr = 'Lingettes humides White chaussures 20 lingettes' where id = 'pos-10641' and name_en is null;
update public.products set name_en = 'Familia kitchen towels classic 2-ply, 2 rolls', name_fr = 'Essuie-tout Familia classique 2 plis, 2 rouleaux' where id = 'pos-10648' and name_en is null;
update public.products set name_en = 'Familia kitchen towels classic 2-ply, 6+2 rolls', name_fr = 'Essuie-tout Familia classique 2 plis, 6+2 rouleaux' where id = 'pos-10649' and name_en is null;
update public.products set name_en = 'Papia kitchen towels 3-ply, 6 rolls', name_fr = 'Essuie-tout Papia 3 plis, 6 rouleaux' where id = 'pos-10654' and name_en is null;
update public.products set name_en = 'Familia Plus kitchen towels 2 rolls', name_fr = 'Essuie-tout Familia Plus 2 rouleaux' where id = 'pos-10656' and name_en is null;
update public.products set name_en = 'Familia compressed toilet tissue 6 rolls', name_fr = 'Papier toilette compressé Familia 6 rouleaux' where id = 'pos-10657' and name_en is null;
update public.products set name_en = 'Familia Triple tissues 500 sheets', name_fr = 'Mouchoirs Familia Triple 500 feuilles' where id = 'pos-10661' and name_en is null;
update public.products set name_en = 'Papia kitchen towels 3-ply, 2 rolls', name_fr = 'Essuie-tout Papia 3 plis, 2 rouleaux' where id = 'pos-10662' and name_en is null;
update public.products set name_en = 'Queen jumbo rubbish bags 90x120 cm, 5 bags', name_fr = 'Sacs poubelle Queen jumbo 90x120 cm, 5 sacs' where id = 'pos-10969' and name_en is null;
update public.products set name_en = 'Papia toilet tissue 3-ply, 5+1 rolls', name_fr = 'Papier toilette Papia 3 plis, 5+1 rouleaux' where id = 'pos-11139' and name_en is null;
update public.products set name_en = 'White tissues 3-ply, 500 sheets', name_fr = 'Mouchoirs White 3 plis, 500 feuilles' where id = 'pos-11639' and name_en is null;
update public.products set name_en = 'Familia toilet tissue 10 rolls + 2 free', name_fr = 'Papier toilette Familia 10 rouleaux + 2 gratuits' where id = 'pos-11754' and name_en is null;
update public.products set name_en = 'Sanita foil 20 m, blue', name_fr = 'Papier aluminium Sanita 20 m, bleu' where id = 'pos-11946' and name_en is null;
update public.products set name_en = 'Papia tissues 500 sheets, pack of 3', name_fr = 'Mouchoirs Papia 500 feuilles, lot de 3' where id = 'pos-11961' and name_en is null;
update public.products set name_en = 'Familia tissues 2-ply, 500 sheets, pack of 3', name_fr = 'Mouchoirs Familia 2 plis, 500 feuilles, lot de 3' where id = 'pos-11962' and name_en is null;
update public.products set name_en = 'Papia Premium tissues 3-ply, 500 sheets', name_fr = 'Mouchoirs Papia Premium 3 plis, 500 feuilles' where id = 'pos-11966' and name_en is null;
update public.products set name_en = 'Papia Premium toilet tissue 5+1 rolls', name_fr = 'Papier toilette Papia Premium 5+1 rouleaux' where id = 'pos-11967' and name_en is null;
update public.products set name_en = 'Familia Plus kitchen towels antibacterial, 5 rolls + 1 free', name_fr = 'Essuie-tout Familia Plus antibactérien, 5 rouleaux + 1 gratuit' where id = 'pos-11969' and name_en is null;
update public.products set name_en = 'Zeina Trio tissues 3-ply, 500 sheets, pack of 3', name_fr = 'Mouchoirs Zeina Trio 3 plis, 500 feuilles, lot de 3' where id = 'pos-12081' and name_en is null;
update public.products set name_en = 'Zeina tissues 500 sheets strawberry, pack of 3', name_fr = 'Mouchoirs Zeina 500 feuilles fraise, lot de 3' where id = 'pos-12304' and name_en is null;
update public.products set name_en = 'Zeina tissues 500 sheets peach, pack of 3', name_fr = 'Mouchoirs Zeina 500 feuilles pêche, lot de 3' where id = 'pos-12305' and name_en is null;
update public.products set name_en = 'Zeina tissues 500 sheets oud, pack of 3', name_fr = 'Mouchoirs Zeina 500 feuilles oud, lot de 3' where id = 'pos-12306' and name_en is null;
update public.products set name_en = 'Familia Classic toilet tissue 24 rolls', name_fr = 'Papier toilette Familia Classique 24 rouleaux' where id = 'pos-12338' and name_en is null;
update public.products set name_en = 'Papia tissues 2-ply, 650 sheets', name_fr = 'Mouchoirs Papia 2 plis, 650 feuilles' where id = 'pos-12340' and name_en is null;
update public.products set name_en = 'Papia tissues 4-ply, 500 sheets', name_fr = 'Mouchoirs Papia 4 plis, 500 feuilles' where id = 'pos-12341' and name_en is null;
update public.products set name_en = 'Fine toilet tissue 6 rolls, deluxe 3-ply', name_fr = 'Papier toilette Fine 6 rouleaux, deluxe 3 plis' where id = 'pos-12871' and name_en is null;
update public.products set name_en = 'Sella table cover roll, 20 covers', name_fr = 'Rouleau nappe Sella, 20 nappes' where id = 'pos-12920' and name_en is null;
update public.products set name_en = 'Papia kitchen towels 3-ply, 3+1 rolls', name_fr = 'Essuie-tout Papia 3 plis, 3+1 rouleaux' where id = 'pos-13018' and name_en is null;
update public.products set name_en = 'Home Genie kitchen rubbish bags 30 bags, medium, floral', name_fr = 'Sacs poubelle cuisine Home Genie 30 sacs, moyens, fleurs' where id = 'pos-13076' and name_en is null;
update public.products set name_en = 'Familia compressed toilet tissue 2 rolls', name_fr = 'Papier toilette compressé Familia 2 rouleaux' where id = 'pos-13192' and name_en is null;
update public.products set name_en = 'Sanita tissues 500 sheets', name_fr = 'Mouchoirs Sanita 500 feuilles' where id = 'pos-13588' and name_en is null;
update public.products set name_en = 'Fine Super Towel kitchen towels 6 rolls', name_fr = 'Essuie-tout Fine Super Towel 6 rouleaux' where id = 'pos-13807' and name_en is null;
update public.products set name_en = 'Papia kitchen towels 4-ply, 5+1 rolls', name_fr = 'Essuie-tout Papia 4 plis, 5+1 rouleaux' where id = 'pos-13941' and name_en is null;
update public.products set name_en = 'Queen rubbish bags 70x90 cm, 12 bags', name_fr = 'Sacs poubelle Queen 70x90 cm, 12 sacs' where id = 'pos-13990' and name_en is null;
update public.products set name_en = 'Fine kitchen towel roll 375 sheets', name_fr = 'Rouleau essuie-tout Fine 375 feuilles' where id = 'pos-14112' and name_en is null;
update public.products set name_en = 'Fine kitchen towels 480 sheets', name_fr = 'Essuie-tout Fine 480 feuilles' where id = 'pos-14113' and name_en is null;
update public.products set name_en = 'Fine kitchen towels 750 sheets', name_fr = 'Essuie-tout Fine 750 feuilles' where id = 'pos-14114' and name_en is null;
update public.products set name_en = 'White Magic kitchen towels 2-ply, 5+1 rolls', name_fr = 'Essuie-tout White Magic 2 plis, 5+1 rouleaux' where id = 'pos-14197' and name_en is null;
update public.products set name_en = 'White Magic kitchen towels 2-ply, 2 rolls', name_fr = 'Essuie-tout White Magic 2 plis, 2 rouleaux' where id = 'pos-14198' and name_en is null;
update public.products set name_en = 'White Magic toilet tissue 2-ply, 2 rolls', name_fr = 'Papier toilette White Magic 2 plis, 2 rouleaux' where id = 'pos-14199' and name_en is null;
update public.products set name_en = 'White Magic toilet tissue 2-ply, 6 rolls (5+1)', name_fr = 'Papier toilette White Magic 2 plis, 6 rouleaux (5+1)' where id = 'pos-14200' and name_en is null;
update public.products set name_en = 'Good Care pocket tissues', name_fr = 'Mouchoirs de poche Good Care' where id = 'pos-14277' and name_en is null;
update public.products set name_en = 'Sella aluminium foil 40 cm x 10 m', name_fr = 'Papier aluminium Sella 40 cm x 10 m' where id = 'pos-14324' and name_en is null;
update public.products set name_en = 'Familia kitchen towels 4 rolls', name_fr = 'Essuie-tout Familia 4 rouleaux' where id = 'pos-14964' and name_en is null;
update public.products set name_en = 'Familia kitchen towels XXL roll', name_fr = 'Essuie-tout Familia rouleau XXL' where id = 'pos-14965' and name_en is null;
update public.products set name_en = 'Sella fridge bags 70 bags', name_fr = 'Sacs congélation Sella 70 sacs' where id = 'pos-15080' and name_en is null;
update public.products set name_en = 'Zeina multi-use drying tissues 2-ply, 300 sheets', name_fr = 'Essuie-tout Zeina multi-usages 2 plis, 300 feuilles' where id = 'pos-15172' and name_en is null;
update public.products set name_en = 'Familia kitchen towels 5+1 rolls', name_fr = 'Essuie-tout Familia 5+1 rouleaux' where id = 'pos-15252' and name_en is null;
update public.products set name_en = 'Papia Premium compressed toilet tissue 10+2 rolls', name_fr = 'Papier toilette compressé Papia Premium 10+2 rouleaux' where id = 'pos-15341' and name_en is null;
update public.products set name_en = 'White tissues 3-ply, 120 sheets', name_fr = 'Mouchoirs White 3 plis, 120 feuilles' where id = 'pos-15574' and name_en is null;
update public.products set name_en = 'Good Care toilet tissue 2 rolls', name_fr = 'Papier toilette Good Care 2 rouleaux' where id = 'pos-15580' and name_en is null;
update public.products set name_en = 'El Shorouk fridge bags 25x40 cm', name_fr = 'Sacs congélation El Shorouk 25x40 cm' where id = 'pos-15749' and name_en is null;
update public.products set name_en = 'El Shorouk fridge bags 20x35 cm, 70 bags', name_fr = 'Sacs congélation El Shorouk 20x35 cm, 70 sacs' where id = 'pos-15750' and name_en is null;
update public.products set name_en = 'El Shorouk rubbish bags 60x70 cm, half kilo', name_fr = 'Sacs poubelle El Shorouk 60x70 cm, demi-kilo' where id = 'pos-15760' and name_en is null;
update public.products set name_en = 'Queen Mega Mini rubbish bags 80x110 cm, 10 bags', name_fr = 'Sacs poubelle Queen Mega Mini 80x110 cm, 10 sacs' where id = 'pos-16024' and name_en is null;
update public.products set name_en = 'El Shorouk foil 10 m', name_fr = 'Papier aluminium El Shorouk 10 m' where id = 'pos-16199' and name_en is null;
update public.products set name_en = 'El Shorouk foil 20 m', name_fr = 'Papier aluminium El Shorouk 20 m' where id = 'pos-16200' and name_en is null;
update public.products set name_en = 'Queen rubbish bags 70x90 cm, white', name_fr = 'Sacs poubelle Queen 70x90 cm, blancs' where id = 'pos-16274' and name_en is null;
update public.products set name_en = 'White tissues 4-ply, 500 sheets, pack of 3', name_fr = 'Mouchoirs White 4 plis, 500 feuilles, lot de 3' where id = 'pos-16277' and name_en is null;
update public.products set name_en = 'White Pro kitchen towels 3-ply, 6 rolls', name_fr = 'Essuie-tout White Pro 3 plis, 6 rouleaux' where id = 'pos-16278' and name_en is null;
update public.products set name_en = 'Familia Classic toilet tissue 2 rolls', name_fr = 'Papier toilette Familia Classique 2 rouleaux' where id = 'pos-16279' and name_en is null;
update public.products set name_en = 'Zeina Trio kitchen roll 6 rolls', name_fr = 'Rouleau essuie-tout Zeina Trio 6 rouleaux' where id = 'pos-16286' and name_en is null;
update public.products set name_en = 'Zeina compressed toilet tissue 12 rolls', name_fr = 'Papier toilette compressé Zeina 12 rouleaux' where id = 'pos-16287' and name_en is null;
update public.products set name_en = 'White pocket tissues', name_fr = 'Mouchoirs de poche White' where id = 'pos-16409' and name_en is null;
update public.products set name_en = 'Zeina Trio toilet tissue 8 rolls', name_fr = 'Papier toilette Zeina Trio 8 rouleaux' where id = 'pos-16490' and name_en is null;
update public.products set name_en = 'White Chef Pro kitchen towels 3-ply, 2 rolls', name_fr = 'Essuie-tout White Chef Pro 3 plis, 2 rouleaux' where id = 'pos-16596' and name_en is null;
update public.products set name_en = 'Home Genie aluminium foil 10 m', name_fr = 'Papier aluminium Home Genie 10 m' where id = 'pos-16728' and name_en is null;
update public.products set name_en = 'El Shorouk rubbish bags 90x120 cm, 1 kg', name_fr = 'Sacs poubelle El Shorouk 90x120 cm, 1 kg' where id = 'pos-16749' and name_en is null;
update public.products set name_en = 'Zeina pull-out tissues 400 sheets, pack of 3', name_fr = 'Mouchoirs Zeina à tirer 400 feuilles, lot de 3' where id = 'pos-16779' and name_en is null;
update public.products set name_en = 'Foil roll, cling film and butter paper, pack of 3', name_fr = 'Rouleau aluminium, film étirable et papier beurre, lot de 3' where id = 'pos-16838' and name_en is null;
update public.products set name_en = 'El Shorouk rubbish bags 50x55 cm, 250 g', name_fr = 'Sacs poubelle El Shorouk 50x55 cm, 250 g' where id = 'pos-17081' and name_en is null;
update public.products set name_en = 'Zeina compressed kitchen towels 2-ply, 2 rolls', name_fr = 'Essuie-tout compressé Zeina 2 plis, 2 rouleaux' where id = 'pos-17108' and name_en is null;
update public.products set name_en = 'Papia Premium tissues 4-ply, 650 sheets', name_fr = 'Mouchoirs Papia Premium 4 plis, 650 feuilles' where id = 'pos-17243' and name_en is null;
update public.products set name_en = 'El Shorouk foil 5 m', name_fr = 'Papier aluminium El Shorouk 5 m' where id = 'pos-17255' and name_en is null;
update public.products set name_en = 'Familia tissues 3-ply, 500 sheets, lavender', name_fr = 'Mouchoirs Familia 3 plis, 500 feuilles, lavande' where id = 'pos-17384' and name_en is null;
update public.products set name_en = 'Papia pocket tissues', name_fr = 'Mouchoirs de poche Papia' where id = 'pos-17573' and name_en is null;
update public.products set name_en = 'Mr Foil foil 8 m', name_fr = 'Papier aluminium Mr Foil 8 m' where id = 'pos-18094' and name_en is null;
update public.products set name_en = 'Mr Foil foil 5 m', name_fr = 'Papier aluminium Mr Foil 5 m' where id = 'pos-18095' and name_en is null;
update public.products set name_en = 'Familia pocket tissues', name_fr = 'Mouchoirs de poche Familia' where id = 'pos-18164' and name_en is null;
