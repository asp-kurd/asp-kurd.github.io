-- 🔒 باکئەپا شەڤانە: هەمی داتا ➔ قفلکری (PGP) ➔ asp_backup.daily. ٣٠ رۆژ دمینن.
-- ل ڤێرێ بتنێ قفلە (public key)؛ کلیلا ڤەکرنێ ل نک خودانی یە.
create schema if not exists asp_backup;
revoke all on schema asp_backup from public, anon, authenticated, service_role;

create table if not exists asp_backup.daily (
  day date primary key,
  made_at timestamptz not null default now(),
  data bytea not null,
  counts jsonb not null
);
create table if not exists asp_backup.conf (k text primary key, v text not null);
alter table asp_backup.daily enable row level security;
alter table asp_backup.conf enable row level security;
revoke all on all tables in schema asp_backup from public, anon, authenticated, service_role;

insert into asp_backup.conf values ('pub', $k$-----BEGIN PGP PUBLIC KEY BLOCK-----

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
=NIjH
-----END PGP PUBLIC KEY BLOCK-----
$k$) on conflict (k) do update set v = excluded.v;

create or replace function asp_backup.run() returns jsonb
language plpgsql security definer set search_path to '' as $f$
declare r record; j jsonb; all_t jsonb := '{}'; cnt jsonb := '{}'; d date := (now() at time zone 'Asia/Baghdad')::date;
begin
  for r in
    select n.nspname s, c.relname t from pg_catalog.pg_class c join pg_catalog.pg_namespace n on n.oid = c.relnamespace
    where c.relkind = 'r' and (n.nspname = 'public' or (n.nspname = 'auth' and c.relname in ('users', 'identities')))
    order by 1, 2
  loop
    execute pg_catalog.format('select coalesce(jsonb_agg(to_jsonb(x)), ''[]'') from %I.%I x', r.s, r.t) into j;
    all_t := all_t || jsonb_build_object(r.s || '.' || r.t, j);
    cnt := cnt || jsonb_build_object(r.s || '.' || r.t, jsonb_array_length(j));
  end loop;
  all_t := jsonb_build_object('made_at', now(), 'counts', cnt, 'tables', all_t,
    'functions', (select jsonb_agg(pg_catalog.pg_get_functiondef(p.oid)) from pg_catalog.pg_proc p where p.pronamespace = 'public'::regnamespace and p.prokind = 'f'),
    'columns', (select jsonb_agg(to_jsonb(c)) from (select table_name, column_name, data_type, udt_name, is_nullable, column_default from information_schema.columns where table_schema = 'public' order by table_name, ordinal_position) c),
    'constraints', (select jsonb_agg(jsonb_build_object('t', conrelid::regclass::text, 'n', conname, 'def', pg_catalog.pg_get_constraintdef(oid))) from pg_catalog.pg_constraint where connamespace = 'public'::regnamespace),
    'policies', (select jsonb_agg(to_jsonb(p)) from pg_catalog.pg_policies p where schemaname = 'public'),
    'triggers', (select jsonb_agg(pg_catalog.pg_get_triggerdef(oid)) from pg_catalog.pg_trigger where not tgisinternal and tgrelid in (select oid from pg_catalog.pg_class where relnamespace = 'public'::regnamespace)));
  insert into asp_backup.daily as b (day, made_at, data, counts)
  values (d, now(), extensions.pgp_pub_encrypt(all_t::text, extensions.dearmor((select v from asp_backup.conf where k = 'pub')), 'compress-algo=2, cipher-algo=aes256, unicode-mode=1'), cnt)
  on conflict (day) do update set made_at = excluded.made_at, data = excluded.data, counts = excluded.counts;
  delete from asp_backup.daily where day < d - 30;
  return cnt;
end $f$;

-- 🔔 سپێدە: کۆپیا ئەڤرۆ نینە ➔ نامەک بۆ ئەدمینی
create or replace function asp_backup.check_today() returns text
language plpgsql security definer set search_path to '' as $f$
declare d date := (now() at time zone 'Asia/Baghdad')::date; bad text;
begin
  if not exists (select 1 from asp_backup.daily where day = d and octet_length(data) > 1000) then bad := 'کۆپیا شەڤێ یا داتایان نەهاتە گرتن.'; end if;
  if bad is null and exists (select 1 from asp_backup.conf where k = 'token')
     and coalesce((select v::timestamptz from asp_backup.conf where k = 'fetched_at'), 'epoch') < now() - interval '50 hours'
  then bad := 'کۆپی ل سەر سێرڤەری هەیە، بەلێ بۆ جهێ تایبەت نەچوویە.'; end if;
  if bad is not null then
    insert into public.messages (learner_id, title, body, kind)
    select l.id, '⚠️ باکئەپ', bad || ' ڤێ نامێ بۆ Claude ڤرێکە.', 'admin' from public.learners l join auth.users u on u.id = l.id
    where lower(u.email) in (select lower(email) from public.admins);
  end if;
  return coalesce(bad, 'ok');
end $f$;
revoke all on all functions in schema asp_backup from public, anon, authenticated, service_role;

select cron.schedule('asp-backup', '7 0 * * *', 'select asp_backup.run()');
select cron.schedule('asp-backup-check', '0 6 * * *', 'select asp_backup.check_today()');
