-- 20270355 — تعديلات التاجر على المنتجات تمر على دوال آمنة
--
-- المشكلة: تطبيق التاجر كان بيكتب على جدول products مباشرة (الخصم، الوزن،
-- الاسم الإنجليزي والفرنسي). سياسة RLS على الجدول مش بتسمح للتاجر يعمل تحديث،
-- فـ PostgREST بيرجع نجاح من غير ما يغيّر أي صف، والتطبيق بيقول «اتحفظ» وهو
-- ما اتحفظش. الدوال دي بتشتغل بصلاحية المالك (security definer)، بتتأكد إن
-- اللي بينادي تاجر أو أدمن، وبترجّع القيمة اللي اتخزنت فعلاً عشان التطبيق
-- يتأكد بدل ما يفترض.

-- 20270355-a — تشغيل أو قفل خصم صنف واحد
create or replace function public.merchant_set_discount_active(
  p_product text,
  p_active boolean
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  row_out public.products;
begin
  if not exists (
    select 1 from public.profiles
     where id = auth.uid() and role in ('merchant','admin')
  ) then
    return jsonb_build_object('ok', false, 'error', 'مش مسموح');
  end if;

  if p_product is null or p_product = '' then
    return jsonb_build_object('ok', false, 'error', 'المنتج مش محدد');
  end if;

  update public.products
     set discount_active = coalesce(p_active, true)
   where id = p_product
  returning * into row_out;

  if row_out.id is null then
    return jsonb_build_object('ok', false, 'error', 'المنتج مش موجود');
  end if;

  return jsonb_build_object(
    'ok', true,
    'id', row_out.id,
    'discount_active', row_out.discount_active
  );
end;
$$;

grant execute on function public.merchant_set_discount_active(text, boolean)
  to authenticated;

-- 20270355-b — تشغيل أو قفل الخصم على قايمة أصناف مرة واحدة
create or replace function public.merchant_set_discount_active_all(
  p_products text[],
  p_active boolean
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  updated integer;
begin
  if not exists (
    select 1 from public.profiles
     where id = auth.uid() and role in ('merchant','admin')
  ) then
    return jsonb_build_object('ok', false, 'error', 'مش مسموح');
  end if;

  if p_products is null or cardinality(p_products) = 0 then
    return jsonb_build_object('ok', true, 'updated', 0);
  end if;

  update public.products
     set discount_active = coalesce(p_active, true)
   where id = any (p_products);

  get diagnostics updated = row_count;

  return jsonb_build_object('ok', true, 'updated', updated);
end;
$$;

grant execute on function public.merchant_set_discount_active_all(text[], boolean)
  to authenticated;

-- 20270355-c — حفظ وزن المنتج (null يرجّعه لوزن القسم)
create or replace function public.merchant_set_product_weight(
  p_product text,
  p_grams integer
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  row_out public.products;
begin
  if not exists (
    select 1 from public.profiles
     where id = auth.uid() and role in ('merchant','admin')
  ) then
    return jsonb_build_object('ok', false, 'error', 'مش مسموح');
  end if;

  if p_grams is not null and p_grams <= 0 then
    return jsonb_build_object('ok', false, 'error', 'الوزن لازم يكون أكبر من صفر');
  end if;

  update public.products
     set weight_grams = p_grams
   where id = p_product
  returning * into row_out;

  if row_out.id is null then
    return jsonb_build_object('ok', false, 'error', 'المنتج مش موجود');
  end if;

  return jsonb_build_object(
    'ok', true,
    'id', row_out.id,
    'weight_grams', row_out.weight_grams
  );
end;
$$;

grant execute on function public.merchant_set_product_weight(text, integer)
  to authenticated;

-- 20270355-d — حفظ الاسم الإنجليزي والفرنسي للمنتج
create or replace function public.merchant_set_product_names(
  p_product text,
  p_en text,
  p_fr text
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  row_out public.products;
begin
  if not exists (
    select 1 from public.profiles
     where id = auth.uid() and role in ('merchant','admin')
  ) then
    return jsonb_build_object('ok', false, 'error', 'مش مسموح');
  end if;

  update public.products
     set name_en = nullif(btrim(coalesce(p_en, '')), ''),
         name_fr = nullif(btrim(coalesce(p_fr, '')), '')
   where id = p_product
  returning * into row_out;

  if row_out.id is null then
    return jsonb_build_object('ok', false, 'error', 'المنتج مش موجود');
  end if;

  return jsonb_build_object(
    'ok', true,
    'id', row_out.id,
    'name_en', row_out.name_en,
    'name_fr', row_out.name_fr
  );
end;
$$;

grant execute on function public.merchant_set_product_names(text, text, text)
  to authenticated;
