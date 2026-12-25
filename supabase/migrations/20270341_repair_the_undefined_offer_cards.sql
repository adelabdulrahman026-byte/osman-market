-- 20270341_repair_the_undefined_offer_cards.sql
--
-- The substitution body used to read the order line's `name`, a column that
-- does not exist — the line's column is `product_name` — so the text it wrote
-- said «undefined» where the sold-out item belongs, and the card's payload
-- carried the same word as the product name. The function is fixed (it reads
-- product_name now, and redeployed); this repairs what it already wrote, so the
-- shop does not keep reading «undefined» in the offers that are already in its
-- inbox.
--
-- Scope is exactly the broken rows: a card (or an answer) whose payload's
-- product_name is the literal 'undefined', or a body containing «undefined»,
-- and only where the line it points at still has a name to put there. Nothing
-- else is touched, and a row whose line is gone keeps what it has.
--
-- Reversible: no. The replaced text is the word «undefined», which carries no
-- information to restore.

update public.order_messages om
   set body = replace(om.body, '«undefined»', '«' || btrim(ol.product_name) || '»'),
       payload = case
         when om.payload is null then om.payload
         else jsonb_set(om.payload, '{product_name}', to_jsonb(btrim(ol.product_name)), true)
       end
  from public.order_lines ol
 where ol.id = om.line_id
   and nullif(btrim(ol.product_name), '') is not null
   and (
     om.body like '%«undefined»%'
     or om.payload->>'product_name' = 'undefined'
   );
