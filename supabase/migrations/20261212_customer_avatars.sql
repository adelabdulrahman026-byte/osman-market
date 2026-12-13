-- Customer profile pictures live on the account, not only on one phone.
--
-- Before this migration a customer's picture was stored as base64 inside the
-- app's local profile, so it was lost on reinstall or on another device. The
-- app now uploads the bytes to this bucket at avatars/<auth.uid()>.jpg and
-- keeps the public URL in the account's own metadata.
--
-- The bucket is public to read, which is what a profile picture needs to be to
-- render without a signed URL; the object name is the customer's own user id,
-- and only that customer can write it.

insert into storage.buckets (id, name, public)
values ('customer-avatars', 'customer-avatars', true)
on conflict (id) do nothing;

drop policy if exists "customer_avatars_read" on storage.objects;
create policy "customer_avatars_read" on storage.objects
  for select using (bucket_id = 'customer-avatars');

drop policy if exists "customer_avatars_insert_own" on storage.objects;
create policy "customer_avatars_insert_own" on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'customer-avatars'
    and (storage.foldername(name))[1] = 'avatars'
    and split_part(name, '/', 2) = auth.uid()::text || '.jpg'
  );

drop policy if exists "customer_avatars_update_own" on storage.objects;
create policy "customer_avatars_update_own" on storage.objects
  for update to authenticated
  using (
    bucket_id = 'customer-avatars'
    and split_part(name, '/', 2) = auth.uid()::text || '.jpg'
  );

drop policy if exists "customer_avatars_delete_own" on storage.objects;
create policy "customer_avatars_delete_own" on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'customer-avatars'
    and split_part(name, '/', 2) = auth.uid()::text || '.jpg'
  );
