-- 20270310_product_names_134.sql
--
-- Product names: the 59 unnamed rows of «منظفات حمام», in id order, one batch.
--
-- Same rules as the batches before it. Bathroom cleaners: Harpic, Clorox and Cloril bleach. This department was also filled by the word كلور, so eleven rows are Clorets chewing gum and one is a dish soap and one a drain unblocker; each is named as what it is.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-11214 | كلور مطهر بريكس لتر
update public.products set name_en = 'Brex disinfectant chlorine 1 L', name_fr = 'Eau de javel désinfectante Brex 1 L' where id = 'pos-11214' and name_en is null;
-- pos-11711 | منظف حمام هاربيك 450 مل ليمون
update public.products set name_en = 'Harpic lemon bathroom cleaner 450 ml', name_fr = 'Nettoyant salle de bain citron Harpic 450 ml' where id = 'pos-11711' and name_en is null;
-- pos-12253 | الوان روز كلوريل ا لتر
update public.products set name_en = 'Cloril rose colours bleach 1 L', name_fr = 'Eau de javel couleurs rose Cloril 1 L' where id = 'pos-12253' and name_en is null;
-- pos-12378 | الوان كلوركس ظرف 210 جم
update public.products set name_en = 'Clorox colours sachet 210 g', name_fr = 'Sachet couleurs Clorox 210 g' where id = 'pos-12378' and name_en is null;
-- pos-12887 | الوان روز كلوريل 500ملل
update public.products set name_en = 'Cloril rose colours bleach 500 ml', name_fr = 'Eau de javel couleurs rose Cloril 500 ml' where id = 'pos-12887' and name_en is null;
-- pos-12888 | الوان ازرق كلوريل 500ملل
update public.products set name_en = 'Cloril blue colours bleach 500 ml', name_fr = 'Eau de javel couleurs bleu Cloril 500 ml' where id = 'pos-12888' and name_en is null;
-- pos-13889 | منظف حمام 190 ملل هاربيك برائحة الليمون خصم 15%
update public.products set name_en = 'Harpic lemon bathroom cleaner 190 ml, 15% off', name_fr = 'Nettoyant salle de bain citron Harpic 190 ml, 15% de remise' where id = 'pos-13889' and name_en is null;
-- pos-13926 | 2 لتر كلوريل الوان برائحة الزهور
update public.products set name_en = 'Cloril flower-scented colours bleach 2 L', name_fr = 'Eau de javel couleurs parfum fleurs Cloril 2 L' where id = 'pos-13926' and name_en is null;
-- pos-14253 | 2 لتر كلوريل مبيض
update public.products set name_en = 'Cloril whitening bleach 2 L', name_fr = 'Eau de javel blanchissante Cloril 2 L' where id = 'pos-14253' and name_en is null;
-- pos-15025 | لبان فكه كلورتس ب 2ج
update public.products set name_en = 'Clorets freshening gum 2 EGP', name_fr = 'Chewing-gum fraîcheur Clorets 2 EGP' where id = 'pos-15025' and name_en is null;
-- pos-15165 | 2 لتر كلوريل ازرق
update public.products set name_en = 'Cloril blue bleach 2 L', name_fr = 'Eau de javel bleue Cloril 2 L' where id = 'pos-15165' and name_en is null;
-- pos-15503 | كلور كلوريل لتر عرض
update public.products set name_en = 'Cloril chlorine 1 L, offer', name_fr = 'Eau de javel Cloril 1 L, offre' where id = 'pos-15503' and name_en is null;
-- pos-15627 | منظف حمامات ازرق بريكس 190 مل
update public.products set name_en = 'Brex blue bathroom cleaner 190 ml', name_fr = 'Nettoyant salle de bain bleu Brex 190 ml' where id = 'pos-15627' and name_en is null;
-- pos-15796 | كلور باوتش كلوركس 350 جم
update public.products set name_en = 'Clorox pouch chlorine 350 g', name_fr = 'Eau de javel Clorox sachet 350 g' where id = 'pos-15796' and name_en is null;
-- pos-16361 | كلورو جيل كلوركس 400 ملل
update public.products set name_en = 'Clorox chlorine gel 400 ml', name_fr = 'Gel javel Clorox 400 ml' where id = 'pos-16361' and name_en is null;
-- pos-16404 | لبان 12 قطعة كلورتس أطعم
update public.products set name_en = 'Clorets chewing gum, 12 pieces, assorted flavours', name_fr = 'Chewing-gum Clorets, 12 pièces, saveurs assorties' where id = 'pos-16404' and name_en is null;
-- pos-16788 | ابيض كلوركس 750 ملى
update public.products set name_en = 'Clorox white bleach 750 ml', name_fr = 'Eau de javel blanche Clorox 750 ml' where id = 'pos-16788' and name_en is null;
-- pos-16906 | ابيض كلوركس 4 لتر
update public.products set name_en = 'Clorox white bleach 4 L', name_fr = 'Eau de javel blanche Clorox 4 L' where id = 'pos-16906' and name_en is null;
-- pos-1715 | لبان كلورتس قرفة 10 قطع
update public.products set name_en = 'Clorets cinnamon chewing gum, 10 pieces', name_fr = 'Chewing-gum Clorets cannelle, 10 pièces' where id = 'pos-1715' and name_en is null;
-- pos-1716 | لبان كلورتس ليمون 10 قطع
update public.products set name_en = 'Clorets lemon chewing gum, 10 pieces', name_fr = 'Chewing-gum Clorets citron, 10 pièces' where id = 'pos-1716' and name_en is null;
-- pos-17245 | كلور باوتش 30 جرام كلوركس باودر
update public.products set name_en = 'Clorox powder chlorine pouch 30 g', name_fr = 'Eau de javel en poudre Clorox sachet 30 g' where id = 'pos-17245' and name_en is null;
-- pos-18194 | ليمون كلورتس 12ق
update public.products set name_en = 'Clorets lemon, 12 pieces', name_fr = 'Clorets citron, 12 pièces' where id = 'pos-18194' and name_en is null;
-- pos-18304 | الوان ازرق كلوريل 1 لتر
update public.products set name_en = 'Cloril blue colours bleach 1 L', name_fr = 'Eau de javel couleurs bleu Cloril 1 L' where id = 'pos-18304' and name_en is null;
-- pos-18443 | كلور مطهر بريكس الوان ازرق لتر
update public.products set name_en = 'Brex blue colours disinfectant chlorine 1 L', name_fr = 'Eau de javel désinfectante couleurs bleu Brex 1 L' where id = 'pos-18443' and name_en is null;
-- pos-18590 | جل نعناع كلوركس 750 مللى
update public.products set name_en = 'Clorox mint gel 750 ml', name_fr = 'Gel menthe Clorox 750 ml' where id = 'pos-18590' and name_en is null;
-- pos-18591 | جل زهور كلوركس 400 مللى
update public.products set name_en = 'Clorox flowers gel 400 ml', name_fr = 'Gel fleurs Clorox 400 ml' where id = 'pos-18591' and name_en is null;
-- pos-18592 | جل نعناع كلوركس 400 مللى
update public.products set name_en = 'Clorox mint gel 400 ml', name_fr = 'Gel menthe Clorox 400 ml' where id = 'pos-18592' and name_en is null;
-- pos-18699 | لبان 12 قطعة كلورتس بالقرفة
update public.products set name_en = 'Clorets cinnamon chewing gum, 12 pieces', name_fr = 'Chewing-gum Clorets cannelle, 12 pièces' where id = 'pos-18699' and name_en is null;
-- pos-19177 | الوان عادى كلوركس 950 ملل
update public.products set name_en = 'Clorox regular colours bleach 950 ml', name_fr = 'Eau de javel couleurs classique Clorox 950 ml' where id = 'pos-19177' and name_en is null;
-- pos-19179 | الوان باوتش كلوركس 150 ملل
update public.products set name_en = 'Clorox colours pouch 150 ml', name_fr = 'Sachet couleurs Clorox 150 ml' where id = 'pos-19179' and name_en is null;
-- pos-19182 | كلور ابيض كلوركس 950 ملل
update public.products set name_en = 'Clorox white chlorine 950 ml', name_fr = 'Eau de javel blanche Clorox 950 ml' where id = 'pos-19182' and name_en is null;
-- pos-19183 | كلور ابيض كلوركس باوتش 350 جم
update public.products set name_en = 'Clorox white chlorine pouch 350 g', name_fr = 'Eau de javel blanche Clorox sachet 350 g' where id = 'pos-19183' and name_en is null;
-- pos-19184 | جل زهور كلوركس 750 ملل
update public.products set name_en = 'Clorox flowers gel 750 ml', name_fr = 'Gel fleurs Clorox 750 ml' where id = 'pos-19184' and name_en is null;
-- pos-19206 | كلور 1 لتر كلوركس بالليمون
update public.products set name_en = 'Clorox lemon chlorine 1 L', name_fr = 'Eau de javel citron Clorox 1 L' where id = 'pos-19206' and name_en is null;
-- pos-19207 | كلور 1 لتر كلوركس زهور
update public.products set name_en = 'Clorox flowers chlorine 1 L', name_fr = 'Eau de javel fleurs Clorox 1 L' where id = 'pos-19207' and name_en is null;
-- pos-19208 | منظف حمام 190 ملل هاربيك صنوبر خصم 15%
update public.products set name_en = 'Harpic pine bathroom cleaner 190 ml, 15% off', name_fr = 'Nettoyant salle de bain pin Harpic 190 ml, 15% de remise' where id = 'pos-19208' and name_en is null;
-- pos-19209 | منظف حمام 190 ملل هاربيك الوان
update public.products set name_en = 'Harpic colours bathroom cleaner 190 ml', name_fr = 'Nettoyant salle de bain couleurs Harpic 190 ml' where id = 'pos-19209' and name_en is null;
-- pos-19210 | منظف حمام 450 ملل هاربيك ليمون خصم 25%
update public.products set name_en = 'Harpic lemon bathroom cleaner 450 ml, 25% off', name_fr = 'Nettoyant salle de bain citron Harpic 450 ml, 25% de remise' where id = 'pos-19210' and name_en is null;
-- pos-19211 | منظف حمام 450 ملل هاربيك لافندر
update public.products set name_en = 'Harpic lavender bathroom cleaner 450 ml', name_fr = 'Nettoyant salle de bain lavande Harpic 450 ml' where id = 'pos-19211' and name_en is null;
-- pos-19212 | منظف حمام 190 ملل هاربيك باور بلاس
update public.products set name_en = 'Harpic Power Plus bathroom cleaner 190 ml', name_fr = 'Nettoyant salle de bain Power Plus Harpic 190 ml' where id = 'pos-19212' and name_en is null;
-- pos-19213 | منظف حمام 450 ملل هاربيك باور بلاس
update public.products set name_en = 'Harpic Power Plus bathroom cleaner 450 ml', name_fr = 'Nettoyant salle de bain Power Plus Harpic 450 ml' where id = 'pos-19213' and name_en is null;
-- pos-19214 | منظف حمام 450 ملل هاربيك باور بلاس خصم 25%
update public.products set name_en = 'Harpic Power Plus bathroom cleaner 450 ml, 25% off', name_fr = 'Nettoyant salle de bain Power Plus Harpic 450 ml, 25% de remise' where id = 'pos-19214' and name_en is null;
-- pos-19592 | كلور ابيض كلوركس باوتش 300 جم
update public.products set name_en = 'Clorox white chlorine pouch 300 g', name_fr = 'Eau de javel blanche Clorox sachet 300 g' where id = 'pos-19592' and name_en is null;
-- pos-19611 | منظف حمامات ازرق بريكس 450 ملل
update public.products set name_en = 'Brex blue bathroom cleaner 450 ml', name_fr = 'Nettoyant salle de bain bleu Brex 450 ml' where id = 'pos-19611' and name_en is null;
-- pos-19745 | لبان كلورتس نعناع 84 جم
update public.products set name_en = 'Clorets mint chewing gum 84 g', name_fr = 'Chewing-gum Clorets menthe 84 g' where id = 'pos-19745' and name_en is null;
-- pos-19746 | لبان كلورتس ليمون 84 جم
update public.products set name_en = 'Clorets lemon chewing gum 84 g', name_fr = 'Chewing-gum Clorets citron 84 g' where id = 'pos-19746' and name_en is null;
-- pos-19747 | لبان كلورتس قرفه 84 جم
update public.products set name_en = 'Clorets cinnamon chewing gum 84 g', name_fr = 'Chewing-gum Clorets cannelle 84 g' where id = 'pos-19747' and name_en is null;
-- pos-19748 | لبان كلورتس ليمون 35 جم
update public.products set name_en = 'Clorets lemon chewing gum 35 g', name_fr = 'Chewing-gum Clorets citron 35 g' where id = 'pos-19748' and name_en is null;
-- pos-19749 | لبان كلورتس قرفه 35 جم
update public.products set name_en = 'Clorets cinnamon chewing gum 35 g', name_fr = 'Chewing-gum Clorets cannelle 35 g' where id = 'pos-19749' and name_en is null;
-- pos-19796 | الوان باوتش كلوركس 400 جم
update public.products set name_en = 'Clorox colours pouch 400 g', name_fr = 'Sachet couleurs Clorox 400 g' where id = 'pos-19796' and name_en is null;
-- pos-20304 | مبيض و معطر لافندر كلوريل 1 كجم
update public.products set name_en = 'Cloril lavender whitening bleach and freshener 1 kg', name_fr = 'Eau de javel blanchissante et parfumée lavande Cloril 1 kg' where id = 'pos-20304' and name_en is null;
-- pos-20305 | مبيض و معطر ليمون كلوريل 1 كجم
update public.products set name_en = 'Cloril lemon whitening bleach and freshener 1 kg', name_fr = 'Eau de javel blanchissante et parfumée citron Cloril 1 kg' where id = 'pos-20305' and name_en is null;
-- pos-20306 | مبيض و معطر زهور كلوريل 1 كجم
update public.products set name_en = 'Cloril flowers whitening bleach and freshener 1 kg', name_fr = 'Eau de javel blanchissante et parfumée fleurs Cloril 1 kg' where id = 'pos-20306' and name_en is null;
-- pos-429 | صابون سائل للصحون اوكسى ليمون اخضر 1 كجم
update public.products set name_en = 'Oxi green lemon liquid dish soap 1 kg', name_fr = 'Liquide vaisselle citron vert Oxi 1 kg' where id = 'pos-429' and name_en is null;
-- pos-6000 | منظف حمام هاربيك باور بلس 190مل
update public.products set name_en = 'Harpic Power Plus bathroom cleaner 190 ml', name_fr = 'Nettoyant salle de bain Power Plus Harpic 190 ml' where id = 'pos-6000' and name_en is null;
-- pos-6001 | منظف حمام هاربيك لافندر 190مل
update public.products set name_en = 'Harpic lavender bathroom cleaner 190 ml', name_fr = 'Nettoyant salle de bain lavande Harpic 190 ml' where id = 'pos-6001' and name_en is null;
-- pos-7065 | مسلك بالوعات سبيد 125جم
update public.products set name_en = 'Speed drain unblocker 125 g', name_fr = 'Déboucheur Speed 125 g' where id = 'pos-7065' and name_en is null;
-- pos-7891 | منظف حمام 450 ملل هاربيك صنوبر 25 %
update public.products set name_en = 'Harpic pine bathroom cleaner 450 ml, 25% off', name_fr = 'Nettoyant salle de bain pin Harpic 450 ml, 25% de remise' where id = 'pos-7891' and name_en is null;
-- pos-8333 | منظف حمام هاربيك اكتف فريش لافندر 450مل خصم
update public.products set name_en = 'Harpic Active Fresh lavender bathroom cleaner 450 ml, discount', name_fr = 'Nettoyant salle de bain Active Fresh lavande Harpic 450 ml, remise' where id = 'pos-8333' and name_en is null;
