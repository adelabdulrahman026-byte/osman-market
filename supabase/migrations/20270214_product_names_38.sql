-- 20270214_product_names_38.sql
--
-- Product names, batch 38: the next 80 unnamed rows of «منظفات ملابس»,
-- in id order, pos-18188 through pos-19363.
--
-- Same rules as batches 1 to 37. The English Lather rows pos-19068 to pos-19071
-- carry nothing but a stray dot or a "1" after the brand in the till, so under
-- your rule from tonight they get the clean name English Lather soap 110 g
-- rather than a copied fragment. Every statement is guarded with
-- "and name_en is null", so a hand correction is never overwritten.
--
-- Safe to re-run.

update public.products set name_en = 'Lifebuoy complete soap 115 g', name_fr = 'Savon Lifebuoy complet 115 g' where id = 'pos-18188' and name_en is null;
update public.products set name_en = 'Lux fresh skin soap 115 g', name_fr = 'Savon Lux peau fraîche 115 g' where id = 'pos-18189' and name_en is null;
update public.products set name_en = 'Lux orchid magic soap 165 g', name_fr = 'Savon Lux magie orchidée 165 g' where id = 'pos-18190' and name_en is null;
update public.products set name_en = 'Velveta Elegance fabric softener 400 ml', name_fr = 'Adoucissant Velveta Elegance 400 ml' where id = 'pos-18305' and name_en is null;
update public.products set name_en = 'Velveta Luxury fabric softener 400 ml', name_fr = 'Adoucissant Velveta Luxury 400 ml' where id = 'pos-18306' and name_en is null;
update public.products set name_en = 'Velveta Relaxation fabric softener 400 ml', name_fr = 'Adoucissant Velveta Relaxation 400 ml' where id = 'pos-18307' and name_en is null;
update public.products set name_en = 'Oxi valley breeze fabric softener 1 L', name_fr = 'Adoucissant Oxi brise de vallée 1 L' where id = 'pos-18440' and name_en is null;
update public.products set name_en = 'Revoly white hand soap 110 g', name_fr = 'Savon pour les mains Revoly blanc 110 g' where id = 'pos-18503' and name_en is null;
update public.products set name_en = 'Pril green lemon liquid soap 1 L', name_fr = 'Savon liquide Pril citron vert 1 L' where id = 'pos-18533' and name_en is null;
update public.products set name_en = 'Persil white automatic gel 3 kg', name_fr = 'Gel automatique Persil blanc 3 kg' where id = 'pos-18534' and name_en is null;
update public.products set name_en = 'Persil Rose automatic gel 3 kg', name_fr = 'Gel automatique Persil Rose 3 kg' where id = 'pos-18535' and name_en is null;
update public.products set name_en = 'Persil lavender automatic gel 3 kg', name_fr = 'Gel automatique Persil lavande 3 kg' where id = 'pos-18537' and name_en is null;
update public.products set name_en = 'Imperial Laser supreme care white soap 125 g', name_fr = 'Savon Imperial Laser soin suprême blanc 125 g' where id = 'pos-18615' and name_en is null;
update public.products set name_en = 'Imperial Laser classic red soap 125 g', name_fr = 'Savon Imperial Laser classique rouge 125 g' where id = 'pos-18616' and name_en is null;
update public.products set name_en = 'Imperial Laser activity and freshness blue soap 125 g', name_fr = 'Savon Imperial Laser vitalité et fraîcheur bleu 125 g' where id = 'pos-18617' and name_en is null;
update public.products set name_en = 'Oxi laundry capsules, 30 tablets', name_fr = 'Capsules de lessive Oxi, 30 tablettes' where id = 'pos-18654' and name_en is null;
update public.products set name_en = 'OMO hand-wash powder, citrus freshness, 1 kg', name_fr = 'Lessive à la main OMO fraîcheur d''agrumes 1 kg' where id = 'pos-18780' and name_en is null;
update public.products set name_en = 'OMO hand-wash powder, citrus freshness, 95 g', name_fr = 'Lessive à la main OMO fraîcheur d''agrumes 95 g' where id = 'pos-18781' and name_en is null;
update public.products set name_en = 'English Lather Pacific Wave soap 110 g', name_fr = 'Savon English Lather Pacific Wave 110 g' where id = 'pos-19063' and name_en is null;
update public.products set name_en = 'English Lather red soap 110 g', name_fr = 'Savon English Lather rouge 110 g' where id = 'pos-19064' and name_en is null;
update public.products set name_en = 'English Lather Deep Blue soap 110 g', name_fr = 'Savon English Lather Deep Blue 110 g' where id = 'pos-19065' and name_en is null;
update public.products set name_en = 'English Lather Royal Glow soap 110 g', name_fr = 'Savon English Lather Royal Glow 110 g' where id = 'pos-19066' and name_en is null;
update public.products set name_en = 'English Lather Royal soap 110 g', name_fr = 'Savon English Lather Royal 110 g' where id = 'pos-19067' and name_en is null;
update public.products set name_en = 'English Lather soap 110 g', name_fr = 'Savon English Lather 110 g' where id = 'pos-19068' and name_en is null;
update public.products set name_en = 'English Lather soap 110 g', name_fr = 'Savon English Lather 110 g' where id = 'pos-19069' and name_en is null;
update public.products set name_en = 'English Lather soap 110 g', name_fr = 'Savon English Lather 110 g' where id = 'pos-19070' and name_en is null;
update public.products set name_en = 'English Lather soap 110 g', name_fr = 'Savon English Lather 110 g' where id = 'pos-19071' and name_en is null;
update public.products set name_en = 'English Lather Rose Bloom soap 110 g', name_fr = 'Savon English Lather Rose Bloom 110 g' where id = 'pos-19072' and name_en is null;
update public.products set name_en = 'Joy mauve hand soap 110 g', name_fr = 'Savon pour les mains Joy mauve 110 g' where id = 'pos-19074' and name_en is null;
update public.products set name_en = 'Joy black hand soap 110 g', name_fr = 'Savon pour les mains Joy noir 110 g' where id = 'pos-19075' and name_en is null;
update public.products set name_en = 'Joy flowers hand soap 110 g', name_fr = 'Savon pour les mains Joy fleurs 110 g' where id = 'pos-19076' and name_en is null;
update public.products set name_en = 'Joy lavender hand soap 165 g', name_fr = 'Savon pour les mains Joy lavande 165 g' where id = 'pos-19077' and name_en is null;
update public.products set name_en = 'Joy bright skin hand soap 165 g', name_fr = 'Savon pour les mains Joy peau éclatante 165 g' where id = 'pos-19078' and name_en is null;
update public.products set name_en = 'Joy natural flowers hand soap 165 g', name_fr = 'Savon pour les mains Joy fleurs naturelles 165 g' where id = 'pos-19079' and name_en is null;
update public.products set name_en = 'Dove pink beauty soap 100 g', name_fr = 'Savon de beauté Dove rose 100 g' where id = 'pos-19080' and name_en is null;
update public.products set name_en = 'Dove lavender and chamomile oil soap 100 g', name_fr = 'Savon Dove huile de lavande et camomille 100 g' where id = 'pos-19081' and name_en is null;
update public.products set name_en = 'Dove cream lather reviving beauty soap 90 g', name_fr = 'Savon de beauté Dove mousse crème revivifiante 90 g' where id = 'pos-19082' and name_en is null;
update public.products set name_en = 'Cameo Soft Stick soap 165 g', name_fr = 'Savon Cameo Soft Stick 165 g' where id = 'pos-19105' and name_en is null;
update public.products set name_en = 'Cameo elegance soap 165 g', name_fr = 'Savon Cameo élégance 165 g' where id = 'pos-19106' and name_en is null;
update public.products set name_en = 'Cameo romantic soap 165 g', name_fr = 'Savon Cameo romantique 165 g' where id = 'pos-19107' and name_en is null;
update public.products set name_en = 'Cameo classic soap 165 g', name_fr = 'Savon Cameo classique 165 g' where id = 'pos-19108' and name_en is null;
update public.products set name_en = 'Cameo romance soap 110 g', name_fr = 'Savon Cameo romance 110 g' where id = 'pos-19122' and name_en is null;
update public.products set name_en = 'Cameo classic soap 110 g', name_fr = 'Savon Cameo classique 110 g' where id = 'pos-19128' and name_en is null;
update public.products set name_en = 'Cameo elegance soap 110 g', name_fr = 'Savon Cameo élégance 110 g' where id = 'pos-19130' and name_en is null;
update public.products set name_en = 'Cameo classic soap 110 g', name_fr = 'Savon Cameo classique 110 g' where id = 'pos-19131' and name_en is null;
update public.products set name_en = 'Cameo vitality soap 110 g', name_fr = 'Savon Cameo vitalité 110 g' where id = 'pos-19132' and name_en is null;
update public.products set name_en = 'Cameo dynamic soap 110 g', name_fr = 'Savon Cameo dynamique 110 g' where id = 'pos-19133' and name_en is null;
update public.products set name_en = 'Cameo romance soap 110 g', name_fr = 'Savon Cameo romance 110 g' where id = 'pos-19134' and name_en is null;
update public.products set name_en = 'Cameo romance rose soap 110 g', name_fr = 'Savon Cameo romance rose 110 g' where id = 'pos-19135' and name_en is null;
update public.products set name_en = 'Cameo Soft Stick soap 110 g', name_fr = 'Savon Cameo Soft Stick 110 g' where id = 'pos-19136' and name_en is null;
update public.products set name_en = 'Lifebuoy lemon freshness soap 165 g', name_fr = 'Savon Lifebuoy fraîcheur citron 165 g' where id = 'pos-19137' and name_en is null;
update public.products set name_en = 'Lifebuoy soft care soap 165 g', name_fr = 'Savon Lifebuoy soin doux 165 g' where id = 'pos-19143' and name_en is null;
update public.products set name_en = 'Lifebuoy complete soap 165 g', name_fr = 'Savon Lifebuoy complet 165 g' where id = 'pos-19144' and name_en is null;
update public.products set name_en = 'Lifebuoy lemon freshness soap 165 g', name_fr = 'Savon Lifebuoy fraîcheur citron 165 g' where id = 'pos-19145' and name_en is null;
update public.products set name_en = 'Lifebuoy light care soap 165 g', name_fr = 'Savon Lifebuoy soin léger 165 g' where id = 'pos-19146' and name_en is null;
update public.products set name_en = 'Lifebuoy soft care blue soap 165 g', name_fr = 'Savon Lifebuoy soin doux bleu 165 g' where id = 'pos-19147' and name_en is null;
update public.products set name_en = 'Lifebuoy cool fresh soap 165 g', name_fr = 'Savon Lifebuoy fraîcheur glaciale 165 g' where id = 'pos-19148' and name_en is null;
update public.products set name_en = 'Lifebuoy lemon freshness soap 125 g', name_fr = 'Savon Lifebuoy fraîcheur citron 125 g' where id = 'pos-19153' and name_en is null;
update public.products set name_en = 'Lifebuoy complete red soap 75 g', name_fr = 'Savon Lifebuoy complet rouge 75 g' where id = 'pos-19154' and name_en is null;
update public.products set name_en = 'Lux rich cream soap 115 g', name_fr = 'Savon Lux crème riche 115 g' where id = 'pos-19166' and name_en is null;
update public.products set name_en = 'Lux white soap with vitamin C and lily 115 g', name_fr = 'Savon Lux blanc à la vitamine C et au lys 115 g' where id = 'pos-19167' and name_en is null;
update public.products set name_en = 'Lux happiness dream soap 75 g', name_fr = 'Savon Lux rêve de bonheur 75 g' where id = 'pos-19168' and name_en is null;
update public.products set name_en = 'Lux fresh skin soap 75 g', name_fr = 'Savon Lux peau fraîche 75 g' where id = 'pos-19169' and name_en is null;
update public.products set name_en = 'Lux white perfect skin soap 75 g', name_fr = 'Savon Lux blanc peau parfaite 75 g' where id = 'pos-19170' and name_en is null;
update public.products set name_en = 'Lux happiness dream soap 165 g', name_fr = 'Savon Lux rêve de bonheur 165 g' where id = 'pos-19171' and name_en is null;
update public.products set name_en = 'Lux beauty magic soap 75 g', name_fr = 'Savon Lux magie de beauté 75 g' where id = 'pos-19172' and name_en is null;
update public.products set name_en = 'Lux soft touch soap 165 g', name_fr = 'Savon Lux toucher doux 165 g' where id = 'pos-19173' and name_en is null;
update public.products set name_en = 'Lux soft touch soap 170 g', name_fr = 'Savon Lux toucher doux 170 g' where id = 'pos-19174' and name_en is null;
update public.products set name_en = 'Lux white perfect skin soap 165 g', name_fr = 'Savon Lux blanc peau parfaite 165 g' where id = 'pos-19175' and name_en is null;
update public.products set name_en = 'Persil white low-foam automatic powder 2.5 kg', name_fr = 'Lessive automatique Persil blanc basse mousse 2,5 kg' where id = 'pos-19176' and name_en is null;
update public.products set name_en = 'Lux fresh skin red soap 165 g', name_fr = 'Savon Lux peau fraîche rouge 165 g' where id = 'pos-19178' and name_en is null;
update public.products set name_en = 'Lux bright skin white soap 165 g', name_fr = 'Savon Lux peau éclatante blanc 165 g' where id = 'pos-19180' and name_en is null;
update public.products set name_en = 'Lux orchid magic soap 165 g', name_fr = 'Savon Lux magie orchidée 165 g' where id = 'pos-19181' and name_en is null;
update public.products set name_en = 'Persil Deep Clean automatic powder 2.5 kg', name_fr = 'Lessive automatique Persil Deep Clean 2,5 kg' where id = 'pos-19185' and name_en is null;
update public.products set name_en = 'Lux happiness dream soap 170 g', name_fr = 'Savon Lux rêve de bonheur 170 g' where id = 'pos-19196' and name_en is null;
update public.products set name_en = 'Lux beauty magic soap 165 g', name_fr = 'Savon Lux magie de beauté 165 g' where id = 'pos-19197' and name_en is null;
update public.products set name_en = 'Revoly musk and vanilla hand soap 110 g', name_fr = 'Savon pour les mains Revoly musc et vanille 110 g' where id = 'pos-19280' and name_en is null;
update public.products set name_en = 'Revoly aloe and chamomile flower hand soap 165 g', name_fr = 'Savon pour les mains Revoly aloès et fleur de camomille 165 g' where id = 'pos-19281' and name_en is null;
update public.products set name_en = 'Shima massage soap, single piece', name_fr = 'Savon de massage Shima, une pièce' where id = 'pos-19362' and name_en is null;
update public.products set name_en = 'Shima massage soap 120 g', name_fr = 'Savon de massage Shima 120 g' where id = 'pos-19363' and name_en is null;
