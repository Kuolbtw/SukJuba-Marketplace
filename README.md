# SukJuba

SukJuba is a Flutter marketplace app for South Sudan that connects buyers and sellers. It includes onboarding, login/sign-up, home/explore, category listings, item details, seller info, post item with image picking, chat with text/image messages, saved items, profile editing, settings, and Supabase connection hooks.

## Project Structure

```text
lib/
  app/          Theme and root app
  data/         Demo categories and seed listings
  models/       Listing, chat message, category, profile models
  screens/      App screens by feature
  services/     Supabase API service
  state/        Local app state and app scope
  widgets/      Shared UI widgets
```

## Run

```powershell
flutter pub get
flutter run
```

For Supabase-backed runs, pass your project values:

```powershell
flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

Without those values, the app still runs in demo mode with local sample listings. Supabase code lives in `lib/services/supabase_service.dart`, so each feature can be connected section by section.

## Supabase Tables

Use this starter schema in the Supabase SQL editor:

```sql
create table profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  phone text,
  avatar_url text,
  city text default 'Juba',
  created_at timestamptz default now()
);

create table listings (
  id uuid primary key default gen_random_uuid(),
  seller_id uuid references profiles(id) on delete cascade not null,
  seller_name text,
  seller_phone text,
  seller_email text,
  seller_city text,
  title text not null,
  description text not null,
  category text not null,
  price numeric not null,
  currency text default 'USD',
  location text default 'Juba, South Sudan',
  image_urls text[] default '{}',
  status text default 'active',
  created_at timestamptz default now()
);

create table saved_listings (
  user_id uuid references profiles(id) on delete cascade not null,
  listing_id uuid references listings(id) on delete cascade not null,
  created_at timestamptz default now(),
  primary key (user_id, listing_id)
);

create table conversations (
  id uuid primary key default gen_random_uuid(),
  listing_id uuid references listings(id) on delete cascade not null,
  buyer_id uuid references profiles(id) on delete cascade not null,
  seller_id uuid references profiles(id) on delete cascade not null,
  created_at timestamptz default now()
);

create table messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid references conversations(id) on delete cascade not null,
  sender_id uuid references profiles(id) on delete cascade not null,
  body text not null,
  image_url text,
  created_at timestamptz default now()
);
```

Create a public storage bucket named `listing-images` for product photos and a bucket named `chat-images` for message attachments.

## Supabase Auth Setup

If sign-up shows `Error sending confirmation email`, fix it in Supabase Dashboard:

- Go to Authentication > Providers and enable Email.
- Go to Authentication > SMTP Settings and configure an email sender, or turn off Confirm email while testing.
- Add the app redirect URL you use for password reset/sign-up links.

Forgot password uses Supabase Auth reset emails, so the same email sender settings must be working.

## Trusted Seller Approval

Users submit trusted seller requests from Profile > Become Trusted. Requests are stored in `trusted_seller_requests` with `status = 'pending'`.

To approve someone in Supabase SQL editor:

```sql
update public.trusted_seller_requests
set status = 'approved', reviewed_at = now(), admin_notes = 'Approved'
where id = 'REQUEST_ID_HERE';

update public.profiles
set trusted_seller_status = 'approved', updated_at = now()
where id = 'USER_ID_HERE';
```

To reject:

```sql
update public.trusted_seller_requests
set status = 'rejected', reviewed_at = now(), admin_notes = 'Reason here'
where id = 'REQUEST_ID_HERE';

update public.profiles
set trusted_seller_status = 'none', updated_at = now()
where id = 'USER_ID_HERE';
```

## Next Backend Steps

Wire each local action in `lib/state/app_state.dart` to the matching Supabase method in `lib/services/supabase_service.dart`: auth, profile updates, listing creation, saved items, conversations, messages, and image uploads.
