-- 20270362 — كسر اللفة في سياسة جدول الموظفين
--
-- سياسة `merchant_staff_owner_all` كانت بتقرا نفس الجدول اللي هي متعرّفة عليه
-- عشان تعرف «هل اللي داخل ده موظف؟». سوبابيز بترفض اللفة دي وقت التنفيذ:
--   infinite recursion detected in policy for relation "merchant_staff"
-- فكل استعلام عن الموظفين كان بيرجع خطأ ٥٠٠، والتطبيق كان بيطلع شريط أحمر
-- «مشكلة في التحويل».
--
-- الحل: نفس الشرط بالحرف، بس جوّه دالة security definer بتقرا الجدول من غير
-- ما تعدّي على الـRLS بتاعه. المنطق نفسه ما اتغيّرش: المالك هو اللي بروفايله
-- merchant ومش مسجّل كموظف.
--
-- آمن لو اتشغل أكتر من مرة.

create or replace function public.is_merchant_owner()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
           select 1 from public.profiles p
            where p.id = auth.uid() and p.role = 'merchant'
         )
     and not exists (
           select 1 from public.merchant_staff s
            where s.user_id = auth.uid()
         )
$$;

comment on function public.is_merchant_owner() is
  'التاجر المالك: بروفايله merchant ومش مسجّل كموظف — بتتقرا من غير RLS عشان تكسر لفة السياسة';

grant execute on function public.is_merchant_owner() to authenticated, anon;

drop policy if exists merchant_staff_owner_all on public.merchant_staff;

create policy merchant_staff_owner_all on public.merchant_staff
  for all
  to public
  using (public.is_merchant_owner())
  with check (public.is_merchant_owner());
