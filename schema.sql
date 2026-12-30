-- Mirwais Regional Hospital website database
-- Run in Supabase SQL Editor. Keep your existing admin_users table and existing admin user.
create extension if not exists pgcrypto;

create table if not exists public.site_settings (
  key text primary key,
  value jsonb not null default 'null'::jsonb,
  updated_at timestamptz not null default now()
);

create table if not exists public.site_content (
  id uuid primary key default gen_random_uuid(),
  section text not null check (section in ('pages','departments','services','news','gallery','achievements')),
  content jsonb not null default '{}'::jsonb,
  sort_order integer not null default 0,
  published boolean not null default true,
  updated_at timestamptz not null default now(),
  updated_by uuid references auth.users(id)
);
create index if not exists site_content_section_idx on public.site_content(section,sort_order);

-- Allow each signed-in user to verify only their own admin membership row.
alter table public.admin_users enable row level security;
drop policy if exists "Admins can read own membership" on public.admin_users;
create policy "Admins can read own membership" on public.admin_users
for select to authenticated using (user_id = auth.uid());

-- Admin membership is controlled by the existing admin_users table.
create or replace function public.is_hospital_admin()
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.admin_users where user_id=auth.uid()); $$;

alter table public.site_settings enable row level security;
alter table public.site_content enable row level security;

drop policy if exists "Public can read website settings" on public.site_settings;
create policy "Public can read website settings" on public.site_settings for select using (true);
drop policy if exists "Admins manage website settings" on public.site_settings;
create policy "Admins manage website settings" on public.site_settings for all using (public.is_hospital_admin()) with check (public.is_hospital_admin());

drop policy if exists "Public can read published content" on public.site_content;
create policy "Public can read published content" on public.site_content for select using (published = true or public.is_hospital_admin());
drop policy if exists "Admins manage website content" on public.site_content;
create policy "Admins manage website content" on public.site_content for all using (public.is_hospital_admin()) with check (public.is_hospital_admin());

-- Public image bucket. Admins can upload/update/delete files.
insert into storage.buckets (id,name,public) values ('hospital-media','hospital-media',true)
on conflict (id) do update set public=true;

drop policy if exists "Public read hospital media" on storage.objects;
create policy "Public read hospital media" on storage.objects for select using (bucket_id='hospital-media');
drop policy if exists "Admins upload hospital media" on storage.objects;
create policy "Admins upload hospital media" on storage.objects for insert with check (bucket_id='hospital-media' and public.is_hospital_admin());
drop policy if exists "Admins update hospital media" on storage.objects;
create policy "Admins update hospital media" on storage.objects for update using (bucket_id='hospital-media' and public.is_hospital_admin()) with check (bucket_id='hospital-media' and public.is_hospital_admin());
drop policy if exists "Admins delete hospital media" on storage.objects;
create policy "Admins delete hospital media" on storage.objects for delete using (bucket_id='hospital-media' and public.is_hospital_admin());

-- IMPORTANT: admin_users.user_id must contain the UUID of an Auth user.
-- Never place a Supabase service_role key in config.js or any public website file.

-- Website visitor contact messages (admin inbox)
create table if not exists public.contact_messages (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  phone text,
  email text,
  message text not null,
  status text not null default 'new' check (status in ('new','read','replied')),
  created_at timestamptz not null default now()
);
alter table public.contact_messages enable row level security;
drop policy if exists "Admins can manage contact messages" on public.contact_messages;
create policy "Admins can manage contact messages" on public.contact_messages
for all to authenticated using (exists (select 1 from public.admin_users a where a.user_id = auth.uid()))
with check (exists (select 1 from public.admin_users a where a.user_id = auth.uid()));
-- Public visitors may submit a message; they cannot read or modify messages.
drop policy if exists "Anyone can submit contact messages" on public.contact_messages;
create policy "Anyone can submit contact messages" on public.contact_messages
for insert to anon, authenticated with check (length(trim(name)) > 0 and length(trim(message)) > 0);
