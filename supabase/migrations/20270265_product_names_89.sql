-- 20270265_product_names_89.sql
--
-- Product names, batch 89: the first 80 unnamed rows of «مشروبات شاي», in id order.
-- The department is read as coalesce(category_override, category_id).
--
-- Same rules as batches 1 to 88. فتلة is a tea bag, ف is its short form in the
-- till, and فلتر a filter bag. شاي كرك is karak tea, شاي ناعم fine tea.
-- A discount stays out; a free mug or a free 40 g stays in.
-- Every statement carries the live Arabic name it was built from.
--
-- Safe to re-run.

-- pos-11191 | شاي احمد تى بابونج 20 ف
update public.products set name_en = 'Ahmad Tea chamomile 20 tea bags', name_fr = 'Thé camomille Ahmad Tea 20 sachets' where id = 'pos-11191' and name_en is null;
-- pos-11895 | شاي 25 فتلة ليبتون أخضر بالنعناع
update public.products set name_en = 'Lipton green tea with mint 25 tea bags', name_fr = 'Thé vert Lipton à la menthe 25 sachets' where id = 'pos-11895' and name_en is null;
-- pos-12007 | شاي اخضر ليبتون 25 فتلة خصم 20%
update public.products set name_en = 'Lipton green tea 25 tea bags', name_fr = 'Thé vert Lipton 25 sachets' where id = 'pos-12007' and name_en is null;
-- pos-12264 | شاي الجوهرة 40 جم
update public.products set name_en = 'El Gawhara tea 40 g', name_fr = 'Thé El Gawhara 40 g' where id = 'pos-12264' and name_en is null;
-- pos-12729 | شاي اخضر ليبتون 12 فتلة
update public.products set name_en = 'Lipton green tea 12 tea bags', name_fr = 'Thé vert Lipton 12 sachets' where id = 'pos-12729' and name_en is null;
-- pos-13173 | شاي اخضر ليبتون 25 فتلة بالنعناع
update public.products set name_en = 'Lipton green tea with mint 25 tea bags', name_fr = 'Thé vert Lipton à la menthe 25 sachets' where id = 'pos-13173' and name_en is null;
-- pos-13339 | ابو العلا شاي اخضر 250 جم
update public.products set name_en = 'Abou El Ela green tea 250 g', name_fr = 'Thé vert Abou El Ela 250 g' where id = 'pos-13339' and name_en is null;
-- pos-13370 | شاي اسود بالنعناع احمد تى 200 جم
update public.products set name_en = 'Ahmad Tea black tea with mint 200 g', name_fr = 'Thé noir à la menthe Ahmad Tea 200 g' where id = 'pos-13370' and name_en is null;
-- pos-13559 | شاي اخضر ليبتون بالنعناع 12 فتلة
update public.products set name_en = 'Lipton green tea with mint 12 tea bags', name_fr = 'Thé vert Lipton à la menthe 12 sachets' where id = 'pos-13559' and name_en is null;
-- pos-13560 | شاي اخضر ليبتون 12 فتلة .
update public.products set name_en = 'Lipton green tea 12 tea bags', name_fr = 'Thé vert Lipton 12 sachets' where id = 'pos-13560' and name_en is null;
-- pos-13992 | شاي ناعم بروك بوند 40 جم
update public.products set name_en = 'Brook Bond fine tea 40 g', name_fr = 'Thé fin Brook Bond 40 g' where id = 'pos-13992' and name_en is null;
-- pos-14083 | شاي اعشاب امتنان فتره الرضاعه 18 فلتر
update public.products set name_en = 'Emtenan breastfeeding herbal tea 18 filter bags', name_fr = 'Thé aux herbes Emtenan allaitement 18 sachets filtre' where id = 'pos-14083' and name_en is null;
-- pos-14084 | شاي اعشاب امتنان الحميه 18 فلتر
update public.products set name_en = 'Emtenan diet herbal tea 18 filter bags', name_fr = 'Thé aux herbes Emtenan régime 18 sachets filtre' where id = 'pos-14084' and name_en is null;
-- pos-15248 | شاي اخضر المعبد 100 جرام
update public.products set name_en = 'El Maabad green tea 100 g', name_fr = 'Thé vert El Maabad 100 g' where id = 'pos-15248' and name_en is null;
-- pos-15391 | شاي كرك دوبيلا اطعم مختلفة 20 جرام
update public.products set name_en = 'Dubela karak tea, assorted flavours 20 g', name_fr = 'Thé karak Dubela, saveurs assorties 20 g' where id = 'pos-15391' and name_en is null;
-- pos-15504 | شاي ناعم الربيع 100 جم
update public.products set name_en = 'El Rabie fine tea 100 g', name_fr = 'Thé fin El Rabie 100 g' where id = 'pos-15504' and name_en is null;
-- pos-15957 | شاي عدن شاهين 18 جرام
update public.products set name_en = 'Shaheen Aden tea 18 g', name_fr = 'Thé Aden Shaheen 18 g' where id = 'pos-15957' and name_en is null;
-- pos-16116 | شاي 100 جرام ناعم الجوهرة ب 20ج
update public.products set name_en = 'El Gawhara fine tea 100 g', name_fr = 'Thé fin El Gawhara 100 g' where id = 'pos-16116' and name_en is null;
-- pos-16118 | شاي 25 فتلة الجوهرة اسود ناعم
update public.products set name_en = 'El Gawhara fine black tea 25 tea bags', name_fr = 'Thé noir fin El Gawhara 25 sachets' where id = 'pos-16118' and name_en is null;
-- pos-16759 | شاي ليبتون 100 فتله .
update public.products set name_en = 'Lipton tea 100 tea bags', name_fr = 'Thé Lipton 100 sachets' where id = 'pos-16759' and name_en is null;
-- pos-17061 | شاي مثلج اطعم صان سيب 352 ملل
update public.products set name_en = 'Sun Sip iced tea, assorted flavours 352 ml', name_fr = 'Thé glacé Sun Sip, saveurs assorties 352 ml' where id = 'pos-17061' and name_en is null;
-- pos-17128 | شاي كرك حبهان مود ظرف
update public.products set name_en = 'Mood cardamom karak tea sachet', name_fr = 'Thé karak cardamome Mood sachet' where id = 'pos-17128' and name_en is null;
-- pos-17129 | شاي كرك زعفران مود ظرف
update public.products set name_en = 'Mood saffron karak tea sachet', name_fr = 'Thé karak safran Mood sachet' where id = 'pos-17129' and name_en is null;
-- pos-17236 | شاي كرك دوبيلا عرض مج
update public.products set name_en = 'Dubela karak tea with free mug', name_fr = 'Thé karak Dubela avec mug offert' where id = 'pos-17236' and name_en is null;
-- pos-17319 | شاي خرز ليبتون 250 جرام
update public.products set name_en = 'Lipton tea beads 250 g', name_fr = 'Thé en perles Lipton 250 g' where id = 'pos-17319' and name_en is null;
-- pos-17880 | شاي اعشاب امتنان راحه المعده 18 فلتر
update public.products set name_en = 'Emtenan stomach comfort herbal tea 18 filter bags', name_fr = 'Thé aux herbes Emtenan confort digestif 18 sachets filtre' where id = 'pos-17880' and name_en is null;
-- pos-17912 | عرض شاي لندن بلند 200 جم احمد تى + 40 جم شاي هدية
update public.products set name_en = 'Ahmad Tea London Blend 200 g + 40 g free', name_fr = 'Thé London Blend Ahmad Tea 200 g + 40 g offerts' where id = 'pos-17912' and name_en is null;
-- pos-17923 | شاي الاقوى الربيع 100 فتله
update public.products set name_en = 'El Rabie El Aqwa tea 100 tea bags', name_fr = 'Thé El Rabie El Aqwa 100 sachets' where id = 'pos-17923' and name_en is null;
-- pos-17924 | شاي كشري ليبتون ظرف
update public.products set name_en = 'Lipton koshary tea sachet', name_fr = 'Thé kochari Lipton sachet' where id = 'pos-17924' and name_en is null;
-- pos-17925 | شاي ناعم محلى بالسكر ليبتون ظرف 14 جرام
update public.products set name_en = 'Lipton sweetened fine tea sachet 14 g', name_fr = 'Thé fin sucré Lipton sachet 14 g' where id = 'pos-17925' and name_en is null;
-- pos-17926 | شاي 25 فتلة ليبتون خصم 10%
update public.products set name_en = 'Lipton tea 25 tea bags', name_fr = 'Thé Lipton 25 sachets' where id = 'pos-17926' and name_en is null;
-- pos-17927 | شاي 25 فتلة ليبتون أخضر
update public.products set name_en = 'Lipton green tea 25 tea bags', name_fr = 'Thé vert Lipton 25 sachets' where id = 'pos-17927' and name_en is null;
-- pos-18295 | شاي ليبتون 40جرام.
update public.products set name_en = 'Lipton tea 40 g', name_fr = 'Thé Lipton 40 g' where id = 'pos-18295' and name_en is null;
-- pos-18452 | شاي كرك 8 اظرف عرض مج سينسو هيل
update public.products set name_en = 'Censo Hill karak tea 8 sachets with free mug', name_fr = 'Thé karak Censo Hill 8 sachets avec mug offert' where id = 'pos-18452' and name_en is null;
-- pos-18453 | شاي كرك 8 اظرف عرض مج سينسو جنزبيل
update public.products set name_en = 'Censo ginger karak tea 8 sachets with free mug', name_fr = 'Thé karak Censo gingembre 8 sachets avec mug offert' where id = 'pos-18453' and name_en is null;
-- pos-18455 | شاي 250 جرام ليبتون عرض اكسب فلوس من فوري
update public.products set name_en = 'Lipton tea 250 g', name_fr = 'Thé Lipton 250 g' where id = 'pos-18455' and name_en is null;
-- pos-18482 | شاي 25 فتلة ليبتون
update public.products set name_en = 'Lipton tea 25 tea bags', name_fr = 'Thé Lipton 25 sachets' where id = 'pos-18482' and name_en is null;
-- pos-18744 | شاي اشراقة البشرة امتنان 18 فلتر
update public.products set name_en = 'Emtenan skin glow herbal tea 18 filter bags', name_fr = 'Thé aux herbes Emtenan éclat de la peau 18 sachets filtre' where id = 'pos-18744' and name_en is null;
-- pos-18905 | شاي ليبتون ناعم 100 جم .
update public.products set name_en = 'Lipton fine tea 100 g', name_fr = 'Thé fin Lipton 100 g' where id = 'pos-18905' and name_en is null;
-- pos-18906 | شاي 250 جرام ليبتون
update public.products set name_en = 'Lipton tea 250 g', name_fr = 'Thé Lipton 250 g' where id = 'pos-18906' and name_en is null;
-- pos-18907 | شاي 25 فتلة ليبتون أخضر بالنعناع .
update public.products set name_en = 'Lipton green tea with mint 25 tea bags', name_fr = 'Thé vert Lipton à la menthe 25 sachets' where id = 'pos-18907' and name_en is null;
-- pos-18908 | شاي كلاسيك باللبن ليبتون ظرف 18 جم
update public.products set name_en = 'Lipton classic tea with milk sachet 18 g', name_fr = 'Thé classique au lait Lipton sachet 18 g' where id = 'pos-18908' and name_en is null;
-- pos-19294 | شاي ليبتون كرك ظرف
update public.products set name_en = 'Lipton karak tea sachet', name_fr = 'Thé karak Lipton sachet' where id = 'pos-19294' and name_en is null;
-- pos-19295 | شاي ايس ليبتون توت وكركديه
update public.products set name_en = 'Lipton ice tea berry and hibiscus', name_fr = 'Thé glacé Lipton fruits rouges et hibiscus' where id = 'pos-19295' and name_en is null;
-- pos-19296 | شاي ايس ليبتون خوخ
update public.products set name_en = 'Lipton ice tea peach', name_fr = 'Thé glacé Lipton pêche' where id = 'pos-19296' and name_en is null;
-- pos-20103 | ايس تي ظرف 28 جرام ليبتون شاي اخضر بالليمون
update public.products set name_en = 'Lipton green tea with lemon ice tea sachet 28 g', name_fr = 'Thé glacé vert au citron Lipton sachet 28 g' where id = 'pos-20103' and name_en is null;
-- pos-20297 | شاي اسود ليبتون 50 فتله
update public.products set name_en = 'Lipton black tea 50 tea bags', name_fr = 'Thé noir Lipton 50 sachets' where id = 'pos-20297' and name_en is null;
-- pos-3397 | شاى العروسه 40جم
update public.products set name_en = 'El Arousa tea 40 g', name_fr = 'Thé El Arousa 40 g' where id = 'pos-3397' and name_en is null;
-- pos-3398 | شاى العروسه 100جم
update public.products set name_en = 'El Arousa tea 100 g', name_fr = 'Thé El Arousa 100 g' where id = 'pos-3398' and name_en is null;
-- pos-3399 | شاى العروسه 250 جم
update public.products set name_en = 'El Arousa tea 250 g', name_fr = 'Thé El Arousa 250 g' where id = 'pos-3399' and name_en is null;
-- pos-4209 | شاى اخضر رويال 12 فتله
update public.products set name_en = 'Royal green tea 12 tea bags', name_fr = 'Thé vert Royal 12 sachets' where id = 'pos-4209' and name_en is null;
-- pos-4231 | شاى الكابوس 200 جم
update public.products set name_en = 'El Kabous tea 200 g', name_fr = 'Thé El Kabous 200 g' where id = 'pos-4231' and name_en is null;
-- pos-4525 | شاي احمد تى فراولة 20 ف
update public.products set name_en = 'Ahmad Tea strawberry 20 tea bags', name_fr = 'Thé fraise Ahmad Tea 20 sachets' where id = 'pos-4525' and name_en is null;
-- pos-522 | شاى احمد تى 100 فتله No1
update public.products set name_en = 'Ahmad Tea No1 100 tea bags', name_fr = 'Thé No1 Ahmad Tea 100 sachets' where id = 'pos-522' and name_en is null;
-- pos-523 | شاى احمد تى 100 فتله بالقرنفل عرض
update public.products set name_en = 'Ahmad Tea clove 100 tea bags', name_fr = 'Thé clou de girofle Ahmad Tea 100 sachets' where id = 'pos-523' and name_en is null;
-- pos-524 | شاى احمد تى 100 فتله اخضر نعناع
update public.products set name_en = 'Ahmad Tea green mint 100 tea bags', name_fr = 'Thé vert menthe Ahmad Tea 100 sachets' where id = 'pos-524' and name_en is null;
-- pos-525 | شاى احمد تى اخضر 100 فتله
update public.products set name_en = 'Ahmad Tea green tea 100 tea bags', name_fr = 'Thé vert Ahmad Tea 100 sachets' where id = 'pos-525' and name_en is null;
-- pos-526 | شاى احمد تى لندن بليند 100 فتله
update public.products set name_en = 'Ahmad Tea London Blend 100 tea bags', name_fr = 'Thé London Blend Ahmad Tea 100 sachets' where id = 'pos-526' and name_en is null;
-- pos-533 | شاى احمد تى بريك فاست 25 فتله
update public.products set name_en = 'Ahmad Tea Breakfast 25 tea bags', name_fr = 'Thé Breakfast Ahmad Tea 25 sachets' where id = 'pos-533' and name_en is null;
-- pos-534 | شاى احمد تى بالقرنفل 25 فتله
update public.products set name_en = 'Ahmad Tea clove 25 tea bags', name_fr = 'Thé clou de girofle Ahmad Tea 25 sachets' where id = 'pos-534' and name_en is null;
-- pos-536 | شاى احمد تى لندن بليند 25 فتله
update public.products set name_en = 'Ahmad Tea London Blend 25 tea bags', name_fr = 'Thé London Blend Ahmad Tea 25 sachets' where id = 'pos-536' and name_en is null;
-- pos-537 | شاى احمد تى اخضر 25 فتله
update public.products set name_en = 'Ahmad Tea green tea 25 tea bags', name_fr = 'Thé vert Ahmad Tea 25 sachets' where id = 'pos-537' and name_en is null;
-- pos-538 | شاى احمد تى اخضر نعناع 25 فتله
update public.products set name_en = 'Ahmad Tea green mint 25 tea bags', name_fr = 'Thé vert menthe Ahmad Tea 25 sachets' where id = 'pos-538' and name_en is null;
-- pos-540 | شاي احمد تى توت ورمان 20ف
update public.products set name_en = 'Ahmad Tea berry and pomegranate 20 tea bags', name_fr = 'Thé fruits rouges et grenade Ahmad Tea 20 sachets' where id = 'pos-540' and name_en is null;
-- pos-542 | شاى 250 جرام احمد تى بريك فاست+ معلقه 250 جم
update public.products set name_en = 'Ahmad Tea Breakfast 250 g + spoon', name_fr = 'Thé Breakfast Ahmad Tea 250 g + cuillère' where id = 'pos-542' and name_en is null;
-- pos-543 | شاى احمد تى اخضر 250 جم
update public.products set name_en = 'Ahmad Tea green tea 250 g', name_fr = 'Thé vert Ahmad Tea 250 g' where id = 'pos-543' and name_en is null;
-- pos-552 | شاى احمد تى لندن بليند ناعم 40 جم
update public.products set name_en = 'Ahmad Tea London Blend fine 40 g', name_fr = 'Thé fin London Blend Ahmad Tea 40 g' where id = 'pos-552' and name_en is null;
-- pos-553 | شاي اسود احمد تى ليمون 20 ف
update public.products set name_en = 'Ahmad Tea lemon black tea 20 tea bags', name_fr = 'Thé noir citron Ahmad Tea 20 sachets' where id = 'pos-553' and name_en is null;
-- pos-554 | شاي احمد تى مانجو 20 ف
update public.products set name_en = 'Ahmad Tea mango 20 tea bags', name_fr = 'Thé mangue Ahmad Tea 20 sachets' where id = 'pos-554' and name_en is null;
-- pos-555 | فواكه احمد تى توت 20 ف
update public.products set name_en = 'Ahmad Tea fruit berry 20 tea bags', name_fr = 'Thé fruits rouges Ahmad Tea 20 sachets' where id = 'pos-555' and name_en is null;
-- pos-557 | فواكه احمد تى عنب اسود 20 ف
update public.products set name_en = 'Ahmad Tea black grape 20 tea bags', name_fr = 'Thé raisin noir Ahmad Tea 20 sachets' where id = 'pos-557' and name_en is null;
-- pos-558 | شاي احمد تى مشمش 20 ف
update public.products set name_en = 'Ahmad Tea apricot 20 tea bags', name_fr = 'Thé abricot Ahmad Tea 20 sachets' where id = 'pos-558' and name_en is null;
-- pos-559 | شاى احمد تى قرفه 20 ف
update public.products set name_en = 'Ahmad Tea cinnamon 20 tea bags', name_fr = 'Thé cannelle Ahmad Tea 20 sachets' where id = 'pos-559' and name_en is null;
-- pos-563 | شاى احمد تى لندن بليند 250 جم خصم
update public.products set name_en = 'Ahmad Tea London Blend 250 g', name_fr = 'Thé London Blend Ahmad Tea 250 g' where id = 'pos-563' and name_en is null;
-- pos-568 | شاى احمد تى لندن بليند 100 جم
update public.products set name_en = 'Ahmad Tea London Blend 100 g', name_fr = 'Thé London Blend Ahmad Tea 100 g' where id = 'pos-568' and name_en is null;
-- pos-569 | شاى احمد تى 25 فتله No1
update public.products set name_en = 'Ahmad Tea No1 25 tea bags', name_fr = 'Thé No1 Ahmad Tea 25 sachets' where id = 'pos-569' and name_en is null;
-- pos-6190 | شاي الوردة 40جم
update public.products set name_en = 'El Warda tea 40 g', name_fr = 'Thé El Warda 40 g' where id = 'pos-6190' and name_en is null;
-- pos-6191 | شاي الوردة 250جم
update public.products set name_en = 'El Warda tea 250 g', name_fr = 'Thé El Warda 250 g' where id = 'pos-6191' and name_en is null;
-- pos-6192 | شاي الوردة 100جم
update public.products set name_en = 'El Warda tea 100 g', name_fr = 'Thé El Warda 100 g' where id = 'pos-6192' and name_en is null;
-- pos-67 | شاي ليبتون ناعم 2*1 100جم
update public.products set name_en = 'Lipton fine tea 2-in-1 100 g', name_fr = 'Thé fin Lipton 2 en 1 100 g' where id = 'pos-67' and name_en is null;
-- pos-68 | شاي ليبتون ناعم 2*1 250جم
update public.products set name_en = 'Lipton fine tea 2-in-1 250 g', name_fr = 'Thé fin Lipton 2 en 1 250 g' where id = 'pos-68' and name_en is null;
-- pos-72 | شاي ليبتون ناعم 2*1 40جم
update public.products set name_en = 'Lipton fine tea 2-in-1 40 g', name_fr = 'Thé fin Lipton 2 en 1 40 g' where id = 'pos-72' and name_en is null;
