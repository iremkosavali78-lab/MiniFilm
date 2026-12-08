-- MiniFilm catalogue schema for Supabase
-- Run this in Supabase SQL Editor after creating a Supabase project.

create table if not exists public.titles (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  type text not null check (type in ('Film', 'Dizi')),
  poster_url text,
  video_url text not null,
  created_at timestamptz not null default now()
);

alter table public.titles enable row level security;

-- Everyone can read the public catalogue.
drop policy if exists "Public can view titles" on public.titles;
create policy "Public can view titles"
on public.titles for select
to anon, authenticated
using (true);

-- Only an account whose trusted app_metadata role is admin can change titles.
-- Set app_metadata.role = "admin" for the owner's user in Supabase Auth.
drop policy if exists "Admins can insert titles" on public.titles;
create policy "Admins can insert titles"
on public.titles for insert
to authenticated
with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

drop policy if exists "Admins can update titles" on public.titles;
create policy "Admins can update titles"
on public.titles for update
to authenticated
using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

drop policy if exists "Admins can delete titles" on public.titles;
create policy "Admins can delete titles"
on public.titles for delete
to authenticated
using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

grant select on public.titles to anon, authenticated;
grant insert, update, delete on public.titles to authenticated;
