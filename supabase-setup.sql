-- Run this whole file once in Supabase: SQL Editor > New query > paste > Run.
-- BEFORE running: replace geniusxjunaid@gmail.com below with the email you will use to log in to the admin panel.

-- ───────── Tables ─────────
create table if not exists public.projects (
  id           bigint generated always as identity primary key,
  title        text not null,
  tag          text,
  category     text,
  year         text,
  client       text,
  views        text,
  ctr_before   text,
  ctr_after    text,
  summary      text,
  image_url    text,
  sort_order   int  not null default 0,
  created_at   timestamptz not null default now()
);

create table if not exists public.messages (
  id            bigint generated always as identity primary key,
  name          text not null,
  email         text not null,
  project_type  text,
  message       text not null,
  is_read       boolean not null default false,
  created_at    timestamptz not null default now()
);

-- ───────── Admin check (only your email counts as admin) ─────────
create or replace function public.is_admin()
returns boolean
language sql
stable
as $$
  select coalesce(auth.jwt() ->> 'email', '') = 'geniusxjunaid@gmail.com'
$$;

-- ───────── Row Level Security ─────────
alter table public.projects enable row level security;
alter table public.messages enable row level security;

-- Projects: everyone can read, only admin can change
drop policy if exists "projects public read" on public.projects;
create policy "projects public read" on public.projects
  for select using (true);

drop policy if exists "projects admin write" on public.projects;
create policy "projects admin write" on public.projects
  for all using (public.is_admin()) with check (public.is_admin());

-- Messages: anyone can send (with size limits), only admin can read/update/delete
drop policy if exists "messages anyone can insert" on public.messages;
create policy "messages anyone can insert" on public.messages
  for insert with check (
    char_length(name) between 1 and 100
    and char_length(email) between 3 and 200
    and char_length(message) between 1 and 5000
    and is_read = false
  );

drop policy if exists "messages admin read" on public.messages;
create policy "messages admin read" on public.messages
  for select using (public.is_admin());

drop policy if exists "messages admin update" on public.messages;
create policy "messages admin update" on public.messages
  for update using (public.is_admin()) with check (public.is_admin());

drop policy if exists "messages admin delete" on public.messages;
create policy "messages admin delete" on public.messages
  for delete using (public.is_admin());

-- ───────── Image storage for project thumbnails ─────────
insert into storage.buckets (id, name, public)
values ('project-images', 'project-images', true)
on conflict (id) do nothing;

drop policy if exists "project images public read" on storage.objects;
create policy "project images public read" on storage.objects
  for select using (bucket_id = 'project-images');

drop policy if exists "project images admin insert" on storage.objects;
create policy "project images admin insert" on storage.objects
  for insert with check (bucket_id = 'project-images' and public.is_admin());

drop policy if exists "project images admin update" on storage.objects;
create policy "project images admin update" on storage.objects
  for update using (bucket_id = 'project-images' and public.is_admin());

drop policy if exists "project images admin delete" on storage.objects;
create policy "project images admin delete" on storage.objects
  for delete using (bucket_id = 'project-images' and public.is_admin());
