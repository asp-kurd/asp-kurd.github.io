-- 👥 هەڤال و تیم (ASP 2.25) — تنێ خشتەیێن نوو؛ چ خشتەیێن کەڤن ناهێنە گوهۆڕین.
-- دەستگەهشتن تنێ ب رێکا فەنکشنان (RPC): خشتە ب خۆ ب RLS گرتینە.
create table if not exists public.social_profiles (
  learner_id uuid primary key references public.learners(id) on delete cascade,
  code text not null unique,
  char_id text,
  created_at timestamptz not null default now()
);
create table if not exists public.friendships (
  a uuid not null references public.learners(id) on delete cascade,
  b uuid not null references public.learners(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (a, b),
  check (a < b)
);
create index if not exists friendships_b on public.friendships(b);
create table if not exists public.teams (
  id bigint generated always as identity primary key,
  code text not null unique,
  name text not null check (char_length(name) between 2 and 24),
  emoji text not null default '🦅',
  owner uuid references public.learners(id) on delete set null,
  created_at timestamptz not null default now()
);
create index if not exists teams_owner on public.teams(owner);
create table if not exists public.team_members (
  learner_id uuid primary key references public.learners(id) on delete cascade,
  team_id bigint not null references public.teams(id) on delete cascade,
  joined_at timestamptz not null default now()
);
create index if not exists team_members_team on public.team_members(team_id);
create table if not exists public.team_claims (
  learner_id uuid not null references public.learners(id) on delete cascade,
  week date not null,
  team_id bigint references public.teams(id) on delete set null,
  primary key (learner_id, week)
);
create index if not exists team_claims_team on public.team_claims(team_id);
create table if not exists public.nudges (
  from_id uuid not null references public.learners(id) on delete cascade,
  to_id uuid not null references public.learners(id) on delete cascade,
  day date not null,
  primary key (from_id, to_id, day)
);
create index if not exists nudges_to on public.nudges(to_id);

-- ⚔️ هەڤڕک: هەر فێرخواز ئێک هەڤالێ تایبەت (accepted_at null = هێشتا داخوازە)
create table if not exists public.duels (
  asker uuid primary key references public.learners(id) on delete cascade,
  other uuid not null references public.learners(id) on delete cascade,
  accepted_at date,
  created_at timestamptz not null default now(),
  check (asker <> other)
);
create index if not exists duels_other on public.duels(other);
create table if not exists public.duel_claims (
  learner_id uuid not null references public.learners(id) on delete cascade,
  kind text not null default 'duel' check (kind in ('duel', 'coop')),
  week date not null,
  primary key (learner_id, kind, week)
);
-- 🎁 تشتێن د ناڤبەرا هەڤالان دا: پرسیار (quiz) · قەشا (gift) · دیالۆگ (duo)
create table if not exists public.friend_items (
  id bigint generated always as identity primary key,
  kind text not null check (kind in ('quiz', 'gift', 'duo')),
  from_id uuid not null references public.learners(id) on delete cascade,
  to_id uuid not null references public.learners(id) on delete cascade,
  key text not null default '' check (char_length(key) <= 60),
  from_done boolean not null default false,
  to_done boolean not null default false,
  ok boolean,
  from_got boolean not null default false,
  to_got boolean not null default false,
  created_at timestamptz not null default now()
);
create index if not exists friend_items_from on public.friend_items(from_id, kind, created_at);
create index if not exists friend_items_to on public.friend_items(to_id, kind, created_at);
-- ⭐ Pro: تنێ ئەدمین ددەت (هەتا ڕۆژەکێ)
create table if not exists public.pro_members (
  learner_id uuid primary key references public.learners(id) on delete cascade,
  until date not null,
  note text not null default '',
  created_at timestamptz not null default now()
);
alter table public.pro_members enable row level security;
drop policy if exists pro_read on public.pro_members;
create policy pro_read on public.pro_members for select to authenticated using (learner_id = (select auth.uid()) or (select public.is_admin()));
drop policy if exists pro_ins on public.pro_members;
create policy pro_ins on public.pro_members for insert to authenticated with check ((select public.is_admin()));
drop policy if exists pro_upd on public.pro_members;
create policy pro_upd on public.pro_members for update to authenticated using ((select public.is_admin())) with check ((select public.is_admin()));
drop policy if exists pro_del on public.pro_members;
create policy pro_del on public.pro_members for delete to authenticated using ((select public.is_admin()));
revoke all on public.pro_members from anon, authenticated;
grant select, insert, update, delete on public.pro_members to authenticated;
alter table public.friend_items enable row level security;
revoke all on public.friend_items from anon, authenticated;
-- 💬 نامەیێن بەرهەڤ (تنێ ژمارا نامەیێ دهێتە پاراستن، چ نڤیسینا ئازاد نینە)
create table if not exists public.cheers (
  id bigint generated always as identity primary key,
  from_id uuid not null references public.learners(id) on delete cascade,
  to_id uuid not null references public.learners(id) on delete cascade,
  key smallint not null,
  seen boolean not null default false,
  created_at timestamptz not null default now()
);
create index if not exists cheers_to on public.cheers(to_id, seen);
create index if not exists cheers_pair on public.cheers(from_id, to_id, id);
-- 📈 کی ل پێشیێ بوو؟ (دا ئاگەهداری تنێ دەمێ دەربازبوونێ بچیت)
create table if not exists public.rank_seen (
  learner uuid not null references public.learners(id) on delete cascade,
  friend uuid not null references public.learners(id) on delete cascade,
  week date not null,
  ahead boolean not null,
  primary key (learner, friend)
);
create index if not exists rank_seen_friend on public.rank_seen(friend);

alter table public.duels enable row level security;
alter table public.duel_claims enable row level security;
alter table public.cheers enable row level security;
alter table public.rank_seen enable row level security;
revoke all on public.duels, public.duel_claims, public.cheers, public.rank_seen from anon, authenticated;
alter table public.social_profiles enable row level security;
alter table public.friendships enable row level security;
alter table public.teams enable row level security;
alter table public.team_members enable row level security;
alter table public.team_claims enable row level security;
alter table public.nudges enable row level security;
revoke all on public.social_profiles, public.friendships, public.teams, public.team_members, public.team_claims, public.nudges from anon, authenticated;

-- ───── هاریکار (نە بۆ دەرڤە) ─────
-- ⚙️ ژمارەیەک ژ ڕێکخستنێن ئەدمینی (content.key = 'settings')
create or replace function public._asp_set(k text, d int, lo int, hi int) returns int language plpgsql stable security definer set search_path = '' as $$
declare v int;
begin
  select (value->>k)::numeric::int into v from public.content where key = 'settings';
  return least(hi, greatest(lo, coalesce(v, d)));
exception when others then return d;
end $$;

create or replace function public._asp_today() returns date language sql stable set search_path = '' as
$$ select (now() at time zone 'Asia/Baghdad')::date $$;

create or replace function public._asp_code(n int) returns text language sql volatile set search_path = '' as
$$ select string_agg(substr('ABCDEFGHJKMNPQRSTUVWXYZ23456789', 1 + floor(random() * 31)::int, 1), '') from generate_series(1, n) $$;

create or replace function public._asp_person(p uuid) returns jsonb language sql stable security definer set search_path = '' as $$
  select jsonb_build_object(
    'id', l.id,
    'name', split_part(coalesce(nullif(trim(l.name), ''), '؟'), ' ', 1),
    'char', s.char_id,
    'streak', case when l.last_study_date >= public._asp_today() - 1 then coalesce(l.streak, 0) else 0 end,
    'today', coalesce(l.last_study_date = public._asp_today(), false),
    'pro', exists (select 1 from public.pro_members pm where pm.learner_id = l.id and pm.until >= public._asp_today()),
    'xp', coalesce((select sum(a.xp) from public.activity a
                    where a.learner_id = l.id and a.day >= date_trunc('week', public._asp_today())::date), 0))
  from public.learners l left join public.social_profiles s on s.learner_id = l.id
  where l.id = p
$$;

create or replace function public._asp_friends(x uuid, y uuid) returns boolean language sql stable security definer set search_path = '' as
$$ select exists (select 1 from public.friendships where a = least(x, y) and b = greatest(x, y)) $$;

create or replace function public._asp_xp(p uuid, d1 date, d2 date) returns int language sql stable security definer set search_path = '' as
$$ select coalesce(sum(xp), 0)::int from public.activity where learner_id = p and day between d1 and d2 $$;

-- ⚔️ حالێ هەڤڕکیێ بۆ من: ڤێ هەفتیێ، ئەنجامێن بەرێ، هەفتیا چوویی، و ئاگرێ هەڤپشک
create or replace function public._asp_duel(me uuid) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
  d public.duels; o uuid; today date := public._asp_today();
  wk date := date_trunc('week', public._asp_today())::date;
  w date; x int; y int; win int := 0; lose int := 0; draw int := 0; lx int; ly int; tg int := 0; k date;
begin
  select * into d from public.duels where me in (asker, other) and accepted_at is not null limit 1;
  if d.asker is null then
    select * into d from public.duels where asker = me;
    if d.asker is null then return null; end if;
    return public._asp_person(d.other) || jsonb_build_object('status', 'sent');
  end if;
  o := case when d.asker = me then d.other else d.asker end;
  w := date_trunc('week', d.accepted_at)::date;
  if w < wk - 7 * 60 then w := wk - 7 * 60; end if;
  while w < wk loop
    x := public._asp_xp(me, greatest(w, d.accepted_at), w + 6);
    y := public._asp_xp(o, greatest(w, d.accepted_at), w + 6);
    if x > y then win := win + 1; elsif y > x then lose := lose + 1; elsif x > 0 then draw := draw + 1; end if;
    lx := x; ly := y;
    w := w + 7;
  end loop;
  -- ئاگرێ هەڤپشک: چەند ڕۆژ ل دویڤ ئێک هەردووان خواند
  k := today;
  if not (public._asp_xp(me, k, k) > 0 and public._asp_xp(o, k, k) > 0) then k := k - 1; end if;
  while tg < 400 and public._asp_xp(me, k, k) > 0 and public._asp_xp(o, k, k) > 0 loop tg := tg + 1; k := k - 1; end loop;
  return public._asp_person(o) || jsonb_build_object(
    'status', 'on', 'since', d.accepted_at,
    'mine', public._asp_xp(me, greatest(wk, d.accepted_at), today),
    'theirs', public._asp_xp(o, greatest(wk, d.accepted_at), today),
    'wins', win, 'losses', lose, 'draws', draw, 'together', tg,
    'last', case when lx is null or (lx = 0 and ly = 0) then null else jsonb_build_object('mine', lx, 'theirs', ly,
      'claimed', exists (select 1 from public.duel_claims c where c.learner_id = me and c.kind = 'duel' and c.week = wk - 7)) end,
    'coop', exists (select 1 from public.duel_claims c where c.learner_id = me and c.kind = 'coop' and c.week = wk));
end $$;

-- ───── هەمی تشت ب ئێک داخوازێ ─────
create or replace function public.social_state(p_char text default null) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := auth.uid();
  wk date := date_trunc('week', public._asp_today())::date;
  t public.teams;
  c text;
  tries int := 0;
  r record;
begin
  if me is null or not exists (select 1 from public.learners where id = me) then
    return jsonb_build_object('error', 'login');
  end if;
  select code into c from public.social_profiles where learner_id = me;
  while c is null and tries < 8 loop
    tries := tries + 1;
    insert into public.social_profiles(learner_id, code, char_id) values (me, public._asp_code(6), left(p_char, 40))
      on conflict do nothing;
    select code into c from public.social_profiles where learner_id = me;
  end loop;
  if p_char is not null then
    update public.social_profiles set char_id = left(p_char, 40) where learner_id = me and char_id is distinct from left(p_char, 40);
  end if;
  -- 🏃 ئەگەر من هەڤالەک دەرباز کربیت: ئاگەهداریەک (بۆ هەر کەسێ هەری زێدە ئێک د ڕۆژێ دا)
  for r in select x.f, public._asp_xp(me, wk, public._asp_today()) > public._asp_xp(x.f, wk, public._asp_today()) ahead,
                  public._asp_xp(x.f, wk, public._asp_today()) fx, s.ahead was, s.week sw
           from (select case when f.a = me then f.b else f.a end f from public.friendships f where me in (f.a, f.b)) x
           left join public.rank_seen s on s.learner = me and s.friend = x.f loop
    if r.ahead and r.was = false and r.sw = wk and r.fx > 0
       and not exists (select 1 from public.messages m where m.learner_id = r.f and m.kind = 'pass' and m.created_at > now() - interval '20 hours') then
      insert into public.messages(learner_id, title, body, kind)
        values (r.f, '🏃 ' || (public._asp_person(me)->>'name') || ' ژ تە دەرباز بوو!', 'د لیستا هەڤالان دا کەفتە پێشیا تە. وانەیەک بەسە دا جهێ خۆ ڤەگەڕینی!', 'pass');
    end if;
    if r.was is distinct from r.ahead or r.sw is distinct from wk then
      insert into public.rank_seen(learner, friend, week, ahead) values (me, r.f, wk, r.ahead)
        on conflict on constraint rank_seen_pkey do update set week = excluded.week, ahead = excluded.ahead;
    end if;
  end loop;
  select tt.* into t from public.teams tt join public.team_members m on m.team_id = tt.id where m.learner_id = me;
  return jsonb_build_object(
    'code', c,
    'me', public._asp_person(me),
    'week', wk,
    'duel', public._asp_duel(me),
    'items', coalesce((select jsonb_agg(jsonb_build_object('id', i.id, 'kind', i.kind, 'key', i.key, 'mine', i.from_id = me, 'ok', i.ok,
        'myDone', case when i.from_id = me then i.from_done else i.to_done end,
        'itsDone', case when i.from_id = me then i.to_done else i.from_done end,
        'who', public._asp_person(case when i.from_id = me then i.to_id else i.from_id end)) order by i.id)
      from public.friend_items i where me in (i.from_id, i.to_id) and i.created_at > now() - interval '14 days' and (
        (i.kind in ('quiz', 'gift') and i.to_id = me and not i.to_done)
        or (i.kind = 'quiz' and i.from_id = me and i.to_done and not i.from_got)
        or (i.kind = 'duo' and not (case when i.from_id = me then i.from_got else i.to_got end)))), '[]'::jsonb),
    'asks', coalesce((select jsonb_agg(public._asp_person(q.asker) order by q.created_at) from public.duels q where q.other = me and q.accepted_at is null), '[]'::jsonb),
    'friends', coalesce((
      select jsonb_agg(public._asp_person(x.f) || jsonb_build_object('unread',
               (select count(*) from public.cheers ch where ch.from_id = x.f and ch.to_id = me and not ch.seen), 'nudged',
               exists (select 1 from public.nudges n where n.from_id = me and n.to_id = x.f and n.day = public._asp_today())))
      from (select case when f.a = me then f.b else f.a end f from public.friendships f where me in (f.a, f.b)) x), '[]'::jsonb),
    'team', case when t.id is null then null else jsonb_build_object(
      'name', t.name, 'emoji', t.emoji, 'code', t.code, 'owner', t.owner = me,
      'goal', greatest(600, 300 * (select count(*) from public.team_members where team_id = t.id)),
      'claimed', exists (select 1 from public.team_claims tc where tc.learner_id = me and tc.week = wk),
      'members', (select jsonb_agg(public._asp_person(m.learner_id) order by m.joined_at) from public.team_members m where m.team_id = t.id)) end);
end $$;

create or replace function public.friend_add(p_code text) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare me uuid := auth.uid(); o uuid; n int;
begin
  if me is null or not exists (select 1 from public.learners where id = me) then return jsonb_build_object('error', 'login'); end if;
  select learner_id into o from public.social_profiles where code = upper(regexp_replace(coalesce(p_code, ''), '[^A-Za-z0-9]', '', 'g'));
  if o is null then return jsonb_build_object('error', 'notfound'); end if;
  if o = me then return jsonb_build_object('error', 'self'); end if;
  if exists (select 1 from public.friendships where a = least(me, o) and b = greatest(me, o)) then
    return jsonb_build_object('error', 'already', 'friend', public._asp_person(o));
  end if;
  select count(*) into n from public.friendships where me in (a, b);
  if n >= 50 then return jsonb_build_object('error', 'full'); end if;
  insert into public.friendships(a, b) values (least(me, o), greatest(me, o)) on conflict do nothing;
  insert into public.messages(learner_id, title, body, kind)
    values (o, '👥 هەڤالەکێ نوو!', (public._asp_person(me)->>'name') || ' نوکە هەڤالێ تە یە د ASP دا. لیستا هەڤالان ڤەکە!', 'friend');
  return jsonb_build_object('ok', true, 'friend', public._asp_person(o));
end $$;

create or replace function public.friend_remove(p_id uuid) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare me uuid := auth.uid();
begin
  if me is null then return jsonb_build_object('error', 'login'); end if;
  delete from public.friendships where a = least(me, p_id) and b = greatest(me, p_id);
  delete from public.duels where (asker = me and other = p_id) or (asker = p_id and other = me);
  delete from public.cheers where (from_id = me and to_id = p_id) or (from_id = p_id and to_id = me);
  delete from public.friend_items where (from_id = me and to_id = p_id) or (from_id = p_id and to_id = me);
  delete from public.rank_seen x where (x.learner = me and x.friend = p_id) or (x.learner = p_id and x.friend = me);
  return jsonb_build_object('ok', true);
end $$;

-- 👋 هاندان: تنێ هەڤال یان هەڤتیم، ئێک جار د رۆژێ دا
create or replace function public.nudge_send(p_to uuid) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare me uuid := auth.uid(); ins int;
begin
  if me is null then return jsonb_build_object('error', 'login'); end if;
  if not exists (select 1 from public.friendships where a = least(me, p_to) and b = greatest(me, p_to))
     and not exists (select 1 from public.team_members x join public.team_members y on x.team_id = y.team_id
                     where x.learner_id = me and y.learner_id = p_to and p_to <> me) then
    return jsonb_build_object('error', 'notfriend');
  end if;
  insert into public.nudges(from_id, to_id, day) values (me, p_to, public._asp_today()) on conflict do nothing;
  get diagnostics ins = row_count;
  if ins = 0 then return jsonb_build_object('error', 'already'); end if;
  insert into public.messages(learner_id, title, body, kind)
    values (p_to, '👋 ' || (public._asp_person(me)->>'name') || ' هاندانا تە دکەت!', 'وەرە، ئەڤرۆ پێکڤە بخوینین! ٥ خولەک بەس ن 💪', 'nudge');
  return jsonb_build_object('ok', true);
end $$;

create or replace function public.team_create(p_name text, p_emoji text) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare me uuid := auth.uid(); tid bigint; nm text := trim(regexp_replace(coalesce(p_name, ''), '\s+', ' ', 'g'));
begin
  if me is null or not exists (select 1 from public.learners where id = me) then return jsonb_build_object('error', 'login'); end if;
  if char_length(nm) < 2 or char_length(nm) > 24 then return jsonb_build_object('error', 'name'); end if;
  if exists (select 1 from public.team_members where learner_id = me) then return jsonb_build_object('error', 'inteam'); end if;
  insert into public.teams(code, name, emoji, owner) values ('T' || public._asp_code(6), nm, left(coalesce(nullif(p_emoji, ''), '🦅'), 8), me) returning id into tid;
  insert into public.team_members(learner_id, team_id) values (me, tid);
  return jsonb_build_object('ok', true);
end $$;

create or replace function public.team_join(p_code text) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare me uuid := auth.uid(); t public.teams; n int;
begin
  if me is null or not exists (select 1 from public.learners where id = me) then return jsonb_build_object('error', 'login'); end if;
  if exists (select 1 from public.team_members where learner_id = me) then return jsonb_build_object('error', 'inteam'); end if;
  select * into t from public.teams where code = upper(regexp_replace(coalesce(p_code, ''), '[^A-Za-z0-9]', '', 'g')) for update;
  if t.id is null then return jsonb_build_object('error', 'notfound'); end if;
  select count(*) into n from public.team_members where team_id = t.id;
  if n >= 5 then return jsonb_build_object('error', 'full'); end if;
  insert into public.team_members(learner_id, team_id) values (me, t.id);
  return jsonb_build_object('ok', true, 'team', t.name);
end $$;

create or replace function public.team_leave() returns jsonb
language plpgsql security definer set search_path = '' as $$
declare me uuid := auth.uid(); tid bigint;
begin
  if me is null then return jsonb_build_object('error', 'login'); end if;
  delete from public.team_members where learner_id = me returning team_id into tid;
  if tid is not null then
    if not exists (select 1 from public.team_members where team_id = tid) then
      delete from public.teams where id = tid;
    else
      update public.teams set owner = (select learner_id from public.team_members where team_id = tid order by joined_at limit 1)
        where id = tid and owner = me;
    end if;
  end if;
  return jsonb_build_object('ok', true);
end $$;

-- 🎁 سندوقا تیمێ: ئارمانجا هەفتیێ + کێمتر ژ ٢ کەسان نە + ئێک جار د هەفتیێ دا + دڤێت تو ب خۆ ژی خواندبیت
create or replace function public.team_claim() returns jsonb
language plpgsql security definer set search_path = '' as $$
declare me uuid := auth.uid(); tid bigint; n int; goal int; total int; mine int; ins int;
  wk date := date_trunc('week', public._asp_today())::date;
begin
  if me is null then return jsonb_build_object('error', 'login'); end if;
  select team_id into tid from public.team_members where learner_id = me;
  if tid is null then return jsonb_build_object('error', 'noteam'); end if;
  select count(*) into n from public.team_members where team_id = tid;
  goal := greatest(600, 300 * n);
  select coalesce(sum(a.xp), 0), coalesce(sum(a.xp) filter (where a.learner_id = me), 0) into total, mine
    from public.activity a join public.team_members m on m.learner_id = a.learner_id where m.team_id = tid and a.day >= wk;
  if n < 2 then return jsonb_build_object('error', 'alone'); end if;
  if total < goal then return jsonb_build_object('error', 'goal'); end if;
  if mine <= 0 then return jsonb_build_object('error', 'study'); end if;
  insert into public.team_claims(learner_id, week, team_id) values (me, wk, tid) on conflict do nothing;
  get diagnostics ins = row_count;
  if ins = 0 then return jsonb_build_object('error', 'already'); end if;
  return jsonb_build_object('ok', true, 'dinar', public._asp_set('team_chest', 30, 0, 500));
end $$;

-- ⚔️ هەڤڕک: داخواز ➔ قەبیل ➔ هەر هەفتی پێشبڕکێ (ژ دووشەمبیێ)
create or replace function public.duel_ask(p_id uuid) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare me uuid := auth.uid();
begin
  if me is null then return jsonb_build_object('error', 'login'); end if;
  if p_id is null or not public._asp_friends(me, p_id) then return jsonb_build_object('error', 'notfriend'); end if;
  if exists (select 1 from public.duels where accepted_at is not null and me in (asker, other)) then return jsonb_build_object('error', 'induel'); end if;
  if exists (select 1 from public.duels where accepted_at is not null and p_id in (asker, other)) then return jsonb_build_object('error', 'busy'); end if;
  if exists (select 1 from public.duels where asker = p_id and other = me) then return public.duel_answer(p_id, true); end if;
  if exists (select 1 from public.duels where asker = me and other = p_id) then return jsonb_build_object('error', 'already'); end if;
  insert into public.duels(asker, other) values (me, p_id)
    on conflict (asker) do update set other = excluded.other, created_at = now(), accepted_at = null;
  if not exists (select 1 from public.messages m where m.learner_id = p_id and m.kind = 'duel' and m.created_at > now() - interval '3 hours') then
    insert into public.messages(learner_id, title, body, kind)
      values (p_id, '⚔️ ' || (public._asp_person(me)->>'name') || ' دخوازیت دگەل تە پێشبڕکێیێ بکەت!', 'ڤێ هەفتیێ کی پتر XP کۆم دکەت؟ لیستا هەڤالان ڤەکە و قەبیل بکە.', 'duel');
  end if;
  return jsonb_build_object('ok', true);
end $$;

create or replace function public.duel_answer(p_id uuid, p_yes boolean) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare me uuid := auth.uid(); n int;
begin
  if me is null then return jsonb_build_object('error', 'login'); end if;
  if not coalesce(p_yes, false) then
    delete from public.duels where asker = p_id and other = me and accepted_at is null;
    return jsonb_build_object('ok', true);
  end if;
  perform pg_advisory_xact_lock(hashtext(least(me, p_id)::text));
  perform pg_advisory_xact_lock(hashtext(greatest(me, p_id)::text));
  if exists (select 1 from public.duels where accepted_at is not null and me in (asker, other)) then return jsonb_build_object('error', 'induel'); end if;
  if exists (select 1 from public.duels where accepted_at is not null and p_id in (asker, other)) then return jsonb_build_object('error', 'busy'); end if;
  update public.duels set accepted_at = public._asp_today() where asker = p_id and other = me and accepted_at is null;
  get diagnostics n = row_count;
  if n = 0 then return jsonb_build_object('error', 'gone'); end if;
  delete from public.duels where accepted_at is null and (asker in (me, p_id) or other in (me, p_id));
  insert into public.messages(learner_id, title, body, kind)
    values (p_id, '⚔️ ' || (public._asp_person(me)->>'name') || ' قەبیل کر!', 'پێشبڕکێیا هەوە دەستپێکر. ئەوێ پتر XP هەبیت هەتا ئێکشەمبیێ، سەرکەفتییە!', 'duel');
  return jsonb_build_object('ok', true);
end $$;

create or replace function public.duel_end() returns jsonb
language plpgsql security definer set search_path = '' as $$
declare me uuid := auth.uid();
begin
  if me is null then return jsonb_build_object('error', 'login'); end if;
  delete from public.duels where asker = me or (other = me and accepted_at is not null);
  return jsonb_build_object('ok', true);
end $$;

-- 🎁 خەلاتێ هەفتیا چوویی: سەرکەفتی ٢٥ · وەکهەڤ ١٥ · یێ دی ١٠ (ئەگەر خواندبیت). ٥٠ XP کێمترین بۆ سەرکەفتنێ
create or replace function public.duel_claim() returns jsonb
language plpgsql security definer set search_path = '' as $$
declare me uuid := auth.uid(); l jsonb; x int; y int; ins int; wk date := date_trunc('week', public._asp_today())::date;
begin
  if me is null then return jsonb_build_object('error', 'login'); end if;
  l := public._asp_duel(me)->'last';
  if l is null or jsonb_typeof(l) <> 'object' then return jsonb_build_object('error', 'gone'); end if;
  x := (l->>'mine')::int; y := (l->>'theirs')::int;
  if x <= 0 then return jsonb_build_object('error', 'study'); end if;
  insert into public.duel_claims(learner_id, kind, week) values (me, 'duel', wk - 7) on conflict do nothing;
  get diagnostics ins = row_count;
  if ins = 0 then return jsonb_build_object('error', 'already'); end if;
  return jsonb_build_object('ok', true, 'dinar', case when x > y and x >= 50 then public._asp_set('duel_win', 25, 0, 500)
    when x = y then public._asp_set('duel_draw', 15, 0, 500) else public._asp_set('duel_lose', 10, 0, 500) end);
end $$;

-- 💬 نامەیێن بەرهەڤ
create or replace function public.cheer_send(p_to uuid, p_key int) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := auth.uid();
  txt text[] := array['👏 Super gemacht! — دەستخۆش!', '💪 Du schaffst das! — تو دشێی!', '🔥 Weiter so! — هەر وەسا بەردەوام بە!', '👋 Hallo! Wie geht''s? — سلاڤ! چاوانی؟',
    '😄 Mir geht''s gut! — ئەز باشم!', '📚 Lernen wir zusammen? — پێکڤە بخوینین؟', '✅ Ja, gern! — بەلێ، ب کەیفخۆشی!', '⏰ Später! — پاشی!',
    '🏃 Ich hole dich ein! — ئەز دێ گەهمە تە!', '🤩 Heute gewinne ich! — ئەڤرۆ ئەز دێ سەرکەڤم!', '🎉 Herzlichen Glückwunsch! — پیرۆزە!', '❤️ Danke! — سوپاس!'];
begin
  if me is null then return jsonb_build_object('error', 'login'); end if;
  if p_to is null or not public._asp_friends(me, p_to) then return jsonb_build_object('error', 'notfriend'); end if;
  if p_key is null or p_key < 1 or p_key > array_length(txt, 1) then return jsonb_build_object('error', 'bad'); end if;
  if (select count(*) from public.cheers where from_id = me and to_id = p_to and created_at > now() - interval '24 hours') >= 20 then
    return jsonb_build_object('error', 'limit');
  end if;
  -- ئاگەهداری تنێ ئەگەر د ١٠ خولەکێن چوویی دا چ نەهاتبیت (دا گەلەک نەبن)
  if not exists (select 1 from public.cheers where from_id = me and to_id = p_to and created_at > now() - interval '10 minutes') then
    insert into public.messages(learner_id, title, body, kind)
      values (p_to, '💬 ' || (public._asp_person(me)->>'name'), txt[p_key], 'cheer');
  end if;
  insert into public.cheers(from_id, to_id, key) values (me, p_to, p_key);
  delete from public.cheers where created_at < now() - interval '60 days' and me in (from_id, to_id);
  return jsonb_build_object('ok', true);
end $$;

create or replace function public.cheer_list(p_with uuid) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare me uuid := auth.uid(); o jsonb;
begin
  if me is null then return jsonb_build_object('error', 'login'); end if;
  select coalesce(jsonb_agg(jsonb_build_object('k', q.key, 'me', q.from_id = me, 'at', q.created_at) order by q.id), '[]'::jsonb) into o
    from (select * from public.cheers where (from_id = me and to_id = p_with) or (from_id = p_with and to_id = me) order by id desc limit 40) q;
  update public.cheers set seen = true where from_id = p_with and to_id = me and not seen;
  return jsonb_build_object('ok', true, 'items', o);
end $$;

-- 🎯 ئارمانجا هەڤپشک: XP یا هەردووان پێکڤە ➔ سندوق بۆ هەر ئێکی (ئێک جار د هەفتیێ دا)
create or replace function public.coop_claim() returns jsonb
language plpgsql security definer set search_path = '' as $$
declare me uuid := auth.uid(); d jsonb; ins int; wk date := date_trunc('week', public._asp_today())::date;
begin
  if me is null then return jsonb_build_object('error', 'login'); end if;
  d := public._asp_duel(me);
  if d is null or d->>'status' <> 'on' then return jsonb_build_object('error', 'gone'); end if;
  if (d->>'mine')::int <= 0 then return jsonb_build_object('error', 'study'); end if;
  if (d->>'mine')::int + (d->>'theirs')::int < public._asp_set('coop_goal', 500, 50, 20000) then return jsonb_build_object('error', 'goal'); end if;
  insert into public.duel_claims(learner_id, kind, week) values (me, 'coop', wk) on conflict do nothing;
  get diagnostics ins = row_count;
  if ins = 0 then return jsonb_build_object('error', 'already'); end if;
  return jsonb_build_object('ok', true, 'dinar', public._asp_set('coop_reward', 20, 0, 500));
end $$;

-- ❓ پرسیار: ئێک د ڕۆژێ دا بۆ هەر هەڤالەکی · 🧊 قەشا: ل دویڤ ڕێکخستنێ د هەفتیێ دا · 🎭 دیالۆگ: ئێک یا ڤەکری د ناڤبەرا دو کەسان دا
create or replace function public.item_send(p_to uuid, p_kind text, p_key text default '') returns jsonb
language plpgsql security definer set search_path = '' as $$
declare me uuid := auth.uid(); nm text; nid bigint; day0 timestamptz := public._asp_today()::timestamp at time zone 'Asia/Baghdad';
begin
  if me is null then return jsonb_build_object('error', 'login'); end if;
  if p_to is null or not public._asp_friends(me, p_to) then return jsonb_build_object('error', 'notfriend'); end if;
  if p_kind not in ('quiz', 'gift', 'duo') or coalesce(p_key, '') !~ '^[A-Za-z0-9_:.\-]{0,60}$' or (p_kind <> 'gift' and coalesce(p_key, '') = '') then
    return jsonb_build_object('error', 'bad');
  end if;
  perform pg_advisory_xact_lock(hashtext(me::text));
  if p_kind = 'quiz' and exists (select 1 from public.friend_items where kind = 'quiz' and from_id = me and to_id = p_to and created_at >= day0) then
    return jsonb_build_object('error', 'today');
  end if;
  if p_kind = 'gift' and (select count(*) from public.friend_items where kind = 'gift' and from_id = me and created_at > now() - interval '7 days')
       >= public._asp_set('gift_freeze_week', 1, 0, 20) then
    return jsonb_build_object('error', 'week');
  end if;
  if p_kind = 'duo' and exists (select 1 from public.friend_items where kind = 'duo' and created_at > now() - interval '14 days' and not (from_done and to_done)
       and ((from_id = me and to_id = p_to) or (from_id = p_to and to_id = me))) then
    return jsonb_build_object('error', 'open');
  end if;
  insert into public.friend_items(kind, from_id, to_id, key, from_done) values (p_kind, me, p_to, coalesce(p_key, ''), true) returning id into nid;
  nm := public._asp_person(me)->>'name';
  insert into public.messages(learner_id, title, body, kind) values (p_to,
    case p_kind when 'quiz' then '❓ پرسیارەک ژ ' || nm when 'gift' then '🧊 دیاریەک ژ ' || nm else '🎭 دیالۆگەک دگەل ' || nm end,
    case p_kind when 'quiz' then 'ئەگەر دروست بەرسڤێ بدەی، هەردوو XP وەردگرن!' when 'gift' then 'قەشایەکا ئاگری بۆ تە هات. لیستا هەڤالان ڤەکە و وەربگرە.'
      else nm || ' ڕۆلا خۆ خواند. نوکە نۆرا تە یە!' end, 'friend');
  delete from public.friend_items where created_at < now() - interval '60 days' and me in (from_id, to_id);
  return jsonb_build_object('ok', true, 'id', nid);
end $$;

-- وەرگر: بەرسڤ دا / دیاری وەرگرت / ڕۆلا خۆ خواند
create or replace function public.item_done(p_id bigint, p_ok boolean default true) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare me uuid := auth.uid(); i public.friend_items; nm text; x int := 0;
begin
  if me is null then return jsonb_build_object('error', 'login'); end if;
  select * into i from public.friend_items where id = p_id and to_id = me for update;
  if i.id is null then return jsonb_build_object('error', 'gone'); end if;
  if i.to_done then return jsonb_build_object('error', 'already'); end if;
  update public.friend_items set to_done = true, ok = coalesce(p_ok, false), to_got = (i.kind <> 'duo') where id = p_id;
  nm := public._asp_person(me)->>'name';
  if i.kind = 'quiz' then
    x := case when p_ok then public._asp_set('ask_xp', 10, 0, 200) else 0 end;
    insert into public.messages(learner_id, title, body, kind) values (i.from_id,
      case when p_ok then '✅ ' || nm || ' دروست بەرسڤ دا!' else '🙂 ' || nm || ' ڤێ جارێ نەزانی' end,
      case when p_ok then 'XP یا تە ل لیستا هەڤالان ل هیڤیا تە یە.' else 'سوبەهی پرسیارەکا دی بۆ بهنێرە.' end, 'friend');
  elsif i.kind = 'gift' then
    insert into public.messages(learner_id, title, body, kind) values (i.from_id, '❤️ ' || nm || ' سوپاسیا تە دکەت!', 'قەشایا تە گەهشت.', 'friend');
  else
    insert into public.messages(learner_id, title, body, kind) values (i.from_id, '🎭 ' || nm || ' ڕۆلا خۆ خواند!', 'دیالۆگا هەوە تەمام بوو. خەلاتێ خۆ وەربگرە!', 'friend');
  end if;
  return jsonb_build_object('ok', true, 'xp', x);
end $$;

-- خەلات: خودانێ پرسیارێ، یان هەردوو د دیالۆگێ دا
create or replace function public.item_collect(p_id bigint) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare me uuid := auth.uid(); i public.friend_items;
begin
  if me is null then return jsonb_build_object('error', 'login'); end if;
  select * into i from public.friend_items where id = p_id and me in (from_id, to_id) for update;
  if i.id is null or not (i.from_done and i.to_done) then return jsonb_build_object('error', 'gone'); end if;
  if (i.from_id = me and i.from_got) or (i.to_id = me and i.to_got) then return jsonb_build_object('error', 'already'); end if;
  if i.from_id = me then update public.friend_items set from_got = true where id = p_id;
  else update public.friend_items set to_got = true where id = p_id; end if;
  if i.kind = 'quiz' then
    return jsonb_build_object('ok', true, 'xp', case when i.ok then public._asp_set('ask_xp', 10, 0, 200) else 0 end);
  end if;
  return jsonb_build_object('ok', true, 'dinar', case when i.kind = 'duo' then public._asp_set('duo_reward', 15, 0, 500) else 0 end);
end $$;

revoke all on function public._asp_set(text, int, int, int) from public, anon, authenticated;
revoke all on function public.coop_claim(), public.item_send(uuid, text, text), public.item_done(bigint, boolean), public.item_collect(bigint) from public, anon;
grant execute on function public.coop_claim(), public.item_send(uuid, text, text), public.item_done(bigint, boolean), public.item_collect(bigint) to authenticated;
revoke all on function public._asp_friends(uuid, uuid), public._asp_xp(uuid, date, date), public._asp_duel(uuid) from public, anon, authenticated;
revoke all on function public.duel_ask(uuid), public.duel_answer(uuid, boolean), public.duel_end(), public.duel_claim(), public.cheer_send(uuid, int), public.cheer_list(uuid) from public, anon;
grant execute on function public.duel_ask(uuid), public.duel_answer(uuid, boolean), public.duel_end(), public.duel_claim(), public.cheer_send(uuid, int), public.cheer_list(uuid) to authenticated;

revoke all on function public._asp_today(), public._asp_code(int), public._asp_person(uuid) from public, anon, authenticated;
revoke all on function public.social_state(text), public.friend_add(text), public.friend_remove(uuid), public.nudge_send(uuid),
  public.team_create(text, text), public.team_join(text), public.team_leave(), public.team_claim() from public, anon;
grant execute on function public.social_state(text), public.friend_add(text), public.friend_remove(uuid), public.nudge_send(uuid),
  public.team_create(text, text), public.team_join(text), public.team_leave(), public.team_claim() to authenticated;
