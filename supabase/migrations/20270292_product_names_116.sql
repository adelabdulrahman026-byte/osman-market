-- 20270292_product_names_116.sql
--
-- Product names: the 37 unnamed rows of «غسول», in id order, one batch.
--
-- Same rules as the batches before it. غسول is a wash: face wash, body wash,
-- shower gel, baby bath and mouthwash all sit here, plus one baby cologne.
-- Each is named by what it washes.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-11108 | غسول للفم ليسترين Advanced White 250 Ml
update public.products set name_en = 'Listerine Advanced White mouthwash 250 ml', name_fr = 'Bain de bouche Listerine Advanced White 250 ml' where id = 'pos-11108' and name_en is null;
-- pos-13170 | غسول يومى بالشاي الاخضر كيرفرى والصبار 200 مل
update public.products set name_en = 'Carefree daily wash with green tea and aloe 200 ml', name_fr = 'Lavage quotidien Carefree thé vert et aloès 200 ml' where id = 'pos-13170' and name_en is null;
-- pos-13714 | غسول وجه 150 مل + غسول 50 مل هدية بوبانا بالريتنول
update public.products set name_en = 'Popana retinol face wash 150 ml plus 50 ml gift', name_fr = 'Nettoyant visage rétinol Popana 150 ml plus 50 ml offert' where id = 'pos-13714' and name_en is null;
-- pos-14283 | ديرموفيا غسول 150مل فاتيكا لجميع انواع البشرة
update public.products set name_en = 'Vatika Dermovia face wash 150 ml, all skin types', name_fr = 'Nettoyant visage Vatika Dermovia 150 ml, tous types de peau' where id = 'pos-14283' and name_en is null;
-- pos-15637 | غسول وجه ايفا بالخيار 150 مللى
update public.products set name_en = 'Eva cucumber face wash 150 ml', name_fr = 'Nettoyant visage concombre Eva 150 ml' where id = 'pos-15637' and name_en is null;
-- pos-15643 | غسول وجه بالجلسرين ايفا 150 مل
update public.products set name_en = 'Eva glycerin face wash 150 ml', name_fr = 'Nettoyant visage glycérine Eva 150 ml' where id = 'pos-15643' and name_en is null;
-- pos-15649 | غسول وجه مقشر ايفا ببروتينات اللبن 150 ملل
update public.products set name_en = 'Eva milk protein exfoliating face wash 150 ml', name_fr = 'Nettoyant visage exfoliant protéines de lait Eva 150 ml' where id = 'pos-15649' and name_en is null;
-- pos-16201 | غسول للفم لسترين منعش للفم 250 ملل
update public.products set name_en = 'Listerine fresh breath mouthwash 250 ml', name_fr = 'Bain de bouche haleine fraîche Listerine 250 ml' where id = 'pos-16201' and name_en is null;
-- pos-16572 | غسول وجه بوبانا 150 ملل
update public.products set name_en = 'Popana face wash 150 ml', name_fr = 'Nettoyant visage Popana 150 ml' where id = 'pos-16572' and name_en is null;
-- pos-16573 | غسول وجه 50 مل بوبانا بحبيات الفحم
update public.products set name_en = 'Popana charcoal beads face wash 50 ml', name_fr = 'Nettoyant visage perles de charbon Popana 50 ml' where id = 'pos-16573' and name_en is null;
-- pos-16583 | غسول جل ستار فيل 400 مل ابيض
update public.products set name_en = 'Star Ville shower gel 400 ml, white', name_fr = 'Gel douche Star Ville 400 ml, blanc' where id = 'pos-16583' and name_en is null;
-- pos-16584 | غسول جل ستار فيل 400 مل ازرق
update public.products set name_en = 'Star Ville shower gel 400 ml, blue', name_fr = 'Gel douche Star Ville 400 ml, bleu' where id = 'pos-16584' and name_en is null;
-- pos-17119 | غسول للفم لسترين منعش للفم 250 ملل خصم 25%
update public.products set name_en = 'Listerine fresh breath mouthwash 250 ml, 25% off', name_fr = 'Bain de bouche haleine fraîche Listerine 250 ml, 25% de remise' where id = 'pos-17119' and name_en is null;
-- pos-18587 | غسول البشرة الدهنية كولاجرا 200 ملل
update public.products set name_en = 'Collagra oily skin face wash 200 ml', name_fr = 'Nettoyant visage peaux grasses Collagra 200 ml' where id = 'pos-18587' and name_en is null;
-- pos-18700 | غسول فم للاطفال 250 جرام تراي كير بطعم الكريز
update public.products set name_en = 'Tri Care kids mouthwash 250 g, cherry', name_fr = 'Bain de bouche enfant Tri Care 250 g, cerise' where id = 'pos-18700' and name_en is null;
-- pos-18701 | غسول فم للاطفال 250 جرام تراي كير تارتار كونترول
update public.products set name_en = 'Tri Care kids mouthwash 250 g, tartar control', name_fr = 'Bain de bouche enfant Tri Care 250 g, anti-tartre' where id = 'pos-18701' and name_en is null;
-- pos-19231 | غسول وجه 50 مل بوبانا لشد واصلاح الوجه
update public.products set name_en = 'Popana face wash 50 ml, firming and repair', name_fr = 'Nettoyant visage Popana 50 ml, fermeté et réparation' where id = 'pos-19231' and name_en is null;
-- pos-19232 | غسول وجه 50 مل بوبانا فيتامين سي
update public.products set name_en = 'Popana vitamin C face wash 50 ml', name_fr = 'Nettoyant visage vitamine C Popana 50 ml' where id = 'pos-19232' and name_en is null;
-- pos-19234 | غسول وجه 150 مل + غسول 50 مل هدية بوبانا بحمض الهيالورونيك
update public.products set name_en = 'Popana hyaluronic acid face wash 150 ml plus 50 ml gift', name_fr = 'Nettoyant visage acide hyaluronique Popana 150 ml plus 50 ml offert' where id = 'pos-19234' and name_en is null;
-- pos-19235 | غسول وجه 150 مل + غسول 50 مل هدية بوبانا شاركول
update public.products set name_en = 'Popana charcoal face wash 150 ml plus 50 ml gift', name_fr = 'Nettoyant visage charbon Popana 150 ml plus 50 ml offert' where id = 'pos-19235' and name_en is null;
-- pos-19236 | غسول وجه 150 مل + غسول 50 مل هدية بوبانا فحم
update public.products set name_en = 'Popana coal face wash 150 ml plus 50 ml gift', name_fr = 'Nettoyant visage au charbon Popana 150 ml plus 50 ml offert' where id = 'pos-19236' and name_en is null;
-- pos-19241 | غسول للوجه 500 ملل دوف تغذية عميقة
update public.products set name_en = 'Dove deep nourishment face wash 500 ml', name_fr = 'Nettoyant visage nutrition profonde Dove 500 ml' where id = 'pos-19241' and name_en is null;
-- pos-19242 | غسول للوجه 500 ملل دوف تغذية عميقة خصم 15%
update public.products set name_en = 'Dove deep nourishment face wash 500 ml, 15% off', name_fr = 'Nettoyant visage nutrition profonde Dove 500 ml, 15% de remise' where id = 'pos-19242' and name_en is null;
-- pos-19243 | غسول للوجه 500 ملل دوف بزيت الافوكادو
update public.products set name_en = 'Dove avocado oil face wash 500 ml', name_fr = 'Nettoyant visage huile d''avocat Dove 500 ml' where id = 'pos-19243' and name_en is null;
-- pos-19255 | ديرموفيا غسول 150مل فاتيكا بشجرة النيم
update public.products set name_en = 'Vatika Dermovia neem face wash 150 ml', name_fr = 'Nettoyant visage neem Vatika Dermovia 150 ml' where id = 'pos-19255' and name_en is null;
-- pos-19256 | ديرموفيا غسول 150مل فاتيكا للبشرة الجافة
update public.products set name_en = 'Vatika Dermovia dry skin face wash 150 ml', name_fr = 'Nettoyant visage peaux sèches Vatika Dermovia 150 ml' where id = 'pos-19256' and name_en is null;
-- pos-19809 | غسول للجسم جوي زيت ورد وروزمارى 1 لتر
update public.products set name_en = 'Joy rose oil and rosemary body wash 1 L', name_fr = 'Gel douche huile de rose et romarin Joy 1 L' where id = 'pos-19809' and name_en is null;
-- pos-19924 | غسول للجسم 500 ملل خصم 10% لوكس الورد الناعم
update public.products set name_en = 'Lux soft rose body wash 500 ml, 10% off', name_fr = 'Gel douche rose douce Lux 500 ml, 10% de remise' where id = 'pos-19924' and name_en is null;
-- pos-19925 | غسول للجسم 500 ملل خصم 10% لوكس الغاردينيا الحريرية
update public.products set name_en = 'Lux silk gardenia body wash 500 ml, 10% off', name_fr = 'Gel douche gardénia soyeux Lux 500 ml, 10% de remise' where id = 'pos-19925' and name_en is null;
-- pos-19926 | غسول للجسم 500 ملل خصم 10% لوكس رومانسية الكركدية
update public.products set name_en = 'Lux hibiscus romance body wash 500 ml, 10% off', name_fr = 'Gel douche romance hibiscus Lux 500 ml, 10% de remise' where id = 'pos-19926' and name_en is null;
-- pos-19928 | غسول للجسم 500 ملل خصم 10% لوكس سحر زهرة الاوركيد..
update public.products set name_en = 'Lux orchid magic body wash 500 ml, 10% off', name_fr = 'Gel douche magie orchidée Lux 500 ml, 10% de remise' where id = 'pos-19928' and name_en is null;
-- pos-2495 | غسول حمام جونسون 300 مل ماقبل النوم
update public.products set name_en = 'Johnson''s bedtime baby bath 300 ml', name_fr = 'Gel bain bébé avant dodo Johnson''s 300 ml' where id = 'pos-2495' and name_en is null;
-- pos-2497 | سائل استحمام للاطفال جونسون 200 مللى
update public.products set name_en = 'Johnson''s kids bath liquid 200 ml', name_fr = 'Gel bain enfant Johnson''s 200 ml' where id = 'pos-2497' and name_en is null;
-- pos-2502 | كولونيا جونسون اطفال الاحلام 100مل
update public.products set name_en = 'Johnson''s baby Dreams cologne 100 ml', name_fr = 'Eau de senteur bébé Dreams Johnson''s 100 ml' where id = 'pos-2502' and name_en is null;
-- pos-5082 | غسول يومى كيرفرى بفيتامين E للمناطق الحساسه 200 مل
update public.products set name_en = 'Carefree daily wash with vitamin E for sensitive areas 200 ml', name_fr = 'Lavage quotidien vitamine E zones sensibles Carefree 200 ml' where id = 'pos-5082' and name_en is null;
-- pos-5619 | غسول للفم ليسترين كول منت 250مل
update public.products set name_en = 'Listerine Cool Mint mouthwash 250 ml', name_fr = 'Bain de bouche Cool Mint Listerine 250 ml' where id = 'pos-5619' and name_en is null;
-- pos-9143 | غسول للفم ليسترين فلوريد 250مل
update public.products set name_en = 'Listerine fluoride mouthwash 250 ml', name_fr = 'Bain de bouche au fluor Listerine 250 ml' where id = 'pos-9143' and name_en is null;
