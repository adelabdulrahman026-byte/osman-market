-- 20270223_product_names_47.sql
--
-- Product names, batch 47: rows 81 to 160 of «مشروبات قهوة», in id order.
-- The department is read as coalesce(category_override, category_id).
--
-- Same rules as batches 1 to 46. «بن سادة» is plain coffee, «بن محوج» is
-- spiced coffee, and فاتح / وسط / غامق are light / medium / dark roast.
-- Every statement is guarded with "and name_en is null".
--
-- Safe to re-run.

update public.products set name_en = 'Anas Café Coffee Lux 2-in-1 6 g', name_fr = 'Anas Café Coffee Lux 2 en 1 6 g' where id = 'pos-18469' and name_en is null;
update public.products set name_en = 'Anas Café Coffee Lux 2-in-1 11 g', name_fr = 'Anas Café Coffee Lux 2 en 1 11 g' where id = 'pos-18470' and name_en is null;
update public.products set name_en = 'Anas Café Classic 2 g', name_fr = 'Anas Café Classique 2 g' where id = 'pos-18471' and name_en is null;
update public.products set name_en = 'Anas Café Golden 1.8 g', name_fr = 'Anas Café Golden 1,8 g' where id = 'pos-18472' and name_en is null;
update public.products set name_en = 'Anas Café 3-in-1 18 g', name_fr = 'Anas Café 3 en 1 18 g' where id = 'pos-18473' and name_en is null;
update public.products set name_en = 'Anas Café Classic jar 45 g', name_fr = 'Anas Café Classique bocal 45 g' where id = 'pos-18474' and name_en is null;
update public.products set name_en = 'Anas Café Coffee Lux jar 100 g', name_fr = 'Anas Café Coffee Lux bocal 100 g' where id = 'pos-18475' and name_en is null;
update public.products set name_en = 'Anas Café Golden jar 90 g', name_fr = 'Anas Café Golden bocal 90 g' where id = 'pos-18476' and name_en is null;
update public.products set name_en = 'Anas Café Golden jar 45 g', name_fr = 'Anas Café Golden bocal 45 g' where id = 'pos-18477' and name_en is null;
update public.products set name_en = 'Anas Café Classic jar 250 g', name_fr = 'Anas Café Classique bocal 250 g' where id = 'pos-18479' and name_en is null;
update public.products set name_en = 'Bopana coffee face scrub 300 g', name_fr = 'Gommage visage au café Bopana 300 g' where id = 'pos-19230' and name_en is null;
update public.products set name_en = 'Torabika cappuccino with no added sugar 12.5 g', name_fr = 'Cappuccino Torabika sans sucre ajouté 12,5 g' where id = 'pos-19539' and name_en is null;
update public.products set name_en = 'Nescafé Ricoffy jar 60 g', name_fr = 'Nescafé Ricoffy bocal 60 g' where id = 'pos-19614' and name_en is null;
update public.products set name_en = 'Nescafé Ricoffy jar 100 g', name_fr = 'Nescafé Ricoffy bocal 100 g' where id = 'pos-19615' and name_en is null;
update public.products set name_en = 'Espresso chocolate, 1 piece', name_fr = 'Chocolat espresso, 1 pièce' where id = 'pos-20037' and name_en is null;
update public.products set name_en = 'Cappuccino Fitness Bar 23.5 g', name_fr = 'Barre Cappuccino Fitness 23,5 g' where id = 'pos-20143' and name_en is null;
update public.products set name_en = 'MiMix hazelnut coffee bonbon', name_fr = 'Bonbon café noisette MiMix' where id = 'pos-20225' and name_en is null;
update public.products set name_en = 'Abdel Maaboud plain coffee light 100 g', name_fr = 'Café nature Abdel Maaboud clair 100 g' where id = 'pos-2943' and name_en is null;
update public.products set name_en = 'Abdel Maaboud plain coffee medium 100 g', name_fr = 'Café nature Abdel Maaboud moyen 100 g' where id = 'pos-2944' and name_en is null;
update public.products set name_en = 'Abdel Maaboud plain coffee dark 100 g', name_fr = 'Café nature Abdel Maaboud foncé 100 g' where id = 'pos-2945' and name_en is null;
update public.products set name_en = 'Abdel Maaboud plain coffee light 200 g', name_fr = 'Café nature Abdel Maaboud clair 200 g' where id = 'pos-2946' and name_en is null;
update public.products set name_en = 'Abdel Maaboud spiced coffee light 200 g', name_fr = 'Café épicé Abdel Maaboud clair 200 g' where id = 'pos-2947' and name_en is null;
update public.products set name_en = 'Abdel Maaboud spiced coffee light 100 g', name_fr = 'Café épicé Abdel Maaboud clair 100 g' where id = 'pos-2948' and name_en is null;
update public.products set name_en = 'Abdel Maaboud spiced coffee medium 100 g', name_fr = 'Café épicé Abdel Maaboud moyen 100 g' where id = 'pos-2949' and name_en is null;
update public.products set name_en = 'Abdel Maaboud spiced coffee dark 100 g', name_fr = 'Café épicé Abdel Maaboud foncé 100 g' where id = 'pos-2950' and name_en is null;
update public.products set name_en = 'Abdel Maaboud spiced coffee light 50 g', name_fr = 'Café épicé Abdel Maaboud clair 50 g' where id = 'pos-2951' and name_en is null;
update public.products set name_en = 'Abdel Maaboud plain coffee light 50 g', name_fr = 'Café nature Abdel Maaboud clair 50 g' where id = 'pos-2956' and name_en is null;
update public.products set name_en = 'Nescafé Gold cappuccino caramel', name_fr = 'Cappuccino Nescafé Gold caramel' where id = 'pos-33' and name_en is null;
update public.products set name_en = 'Nescafé Gold cappuccino vanilla', name_fr = 'Cappuccino Nescafé Gold vanille' where id = 'pos-34' and name_en is null;
update public.products set name_en = 'Nescafé Gold cappuccino sweetened', name_fr = 'Cappuccino Nescafé Gold sucré' where id = 'pos-35' and name_en is null;
update public.products set name_en = 'Abu Auf plain coffee light 200 g', name_fr = 'Café nature Abu Auf clair 200 g' where id = 'pos-3585' and name_en is null;
update public.products set name_en = 'Abu Auf plain coffee medium 200 g', name_fr = 'Café nature Abu Auf moyen 200 g' where id = 'pos-3586' and name_en is null;
update public.products set name_en = 'Abu Auf spiced coffee light 200 g', name_fr = 'Café épicé Abu Auf clair 200 g' where id = 'pos-3588' and name_en is null;
update public.products set name_en = 'Abu Auf spiced coffee medium 200 g', name_fr = 'Café épicé Abu Auf moyen 200 g' where id = 'pos-3589' and name_en is null;
update public.products set name_en = 'Abu Auf plain coffee light 250 g', name_fr = 'Café nature Abu Auf clair 250 g' where id = 'pos-3590' and name_en is null;
update public.products set name_en = 'Abu Auf plain coffee medium 250 g', name_fr = 'Café nature Abu Auf moyen 250 g' where id = 'pos-3591' and name_en is null;
update public.products set name_en = 'Abu Auf plain coffee dark 250 g', name_fr = 'Café nature Abu Auf foncé 250 g' where id = 'pos-3592' and name_en is null;
update public.products set name_en = 'Abu Auf spiced coffee light 250 g', name_fr = 'Café épicé Abu Auf clair 250 g' where id = 'pos-3593' and name_en is null;
update public.products set name_en = 'Abu Auf spiced coffee medium 250 g', name_fr = 'Café épicé Abu Auf moyen 250 g' where id = 'pos-3594' and name_en is null;
update public.products set name_en = 'Abu Auf plain coffee light 100 g', name_fr = 'Café nature Abu Auf clair 100 g' where id = 'pos-3595' and name_en is null;
update public.products set name_en = 'Abu Auf plain coffee medium 100 g', name_fr = 'Café nature Abu Auf moyen 100 g' where id = 'pos-3596' and name_en is null;
update public.products set name_en = 'Abu Auf spiced coffee light 100 g', name_fr = 'Café épicé Abu Auf clair 100 g' where id = 'pos-3597' and name_en is null;
update public.products set name_en = 'Abu Auf spiced coffee medium 100 g', name_fr = 'Café épicé Abu Auf moyen 100 g' where id = 'pos-3598' and name_en is null;
update public.products set name_en = 'Nescafé Gold cappuccino mocha', name_fr = 'Cappuccino Nescafé Gold moka' where id = 'pos-36' and name_en is null;
update public.products set name_en = 'Nescafé Gold cappuccino latte', name_fr = 'Cappuccino Nescafé Gold latte' where id = 'pos-37' and name_en is null;
update public.products set name_en = 'Nescafé Coffee Mate coffee whitener 170 g', name_fr = 'Nescafé Coffee Mate blanco café 170 g' where id = 'pos-38' and name_en is null;
update public.products set name_en = 'Bonjourno Coffee Mix, 50 g pack', name_fr = 'Coffee Mix Bonjourno, paquet 50 g' where id = 'pos-3888' and name_en is null;
update public.products set name_en = 'Nescafé Coffee Mate coffee whitener 400 g', name_fr = 'Nescafé Coffee Mate blanco café 400 g' where id = 'pos-39' and name_en is null;
update public.products set name_en = 'Gourmet mochaccino drink 240 ml', name_fr = 'Boisson Gourmet mokaccino 240 ml' where id = 'pos-3931' and name_en is null;
update public.products set name_en = 'Gourmet cappuccino drink 240 ml', name_fr = 'Boisson Gourmet cappuccino 240 ml' where id = 'pos-3932' and name_en is null;
update public.products set name_en = 'Abu Auf French coffee 250 g', name_fr = 'Café français Abu Auf 250 g' where id = 'pos-4362' and name_en is null;
update public.products set name_en = 'Abu Auf spiced coffee dark 250 g', name_fr = 'Café épicé Abu Auf foncé 250 g' where id = 'pos-4651' and name_en is null;
update public.products set name_en = 'Abu Auf hazelnut coffee 250 g', name_fr = 'Café à la noisette Abu Auf 250 g' where id = 'pos-4653' and name_en is null;
update public.products set name_en = 'Abu Auf Colombian espresso 250 g', name_fr = 'Espresso colombien Abu Auf 250 g' where id = 'pos-5063' and name_en is null;
update public.products set name_en = 'Abu Auf ground espresso 250 g', name_fr = 'Espresso moulu Abu Auf 250 g' where id = 'pos-5064' and name_en is null;
update public.products set name_en = 'Coffee Break 2-in-1', name_fr = 'Coffee Break 2 en 1' where id = 'pos-6154' and name_en is null;
update public.products set name_en = 'Bonjourno Coffee Mix 2-in-1', name_fr = 'Coffee Mix Bonjourno 2 en 1' where id = 'pos-6387' and name_en is null;
update public.products set name_en = 'Shaheen plain coffee light 100 g', name_fr = 'Café nature Shaheen clair 100 g' where id = 'pos-6535' and name_en is null;
update public.products set name_en = 'Shaheen plain coffee medium 100 g', name_fr = 'Café nature Shaheen moyen 100 g' where id = 'pos-6536' and name_en is null;
update public.products set name_en = 'Shaheen spiced coffee light 100 g', name_fr = 'Café épicé Shaheen clair 100 g' where id = 'pos-6538' and name_en is null;
update public.products set name_en = 'Shaheen plain coffee light 200 g', name_fr = 'Café nature Shaheen clair 200 g' where id = 'pos-6539' and name_en is null;
update public.products set name_en = 'Gourmet natural coffee drink 240 ml', name_fr = 'Boisson Gourmet café nature 240 ml' where id = 'pos-6626' and name_en is null;
update public.products set name_en = 'Shaheen green coffee packet 10 g', name_fr = 'Café vert Shaheen paquet 10 g' where id = 'pos-6718' and name_en is null;
update public.products set name_en = 'Abu Auf plain coffee dark 200 g', name_fr = 'Café nature Abu Auf foncé 200 g' where id = 'pos-6740' and name_en is null;
update public.products set name_en = 'Abu Auf spiced coffee dark 200 g', name_fr = 'Café épicé Abu Auf foncé 200 g' where id = 'pos-6963' and name_en is null;
update public.products set name_en = 'Shaheen spiced coffee light 200 g', name_fr = 'Café épicé Shaheen clair 200 g' where id = 'pos-7464' and name_en is null;
update public.products set name_en = 'Shaheen plain coffee light 50 g', name_fr = 'Café nature Shaheen clair 50 g' where id = 'pos-7941' and name_en is null;
update public.products set name_en = 'Shaheen spiced coffee medium 100 g', name_fr = 'Café épicé Shaheen moyen 100 g' where id = 'pos-8452' and name_en is null;
update public.products set name_en = 'Gourmet vanilla coffee drink 240 ml', name_fr = 'Boisson Gourmet café à la vanille 240 ml' where id = 'pos-8464' and name_en is null;
update public.products set name_en = 'Abu Auf plain coffee light 50 g', name_fr = 'Café nature Abu Auf clair 50 g' where id = 'pos-8533' and name_en is null;
update public.products set name_en = 'Coffee Break cappuccino classic sachet', name_fr = 'Cappuccino Coffee Break classique sachet' where id = 'pos-9038' and name_en is null;
update public.products set name_en = 'Coffee Break cappuccino hazelnut sachet', name_fr = 'Cappuccino Coffee Break noisette sachet' where id = 'pos-9039' and name_en is null;
update public.products set name_en = 'Coffee Break cappuccino vanilla sachet', name_fr = 'Cappuccino Coffee Break vanille sachet' where id = 'pos-9040' and name_en is null;
update public.products set name_en = 'Coffee Break cappuccino mocha sachet', name_fr = 'Cappuccino Coffee Break moka sachet' where id = 'pos-9042' and name_en is null;
update public.products set name_en = 'Coffee Break 3-in-1', name_fr = 'Coffee Break 3 en 1' where id = 'pos-9043' and name_en is null;
update public.products set name_en = 'Shaheen plain coffee medium 200 g', name_fr = 'Café nature Shaheen moyen 200 g' where id = 'pos-9130' and name_en is null;
update public.products set name_en = 'Nescafé Gold 47.5 g', name_fr = 'Nescafé Gold 47,5 g' where id = 'pos-9467' and name_en is null;
update public.products set name_en = 'Abu Auf French coffee 100 g', name_fr = 'Café français Abu Auf 100 g' where id = 'pos-9488' and name_en is null;
update public.products set name_en = 'Mr Brown ice coffee Blue Mountain 240 g', name_fr = 'Café glacé Mr Brown Blue Mountain 240 g' where id = 'pos-9868' and name_en is null;
update public.products set name_en = 'Mr Brown ice coffee cappuccino 240 g', name_fr = 'Café glacé Mr Brown cappuccino 240 g' where id = 'pos-9872' and name_en is null;
