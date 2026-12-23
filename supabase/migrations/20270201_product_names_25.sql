-- 20270201_product_names_25.sql
--
-- Product names, batch 25: the first 80 unnamed rows of «عناية الجسم»
-- (body care), in id order, pos-10615 through pos-15452.
--
-- Same rules as batches 1 to 24: the Arabic name is never touched, sizes keep
-- their unit, a price inside the source name stays in the price column while a
-- discount stays in the name, brand names stay as the brand writes them, and
-- French writes decimals with a comma. Every statement is guarded with
-- "and name_en is null", so a hand correction is never overwritten.
--
-- The till files more than body care under this department (cake, pudding,
-- laundry gel, tea), so those rows are named as they are rather than moved.
--
-- Safe to re-run.

update public.products set name_en = 'Dove beauty cream 150 ml, concentrated and nourishing for the body', name_fr = 'Crème de beauté Dove 150 ml, concentrée et nourrissante pour le corps' where id = 'pos-10615' and name_en is null;
update public.products set name_en = 'El Motaheda chantilly cream', name_fr = 'Crème chantilly El Motaheda' where id = 'pos-10667' and name_en is null;
update public.products set name_en = 'El Sunbula goulash 400+100 g', name_fr = 'Goulash El Sunbula 400+100 g' where id = 'pos-10821' and name_en is null;
update public.products set name_en = 'Velveta automatic laundry gel 1.5 L, black', name_fr = 'Gel lessive automatique Velveta 1,5 L, noir' where id = 'pos-10826' and name_en is null;
update public.products set name_en = 'Velveta automatic laundry gel 1.5 L, colours', name_fr = 'Gel lessive automatique Velveta 1,5 L, couleurs' where id = 'pos-10827' and name_en is null;
update public.products set name_en = 'Velveta automatic laundry gel 1.5 L, oxygen', name_fr = 'Gel lessive automatique Velveta 1,5 L, oxygène' where id = 'pos-10828' and name_en is null;
update public.products set name_en = 'Unilever medical Vaseline 100 ml', name_fr = 'Vaseline médicale Unilever 100 ml' where id = 'pos-10842' and name_en is null;
update public.products set name_en = 'Twix single caramel 11.25 g', name_fr = 'Caramel Twix single 11,25 g' where id = 'pos-11039' and name_en is null;
update public.products set name_en = 'Vaseline essential care lotion 400 ml, cocoa', name_fr = 'Lotion soin essentiel Vaseline 400 ml, cacao' where id = 'pos-11086' and name_en is null;
update public.products set name_en = 'Clear refreshing menthol hair cream 210 g', name_fr = 'Crème capillaire Clear menthol rafraîchissant 210 g' where id = 'pos-11265' and name_en is null;
update public.products set name_en = 'Clear anti-hairfall hair cream 210 g', name_fr = 'Crème capillaire Clear anti-chute 210 g' where id = 'pos-11266' and name_en is null;
update public.products set name_en = 'Dream coffee whitener 300 g', name_fr = 'Blanchisseur de café Dream 300 g' where id = 'pos-11305' and name_en is null;
update public.products set name_en = 'Haircode blue gel 250 ml, Free Style tube, discount', name_fr = 'Gel Haircode bleu 250 ml, tube Free Style, remise' where id = 'pos-114' and name_en is null;
update public.products set name_en = 'Haircode gel 160 ml, Free Style tube, 25 ml extra', name_fr = 'Gel Haircode 160 ml, tube Free Style, 25 ml offerts' where id = 'pos-115' and name_en is null;
update public.products set name_en = 'HoHo''s mix, cream and chocolate, jumbo', name_fr = 'Mix HoHo''s, crème et chocolat, géant' where id = 'pos-11516' and name_en is null;
update public.products set name_en = 'Glycerin oil', name_fr = 'Glycérine huile' where id = 'pos-11582' and name_en is null;
update public.products set name_en = 'Lipton English Breakfast tea, 25 tea bags', name_fr = 'Thé English Breakfast Lipton, 25 sachets' where id = 'pos-11625' and name_en is null;
update public.products set name_en = 'Vitrac Teen creamy spread 430 g', name_fr = 'Tartinable crémeux Vitrac Teen 430 g' where id = 'pos-11703' and name_en is null;
update public.products set name_en = 'Palmer''s olive oil hair cream 50 g', name_fr = 'Crème capillaire Palmer''s huile d''olive 50 g' where id = 'pos-11751' and name_en is null;
update public.products set name_en = 'Handy loofah, 3 pieces with glitter', name_fr = 'Fleur de douche Handy, 3 pièces avec paillettes' where id = 'pos-11880' and name_en is null;
update public.products set name_en = 'Oxi gel 3 kg, black', name_fr = 'Gel Oxi 3 kg, noir' where id = 'pos-12207' and name_en is null;
update public.products set name_en = 'Fiancée gel cream 125 ml, extra protection', name_fr = 'Crème gel Fiancée 125 ml, protection renforcée' where id = 'pos-12291' and name_en is null;
update public.products set name_en = 'Fun Day cupcake filled with strawberry cream 60 g', name_fr = 'Cupcake Fun Day fourré à la crème de fraise 60 g' where id = 'pos-12395' and name_en is null;
update public.products set name_en = 'Eva skin cream 20 g, honey', name_fr = 'Crème pour la peau Eva 20 g, miel' where id = 'pos-12429' and name_en is null;
update public.products set name_en = 'Eva skin cream 20 g, cucumber', name_fr = 'Crème pour la peau Eva 20 g, concombre' where id = 'pos-12430' and name_en is null;
update public.products set name_en = 'Care & More cream 75 ml, glycerin and vanilla', name_fr = 'Crème Care & More 75 ml, glycérine et vanille' where id = 'pos-12748' and name_en is null;
update public.products set name_en = 'Unilever medical Vaseline 100 ml, plain', name_fr = 'Vaseline médicale Unilever 100 ml, nature' where id = 'pos-12750' and name_en is null;
update public.products set name_en = 'Velveta gel for black clothes 1 L', name_fr = 'Gel Velveta pour vêtements noirs 1 L' where id = 'pos-12878' and name_en is null;
update public.products set name_en = 'Casanova hair cream 150 g', name_fr = 'Crème capillaire Casanova 150 g' where id = 'pos-13006' and name_en is null;
update public.products set name_en = 'Vaseline cocoa glow lotion 200 ml', name_fr = 'Lotion Vaseline éclat cacao 200 ml' where id = 'pos-13117' and name_en is null;
update public.products set name_en = 'Vaseline pure moisture jelly 250 ml', name_fr = 'Gelée hydratante Vaseline pure 250 ml' where id = 'pos-13119' and name_en is null;
update public.products set name_en = 'Pandoline moringa hair cream', name_fr = 'Crème capillaire Pandoline à la moringa' where id = 'pos-13201' and name_en is null;
update public.products set name_en = 'Care & More cream 75 g, coconut', name_fr = 'Crème Care & More 75 g, coco' where id = 'pos-13214' and name_en is null;
update public.products set name_en = 'Johnson''s soft cream 100 g', name_fr = 'Crème douce Johnson''s 100 g' where id = 'pos-13305' and name_en is null;
update public.products set name_en = 'Herbal cream bath 600 ml, jojoba', name_fr = 'Bain de crème Herbal 600 ml, jojoba' where id = 'pos-13398' and name_en is null;
update public.products set name_en = 'Bless argan cream bath 250 ml', name_fr = 'Bain de crème Bless argan 250 ml' where id = 'pos-13399' and name_en is null;
update public.products set name_en = 'Unilever medical Vaseline 50 ml', name_fr = 'Vaseline médicale Unilever 50 ml' where id = 'pos-13407' and name_en is null;
update public.products set name_en = 'HoHo''s cream, small', name_fr = 'Crème HoHo''s, petit' where id = 'pos-13445' and name_en is null;
update public.products set name_en = 'Cocoa Lovers cream sandwich', name_fr = 'Sandwich Cocoa Lovers à la crème' where id = 'pos-13450' and name_en is null;
update public.products set name_en = 'Mood hand cream 50 g, assorted', name_fr = 'Crème pour les mains Mood 50 g, assortis' where id = 'pos-13598' and name_en is null;
update public.products set name_en = 'Mood body lotion 150 g, assorted', name_fr = 'Lotion corporelle Mood 150 g, assortis' where id = 'pos-13599' and name_en is null;
update public.products set name_en = 'Mood body splash 175 ml', name_fr = 'Body splash Mood 175 ml' where id = 'pos-13600' and name_en is null;
update public.products set name_en = 'HoHo''s cream, large', name_fr = 'Crème HoHo''s, grand' where id = 'pos-13606' and name_en is null;
update public.products set name_en = 'Twinkies cream cake, small', name_fr = 'Cake Twinkies à la crème, petit' where id = 'pos-13612' and name_en is null;
update public.products set name_en = 'Enchanter body lotion 250 ml + 50 g gift', name_fr = 'Lotion corporelle Enchanter 250 ml + 50 g offerts' where id = 'pos-13728' and name_en is null;
update public.products set name_en = 'Eva Aloe hair cream 85 g', name_fr = 'Crème capillaire Eva Aloe 85 g' where id = 'pos-13770' and name_en is null;
update public.products set name_en = 'Eva body splash 240 ml, Red Glamour', name_fr = 'Body splash Eva 240 ml, Red Glamour' where id = 'pos-13984' and name_en is null;
update public.products set name_en = 'Relisho gluten-free pen pasta 300 g', name_fr = 'Pâtes stylos sans gluten Relisho 300 g' where id = 'pos-14208' and name_en is null;
update public.products set name_en = 'Juhayna vanilla pudding 100 g', name_fr = 'Flan Juhayna vanille 100 g' where id = 'pos-14255' and name_en is null;
update public.products set name_en = 'Juhayna chocolate pudding 60 g', name_fr = 'Flan Juhayna chocolat 60 g' where id = 'pos-14258' and name_en is null;
update public.products set name_en = 'Vatika baby lotion 100 ml', name_fr = 'Lotion bébé Vatika 100 ml' where id = 'pos-14281' and name_en is null;
update public.products set name_en = 'Natag El Tabeea cream bath 35 g', name_fr = 'Bain de crème Natag El Tabeea 35 g' where id = 'pos-14282' and name_en is null;
update public.products set name_en = 'Juhayna chocolate pudding 100 g, 4-piece offer', name_fr = 'Flan Juhayna chocolat 100 g, offre 4 pièces' where id = 'pos-14354' and name_en is null;
update public.products set name_en = 'Oxi black gel 2.5 kg', name_fr = 'Gel Oxi noir 2,5 kg' where id = 'pos-14438' and name_en is null;
update public.products set name_en = 'Fair & Lovely cream 90 g, for the skin', name_fr = 'Crème Fair & Lovely 90 g, pour la peau' where id = 'pos-14509' and name_en is null;
update public.products set name_en = 'Haircode red cream 140 g', name_fr = 'Crème Haircode rouge 140 g' where id = 'pos-14666' and name_en is null;
update public.products set name_en = 'Nivea Soft skin cream 50 ml', name_fr = 'Crème pour la peau Nivea Soft 50 ml' where id = 'pos-14674' and name_en is null;
update public.products set name_en = 'Ketilo creamy 250 g', name_fr = 'Crémeux Ketilo 250 g' where id = 'pos-14733' and name_en is null;
update public.products set name_en = 'HoHo''s cake filled with cocoa cream', name_fr = 'Cake HoHo''s fourré à la crème de cacao' where id = 'pos-14759' and name_en is null;
update public.products set name_en = 'HoHo''s cake filled with cocoa cream, family', name_fr = 'Cake HoHo''s fourré à la crème de cacao, familial' where id = 'pos-14760' and name_en is null;
update public.products set name_en = 'HoHo''s vanilla cream cake, family', name_fr = 'Cake HoHo''s à la crème de vanille, familial' where id = 'pos-14762' and name_en is null;
update public.products set name_en = 'Original Twinkies filled with cream, super', name_fr = 'Twinkies Original fourré à la crème, super' where id = 'pos-14763' and name_en is null;
update public.products set name_en = 'Juhayna caramel pudding 100 g', name_fr = 'Flan Juhayna caramel 100 g' where id = 'pos-14787' and name_en is null;
update public.products set name_en = 'Theo creamy French onion sauce 300 g', name_fr = 'Sauce oignon français crémeuse Theo 300 g' where id = 'pos-14824' and name_en is null;
update public.products set name_en = 'El Rashidi El Mizan cremita 350 g', name_fr = 'Cremita El Rashidi El Mizan 350 g' where id = 'pos-14880' and name_en is null;
update public.products set name_en = 'Dove leave-in cream for curly hair 300 g', name_fr = 'Crème sans rinçage Dove cheveux bouclés 300 g' where id = 'pos-14921' and name_en is null;
update public.products set name_en = 'Pandoline Wavy apricot hair cream', name_fr = 'Crème capillaire Pandoline Wavy abricot' where id = 'pos-15018' and name_en is null;
update public.products set name_en = 'Fiancée hair cream 225 g, blue', name_fr = 'Crème capillaire Fiancée 225 g, bleu' where id = 'pos-15019' and name_en is null;
update public.products set name_en = 'Dream coffee whitener 150 g', name_fr = 'Blanchisseur de café Dream 150 g' where id = 'pos-15060' and name_en is null;
update public.products set name_en = 'Sky Extra Hold gel cream 250 g', name_fr = 'Crème gel Sky Extra Hold 250 g' where id = 'pos-15159' and name_en is null;
update public.products set name_en = 'Luna hand and heel cream 20 g', name_fr = 'Crème mains et talons Luna 20 g' where id = 'pos-15186' and name_en is null;
update public.products set name_en = 'Two Twinkies, cream and chocolate', name_fr = 'Deux Twinkies, crème et chocolat' where id = 'pos-15245' and name_en is null;
update public.products set name_en = 'Two Twinkies, cream and strawberry', name_fr = 'Deux Twinkies, crème et fraise' where id = 'pos-15246' and name_en is null;
update public.products set name_en = 'Double cream Twinkies super', name_fr = 'Twinkies double crème super' where id = 'pos-15247' and name_en is null;
update public.products set name_en = 'Vatika almond and honey hair styling cream 190 ml, 10% off', name_fr = 'Crème coiffante Vatika amande et miel 190 ml, -10%' where id = 'pos-15286' and name_en is null;
update public.products set name_en = 'Care & More tropical lotion 150 g', name_fr = 'Lotion tropicale Care & More 150 g' where id = 'pos-15290' and name_en is null;
update public.products set name_en = 'Badawy goulash 350 g', name_fr = 'Goulash Badawy 350 g' where id = 'pos-15387' and name_en is null;
update public.products set name_en = 'Haircode biotin green spray cream 140 ml', name_fr = 'Crème en spray Haircode biotine vert 140 ml' where id = 'pos-15396' and name_en is null;
update public.products set name_en = 'Parchute hair cream 210 g', name_fr = 'Crème capillaire Parchute 210 g' where id = 'pos-15410' and name_en is null;
update public.products set name_en = 'Juhayna premium pudding 150 g, caramel toffee', name_fr = 'Flan Juhayna premium 150 g, caramel toffee' where id = 'pos-15452' and name_en is null;
