-- 個人通訊錄資料表：每位使用者只能存取自己的聯絡人
begin;

create table public.contacts (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name        text not null check (char_length(btrim(name)) between 1 and 50),
  phone       text not null default '',
  email       text not null default '',
  group_name  text not null default '',
  address     text not null default '',
  note        text not null default ''
);

create index contacts_user_id_idx on public.contacts (user_id);

alter table public.contacts enable row level security;

create policy own_rows on public.contacts
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

revoke all on public.contacts from anon;
grant select, insert, update, delete on public.contacts to authenticated;

commit;
