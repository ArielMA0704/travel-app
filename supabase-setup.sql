-- 旅行優惠手帳：手機電腦同步用的資料表
-- 在 Supabase 專案的 SQL Editor 貼上整段後按 Run。
-- 每個使用者只有一列，存整包 App 資料；rev 用來避免兩台裝置同時寫入互相覆蓋。

create table if not exists public.app_state (
  user_id    uuid primary key references auth.users (id) on delete cascade,
  data       jsonb not null default '{}'::jsonb,
  rev        bigint not null default 1,
  updated_at timestamptz not null default now()
);

-- 只允許登入的人讀寫「自己那一列」
alter table public.app_state enable row level security;

drop policy if exists "read own state" on public.app_state;
drop policy if exists "insert own state" on public.app_state;
drop policy if exists "update own state" on public.app_state;

create policy "read own state" on public.app_state
  for select to authenticated using ((select auth.uid()) = user_id);

create policy "insert own state" on public.app_state
  for insert to authenticated with check ((select auth.uid()) = user_id);

create policy "update own state" on public.app_state
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- 不開放刪除；未登入（anon）完全沒有權限
revoke all on public.app_state from anon;
grant select, insert, update on public.app_state to authenticated;
