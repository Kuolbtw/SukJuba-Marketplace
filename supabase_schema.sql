create extension if not exists pgcrypto;

create table if not exists public.app_admins (
  email text primary key
);

insert into public.app_admins (email)
values ('sukjuba.support@gmail.com')
on conflict (email) do nothing;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  email_or_phone text,
  phone text,
  city text default 'Juba',
  bio text default '',
  avatar_url text,
  trusted_seller_status text default 'none',
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

alter table public.profiles
add column if not exists trusted_seller_status text default 'none';

create table if not exists public.listings (
  id uuid primary key default gen_random_uuid(),
  seller_id uuid references public.profiles(id) on delete set null,
  title text not null,
  description text not null,
  category text not null,
  price numeric default 0,
  currency text default 'USD',
  location text default 'Juba, South Sudan',
  image_urls text[] default '{}',
  seller_name text,
  seller_phone text,
  seller_email text,
  seller_city text,
  details jsonb default '{}',
  promoted boolean default false,
  status text default 'active',
  created_at timestamptz default now()
);

alter table public.listings
add column if not exists seller_id uuid references public.profiles(id) on delete set null,
add column if not exists seller_name text,
add column if not exists seller_phone text,
add column if not exists seller_email text,
add column if not exists seller_city text,
add column if not exists image_urls text[] default '{}',
add column if not exists details jsonb default '{}',
add column if not exists promoted boolean default false,
add column if not exists status text default 'active';

create table if not exists public.chat_messages (
  id uuid primary key default gen_random_uuid(),
  listing_id uuid references public.listings(id) on delete cascade,
  buyer_id uuid references public.profiles(id) on delete cascade,
  sender_id uuid references public.profiles(id) on delete set null,
  body text default '',
  image_url text,
  created_at timestamptz default now()
);

alter table public.chat_messages
add column if not exists buyer_id uuid references public.profiles(id) on delete cascade;

create table if not exists public.saved_listings (
  user_id uuid references public.profiles(id) on delete cascade,
  listing_id uuid references public.listings(id) on delete cascade,
  created_at timestamptz default now(),
  primary key (user_id, listing_id)
);

create table if not exists public.app_reviews (
  id uuid primary key default gen_random_uuid(),
  rating int not null,
  title text not null,
  body text not null,
  user_id uuid references public.profiles(id) on delete set null,
  user_name text,
  user_email text,
  created_at timestamptz default now()
);

create table if not exists public.app_notifications (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  body text not null,
  type text default 'general',
  target_id text,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz default now()
);

create table if not exists public.support_issues (
  id uuid primary key default gen_random_uuid(),
  topic text not null,
  subject text not null,
  message text not null,
  user_id uuid references public.profiles(id) on delete set null,
  user_name text,
  user_email text,
  created_at timestamptz default now()
);

create table if not exists public.wanted_posts (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  category text not null,
  budget text,
  location text,
  description text not null,
  user_id uuid references public.profiles(id) on delete set null,
  user_name text,
  user_email text,
  user_phone text,
  created_at timestamptz default now()
);

create table if not exists public.trusted_seller_requests (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references public.profiles(id) on delete cascade not null,
  full_name text not null,
  email_or_phone text,
  phone text,
  city text,
  id_type text not null,
  id_number text not null,
  business_name text,
  market_location text not null,
  reason text not null,
  status text default 'pending',
  admin_notes text,
  created_at timestamptz default now(),
  reviewed_at timestamptz
);

insert into storage.buckets (id, name, public)
values
  ('listing-images', 'listing-images', true),
  ('chat-images', 'chat-images', true),
  ('profile-images', 'profile-images', true)
on conflict (id) do update set public = excluded.public;

alter table public.profiles enable row level security;
alter table public.listings enable row level security;
alter table public.chat_messages enable row level security;
alter table public.saved_listings enable row level security;
alter table public.app_reviews enable row level security;
alter table public.app_notifications enable row level security;
alter table public.support_issues enable row level security;
alter table public.wanted_posts enable row level security;
alter table public.trusted_seller_requests enable row level security;
alter table public.app_admins enable row level security;

drop policy if exists "admins_select_self" on public.app_admins;
create policy "admins_select_self" on public.app_admins
for select using (lower(email) = lower(auth.jwt() ->> 'email'));

drop policy if exists "profiles_select_all" on public.profiles;
create policy "profiles_select_all" on public.profiles
for select using (true);

drop policy if exists "profiles_upsert_self" on public.profiles;
create policy "profiles_upsert_self" on public.profiles
for all using (auth.uid() = id) with check (auth.uid() = id);

drop policy if exists "profiles_update_admin" on public.profiles;
create policy "profiles_update_admin" on public.profiles
for update using (
  exists (
    select 1 from public.app_admins
    where lower(email) = lower(auth.jwt() ->> 'email')
  )
) with check (
  exists (
    select 1 from public.app_admins
    where lower(email) = lower(auth.jwt() ->> 'email')
  )
);

drop policy if exists "listings_select_all" on public.listings;
create policy "listings_select_all" on public.listings
for select using (true);

drop policy if exists "listings_insert_owner" on public.listings;
create policy "listings_insert_owner" on public.listings
for insert with check (auth.uid() = seller_id);

drop policy if exists "listings_update_owner" on public.listings;
create policy "listings_update_owner" on public.listings
for update using (auth.uid() = seller_id) with check (auth.uid() = seller_id);

drop policy if exists "listings_delete_owner" on public.listings;
create policy "listings_delete_owner" on public.listings
for delete using (auth.uid() = seller_id);

drop policy if exists "chat_select_related" on public.chat_messages;
create policy "chat_select_related" on public.chat_messages
for select using (
  auth.uid() = buyer_id
  or auth.uid() = sender_id
  or exists (
    select 1 from public.listings
    where listings.id = chat_messages.listing_id
    and listings.seller_id = auth.uid()
  )
);

drop policy if exists "chat_insert_self" on public.chat_messages;
create policy "chat_insert_self" on public.chat_messages
for insert with check (auth.uid() = sender_id and auth.uid() = buyer_id);

drop policy if exists "support_select_admin" on public.support_issues;
create policy "support_select_admin" on public.support_issues
for select using (
  exists (
    select 1 from public.app_admins
    where lower(email) = lower(auth.jwt() ->> 'email')
  )
);

drop policy if exists "wanted_select_all" on public.wanted_posts;
create policy "wanted_select_all" on public.wanted_posts
for select using (true);

drop policy if exists "saved_select_self" on public.saved_listings;
create policy "saved_select_self" on public.saved_listings
for select using (auth.uid() = user_id);

drop policy if exists "saved_write_self" on public.saved_listings;
create policy "saved_write_self" on public.saved_listings
for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "authenticated_insert_reviews" on public.app_reviews;
create policy "authenticated_insert_reviews" on public.app_reviews
for insert with check (auth.uid() = user_id);

drop policy if exists "notifications_select_all" on public.app_notifications;
create policy "notifications_select_all" on public.app_notifications
for select using (true);

drop policy if exists "notifications_insert_admin" on public.app_notifications;
create policy "notifications_insert_admin" on public.app_notifications
for insert with check (
  exists (
    select 1 from public.app_admins
    where lower(email) = lower(auth.jwt() ->> 'email')
  )
);

drop policy if exists "authenticated_insert_support" on public.support_issues;
create policy "authenticated_insert_support" on public.support_issues
for insert with check (auth.uid() = user_id);

drop policy if exists "authenticated_insert_wanted" on public.wanted_posts;
create policy "authenticated_insert_wanted" on public.wanted_posts
for insert with check (auth.uid() = user_id);

drop policy if exists "trusted_requests_insert_self" on public.trusted_seller_requests;
create policy "trusted_requests_insert_self" on public.trusted_seller_requests
for insert with check (auth.uid() = user_id);

drop policy if exists "trusted_requests_select_self" on public.trusted_seller_requests;
create policy "trusted_requests_select_self" on public.trusted_seller_requests
for select using (
  auth.uid() = user_id
  or exists (
    select 1 from public.app_admins
    where lower(email) = lower(auth.jwt() ->> 'email')
  )
);

drop policy if exists "trusted_requests_update_admin" on public.trusted_seller_requests;
create policy "trusted_requests_update_admin" on public.trusted_seller_requests
for update using (
  exists (
    select 1 from public.app_admins
    where lower(email) = lower(auth.jwt() ->> 'email')
  )
) with check (
  exists (
    select 1 from public.app_admins
    where lower(email) = lower(auth.jwt() ->> 'email')
  )
);

drop policy if exists "storage_public_read" on storage.objects;
create policy "storage_public_read" on storage.objects
for select using (bucket_id in ('listing-images', 'chat-images', 'profile-images'));

drop policy if exists "storage_authenticated_upload" on storage.objects;
create policy "storage_authenticated_upload" on storage.objects
for insert with check (
  auth.uid() is not null
  and bucket_id in ('listing-images', 'chat-images', 'profile-images')
);

drop policy if exists "storage_authenticated_update" on storage.objects;
create policy "storage_authenticated_update" on storage.objects
for update using (
  auth.uid() is not null
  and bucket_id in ('listing-images', 'chat-images', 'profile-images')
);
