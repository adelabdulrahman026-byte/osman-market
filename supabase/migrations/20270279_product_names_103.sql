-- 20270279_product_names_103.sql
--
-- Product names: the 48 unnamed rows of «حلاوة طحينية», in id order, one batch.
--
-- Same rules as the batches before it. حلاوة طحينية is tahini halawa, سبريد the spread version, بار the bar.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-11003 | حلاوة البوادى 4 ك
update public.products set name_en = 'El Bawadi halawa 4 kg', name_fr = 'Halawa El Bawadi 4 kg' where id = 'pos-11003' and name_en is null;
-- pos-111 | حلاوة الحلوه طحينية سادة 750 جم
update public.products set name_en = 'El Helwa plain tahini halawa 750 g', name_fr = 'Halawa tahini nature El Helwa 750 g' where id = 'pos-111' and name_en is null;
-- pos-11334 | حلاوة البوادى 70 جم
update public.products set name_en = 'El Bawadi halawa 70 g', name_fr = 'Halawa El Bawadi 70 g' where id = 'pos-11334' and name_en is null;
-- pos-12010 | حلاوة سبريد البوادى سادة 160جم
update public.products set name_en = 'El Bawadi plain halawa spread 160 g', name_fr = 'Pâte de halawa nature El Bawadi 160 g' where id = 'pos-12010' and name_en is null;
-- pos-12011 | حلاوة سبريد البوادى شيكولاته 160جم
update public.products set name_en = 'El Bawadi chocolate halawa spread 160 g', name_fr = 'Pâte de halawa chocolat El Bawadi 160 g' where id = 'pos-12011' and name_en is null;
-- pos-12349 | حلاوة الرشيدى الميزان بار
update public.products set name_en = 'El Rashidi El Mizan halawa bar', name_fr = 'Barre de halawa El Rashidi El Mizan' where id = 'pos-12349' and name_en is null;
-- pos-12580 | حلاوة زند البوادى 970 جم
update public.products set name_en = 'El Bawadi zand halawa 970 g', name_fr = 'Halawa zand El Bawadi 970 g' where id = 'pos-12580' and name_en is null;
-- pos-14203 | حلاوة طحينية الفارس 1 كجم
update public.products set name_en = 'El Fares tahini halawa 1 kg', name_fr = 'Halawa tahini El Fares 1 kg' where id = 'pos-14203' and name_en is null;
-- pos-16708 | حلاوة الرشيدى الميزان 1350 جم
update public.products set name_en = 'El Rashidi El Mizan halawa 1350 g', name_fr = 'Halawa El Rashidi El Mizan 1350 g' where id = 'pos-16708' and name_en is null;
-- pos-16710 | حلاوة سبريد البوادى بالكنافه 285 جم
update public.products set name_en = 'El Bawadi kunafa halawa spread 285 g', name_fr = 'Pâte de halawa kunafa El Bawadi 285 g' where id = 'pos-16710' and name_en is null;
-- pos-16711 | حلاوة سبريد البوادى برتقال 285 جم
update public.products set name_en = 'El Bawadi orange halawa spread 285 g', name_fr = 'Pâte de halawa orange El Bawadi 285 g' where id = 'pos-16711' and name_en is null;
-- pos-16712 | حلاوة سبريد البوادى فستق 285 جم
update public.products set name_en = 'El Bawadi pistachio halawa spread 285 g', name_fr = 'Pâte de halawa pistache El Bawadi 285 g' where id = 'pos-16712' and name_en is null;
-- pos-16713 | حلاوة سبريد البوادى بندق 285 جم
update public.products set name_en = 'El Bawadi hazelnut halawa spread 285 g', name_fr = 'Pâte de halawa noisette El Bawadi 285 g' where id = 'pos-16713' and name_en is null;
-- pos-16977 | حلاوة سبريد قهوة وكراميل البوادى 300 جرام
update public.products set name_en = 'El Bawadi coffee and caramel halawa spread 300 g', name_fr = 'Pâte de halawa café et caramel El Bawadi 300 g' where id = 'pos-16977' and name_en is null;
-- pos-17279 | حلاوة سبريد البوادى بالكنافه 160جم
update public.products set name_en = 'El Bawadi kunafa halawa spread 160 g', name_fr = 'Pâte de halawa kunafa El Bawadi 160 g' where id = 'pos-17279' and name_en is null;
-- pos-17280 | حلاوة سبريد البوادى فستق 160جم
update public.products set name_en = 'El Bawadi pistachio halawa spread 160 g', name_fr = 'Pâte de halawa pistache El Bawadi 160 g' where id = 'pos-17280' and name_en is null;
-- pos-17281 | حلاوة سبريد البوادى شيكولاته 160جم.
update public.products set name_en = 'El Bawadi chocolate halawa spread 160 g', name_fr = 'Pâte de halawa chocolat El Bawadi 160 g' where id = 'pos-17281' and name_en is null;
-- pos-1814 | حلاوة الرشيدى الميزان عبوة 525 جم
update public.products set name_en = 'El Rashidi El Mizan halawa 525 g', name_fr = 'Halawa El Rashidi El Mizan 525 g' where id = 'pos-1814' and name_en is null;
-- pos-1819 | حلاوة الرشيدى الميزان عبوة 295 جم
update public.products set name_en = 'El Rashidi El Mizan halawa 295 g', name_fr = 'Halawa El Rashidi El Mizan 295 g' where id = 'pos-1819' and name_en is null;
-- pos-1825 | حلاوه اسبريد شيكولاته الرشيدى الميزان عبوة 300 جم
update public.products set name_en = 'El Rashidi El Mizan chocolate halawa spread 300 g', name_fr = 'Pâte de halawa chocolat El Rashidi El Mizan 300 g' where id = 'pos-1825' and name_en is null;
-- pos-1826 | حلاوه اسبريد ساده الرشيدى الميزان عبوة 300 جم
update public.products set name_en = 'El Rashidi El Mizan plain halawa spread 300 g', name_fr = 'Pâte de halawa nature El Rashidi El Mizan 300 g' where id = 'pos-1826' and name_en is null;
-- pos-3173 | طحينية حلاوة سادة
update public.products set name_en = 'Plain tahini halawa', name_fr = 'Halawa tahini nature' where id = 'pos-3173' and name_en is null;
-- pos-3393 | طحينية حلاوة بندق / لوز
update public.products set name_en = 'Hazelnut or almond tahini halawa', name_fr = 'Halawa tahini noisette ou amande' where id = 'pos-3393' and name_en is null;
-- pos-375 | حلاوة طحينيه ساده البوادى 130 جم
update public.products set name_en = 'El Bawadi plain tahini halawa 130 g', name_fr = 'Halawa tahini nature El Bawadi 130 g' where id = 'pos-375' and name_en is null;
-- pos-376 | حلاوة طحينيه ساده البوادى 275جم
update public.products set name_en = 'El Bawadi plain tahini halawa 275 g', name_fr = 'Halawa tahini nature El Bawadi 275 g' where id = 'pos-376' and name_en is null;
-- pos-377 | حلاوة طحينيه ساده البوادى عائلى 760جم
update public.products set name_en = 'El Bawadi family plain tahini halawa 760 g', name_fr = 'Halawa tahini nature familiale El Bawadi 760 g' where id = 'pos-377' and name_en is null;
-- pos-378 | حلاوه البوادى فستق 300جم
update public.products set name_en = 'El Bawadi pistachio halawa 300 g', name_fr = 'Halawa pistache El Bawadi 300 g' where id = 'pos-378' and name_en is null;
-- pos-379 | حلاوة البوادى بندق 300جم
update public.products set name_en = 'El Bawadi hazelnut halawa 300 g', name_fr = 'Halawa noisette El Bawadi 300 g' where id = 'pos-379' and name_en is null;
-- pos-381 | حلاوه البوادى باللوز 300جم
update public.products set name_en = 'El Bawadi almond halawa 300 g', name_fr = 'Halawa amande El Bawadi 300 g' where id = 'pos-381' and name_en is null;
-- pos-383 | حلاوه البوادى اسبريد ساده 300جم
update public.products set name_en = 'El Bawadi plain halawa spread 300 g', name_fr = 'Pâte de halawa nature El Bawadi 300 g' where id = 'pos-383' and name_en is null;
-- pos-384 | حلاوه اسبريد شيكولاته وبندق البوادى 300 جم
update public.products set name_en = 'El Bawadi chocolate and hazelnut halawa spread 300 g', name_fr = 'Pâte de halawa chocolat et noisette El Bawadi 300 g' where id = 'pos-384' and name_en is null;
-- pos-385 | حلاوة طحينيه ساده البوادى 1460 جم
update public.products set name_en = 'El Bawadi plain tahini halawa 1460 g', name_fr = 'Halawa tahini nature El Bawadi 1460 g' where id = 'pos-385' and name_en is null;
-- pos-3925 | وزن شيكولاته
update public.products set name_en = 'Chocolate by weight', name_fr = 'Chocolat au poids' where id = 'pos-3925' and name_en is null;
-- pos-393 | حلاوه بار البوادى 39 جم
update public.products set name_en = 'El Bawadi halawa bar 39 g', name_fr = 'Barre de halawa El Bawadi 39 g' where id = 'pos-393' and name_en is null;
-- pos-402 | حلاوة طحينيه ساده البوادى 570جم
update public.products set name_en = 'El Bawadi plain tahini halawa 570 g', name_fr = 'Halawa tahini nature El Bawadi 570 g' where id = 'pos-402' and name_en is null;
-- pos-4384 | حلاوة الرشيدى الميزان 150 جم
update public.products set name_en = 'El Rashidi El Mizan halawa 150 g', name_fr = 'Halawa El Rashidi El Mizan 150 g' where id = 'pos-4384' and name_en is null;
-- pos-5004 | حلاوة الرشيدى الميزان بار 15 % خصم
update public.products set name_en = 'El Rashidi El Mizan halawa bar', name_fr = 'Barre de halawa El Rashidi El Mizan' where id = 'pos-5004' and name_en is null;
-- pos-5458 | حلاوة البوادى بالشيكولاتة 275 جم
update public.products set name_en = 'El Bawadi chocolate halawa 275 g', name_fr = 'Halawa chocolat El Bawadi 275 g' where id = 'pos-5458' and name_en is null;
-- pos-6449 | طحينية حلاوة بالشيكولاته
update public.products set name_en = 'Chocolate tahini halawa', name_fr = 'Halawa tahini au chocolat' where id = 'pos-6449' and name_en is null;
-- pos-7503 | سادة حلاوة 250جم
update public.products set name_en = 'Plain halawa 250 g', name_fr = 'Halawa nature 250 g' where id = 'pos-7503' and name_en is null;
-- pos-7523 | شيكولاته حلاوة 250جم
update public.products set name_en = 'Chocolate halawa 250 g', name_fr = 'Halawa chocolat 250 g' where id = 'pos-7523' and name_en is null;
-- pos-89 | حلاوة حلواني طحينية سادة 250 جم
update public.products set name_en = 'Helwany plain tahini halawa 250 g', name_fr = 'Halawa tahini nature Helwany 250 g' where id = 'pos-89' and name_en is null;
-- pos-90 | حلاوة حلواني طحينية سادة 530 جم
update public.products set name_en = 'Helwany plain tahini halawa 530 g', name_fr = 'Halawa tahini nature Helwany 530 g' where id = 'pos-90' and name_en is null;
-- pos-93 | حلاوة حلواني طحينية بالفستق 250 جم
update public.products set name_en = 'Helwany pistachio tahini halawa 250 g', name_fr = 'Halawa tahini pistache Helwany 250 g' where id = 'pos-93' and name_en is null;
-- pos-94 | حلاوة حلواني طحينية بالشيكولاتة 275 جم
update public.products set name_en = 'Helwany chocolate tahini halawa 275 g', name_fr = 'Halawa tahini chocolat Helwany 275 g' where id = 'pos-94' and name_en is null;
-- pos-95 | حلاوة حلواني طحينية بالبندق 275 جم
update public.products set name_en = 'Helwany hazelnut tahini halawa 275 g', name_fr = 'Halawa tahini noisette Helwany 275 g' where id = 'pos-95' and name_en is null;
-- pos-96 | حلاوة حلواني طحينية لوز 250 جم
update public.products set name_en = 'Helwany almond tahini halawa 250 g', name_fr = 'Halawa tahini amande Helwany 250 g' where id = 'pos-96' and name_en is null;
-- pos-97 | حلاوة حلواني طحينية لايت 250 جم
update public.products set name_en = 'Helwany Light tahini halawa 250 g', name_fr = 'Halawa tahini Light Helwany 250 g' where id = 'pos-97' and name_en is null;
