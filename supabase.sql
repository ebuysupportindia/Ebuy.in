-- eBuy schema additions / policies
-- Run in Supabase SQL editor. Existing tables/data are retained.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 full_name text, phone text, role text not null default 'customer',
 created_at timestamptz default now()
);
alter table public.profiles add column if not exists full_name text,
 add column if not exists phone text,
 add column if not exists role text default 'customer',
 add column if not exists created_at timestamptz default now();

create table if not exists public.stores (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null references public.profiles(id),
 store_name text not null, description text,
 status text not null default 'pending' check(status in ('pending','approved','rejected','blocked')),
 created_at timestamptz default now()
);
create table if not exists public.products (
 id uuid primary key default gen_random_uuid(),
 store_id uuid not null references public.stores(id),
 name text not null, description text, category text,
 price numeric(12,2) not null check(price>=0), mrp numeric(12,2),
 stock integer not null default 0 check(stock>=0), image_url text,
 status text not null default 'pending' check(status in ('pending','active','rejected','inactive')),
 created_at timestamptz default now()
);
create table if not exists public.orders (
 id uuid primary key default gen_random_uuid(),
 customer_id uuid not null references public.profiles(id),
 total numeric(12,2) not null check(total>=0),
 payment_status text not null default 'pending' check(payment_status in ('pending','paid','failed','refunded')),
 order_status text not null default 'placed' check(order_status in ('placed','confirmed','shipped','delivered','cancelled')),
 address jsonb not null, created_at timestamptz default now()
);
create table if not exists public.order_items (
 id uuid primary key default gen_random_uuid(),
 order_id uuid not null references public.orders(id),
 product_id uuid not null references public.products(id),
 seller_store_id uuid not null references public.stores(id),
 quantity integer not null check(quantity>0), unit_price numeric(12,2) not null check(unit_price>=0)
);
create table if not exists public.payments (
 id uuid primary key default gen_random_uuid(),
 order_id uuid not null references public.orders(id),
 provider text not null default 'razorpay',
 provider_order_id text unique, provider_payment_id text unique,
 amount numeric(12,2) not null,
 status text not null default 'created' check(status in ('created','paid','failed','refunded')),
 created_at timestamptz default now()
);
create table if not exists public.wishlists (
 user_id uuid references public.profiles(id) on delete cascade,
 product_id uuid references public.products(id) on delete cascade,
 created_at timestamptz default now(), primary key(user_id,product_id)
);

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path=''
as $$
begin
 insert into public.profiles(id,full_name) values(new.id,new.raw_user_meta_data->>'full_name')
 on conflict(id) do nothing;
 return new;
end; $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute function public.handle_new_user();

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path=''
as $$ select exists(select 1 from public.profiles where id=(select auth.uid()) and role='admin'); $$;

alter table public.profiles enable row level security;
alter table public.stores enable row level security;
alter table public.products enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.payments enable row level security;
alter table public.wishlists enable row level security;

-- Recreate named policies safely
drop policy if exists "profile_read" on public.profiles;
drop policy if exists "profile_update" on public.profiles;
drop policy if exists "store_read" on public.stores;
drop policy if exists "store_insert" on public.stores;
drop policy if exists "product_read" on public.products;
drop policy if exists "product_public_read" on public.products;
drop policy if exists "wishlist_own" on public.wishlists;
drop policy if exists "order_read" on public.orders;
drop policy if exists "items_read" on public.order_items;
drop policy if exists "payments_read" on public.payments;

create policy "profile_read" on public.profiles for select to authenticated
using(id=(select auth.uid()) or public.is_admin());
create policy "profile_update" on public.profiles for update to authenticated
using(id=(select auth.uid())) with check(id=(select auth.uid()));
revoke update on public.profiles from authenticated;
grant update(full_name,phone) on public.profiles to authenticated;

create policy "store_read" on public.stores for select to authenticated
using(status='approved' or owner_id=(select auth.uid()) or public.is_admin());
create policy "store_insert" on public.stores for insert to authenticated
with check(owner_id=(select auth.uid()) and status='pending');

create policy "product_read" on public.products for select to authenticated
using(status='active' or exists(select 1 from public.stores s where s.id=store_id and s.owner_id=(select auth.uid())) or public.is_admin());
create policy "product_public_read" on public.products for select to anon using(status='active');

create policy "order_read" on public.orders for select to authenticated
using(customer_id=(select auth.uid()) or public.is_admin());
create policy "items_read" on public.order_items for select to authenticated
using(exists(select 1 from public.orders o where o.id=order_id and o.customer_id=(select auth.uid()))
or exists(select 1 from public.stores s where s.id=seller_store_id and s.owner_id=(select auth.uid()))
or public.is_admin());
create policy "payments_read" on public.payments for select to authenticated
using(exists(select 1 from public.orders o where o.id=order_id and o.customer_id=(select auth.uid())) or public.is_admin());
create policy "wishlist_own" on public.wishlists for all to authenticated
using(user_id=(select auth.uid())) with check(user_id=(select auth.uid()));
