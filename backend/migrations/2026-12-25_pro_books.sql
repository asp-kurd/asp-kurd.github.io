-- ⭐ Pro: کی دشێت هەمی تشتان ببینیت؟ + 📗 کلیلێن پەرتووکان (پەرتووک ل سەر مالپەڕی قفلکرینە)
create table if not exists public.book_keys (
  book text primary key check (book ~ '^[a-z0-9-]{2,20}$'),
  k text not null check (k ~ '^[0-9a-f]{64}$')
);
alter table public.book_keys enable row level security;
revoke all on public.book_keys from anon, authenticated;

-- Pro گرتی بیت ➔ هەمی کەس؛ دەنا تنێ ئەدمین و ئەندامێن Pro
create or replace function public.has_pro() returns boolean
language sql stable security definer set search_path = '' as $$
  select (select auth.uid()) is not null and (
    coalesce((select c.value ->> 'pro_on' from public.content c where c.key = 'settings'), 'false') <> 'true'
    or public.is_admin()
    or exists (select 1 from public.pro_members p where p.learner_id = (select auth.uid()) and p.until >= current_date)
  )
$$;

create or replace function public.book_key(b text) returns jsonb
language sql stable security definer set search_path = '' as $$
  select case
    when not public.has_pro() then jsonb_build_object('error', 'pro')
    else coalesce((select jsonb_build_object('ok', true, 'k', x.k) from public.book_keys x where x.book = b), jsonb_build_object('error', 'none'))
  end
$$;

-- دەمێ ئەدمین Pro جارا ئێکێ ڤەدکەت: هەمی ئەوێن نوکە هەین، هەر و هەر Pro دمینن
create or replace function public.pro_keep_existing() returns jsonb
language plpgsql security definer set search_path = '' as $$
declare n int;
begin
  if not public.is_admin() then return jsonb_build_object('error', 'admin'); end if;
  insert into public.pro_members (learner_id, until, note)
  select l.id, date '2099-12-31', 'early' from public.learners l
  on conflict (learner_id) do nothing;
  get diagnostics n = row_count;
  return jsonb_build_object('ok', true, 'n', n);
end $$;

-- هەژمارا ب ناڤ ➔ هەژمارا ب ئیمەیل: Pro دگەل خۆ دچیت (ئێک Pro هەر ئێک Pro)
create or replace function public.pro_move(to_id uuid) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare me uuid := (select auth.uid()); u date; t text;
begin
  if me is null or to_id is null or to_id = me then return jsonb_build_object('error', 'bad'); end if;
  if not exists (select 1 from public.learners where id = to_id) then return jsonb_build_object('error', 'bad'); end if;
  delete from public.pro_members where learner_id = me returning until, note into u, t;
  if u is null then return jsonb_build_object('ok', true, 'moved', false); end if;
  insert into public.pro_members (learner_id, until, note) values (to_id, u, t)
  on conflict (learner_id) do update set until = greatest(public.pro_members.until, excluded.until);
  return jsonb_build_object('ok', true, 'moved', true);
end $$;

revoke all on function public.has_pro(), public.book_key(text), public.pro_keep_existing(), public.pro_move(uuid) from public, anon;
grant execute on function public.has_pro(), public.book_key(text), public.pro_keep_existing(), public.pro_move(uuid) to authenticated;
