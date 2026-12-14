-- Run ONCE in Supabase: SQL Editor > New query > paste all > Run.

create extension if not exists pg_trgm;

-- Shared catalog: one row per book for everyone (no duplicates: key and file_hash are unique)
create table if not exists public.catalog (
  id uuid primary key default gen_random_uuid(),
  key text not null unique,
  file_hash text unique,
  title text not null,
  authors text not null default '',
  series text not null default '',
  series_no text not null default '',
  pages int,
  synopsis text not null default '',
  tags text[] not null default '{}',
  cover text,
  file_path text,
  file_type text,
  created_by uuid not null default auth.uid() references auth.users(id),
  created_at timestamptz not null default now()
);
create index if not exists catalog_title_trgm on public.catalog using gin (title gin_trgm_ops);
create index if not exists catalog_authors_trgm on public.catalog using gin (authors gin_trgm_ops);
alter table public.catalog enable row level security;
create policy "catalog read" on public.catalog for select to authenticated using (true);
create policy "catalog insert" on public.catalog for insert to authenticated with check (created_by = auth.uid());
-- no update/delete policies: shared rows can't be edited or removed by other users

create or replace function public.attach_file(p_cid uuid, p_path text, p_type text)
returns void language sql security definer set search_path = public as $$
  update public.catalog set file_path = p_path, file_type = p_type where id = p_cid and file_path is null;
$$;
revoke all on function public.attach_file(uuid, text, text) from public;
grant execute on function public.attach_file(uuid, text, text) to authenticated;

-- Each person's own data (status, progress, notes, quotes, ratings, history): visible only to them
create table if not exists public.user_books (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  cid uuid not null references public.catalog(id) on delete cascade,
  data jsonb not null,
  deleted boolean not null default false,
  updated_at timestamptz not null default now(),
  primary key (user_id, cid)
);
alter table public.user_books enable row level security;
create policy "own books" on public.user_books for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

create table if not exists public.user_prefs (
  user_id uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  data jsonb,
  updated_at timestamptz not null default now()
);
alter table public.user_prefs enable row level security;
create policy "own prefs" on public.user_prefs for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Private file bucket: only signed-in users can read or add files
insert into storage.buckets (id, name, public) values ('books', 'books', false) on conflict (id) do nothing;
create policy "books read" on storage.objects for select to authenticated using (bucket_id = 'books');
create policy "books upload" on storage.objects for insert to authenticated with check (bucket_id = 'books');
