-- 20270239_product_names_63.sql
--
-- Product names, batch 63: rows 81 to 160 of «غير مصنف», in id order.
-- The department is read as coalesce(category_override, category_id).
--
-- Same rules as batches 1 to 62. The Oxi washing powders are one product in
-- many sizes and two scents, so the size and the scent are the name.
-- نسيم الشرق is eastern breeze and نسيم الربيع spring breeze.
-- Every statement is guarded with "and name_en is null".
--
-- Safe to re-run.

update public.products set name_en = 'Molto plain croissant', name_fr = 'Croissant nature Molto' where id = 'pos-19458' and name_en is null;
update public.products set name_en = 'Obour Land cheddar flavour 140 g', name_fr = 'Obour Land saveur cheddar 140 g' where id = 'pos-19466' and name_en is null;
update public.products set name_en = 'Obour Land cheddar flavour 240 g', name_fr = 'Obour Land saveur cheddar 240 g' where id = 'pos-19468' and name_en is null;
update public.products set name_en = 'Barbican classic malt drink', name_fr = 'Boisson malt Barbican classique' where id = 'pos-19471' and name_en is null;
update public.products set name_en = 'Rich Bake baladi bread with barley sourdough', name_fr = 'Pain baladi au levain d''orge Rich Bake' where id = 'pos-19473' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder 40 g', name_fr = 'Lessive à la main Oxi 40 g' where id = 'pos-19476' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder 40 g, eastern breeze', name_fr = 'Lessive à la main Oxi 40 g, brise d''Orient' where id = 'pos-19477' and name_en is null;
update public.products set name_en = 'Oxi automatic washing powder 8 kg + 2 kg free', name_fr = 'Lessive automatique Oxi 8 kg + 2 kg gratuits' where id = 'pos-19478' and name_en is null;
update public.products set name_en = 'Oxi automatic washing powder 8 kg + 1 kg, perfume breeze', name_fr = 'Lessive automatique Oxi 8 kg + 1 kg, brise de parfums' where id = 'pos-19479' and name_en is null;
update public.products set name_en = 'Oxi automatic washing powder 8 kg + 1 kg, eastern breeze', name_fr = 'Lessive automatique Oxi 8 kg + 1 kg, brise d''Orient' where id = 'pos-19480' and name_en is null;
update public.products set name_en = 'Oxi automatic washing powder 8 kg + 1 kg free, spring breeze', name_fr = 'Lessive automatique Oxi 8 kg + 1 kg gratuits, brise de printemps' where id = 'pos-19481' and name_en is null;
update public.products set name_en = 'Oxi automatic washing powder 2.5 kg, lavender', name_fr = 'Lessive automatique Oxi 2,5 kg, lavande' where id = 'pos-19482' and name_en is null;
update public.products set name_en = 'Oxi automatic washing powder 2.5 kg, eastern breeze', name_fr = 'Lessive automatique Oxi 2,5 kg, brise d''Orient' where id = 'pos-19483' and name_en is null;
update public.products set name_en = 'Oxi automatic washing powder 2.5 kg, spring breeze', name_fr = 'Lessive automatique Oxi 2,5 kg, brise de printemps' where id = 'pos-19484' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder 1.5 kg, lavender', name_fr = 'Lessive à la main Oxi 1,5 kg, lavande' where id = 'pos-19485' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder 1.5 kg, eastern breeze', name_fr = 'Lessive à la main Oxi 1,5 kg, brise d''Orient' where id = 'pos-19486' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder 2 kg, lavender', name_fr = 'Lessive à la main Oxi 2 kg, lavande' where id = 'pos-19487' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder 2 kg, eastern breeze', name_fr = 'Lessive à la main Oxi 2 kg, brise d''Orient' where id = 'pos-19488' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder 280 g, lavender', name_fr = 'Lessive à la main Oxi 280 g, lavande' where id = 'pos-19489' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder 110 g, spring breeze', name_fr = 'Lessive à la main Oxi 110 g, brise de printemps' where id = 'pos-19490' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder 110 g, eastern breeze', name_fr = 'Lessive à la main Oxi 110 g, brise d''Orient' where id = 'pos-19491' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder 330 g, lavender', name_fr = 'Lessive à la main Oxi 330 g, lavande' where id = 'pos-19492' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder 330 g, eastern breeze', name_fr = 'Lessive à la main Oxi 330 g, brise d''Orient' where id = 'pos-19493' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder 330 g, spring breeze', name_fr = 'Lessive à la main Oxi 330 g, brise de printemps' where id = 'pos-19494' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder 500 g, spring breeze', name_fr = 'Lessive à la main Oxi 500 g, brise de printemps' where id = 'pos-19495' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder 500 g, lavender', name_fr = 'Lessive à la main Oxi 500 g, lavande' where id = 'pos-19496' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder 500 g', name_fr = 'Lessive à la main Oxi 500 g' where id = 'pos-19497' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder 500 g, eastern breeze', name_fr = 'Lessive à la main Oxi 500 g, brise d''Orient' where id = 'pos-19498' and name_en is null;
update public.products set name_en = 'Vanish stain remover 450 ml, colours', name_fr = 'Détachant Vanish 450 ml, couleurs' where id = 'pos-19501' and name_en is null;
update public.products set name_en = 'Forni pizza bun pepperoni', name_fr = 'Pain pizza Forni pepperoni' where id = 'pos-19509' and name_en is null;
update public.products set name_en = 'Rich Bake Fino plain Vienna', name_fr = 'Pain viennois nature Fino Rich Bake' where id = 'pos-19511' and name_en is null;
update public.products set name_en = 'Double X strawberry tube lollipop 42 g', name_fr = 'Sucette tube fraise Double X 42 g' where id = 'pos-19517' and name_en is null;
update public.products set name_en = 'Mentos fruit 30 g', name_fr = 'Mentos fruits 30 g' where id = 'pos-19518' and name_en is null;
update public.products set name_en = 'Mentos mint 30 g', name_fr = 'Mentos menthe 30 g' where id = 'pos-19519' and name_en is null;
update public.products set name_en = 'Big Frank Ubee 20 g', name_fr = 'Big Frank Ubee 20 g' where id = 'pos-19520' and name_en is null;
update public.products set name_en = 'Mojo Mojo mango flavour 320 ml', name_fr = 'Mojo Mojo saveur mangue 320 ml' where id = 'pos-19521' and name_en is null;
update public.products set name_en = 'Protein Bites oat cookies 30 g', name_fr = 'Cookies avoine Protein Bites 30 g' where id = 'pos-19524' and name_en is null;
update public.products set name_en = 'Protein Bites Lotus cookies 30 g', name_fr = 'Cookies Lotus Protein Bites 30 g' where id = 'pos-19525' and name_en is null;
update public.products set name_en = 'Protein Bites Oreo cookies 30 g', name_fr = 'Cookies Oreo Protein Bites 30 g' where id = 'pos-19526' and name_en is null;
update public.products set name_en = 'Legend crispy caramel bar 70 g', name_fr = 'Barre croustillante caramel Legend 70 g' where id = 'pos-19527' and name_en is null;
update public.products set name_en = 'Legend bar with Oreo 70 g', name_fr = 'Barre Legend à l''Oreo 70 g' where id = 'pos-19528' and name_en is null;
update public.products set name_en = 'Legend coffee bar 70 g', name_fr = 'Barre Legend café 70 g' where id = 'pos-19529' and name_en is null;
update public.products set name_en = 'Milty protein bar nuts with butter 70 g', name_fr = 'Barre protéinée Milty fruits secs au beurre 70 g' where id = 'pos-19530' and name_en is null;
update public.products set name_en = 'Zero protein bar caramel 70 g', name_fr = 'Barre protéinée Zero caramel 70 g' where id = 'pos-19532' and name_en is null;
update public.products set name_en = 'Zero protein bar butter 70 g', name_fr = 'Barre protéinée Zero beurre 70 g' where id = 'pos-19533' and name_en is null;
update public.products set name_en = 'Zero protein bar berry 70 g', name_fr = 'Barre protéinée Zero fruits rouges 70 g' where id = 'pos-19534' and name_en is null;
update public.products set name_en = 'Pizza Gummies fruit jelly sweets 22 g', name_fr = 'Bonbons gélifiés Pizza Gummies fruits 22 g' where id = 'pos-19540' and name_en is null;
update public.products set name_en = 'Crystal butter 1 kg plastic tub', name_fr = 'Beurre Crystal 1 kg pot plastique' where id = 'pos-19544' and name_en is null;
update public.products set name_en = 'Diva Fresh shower gel 2 L', name_fr = 'Gel douche Diva Fresh 2 L' where id = 'pos-19549' and name_en is null;
update public.products set name_en = 'Diva Luxury shower gel 2 L', name_fr = 'Gel douche Diva Luxe 2 L' where id = 'pos-19550' and name_en is null;
update public.products set name_en = 'Domty whole wheat patty', name_fr = 'Feuilleté complet Domty' where id = 'pos-19554' and name_en is null;
update public.products set name_en = 'Milka strawberry 90 g', name_fr = 'Milka fraise 90 g' where id = 'pos-19555' and name_en is null;
update public.products set name_en = 'Chocolate sponge cake by weight', name_fr = 'Gâteau éponge chocolat au poids' where id = 'pos-19566' and name_en is null;
update public.products set name_en = 'Vanilla sponge cake by weight', name_fr = 'Gâteau éponge vanille au poids' where id = 'pos-19567' and name_en is null;
update public.products set name_en = 'Dolce Cup mango and vanilla sauce', name_fr = 'Sauce mangue et vanille Dolce Cup' where id = 'pos-19568' and name_en is null;
update public.products set name_en = 'Dixy paneer escalope 1 kg', name_fr = 'Escalope paneer Dixy 1 kg' where id = 'pos-19570' and name_en is null;
update public.products set name_en = 'Dixy paneer escalope spicy 1 kg', name_fr = 'Escalope paneer Dixy épicée 1 kg' where id = 'pos-19571' and name_en is null;
update public.products set name_en = 'Dixy strips mild 1 kg', name_fr = 'Aiguillettes Dixy douces 1 kg' where id = 'pos-19572' and name_en is null;
update public.products set name_en = 'Dixy strips spicy 1 kg', name_fr = 'Aiguillettes Dixy épicées 1 kg' where id = 'pos-19573' and name_en is null;
update public.products set name_en = 'Baker toasted pizza 70 g', name_fr = 'Pizza toastée Baker 70 g' where id = 'pos-19577' and name_en is null;
update public.products set name_en = 'Baker sweet pretzel 70 g', name_fr = 'Bretzel sucré Baker 70 g' where id = 'pos-19578' and name_en is null;
update public.products set name_en = 'Abu Auf beetroot and onion snacks 40 g', name_fr = 'Snacks betterave et oignon Abu Auf 40 g' where id = 'pos-19582' and name_en is null;
update public.products set name_en = 'Ahmad Tea cardamom tea 20 sachets', name_fr = 'Thé à la cardamome Ahmad Tea 20 sachets' where id = 'pos-19584' and name_en is null;
update public.products set name_en = 'Ahmad Tea Breakfast 100 tea bags', name_fr = 'Thé Breakfast Ahmad Tea 100 sachets' where id = 'pos-19585' and name_en is null;
update public.products set name_en = 'Ahmad Tea rose 20 tea bags', name_fr = 'Thé à la rose Ahmad Tea 20 sachets' where id = 'pos-19586' and name_en is null;
update public.products set name_en = 'Ahmad Tea green tea 100 g', name_fr = 'Thé vert Ahmad Tea 100 g' where id = 'pos-19587' and name_en is null;
update public.products set name_en = 'Maggi double minced meat stock 65 g', name_fr = 'Bouillon viande hachée double Maggi 65 g' where id = 'pos-19588' and name_en is null;
update public.products set name_en = 'Cadbury coffee biscuit', name_fr = 'Biscuit café Cadbury' where id = 'pos-19591' and name_en is null;
update public.products set name_en = 'Snickers coffee 40 g', name_fr = 'Snickers café 40 g' where id = 'pos-19594' and name_en is null;
update public.products set name_en = 'Coin chocolate, 1 piece', name_fr = 'Chocolat pièce, 1 pièce' where id = 'pos-19596' and name_en is null;
update public.products set name_en = 'Ahly Power Red energy drink 500 ml', name_fr = 'Boisson énergisante Ahly Power Red 500 ml' where id = 'pos-19597' and name_en is null;
update public.products set name_en = 'Extir corned beef 200 g', name_fr = 'Corned-beef Extir 200 g' where id = 'pos-19609' and name_en is null;
update public.products set name_en = 'Sofy long large panty, 76 pads', name_fr = 'Sofy panty long grand, 76 serviettes' where id = 'pos-19616' and name_en is null;
update public.products set name_en = 'Sofy regular panty with musk, 80 pads', name_fr = 'Sofy panty classique au musc, 80 serviettes' where id = 'pos-19617' and name_en is null;
update public.products set name_en = 'Kayan clear gloves', name_fr = 'Gants transparents Kayan' where id = 'pos-19620' and name_en is null;
update public.products set name_en = 'El Tahhan maamoul, 2 tubs', name_fr = 'Maamoul El Tahhan, 2 boîtes' where id = 'pos-19622' and name_en is null;
update public.products set name_en = 'Nestlé Ice Coffee American white', name_fr = 'Café glacé Nestlé American white' where id = 'pos-19625' and name_en is null;
update public.products set name_en = 'Nestlé Ice Coffee Americano', name_fr = 'Café glacé Nestlé Americano' where id = 'pos-19626' and name_en is null;
update public.products set name_en = 'Domty Fino whole wheat bread, 4 pieces', name_fr = 'Pain Fino complet Domty, 4 pièces' where id = 'pos-19627' and name_en is null;
update public.products set name_en = 'Mandolin 2 fingers 45 g', name_fr = 'Mandolin 2 doigts 45 g' where id = 'pos-19630' and name_en is null;
