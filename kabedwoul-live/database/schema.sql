-- KABEDWOUL schema v1 (2026-12-29)
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key default gen_random_uuid(),
  customer_id text unique not null,
  role text not null check (role in ('seller','collector','admin')),
  name text not null,
  mobile text unique not null,
  email text,
  collector_status text check (collector_status in ('pending','approved','rejected','suspended')),
  created_at timestamptz not null default now()
);

create table if not exists public.service_areas (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.bookings (
  id uuid primary key default gen_random_uuid(),
  booking_id text unique not null,
  seller_id uuid not null references public.profiles(id),
  collector_id uuid references public.profiles(id),
  status text not null default 'received' check (status in
    ('received','confirmed','collector_assigned','pickup_scheduled','on_the_way',
     'arrived','in_progress','payment_verification_pending','payment_verified',
     'completed','cancelled')),
  address text not null,
  area text,
  pickup_date date,
  pickup_slot text,
  instructions text,
  total_weight_kg numeric,
  final_amount numeric,
  payment_method text check (payment_method in ('cash','upi')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.booking_items (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references public.bookings(id) on delete cascade,
  category text not null check (category in
    ('Plastic','Iron','Copper','Aluminium','Other Metals','Cardboard','Newspaper','Paper','E-waste')),
  estimated_qty text,
  actual_weight_kg numeric,
  created_at timestamptz not null default now()
);

create table if not exists public.payments (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null unique references public.bookings(id),
  amount numeric not null,
  method text check (method in ('cash','upi')),
  otp_hash text,
  otp_expires_at timestamptz,
  otp_attempts int not null default 0,
  verified_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.inventory (
  id uuid primary key default gen_random_uuid(),
  category text not null unique,
  quantity_kg numeric not null default 0,
  updated_at timestamptz not null default now()
);

create table if not exists public.resale_transactions (
  id uuid primary key default gen_random_uuid(),
  buyer_name text not null,
  category text not null,
  quantity_kg numeric not null,
  rate_per_kg numeric not null,
  total_amount numeric not null,
  amount_received numeric not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.expenses (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  amount numeric not null,
  category text,
  expense_date date not null default current_date,
  created_at timestamptz not null default now()
);

create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid references public.profiles(id),
  title text not null,
  body text,
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references public.profiles(id),
  action text not null,
  details jsonb,
  created_at timestamptz not null default now()
);

insert into public.inventory (category) values
  ('Plastic'),('Iron'),('Copper'),('Aluminium'),('Other Metals'),
  ('Cardboard'),('Newspaper'),('Paper'),('E-waste')
on conflict (category) do nothing;

insert into public.service_areas (name) values ('Srinagar')
on conflict (name) do nothing;

alter table public.profiles enable row level security;
alter table public.service_areas enable row level security;
alter table public.bookings enable row level security;
alter table public.booking_items enable row level security;
alter table public.payments enable row level security;
alter table public.inventory enable row level security;
alter table public.resale_transactions enable row level security;
alter table public.expenses enable row level security;
alter table public.notifications enable row level security;
alter table public.audit_logs enable row level security;
-- No public policies yet: access only via server-side keys until auth is wired.
