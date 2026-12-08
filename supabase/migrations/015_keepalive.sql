-- 紅華祭 整理券アプリ Supabase版 DB定義 v15：無料プラン休眠対策の「起こし用」表
-- 014_contest_adjust.sql のあとに、SQL Editor に全文を貼り付けて実行します。
-- GitHub Actions が1日1回、この表の時刻を書き換えて「使っている」痕跡を残します。
-- 整理券・投票・出場者のデータは変えません。何度実行しても同じ結果になります。
-- ※ 無料プランが絶対に止まらない保証ではありません。止まっていたら Restore が必要です。

create table if not exists public.keepalive (
  id integer primary key check (id = 1),
  updated_at timestamptz not null default now(),
  note text not null default 'github-actions'
);

insert into public.keepalive(id, updated_at, note)
values (1, now(), 'github-actions')
on conflict (id) do nothing;

alter table public.keepalive enable row level security;
revoke all on public.keepalive from anon, authenticated, public;

create or replace function public.keepalive_ping() returns jsonb
language plpgsql security definer set search_path = '' as $$
declare ts timestamptz;
begin
  insert into public.keepalive(id, updated_at, note)
  values (1, now(), 'github-actions')
  on conflict (id) do update
    set updated_at = excluded.updated_at,
        note = excluded.note
  returning updated_at into ts;
  return jsonb_build_object('ok', true, 'updated_at', private.iso(ts));
end $$;

revoke execute on function public.keepalive_ping() from public, anon, authenticated;
grant execute on function public.keepalive_ping() to anon, authenticated;
