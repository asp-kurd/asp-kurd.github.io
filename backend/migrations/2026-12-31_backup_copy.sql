-- 🔒 کۆپیا دووێ: جهێ تایبەت هەر شەڤ کۆپیا قفلکری دکێشیت. بێ کلیلا وەرگرتنێ چ نادەت؛ و داتا ب خۆ ژی یا قفلکری یە.
-- (hash یا کلیلێ د asp_backup.conf k='token' دا یە)
create or replace function public.backup_fetch(p_token text, p_saved text default null) returns jsonb
language plpgsql security definer set search_path to '' as $f$
declare b record; h text;
begin
  if p_token is null or not exists (
    select 1 from asp_backup.conf where k = 'token'
      and v = pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to(p_token, 'UTF8')), 'hex')) then
    raise exception 'no access' using errcode = '42501';
  end if;
  select day, data, counts into b from asp_backup.daily order by day desc limit 1;
  if not found then return jsonb_build_object('ok', false); end if;
  h := pg_catalog.encode(pg_catalog.sha256(b.data), 'hex');
  if p_saved is not null then
    if p_saved <> h then return jsonb_build_object('ok', false); end if;
    insert into asp_backup.conf values ('fetched_at', now()::text) on conflict (k) do update set v = excluded.v;
    return jsonb_build_object('ok', true, 'day', b.day);
  end if;
  return jsonb_build_object('ok', true, 'day', b.day, 'sha256', h, 'counts', b.counts,
    'data', pg_catalog.translate(pg_catalog.encode(b.data, 'base64'), E'\n', ''));
end $f$;
revoke all on function public.backup_fetch(text, text) from public, authenticated;
grant execute on function public.backup_fetch(text, text) to anon;
