create table if not exists public.delivery_proofs(
  order_id uuid not null references public.orders(id) on delete cascade,
  kind text not null check(kind in ('selfie','delivery')),
  driver_id uuid not null references public.profiles(id),
  storage_path text not null,
  created_at timestamptz not null default now(),
  primary key(order_id,kind)
);
alter table public.delivery_proofs enable row level security;
revoke all on public.delivery_proofs from anon,authenticated;
grant select on public.delivery_proofs to authenticated;
drop policy if exists "proofs_staff_read" on public.delivery_proofs;
create policy "proofs_staff_read" on public.delivery_proofs for select to authenticated using(
  driver_id=auth.uid() or exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='merchant')
);
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('delivery-proofs','delivery-proofs',false,8388608,array['image/jpeg','image/png','image/webp']) on conflict(id) do nothing;
drop policy if exists "proof_upload_assigned_driver" on storage.objects;
create policy "proof_upload_assigned_driver" on storage.objects for insert to authenticated with check(
  bucket_id='delivery-proofs' and (storage.foldername(name))[1]=auth.uid()::text
  and exists(select 1 from public.orders o where o.id::text=(storage.foldername(name))[2]
    and o.driver_id=auth.uid() and o.status='onTheWay')
);
drop policy if exists "proof_read_staff" on storage.objects;
create policy "proof_read_staff" on storage.objects for select to authenticated using(
  bucket_id='delivery-proofs' and (
    (owner_id=auth.uid()::text) or exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='merchant')
  )
);
