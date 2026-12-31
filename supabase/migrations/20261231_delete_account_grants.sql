-- حذف الحساب (customer-delete-account) بيمسح محادثات الدعم بتاعة العميل كمان،
-- ودور الخدمة محتاج إذن الحذف على الجدولين دول.
grant select, delete on public.customer_threads to service_role;
grant select, delete on public.customer_thread_messages to service_role;
