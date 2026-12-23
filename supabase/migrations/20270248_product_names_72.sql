-- 20270248_product_names_72.sql
--
-- Product names, batch 72: the first 80 unnamed rows of «صوصات», in id order.
-- The department is read as coalesce(category_override, category_id).
--
-- Same rules as batches 1 to 71. دوي باك is a double pack, سكويز or اسكويز is a
-- squeeze bottle, ظرف is a sachet, and بارد / حار on a ketchup is mild / spicy.
-- A gift bottle or a free top-up stays in the name; a price does not.
-- Every statement is guarded with "and name_en is null".
--
-- Safe to re-run.

update public.products set name_en = 'Heinz ketchup double pack 125 g', name_fr = 'Ketchup Heinz double pack 125 g' where id = 'pos-10674' and name_en is null;
update public.products set name_en = 'Heinz mayonnaise double pack 125 g', name_fr = 'Mayonnaise Heinz double pack 125 g' where id = 'pos-10675' and name_en is null;
update public.products set name_en = 'Heinz sauce sachet 35 g', name_fr = 'Sachet de sauce Heinz 35 g' where id = 'pos-11417' and name_en is null;
update public.products set name_en = 'Elio mayonnaise sachet 9 g', name_fr = 'Sachet de mayonnaise Elio 9 g' where id = 'pos-12484' and name_en is null;
update public.products set name_en = 'Heinz mayonnaise, pack of 2', name_fr = 'Mayonnaise Heinz, lot de 2' where id = 'pos-13059' and name_en is null;
update public.products set name_en = 'Add Me squeeze ketchup 245 g', name_fr = 'Ketchup Add Me à presser 245 g' where id = 'pos-13248' and name_en is null;
update public.products set name_en = 'Add Me mayonnaise 360 g', name_fr = 'Mayonnaise Add Me 360 g' where id = 'pos-13249' and name_en is null;
update public.products set name_en = 'Add Me spicy squeeze ketchup 245 g', name_fr = 'Ketchup épicé Add Me à presser 245 g' where id = 'pos-13483' and name_en is null;
update public.products set name_en = 'Mazag sauce 370 g + 30 g free', name_fr = 'Sauce Mazag 370 g + 30 g gratuits' where id = 'pos-13602' and name_en is null;
update public.products set name_en = 'Pringles ketchup 165 g', name_fr = 'Pringles ketchup 165 g' where id = 'pos-13626' and name_en is null;
update public.products set name_en = 'Heinz fiery chilli ketchup double pack 125 g', name_fr = 'Ketchup Heinz piment ardent double pack 125 g' where id = 'pos-13670' and name_en is null;
update public.products set name_en = 'Heinz grilled tomato ketchup double pack 125 g', name_fr = 'Ketchup Heinz tomate grillée double pack 125 g' where id = 'pos-13671' and name_en is null;
update public.products set name_en = 'Heinz garlic and thyme ketchup double pack 125 g', name_fr = 'Ketchup Heinz ail et thym double pack 125 g' where id = 'pos-13672' and name_en is null;
update public.products set name_en = 'Heinz pickle ketchup double pack 125 g', name_fr = 'Ketchup Heinz cornichon double pack 125 g' where id = 'pos-13674' and name_en is null;
update public.products set name_en = 'El Arrab sauce 300 g', name_fr = 'Sauce El Arrab 300 g' where id = 'pos-13786' and name_en is null;
update public.products set name_en = 'Doritos ketchup jalapeño corn chips 55 g', name_fr = 'Chips de maïs Doritos ketchup jalapeño 55 g' where id = 'pos-14030' and name_en is null;
update public.products set name_en = 'Abu Auf ketchup baked pretzels 200 g', name_fr = 'Bretzels cuits Abu Auf ketchup 200 g' where id = 'pos-14902' and name_en is null;
update public.products set name_en = 'Abu Auf Puffs ketchup 40 g', name_fr = 'Puffs Abu Auf ketchup 40 g' where id = 'pos-14906' and name_en is null;
update public.products set name_en = 'Regina sauce 360 g', name_fr = 'Sauce Regina 360 g' where id = 'pos-14913' and name_en is null;
update public.products set name_en = 'Add Me garlic mayonnaise 360 g', name_fr = 'Mayonnaise à l''ail Add Me 360 g' where id = 'pos-15283' and name_en is null;
update public.products set name_en = 'Dixy Mills chipotle mayonnaise 400 g', name_fr = 'Mayonnaise chipotle Dixy Mills 400 g' where id = 'pos-15350' and name_en is null;
update public.products set name_en = 'Life Green ketchup baked bites 125 g', name_fr = 'Bouchées cuites Life Green ketchup 125 g' where id = 'pos-15662' and name_en is null;
update public.products set name_en = 'Dorrah mild ketchup 250 g', name_fr = 'Ketchup doux Dorrah 250 g' where id = 'pos-16025' and name_en is null;
update public.products set name_en = 'Dorrah mild ketchup 400 g', name_fr = 'Ketchup doux Dorrah 400 g' where id = 'pos-16026' and name_en is null;
update public.products set name_en = 'Dorrah kids ketchup 500 ml', name_fr = 'Ketchup Dorrah enfants 500 ml' where id = 'pos-16027' and name_en is null;
update public.products set name_en = 'Dorrah ketchup 900 g + 230 g free', name_fr = 'Ketchup Dorrah 900 g + 230 g gratuits' where id = 'pos-16028' and name_en is null;
update public.products set name_en = 'Dorrah mayonnaise 380 g', name_fr = 'Mayonnaise Dorrah 380 g' where id = 'pos-16029' and name_en is null;
update public.products set name_en = 'Dorrah tin sauce 400 g', name_fr = 'Sauce Dorrah en boîte 400 g' where id = 'pos-16034' and name_en is null;
update public.products set name_en = 'Dorrah pizza sauce 350 g', name_fr = 'Sauce pizza Dorrah 350 g' where id = 'pos-16035' and name_en is null;
update public.products set name_en = 'Dorrah back-to-school pack: 2 ketchup 250 g + chicken stock 8 cubes + free lunch box', name_fr = 'Pack rentrée Dorrah : 2 ketchups 250 g + bouillon de poulet 8 cubes + lunch box offerte' where id = 'pos-16039' and name_en is null;
update public.products set name_en = 'Matrix pizza sauce 320 g', name_fr = 'Sauce pizza Matrix 320 g' where id = 'pos-16074' and name_en is null;
update public.products set name_en = 'Dorrah spicy ketchup 250 g', name_fr = 'Ketchup épicé Dorrah 250 g' where id = 'pos-16246' and name_en is null;
update public.products set name_en = 'Dorrah smoked mayonnaise 390 ml', name_fr = 'Mayonnaise fumée Dorrah 390 ml' where id = 'pos-16248' and name_en is null;
update public.products set name_en = 'Dorrah pasta sauce 360 g', name_fr = 'Sauce pâtes Dorrah 360 g' where id = 'pos-16438' and name_en is null;
update public.products set name_en = 'Dorrah tin sauce 800 g', name_fr = 'Sauce Dorrah en boîte 800 g' where id = 'pos-16439' and name_en is null;
update public.products set name_en = 'Dorrah mayonnaise 250 g', name_fr = 'Mayonnaise Dorrah 250 g' where id = 'pos-16442' and name_en is null;
update public.products set name_en = 'Dorrah ketchup 500 g', name_fr = 'Ketchup Dorrah 500 g' where id = 'pos-16443' and name_en is null;
update public.products set name_en = 'Dorrah ketchup 350 g', name_fr = 'Ketchup Dorrah 350 g' where id = 'pos-16444' and name_en is null;
update public.products set name_en = 'Dorrah spicy ketchup 440 g', name_fr = 'Ketchup épicé Dorrah 440 g' where id = 'pos-16445' and name_en is null;
update public.products set name_en = 'Elio Korean bulmat sauce 400 g', name_fr = 'Sauce coréenne bulmat Elio 400 g' where id = 'pos-16693' and name_en is null;
update public.products set name_en = 'AMR tomato sauce 300 g', name_fr = 'Sauce tomate AMR 300 g' where id = 'pos-16777' and name_en is null;
update public.products set name_en = 'Add Me spicy squeeze ketchup 425 g', name_fr = 'Ketchup épicé Add Me à presser 425 g' where id = 'pos-16830' and name_en is null;
update public.products set name_en = 'Dixy Mills tomato sauce 360 g', name_fr = 'Sauce tomate Dixy Mills 360 g' where id = 'pos-17016' and name_en is null;
update public.products set name_en = 'Dixy Mills ketchup sachet 7 g', name_fr = 'Sachet de ketchup Dixy Mills 7 g' where id = 'pos-17019' and name_en is null;
update public.products set name_en = 'Dixy Mills Caesar sauce 300 g', name_fr = 'Sauce César Dixy Mills 300 g' where id = 'pos-17021' and name_en is null;
update public.products set name_en = 'Gardenio ketchup double pack 280 g', name_fr = 'Ketchup Gardenio double pack 280 g' where id = 'pos-17322' and name_en is null;
update public.products set name_en = 'Gardenio squeeze spicy ketchup 500 g', name_fr = 'Ketchup épicé Gardenio à presser 500 g' where id = 'pos-17324' and name_en is null;
update public.products set name_en = 'Gardenio mild ketchup 310 g', name_fr = 'Ketchup doux Gardenio 310 g' where id = 'pos-17325' and name_en is null;
update public.products set name_en = 'Gardenio spicy ketchup 310 g', name_fr = 'Ketchup épicé Gardenio 310 g' where id = 'pos-17326' and name_en is null;
update public.products set name_en = 'Gardenio mayonnaise double pack 280 g', name_fr = 'Mayonnaise Gardenio double pack 280 g' where id = 'pos-17327' and name_en is null;
update public.products set name_en = 'Flamenco ketchup flavour 29 g', name_fr = 'Flamenco saveur ketchup 29 g' where id = 'pos-17649' and name_en is null;
update public.products set name_en = 'Pringles ketchup 40 g', name_fr = 'Pringles ketchup 40 g' where id = 'pos-17755' and name_en is null;
update public.products set name_en = 'Frita ketchup fried chips 40 g', name_fr = 'Chips frites Frita ketchup 40 g' where id = 'pos-18000' and name_en is null;
update public.products set name_en = 'Dorrah mayonnaise 220 g', name_fr = 'Mayonnaise Dorrah 220 g' where id = 'pos-18003' and name_en is null;
update public.products set name_en = 'Bake Rolls ketchup family 90 g', name_fr = 'Bake Rolls ketchup familial 90 g' where id = 'pos-18014' and name_en is null;
update public.products set name_en = 'Abu Auf ketchup baked pretzels 54 g', name_fr = 'Bretzels cuits Abu Auf ketchup 54 g' where id = 'pos-18030' and name_en is null;
update public.products set name_en = 'Jaguar puff corn ketchup', name_fr = 'Puff corn Jaguar ketchup' where id = 'pos-18062' and name_en is null;
update public.products set name_en = 'Hermann mild ketchup 340 g', name_fr = 'Ketchup doux Hermann 340 g' where id = 'pos-18376' and name_en is null;
update public.products set name_en = 'Hermann mayonnaise 473 ml', name_fr = 'Mayonnaise Hermann 473 ml' where id = 'pos-18377' and name_en is null;
update public.products set name_en = 'Hermann mild ketchup 340 g glass', name_fr = 'Ketchup doux Hermann 340 g verre' where id = 'pos-18379' and name_en is null;
update public.products set name_en = 'Hermann mayonnaise 525 g plastic', name_fr = 'Mayonnaise Hermann 525 g plastique' where id = 'pos-18380' and name_en is null;
update public.products set name_en = 'Hermann mild ketchup 567 g', name_fr = 'Ketchup doux Hermann 567 g' where id = 'pos-18381' and name_en is null;
update public.products set name_en = 'Hermann mayonnaise 300 g plastic', name_fr = 'Mayonnaise Hermann 300 g plastique' where id = 'pos-18384' and name_en is null;
update public.products set name_en = 'Abu Auf ketchup pretzel 35 g', name_fr = 'Bretzel Abu Auf ketchup 35 g' where id = 'pos-18629' and name_en is null;
update public.products set name_en = 'Dorrah sauce jar 650 g', name_fr = 'Sauce Dorrah en bocal 650 g' where id = 'pos-19141' and name_en is null;
update public.products set name_en = 'Dorrah pack: ketchup + mayonnaise', name_fr = 'Pack Dorrah : ketchup + mayonnaise' where id = 'pos-19149' and name_en is null;
update public.products set name_en = 'Dorrah pack: ketchup + ketchup', name_fr = 'Pack Dorrah : ketchup + ketchup' where id = 'pos-19150' and name_en is null;
update public.products set name_en = 'Dorrah pack: ketchup + barbecue', name_fr = 'Pack Dorrah : ketchup + barbecue' where id = 'pos-19151' and name_en is null;
update public.products set name_en = 'Dorrah pack: ketchup + mustard + mayonnaise', name_fr = 'Pack Dorrah : ketchup + moutarde + mayonnaise' where id = 'pos-19152' and name_en is null;
update public.products set name_en = 'Kretz Protein ketchup pretzel 55-65 g', name_fr = 'Bretzel Protein Kretz ketchup 55-65 g' where id = 'pos-19443' and name_en is null;
update public.products set name_en = 'Dixy Mills plant-based mayonnaise 250 g', name_fr = 'Mayonnaise végétale Dixy Mills 250 g' where id = 'pos-19580' and name_en is null;
update public.products set name_en = 'Good France mild ketchup 1 kg', name_fr = 'Ketchup doux Good France 1 kg' where id = 'pos-20070' and name_en is null;
update public.products set name_en = 'Dixy Mills garlic mayonnaise 250 ml', name_fr = 'Mayonnaise à l''ail Dixy Mills 250 ml' where id = 'pos-20150' and name_en is null;
update public.products set name_en = 'California Gardens Qom mayonnaise 300 ml', name_fr = 'Mayonnaise Qom California Gardens 300 ml' where id = 'pos-20243' and name_en is null;
update public.products set name_en = 'California Gardens mayonnaise 300 ml', name_fr = 'Mayonnaise California Gardens 300 ml' where id = 'pos-20244' and name_en is null;
update public.products set name_en = 'Elio ketchup 400 g', name_fr = 'Ketchup Elio 400 g' where id = 'pos-2188' and name_en is null;
update public.products set name_en = 'Heinz Light mayonnaise 310 g', name_fr = 'Mayonnaise Heinz Light 310 g' where id = 'pos-2677' and name_en is null;
update public.products set name_en = 'Heinz garlic mayonnaise 285 g', name_fr = 'Mayonnaise à l''ail Heinz 285 g' where id = 'pos-2678' and name_en is null;
update public.products set name_en = 'Heinz mayonnaise 310 g', name_fr = 'Mayonnaise Heinz 310 g' where id = 'pos-2682' and name_en is null;
update public.products set name_en = 'Heinz mayonnaise sachet 7 g, box of 200', name_fr = 'Sachet de mayonnaise Heinz 7 g, boîte de 200' where id = 'pos-2684' and name_en is null;
