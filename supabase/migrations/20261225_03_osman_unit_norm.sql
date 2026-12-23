-- public.osman_unit_norm(text) - one spelling per unit.
--
-- The till sends the same unit several ways (كرتوتة / كرتونه, بالته, قطعه); the
-- catalogue keeps one. Applied to the live project on 2026-12-23 and called by
-- pos_sync_apply for unit, u2name and u3name.
--
-- The definition below is the live one, verbatim from
-- pg_get_functiondef('public.osman_unit_norm'::regproc).

CREATE OR REPLACE FUNCTION public.osman_unit_norm(p text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
AS $function$
  select case btrim(coalesce(p,''))
           when 'كرتوتة' then 'كرتونة'
           when 'كرتونه' then 'كرتونة'
           when 'بالته'  then 'بالتة'
           when 'قطعه'   then 'قطعة'
           else btrim(coalesce(p,''))
         end
$function$
