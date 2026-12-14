-- Run ONCE in Supabase: SQL Editor > New query > paste all > Run.
-- Needed for "Delete Account". Safe to run even if you already ran setup.sql.

alter table public.catalog alter column created_by drop not null;
alter table public.catalog drop constraint if exists catalog_created_by_fkey;
alter table public.catalog add constraint catalog_created_by_fkey
  foreign key (created_by) references auth.users(id) on delete set null;

create or replace function public.delete_my_account()
returns void language sql security definer set search_path = public, auth as $$
  delete from auth.users where id = auth.uid();
$$;
revoke all on function public.delete_my_account() from public;
grant execute on function public.delete_my_account() to authenticated;
