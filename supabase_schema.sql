-- Enable pg_trgm extension for fast text search on products
CREATE EXTENSION IF NOT EXISTS pg_trgm;

-- 1. Profiles Table
CREATE TABLE public.profiles (
  id uuid references auth.users on delete cascade primary key,
  display_name text,
  role text check (role in ('super_admin', 'admin', 'user')),
  is_active boolean default true,
  created_at timestamptz default now()
);

-- 2. Wholesalers Table
CREATE TABLE public.wholesalers (
  id uuid default gen_random_uuid() primary key,
  name text not null,
  phone text,
  email text,
  address text,
  latitude double precision,
  longitude double precision,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- 3. Channels Table
CREATE TABLE public.channels (
  id uuid default gen_random_uuid() primary key,
  telegram_handle text unique not null,
  wholesaler_id uuid references public.wholesalers(id) on delete set null,
  is_active boolean default true,
  last_scraped_at timestamptz,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz default now()
);

-- 4. Products Table
CREATE TABLE public.products (
  id uuid default gen_random_uuid() primary key,
  name text not null,
  normalized_name text not null,
  description text,
  category text,
  image_url text,
  mrp numeric,
  stock int,
  hsn text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- Unique index for dedup on normalized_name
CREATE UNIQUE INDEX idx_products_normalized_name ON public.products (normalized_name);
-- GIN index for search on name
CREATE INDEX idx_products_name_trgm ON public.products USING GIN (name gin_trgm_ops);

-- 5. Prices Table
CREATE TABLE public.prices (
  id uuid default gen_random_uuid() primary key,
  product_id uuid references public.products(id) on delete cascade not null,
  wholesaler_id uuid references public.wholesalers(id) on delete cascade not null,
  price numeric not null,
  unit text,
  updated_at timestamptz default now(),
  unique(product_id, wholesaler_id)
);

-- 6. Scrape Runs Table
CREATE TABLE public.scrape_runs (
  id uuid default gen_random_uuid() primary key,
  channel_id uuid references public.channels(id) on delete set null,
  channel_handle text,
  started_at timestamptz default now(),
  finished_at timestamptz,
  status text,
  products_found int default 0,
  products_new int default 0,
  products_updated int default 0,
  error_message text
);

-- Row Level Security (RLS)
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.channels ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wholesalers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.prices ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.scrape_runs ENABLE ROW LEVEL SECURITY;

-- Policies

-- profiles: only super_admin can write, everyone can read
CREATE POLICY "Profiles are readable by everyone" ON public.profiles FOR SELECT USING (true);
CREATE POLICY "Profiles are writable by super_admin" ON public.profiles FOR ALL USING (
  (SELECT role FROM public.profiles WHERE id = auth.uid()) = 'super_admin'
);

-- channels: only super_admin can write, everyone can read
CREATE POLICY "Channels are readable by everyone" ON public.channels FOR SELECT USING (true);
CREATE POLICY "Channels are writable by super_admin" ON public.channels FOR ALL USING (
  (SELECT role FROM public.profiles WHERE id = auth.uid()) = 'super_admin'
);

-- wholesalers, products, prices: readable by authenticated active users, writable by service role or super_admin
-- Note: 'authenticated' role check is default when using Supabase Auth.
-- To allow service_role to bypass RLS, it's automatic. We just need to define for authenticated users.

CREATE POLICY "Wholesalers are readable by active users" ON public.wholesalers FOR SELECT USING (
  EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND is_active = true)
);
CREATE POLICY "Wholesalers are writable by super_admin" ON public.wholesalers FOR ALL USING (
  (SELECT role FROM public.profiles WHERE id = auth.uid()) = 'super_admin'
);

CREATE POLICY "Products are readable by active users" ON public.products FOR SELECT USING (
  EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND is_active = true)
);
CREATE POLICY "Products are writable by super_admin" ON public.products FOR ALL USING (
  (SELECT role FROM public.profiles WHERE id = auth.uid()) = 'super_admin'
);

CREATE POLICY "Prices are readable by active users" ON public.prices FOR SELECT USING (
  EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND is_active = true)
);
CREATE POLICY "Prices are writable by super_admin" ON public.prices FOR ALL USING (
  (SELECT role FROM public.profiles WHERE id = auth.uid()) = 'super_admin'
);

-- scrape_runs: readable and writable by super_admin only (and service_role inherently)
CREATE POLICY "Scrape runs are accessible by super_admin" ON public.scrape_runs FOR ALL USING (
  (SELECT role FROM public.profiles WHERE id = auth.uid()) = 'super_admin'
);

-- Add functions to automatically handle updated_at
CREATE OR REPLACE FUNCTION update_modified_column()   
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;   
END;
$$ language 'plpgsql';

CREATE TRIGGER update_wholesalers_modtime BEFORE UPDATE ON public.wholesalers FOR EACH ROW EXECUTE FUNCTION update_modified_column();
CREATE TRIGGER update_products_modtime BEFORE UPDATE ON public.products FOR EACH ROW EXECUTE FUNCTION update_modified_column();
CREATE TRIGGER update_prices_modtime BEFORE UPDATE ON public.prices FOR EACH ROW EXECUTE FUNCTION update_modified_column();
