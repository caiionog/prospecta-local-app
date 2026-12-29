-- Prospecta shared workspace for Supabase Auth + Postgres.
-- Run in Supabase SQL Editor. Keep service-role credentials server-side only.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '',
  role text not null default 'member' check (role in ('admin','member')),
  created_at timestamptz not null default now()
);

create table if not exists public.prospects (
  id text primary key,
  name text not null,
  address text not null default '',
  phone text not null default '',
  phone_e164 text not null default '',
  is_mobile boolean not null default false,
  website text not null default '',
  city text not null,
  country char(2) not null,
  niche text not null,
  source text not null default 'OpenStreetMap',
  temperature text not null check (temperature in ('quente','morno','frio')),
  score smallint not null default 0 check (score between 0 and 100),
  status text not null default 'novo' check (status in ('novo','contatado','respondeu','recusou','fechado')),
  assigned_to uuid references public.profiles(id) on delete set null,
  latitude double precision,
  longitude double precision,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists prospects_temperature_idx on public.prospects(temperature, score desc);
create index if not exists prospects_assigned_to_idx on public.prospects(assigned_to);
create index if not exists prospects_city_niche_idx on public.prospects(country, city, niche);

create table if not exists public.search_runs (
  id uuid primary key default gen_random_uuid(),
  country char(2) not null,
  country_name text not null,
  city text not null,
  city_label text not null default '',
  city_osm_type text not null default '',
  city_osm_id text not null default '',
  niche text not null,
  found integer not null default 0 check (found >= 0),
  added integer not null default 0 check (added >= 0),
  source text not null default 'OpenStreetMap',
  searcher_id uuid not null references public.profiles(id) on delete restrict,
  searched_at timestamptz not null default now()
);
create index if not exists search_runs_recent_idx on public.search_runs(searched_at desc);

create table if not exists public.site_previews (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique check (slug ~ '^[a-z0-9-]+-[a-f0-9]{6}$'),
  prospect_id text not null references public.prospects(id) on delete cascade,
  preview_data jsonb not null,
  created_by uuid not null references public.profiles(id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  expires_at timestamptz not null default (now() + interval '15 days'),
  sold_at timestamptz,
  deleted_at timestamptz
);
create index if not exists site_previews_prospect_idx on public.site_previews(prospect_id);
create index if not exists site_previews_active_idx on public.site_previews(expires_at) where deleted_at is null;

create table if not exists public.sales (
  id uuid primary key default gen_random_uuid(),
  prospect_id text not null references public.prospects(id) on delete restrict,
  profile_id uuid not null references public.profiles(id) on delete restrict,
  amount numeric(12,2) not null check (amount > 0),
  currency char(3) not null default 'BRL',
  plan text not null,
  payment_method text not null,
  sold_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

create index if not exists sales_profile_id_idx on public.sales(profile_id, sold_at desc);
create index if not exists sales_prospect_id_idx on public.sales(prospect_id);

create or replace function public.is_prospecta_admin()
returns boolean language sql stable security definer set search_path = public
as $$ select exists (select 1 from public.profiles where id = auth.uid() and role = 'admin') $$;

create or replace function public.create_prospecta_profile()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
  insert into public.profiles(id, display_name, role)
  values (new.id, coalesce(new.raw_user_meta_data->>'display_name', split_part(coalesce(new.email,''),'@',1)), 'member')
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created_prospecta on auth.users;
create trigger on_auth_user_created_prospecta after insert on auth.users
for each row execute procedure public.create_prospecta_profile();

alter table public.profiles enable row level security;
alter table public.prospects enable row level security;
alter table public.search_runs enable row level security;
alter table public.site_previews enable row level security;
alter table public.sales enable row level security;

drop policy if exists profiles_team_read on public.profiles;
create policy profiles_team_read on public.profiles for select to authenticated using (true);
drop policy if exists profiles_self_update on public.profiles;
create policy profiles_self_update on public.profiles for update to authenticated using (id = auth.uid()) with check (id = auth.uid());
revoke update on public.profiles from authenticated;
grant update(display_name) on public.profiles to authenticated;

drop policy if exists prospects_team_read on public.prospects;
create policy prospects_team_read on public.prospects for select to authenticated using (true);
drop policy if exists prospects_team_insert on public.prospects;
create policy prospects_team_insert on public.prospects for insert to authenticated with check (true);
drop policy if exists prospects_team_update on public.prospects;
create policy prospects_team_update on public.prospects for update to authenticated using (true) with check (true);

drop policy if exists search_runs_team_read on public.search_runs;
create policy search_runs_team_read on public.search_runs for select to authenticated using (true);
drop policy if exists search_runs_member_insert on public.search_runs;
create policy search_runs_member_insert on public.search_runs for insert to authenticated with check (searcher_id = auth.uid());

drop policy if exists site_previews_team_select on public.site_previews;
create policy site_previews_team_select on public.site_previews for select to authenticated using (true);
drop policy if exists site_previews_team_insert on public.site_previews;
create policy site_previews_team_insert on public.site_previews for insert to authenticated with check (created_by = auth.uid());
drop policy if exists site_previews_team_update on public.site_previews;
create policy site_previews_team_update on public.site_previews for update to authenticated using (true) with check (true);
revoke all on public.site_previews from public, anon, authenticated;
grant select, insert, update on public.site_previews to authenticated;

drop policy if exists sales_team_read on public.sales;
create policy sales_team_read on public.sales for select to authenticated using (true);
drop policy if exists sales_self_insert on public.sales;
create policy sales_self_insert on public.sales for insert to authenticated with check (profile_id = auth.uid());
drop policy if exists sales_admin_update on public.sales;
create policy sales_admin_update on public.sales for update to authenticated using (public.is_prospecta_admin()) with check (public.is_prospecta_admin());

-- First hosted admin: create the account in Supabase Auth, then promote its UUID
-- in the SQL editor: update public.profiles set role='admin' where id='AUTH_USER_UUID';
-- Do not reuse the local-only admin/1234 credentials for the hosted deployment.
