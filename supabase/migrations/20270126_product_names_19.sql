-- 20270126_product_names_19.sql
--
-- Product names, batch 19: the next 80 rows of «غير مصنف», in id order
-- (pos-18605 through pos-18846).
--
-- Same rules as batches 1 to 18: the Arabic name is never touched, sizes keep
-- their unit, a price inside the source name stays in the price column and out
-- of the generated name, brand names stay as the brand writes them, and French
-- writes decimals with a comma. Every statement is guarded with
-- "and name_en is null", so a hand correction is never overwritten.
--
-- Safe to re-run.

update public.products set name_en = 'Rich Bake fino bread, 4 pieces', name_fr = 'Pain fino Rich Bake, 4 pièces' where id = 'pos-18605' and name_en is null;
update public.products set name_en = 'Rich Bake tannour bread with bran', name_fr = 'Pain tannour au son Rich Bake' where id = 'pos-18606' and name_en is null;
update public.products set name_en = 'Frolla peach Mimix stick', name_fr = 'Stick Frolla pêche Mimix' where id = 'pos-18611' and name_en is null;
update public.products set name_en = 'Timys Honey Pops 225 g', name_fr = 'Honey Pops Timys 225 g' where id = 'pos-18613' and name_en is null;
update public.products set name_en = 'Sabdz lemon 95 g', name_fr = 'Citron Sabdz 95 g' where id = 'pos-18614' and name_en is null;
update public.products set name_en = 'Abu Auf nut bar with coconut and fruit 40 g', name_fr = 'Barre aux fruits secs coco et fruits Abu Auf 40 g' where id = 'pos-18622' and name_en is null;
update public.products set name_en = 'Abu Auf barbecue pretzel 35 g', name_fr = 'Bretzel barbecue Abu Auf 35 g' where id = 'pos-18625' and name_en is null;
update public.products set name_en = 'Zahret El Wady couscous', name_fr = 'Couscous Zahret El Wady' where id = 'pos-18634' and name_en is null;
update public.products set name_en = 'El Karma nectarine', name_fr = 'Nectarine El Karma' where id = 'pos-18635' and name_en is null;
update public.products set name_en = 'Jaguar Prime chilli', name_fr = 'Jaguar Prime piment' where id = 'pos-18650' and name_en is null;
update public.products set name_en = 'Oxi automatic washing powder 4+1 kg, perfume breeze', name_fr = 'Lessive automatique Oxi 4+1 kg, brise de parfums' where id = 'pos-18653' and name_en is null;
update public.products set name_en = 'El Shorouk cling film 100 m', name_fr = 'Film étirable El Shorouk 100 m' where id = 'pos-18658' and name_en is null;
update public.products set name_en = 'El Shorouk cling film 40 m', name_fr = 'Film étirable El Shorouk 40 m' where id = 'pos-18659' and name_en is null;
update public.products set name_en = 'El Shorouk table cover 1 kg', name_fr = 'Nappe El Shorouk 1 kg' where id = 'pos-18660' and name_en is null;
update public.products set name_en = 'El Shorouk table cover, half kilo', name_fr = 'Nappe El Shorouk, un demi-kilo' where id = 'pos-18661' and name_en is null;
update public.products set name_en = 'Troopy Dips lollipop 25 g', name_fr = 'Sucette Troopy Dips 25 g' where id = 'pos-18671' and name_en is null;
update public.products set name_en = 'Joyce Drop lollipop, berry flavour, 26', name_fr = 'Sucette Joyce Drop, saveur fruits rouges, 26' where id = 'pos-18673' and name_en is null;
update public.products set name_en = 'CC Stick strawberry chewing gum 16 g', name_fr = 'Chewing-gum CC Stick fraise 16 g' where id = 'pos-18675' and name_en is null;
update public.products set name_en = 'Mr Bubble chewing gum, blueberry flavour', name_fr = 'Chewing-gum Mr Bubble, saveur myrtille' where id = 'pos-18676' and name_en is null;
update public.products set name_en = 'El Samman karak tea light sachet', name_fr = 'Thé karak El Samman light sachet' where id = 'pos-18678' and name_en is null;
update public.products set name_en = 'El Damiaty cheddar sauce 250 g', name_fr = 'Sauce cheddar El Damiaty 250 g' where id = 'pos-18688' and name_en is null;
update public.products set name_en = 'Ben Suleiman spiced coffee with cardamom 125 g', name_fr = 'Café épicé à la cardamome Ben Suleiman 125 g' where id = 'pos-18689' and name_en is null;
update public.products set name_en = 'Barbican barley drink 330 ml glass, peach', name_fr = 'Boisson d''orge Barbican 330 ml verre, pêche' where id = 'pos-18695' and name_en is null;
update public.products set name_en = 'Barbican barley drink 330 ml glass, pineapple', name_fr = 'Boisson d''orge Barbican 330 ml verre, ananas' where id = 'pos-18696' and name_en is null;
update public.products set name_en = 'Barbican barley drink 330 ml glass, apple', name_fr = 'Boisson d''orge Barbican 330 ml verre, pomme' where id = 'pos-18697' and name_en is null;
update public.products set name_en = 'Fox hard toothbrush', name_fr = 'Brosse à dents Fox dure' where id = 'pos-18715' and name_en is null;
update public.products set name_en = 'Fox medium toothbrush', name_fr = 'Brosse à dents Fox médium' where id = 'pos-18716' and name_en is null;
update public.products set name_en = 'Fox Interdent medium toothbrush', name_fr = 'Brosse à dents Fox Interdent médium' where id = 'pos-18717' and name_en is null;
update public.products set name_en = 'Fox Interdent hard toothbrush', name_fr = 'Brosse à dents Fox Interdent dure' where id = 'pos-18718' and name_en is null;
update public.products set name_en = 'Fox Black and White toothbrush', name_fr = 'Brosse à dents Fox Black and White' where id = 'pos-18722' and name_en is null;
update public.products set name_en = 'Fox Black and White toothbrush', name_fr = 'Brosse à dents Fox Black and White' where id = 'pos-18723' and name_en is null;
update public.products set name_en = 'Maple curved cleaning sponge, 2 pieces', name_fr = 'Éponge de nettoyage courbée Maple, 2 pièces' where id = 'pos-18727' and name_en is null;
update public.products set name_en = 'Tello lint-free roll, 15 pieces', name_fr = 'Rouleau sans peluches Tello, 15 pièces' where id = 'pos-18728' and name_en is null;
update public.products set name_en = 'Vixelon cover cap, large, 25 pieces', name_fr = 'Coiffe de protection Vixelon, grande, 25 pièces' where id = 'pos-18729' and name_en is null;
update public.products set name_en = 'Vixelon cover cap, medium, 50 pieces', name_fr = 'Coiffe de protection Vixelon, moyenne, 50 pièces' where id = 'pos-18730' and name_en is null;
update public.products set name_en = 'Vixelon cover cap, small, 60 pieces', name_fr = 'Coiffe de protection Vixelon, petite, 60 pièces' where id = 'pos-18731' and name_en is null;
update public.products set name_en = 'Dogra bin bag roll 70x98', name_fr = 'Rouleau de sacs poubelle Dogra 70x98' where id = 'pos-18734' and name_en is null;
update public.products set name_en = 'Fox View medium toothbrush', name_fr = 'Brosse à dents Fox View médium' where id = 'pos-18735' and name_en is null;
update public.products set name_en = 'Fox View soft toothbrush', name_fr = 'Brosse à dents Fox View souple' where id = 'pos-18736' and name_en is null;
update public.products set name_en = 'Fox Comfort hard toothbrush', name_fr = 'Brosse à dents Fox Comfort dure' where id = 'pos-18737' and name_en is null;
update public.products set name_en = 'Fox Comfort medium toothbrush', name_fr = 'Brosse à dents Fox Comfort médium' where id = 'pos-18738' and name_en is null;
update public.products set name_en = 'Blue Shark energy drink 250 ml', name_fr = 'Boisson énergisante Blue Shark 250 ml' where id = 'pos-18746' and name_en is null;
update public.products set name_en = 'Friska sticks, 5 pieces', name_fr = 'Sticks Friska, 5 pièces' where id = 'pos-18747' and name_en is null;
update public.products set name_en = 'Domty cheddar sauce 250 g', name_fr = 'Sauce cheddar Domty 250 g' where id = 'pos-18748' and name_en is null;
update public.products set name_en = 'Domty smoked cheddar sauce 250 g', name_fr = 'Sauce cheddar fumé Domty 250 g' where id = 'pos-18749' and name_en is null;
update public.products set name_en = 'Domty cheddar sauce 250 g', name_fr = 'Sauce cheddar Domty 250 g' where id = 'pos-18750' and name_en is null;
update public.products set name_en = 'Eva Sensz 85 ml, In The Clouds', name_fr = 'Eva Sensz 85 ml, In The Clouds' where id = 'pos-18751' and name_en is null;
update public.products set name_en = 'Kiri salami salad', name_fr = 'Salade au salami Kiri' where id = 'pos-18753' and name_en is null;
update public.products set name_en = 'Cooky liver and gizzards 500 g', name_fr = 'Foie et gésiers Cooky 500 g' where id = 'pos-18759' and name_en is null;
update public.products set name_en = 'Close Up charcoal and coconut 75 ml', name_fr = 'Close Up charbon et coco 75 ml' where id = 'pos-18760' and name_en is null;
update public.products set name_en = 'Rexona spray 150 ml, women invisible', name_fr = 'Spray Rexona 150 ml, femme invisible' where id = 'pos-18763' and name_en is null;
update public.products set name_en = 'Rexona roll-on 50 ml, peach and lemongrass', name_fr = 'Roll-on Rexona 50 ml, pêche et citronnelle' where id = 'pos-18764' and name_en is null;
update public.products set name_en = 'Rexona spray 150 ml, women bamboo', name_fr = 'Spray Rexona 150 ml, femme bambou' where id = 'pos-18765' and name_en is null;
update public.products set name_en = 'Rexona roll-on 20 ml, men', name_fr = 'Roll-on Rexona 20 ml, homme' where id = 'pos-18766' and name_en is null;
update public.products set name_en = 'Rexona roll-on 50 ml, men rosewood and mint', name_fr = 'Roll-on Rexona 50 ml, homme bois de rose et menthe' where id = 'pos-18767' and name_en is null;
update public.products set name_en = 'Rexona spray 150 ml, men Extra Cool', name_fr = 'Spray Rexona 150 ml, homme Extra Cool' where id = 'pos-18768' and name_en is null;
update public.products set name_en = 'Rexona spray 150 ml, men charcoal purity', name_fr = 'Spray Rexona 150 ml, homme pureté au charbon' where id = 'pos-18769' and name_en is null;
update public.products set name_en = 'Rexona spray 150 ml, men Extra Cool, discount', name_fr = 'Spray Rexona 150 ml, homme Extra Cool, remise' where id = 'pos-18770' and name_en is null;
update public.products set name_en = 'X Black Night spray 150 ml', name_fr = 'Spray X Black Night 150 ml' where id = 'pos-18771' and name_en is null;
update public.products set name_en = 'Gazila mix mozzarella 200 g', name_fr = 'Mozzarella mix Gazila 200 g' where id = 'pos-18772' and name_en is null;
update public.products set name_en = 'Gazila mozzarella 200 g', name_fr = 'Mozzarella Gazila 200 g' where id = 'pos-18773' and name_en is null;
update public.products set name_en = 'Gazila natural mozzarella 1 kg', name_fr = 'Mozzarella naturelle Gazila 1 kg' where id = 'pos-18774' and name_en is null;
update public.products set name_en = 'Gazila natural mozzarella sticks 1 kg', name_fr = 'Bâtonnets de mozzarella naturelle Gazila 1 kg' where id = 'pos-18775' and name_en is null;
update public.products set name_en = 'Gazila vegetarian mozzarella sticks 1 kg', name_fr = 'Bâtonnets de mozzarella végétale Gazila 1 kg' where id = 'pos-18776' and name_en is null;
update public.products set name_en = 'Gazila vegetarian mozzarella 1 kg', name_fr = 'Mozzarella végétale Gazila 1 kg' where id = 'pos-18777' and name_en is null;
update public.products set name_en = 'Bubana charcoal sheet mask', name_fr = 'Masque en feuille Bubana au charbon' where id = 'pos-18822' and name_en is null;
update public.products set name_en = 'Conree corned beef 340 g', name_fr = 'Corned-beef Conree 340 g' where id = 'pos-18826' and name_en is null;
update public.products set name_en = 'Nivea roll-on Pearl and Beauty 50 ml', name_fr = 'Roll-on Nivea Pearl and Beauty 50 ml' where id = 'pos-18828' and name_en is null;
update public.products set name_en = 'Nivea roll-on Pearl and Beauty Fine Fragrance 50 ml', name_fr = 'Roll-on Nivea Pearl and Beauty Fine Fragrance 50 ml' where id = 'pos-18829' and name_en is null;
update public.products set name_en = 'Nivea roll-on Silver Protect 50 ml', name_fr = 'Roll-on Nivea Silver Protect 50 ml' where id = 'pos-18831' and name_en is null;
update public.products set name_en = 'Nivea roll-on Deep Espresso 50 ml', name_fr = 'Roll-on Nivea Deep Espresso 50 ml' where id = 'pos-18832' and name_en is null;
update public.products set name_en = 'Nivea roll-on Fresh Active 50 ml', name_fr = 'Roll-on Nivea Fresh Active 50 ml' where id = 'pos-18833' and name_en is null;
update public.products set name_en = 'Nivea roll-on Deep Dark Wood 50 ml', name_fr = 'Roll-on Nivea Deep Dark Wood 50 ml' where id = 'pos-18837' and name_en is null;
update public.products set name_en = 'Nivea roll-on Black and White Silk Smooth 50 ml', name_fr = 'Roll-on Nivea Black and White Silk Smooth 50 ml' where id = 'pos-18839' and name_en is null;
update public.products set name_en = 'Nivea roll-on Black and White Original 50 ml', name_fr = 'Roll-on Nivea Black and White Original 50 ml' where id = 'pos-18841' and name_en is null;
update public.products set name_en = 'Nivea roll-on Fresh Natural 50 ml', name_fr = 'Roll-on Nivea Fresh Natural 50 ml' where id = 'pos-18842' and name_en is null;
update public.products set name_en = 'Nivea spray 150 ml, Fresh Active', name_fr = 'Spray Nivea 150 ml, Fresh Active' where id = 'pos-18843' and name_en is null;
update public.products set name_en = 'Nivea spray 150 ml, Fresh Natural', name_fr = 'Spray Nivea 150 ml, Fresh Natural' where id = 'pos-18844' and name_en is null;
update public.products set name_en = 'Nivea spray 150 ml, Black and White Original', name_fr = 'Spray Nivea 150 ml, Black and White Original' where id = 'pos-18845' and name_en is null;
update public.products set name_en = 'Nivea spray 150 ml, Black and White Silk Smooth', name_fr = 'Spray Nivea 150 ml, Black and White Silk Smooth' where id = 'pos-18846' and name_en is null;
