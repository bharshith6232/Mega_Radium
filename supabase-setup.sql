-- MEGA RADIUM: order requests + reference photos
-- Run once in Supabase: SQL Editor -> New query -> paste -> Run

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  ref text unique not null,
  created_at timestamptz not null default now(),
  status text not null default 'new',
  name text not null check (char_length(name) between 2 and 100),
  phone text not null check (phone ~ '^[0-9]{10}$'),
  service text not null check (char_length(service) <= 100),
  width numeric not null check (width > 0 and width <= 1000),
  height numeric not null check (height > 0 and height <= 1000),
  unit text not null check (unit in ('inch','cm','mm','ft')),
  qty int not null default 1 check (qty between 1 and 1000),
  description text check (char_length(description) <= 2000),
  photo_path text
);

alter table public.orders enable row level security;

-- Website visitors may ONLY add new requests. They cannot read, edit or delete anything.
drop policy if exists "public can place orders" on public.orders;
create policy "public can place orders" on public.orders
  for insert to anon with check (status = 'new');

-- Private bucket: photos are visible only to you (logged in to the Supabase dashboard).
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('order-photos', 'order-photos', false, 5242880,
        array['image/jpeg','image/png','image/webp','image/gif'])
on conflict (id) do nothing;

drop policy if exists "public can upload order photos" on storage.objects;
create policy "public can upload order photos" on storage.objects
  for insert to anon with check (bucket_id = 'order-photos');

-- View orders: Supabase dashboard -> Table Editor -> orders
-- View photos: Storage -> order-photos -> folder named after the order reference (MR-XXXXXXXX)
