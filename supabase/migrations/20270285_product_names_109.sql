-- 20270285_product_names_109.sql
--
-- Product names: the 42 unnamed rows of «بيض», in id order, one batch.
--
-- Same rules as the batches before it. This department was filled by the word ابيض (white), so it is not an egg shelf: only pos-3279 and pos-3280 are eggs. The rest are named as the product they actually are.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-11100 | خل ابيض الرحيق المختوم لتر
update public.products set name_en = 'Sealed Nectar white vinegar 1 L', name_fr = 'Vinaigre blanc Le Nectar Scellé 1 L' where id = 'pos-11100' and name_en is null;
-- pos-11178 | ابيض مسك الومنيوم
update public.products set name_en = 'White aluminium musk, per kilo', name_fr = 'Musc blanc aluminium, au kilo' where id = 'pos-11178' and name_en is null;
-- pos-11179 | الطهارة مسك ابيض و اسود
update public.products set name_en = 'El Tahara white and black musk', name_fr = 'Musc blanc et noir El Tahara' where id = 'pos-11179' and name_en is null;
-- pos-11982 | العجينة البيضاء افوفا دلكا 100 جم
update public.products set name_en = 'Afofa white dough Delka 100 g', name_fr = 'Pâte blanche Afofa Delka 100 g' where id = 'pos-11982' and name_en is null;
-- pos-11983 | العجينة البيضاء افوفا رد فيلفيد 100 جم
update public.products set name_en = 'Afofa white dough Red Velvet 100 g', name_fr = 'Pâte blanche Afofa Red Velvet 100 g' where id = 'pos-11983' and name_en is null;
-- pos-12456 | جل اوتوماتيك 3ك أوكسى ابيض / لافندر
update public.products set name_en = 'Oxi automatic washing gel 3 kg, white and lavender', name_fr = 'Gel lavage automatique Oxi 3 kg, blanc et lavande' where id = 'pos-12456' and name_en is null;
-- pos-12499 | بصل الكرمه ابيض جديد
update public.products set name_en = 'El Karma white onion, new', name_fr = 'Oignon blanc El Karma, nouveau' where id = 'pos-12499' and name_en is null;
-- pos-12877 | للملابس البيضاء فلفيتا 1 لتر
update public.products set name_en = 'Velveta white laundry liquid 1 L', name_fr = 'Lessive blanche Velveta 1 L' where id = 'pos-12877' and name_en is null;
-- pos-13323 | بار فريسكا شوكلاته بيضا
update public.products set name_en = 'Freska white chocolate bar', name_fr = 'Barre chocolat blanc Freska' where id = 'pos-13323' and name_en is null;
-- pos-13641 | ابيض طرى رودس طبيعى 250 جم
update public.products set name_en = 'Rhodes natural white soft cheese 250 g', name_fr = 'Fromage blanc doux naturel Rhodes 250 g' where id = 'pos-13641' and name_en is null;
-- pos-13669 | سمك فيليه اتش ام ابيض باسا 1.1 كجم
update public.products set name_en = 'HM white basa fish fillet 1.1 kg', name_fr = 'Filet de poisson basa blanc HM 1,1 kg' where id = 'pos-13669' and name_en is null;
-- pos-13850 | بيضة بالشيكولاته كريزي
update public.products set name_en = 'Crazy chocolate egg', name_fr = 'Œuf en chocolat Crazy' where id = 'pos-13850' and name_en is null;
-- pos-13929 | بيض ماكس تويز مشرشر
update public.products set name_en = 'Max Toys zigzag egg', name_fr = 'Œuf Max Toys zigzag' where id = 'pos-13929' and name_en is null;
-- pos-14005 | ابيض طرى رودس طبيعى 500 جم
update public.products set name_en = 'Rhodes natural white soft cheese 500 g', name_fr = 'Fromage blanc doux naturel Rhodes 500 g' where id = 'pos-14005' and name_en is null;
-- pos-14385 | بيض أوزمو شيكولاته 20جم
update public.products set name_en = 'Osmo chocolate egg 20 g', name_fr = 'Œuf en chocolat Osmo 20 g' where id = 'pos-14385' and name_en is null;
-- pos-15676 | وايتينج مبيض سيجنال 50 جم
update public.products set name_en = 'Signal whitening powder 50 g', name_fr = 'Poudre éclaircissante Signal 50 g' where id = 'pos-15676' and name_en is null;
-- pos-16486 | مشروب 250 ملل بطعم راوخ العنب الابيض
update public.products set name_en = 'Rawk drink 250 ml, white grape flavour', name_fr = 'Boisson Rawk 250 ml, raisin blanc' where id = 'pos-16486' and name_en is null;
-- pos-16780 | رول كوين قمامة ابيض 1 ك 60*70
update public.products set name_en = 'Queen white bin bag roll 1 kg, 60 x 70', name_fr = 'Rouleau sacs poubelle blancs Queen 1 kg, 60 x 70' where id = 'pos-16780' and name_en is null;
-- pos-16866 | خل ابيض طبيعى وسام لاند 900 جم
update public.products set name_en = 'Sam Land natural white vinegar 900 g', name_fr = 'Vinaigre blanc naturel Sam Land 900 g' where id = 'pos-16866' and name_en is null;
-- pos-17522 | هاند ووش دوش ابيض 450 ملى
update public.products set name_en = 'Doush white hand wash 450 ml', name_fr = 'Savon mains blanc Doush 450 ml' where id = 'pos-17522' and name_en is null;
-- pos-18079 | مشروب طاقه 250 مل ريد بول خوخ ابيض
update public.products set name_en = 'Red Bull energy drink 250 ml, white peach', name_fr = 'Boisson énergisante Red Bull 250 ml, pêche blanche' where id = 'pos-18079' and name_en is null;
-- pos-18080 | بيضة اولادي تيكا فان صغيرة
update public.products set name_en = 'Tika Fan Oladi small egg', name_fr = 'Petit œuf Tika Fan Oladi' where id = 'pos-18080' and name_en is null;
-- pos-18081 | بيضة صغيرة تيكا فن بناتي
update public.products set name_en = 'Tika Fan girls small egg', name_fr = 'Petit œuf Tika Fan filles' where id = 'pos-18081' and name_en is null;
-- pos-18214 | ويكي بيض اطفال هيمتو لعبة
update public.products set name_en = 'Hemto Wiki kids egg with toy', name_fr = 'Œuf enfant Wiki Hemto avec jouet' where id = 'pos-18214' and name_en is null;
-- pos-18802 | سمك باسا وايت فيش ابيض 1 ك
update public.products set name_en = 'White basa fish 1 kg', name_fr = 'Poisson basa blanc 1 kg' where id = 'pos-18802' and name_en is null;
-- pos-19422 | سمك فيليه باسا شرائح طويله ابيض الفيومي 1 كجم
update public.products set name_en = 'El Fayoumi white basa fillet, long slices 1 kg', name_fr = 'Filet de basa blanc El Fayoumi, longues tranches 1 kg' where id = 'pos-19422' and name_en is null;
-- pos-19514 | بيض الوان فروت سلات 20 جم
update public.products set name_en = 'Fruit Slots colour egg 20 g', name_fr = 'Œuf coloré Fruit Slots 20 g' where id = 'pos-19514' and name_en is null;
-- pos-19515 | بيض الوان بالفواكه فروت سلات 20 جم
update public.products set name_en = 'Fruit Slots fruit colour egg 20 g', name_fr = 'Œuf coloré aux fruits Fruit Slots 20 g' where id = 'pos-19515' and name_en is null;
-- pos-19516 | بيض الوان برجر فروت سلات 20 جم
update public.products set name_en = 'Fruit Slots burger colour egg 20 g', name_fr = 'Œuf coloré burger Fruit Slots 20 g' where id = 'pos-19516' and name_en is null;
-- pos-19966 | وايتينج مبيض سيجنال 100 مل
update public.products set name_en = 'Signal whitening powder 100 ml', name_fr = 'Poudre éclaircissante Signal 100 ml' where id = 'pos-19966' and name_en is null;
-- pos-19988 | جل اوريجنال ابيض اوكسى 900 جم
update public.products set name_en = 'Oxi original white gel 900 g', name_fr = 'Gel blanc original Oxi 900 g' where id = 'pos-19988' and name_en is null;
-- pos-20272 | ابيض ليف صينى
update public.products set name_en = 'Chinese white loofah', name_fr = 'Loofah blanc chinois' where id = 'pos-20272' and name_en is null;
-- pos-3279 | بالعدد بيض أحمر
update public.products set name_en = 'Red eggs, sold by the piece', name_fr = 'Œufs rouges, à la pièce' where id = 'pos-3279' and name_en is null;
-- pos-3280 | بالعدد بيض بلدي
update public.products set name_en = 'Local eggs, sold by the piece', name_fr = 'Œufs locaux, à la pièce' where id = 'pos-3280' and name_en is null;
-- pos-4691 | ابيض فلفل حصى
update public.products set name_en = 'White peppercorns', name_fr = 'Poivre blanc en grains' where id = 'pos-4691' and name_en is null;
-- pos-4692 | ابيض فلفل ناعم
update public.products set name_en = 'Ground white pepper', name_fr = 'Poivre blanc moulu' where id = 'pos-4692' and name_en is null;
-- pos-4716 | ابيض سمسم
update public.products set name_en = 'White sesame', name_fr = 'Sésame blanc' where id = 'pos-4716' and name_en is null;
-- pos-4757 | ابيض خردل
update public.products set name_en = 'White mustard', name_fr = 'Moutarde blanche' where id = 'pos-4757' and name_en is null;
-- pos-5766 | بيضة تيكا فان اولادي كبيره
update public.products set name_en = 'Tika Fan Oladi large egg', name_fr = 'Grand œuf Tika Fan Oladi' where id = 'pos-5766' and name_en is null;
-- pos-5767 | بيضة تيكا فان بناتي كبيره
update public.products set name_en = 'Tika Fan girls large egg', name_fr = 'Grand œuf Tika Fan filles' where id = 'pos-5767' and name_en is null;
-- pos-7825 | سمك فيليه باسا ابيض 1كجم
update public.products set name_en = 'White basa fish fillet 1 kg', name_fr = 'Filet de poisson basa blanc 1 kg' where id = 'pos-7825' and name_en is null;
-- pos-9908 | بيضة تيكا فان وسط أحمر
update public.products set name_en = 'Tika Fan medium red egg', name_fr = 'Œuf rouge moyen Tika Fan' where id = 'pos-9908' and name_en is null;
