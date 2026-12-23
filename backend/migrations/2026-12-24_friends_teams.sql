-- 👥 هەڤال و تیم (ASP 2.23) — تنێ خشتەیێن نوو؛ چ خشتەیێن کەڤن ناهێنە گوهۆڕین.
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

alter table public.social_profiles enable row level security;
alter table public.friendships enable row level security;
alter table public.teams enable row level security;
alter table public.team_members enable row level security;
alter table public.team_claims enable row level security;
alter table public.nudges enable row level security;
revoke all on public.social_profiles, public.friendships, public.teams, public.team_members, public.team_claims, public.nudges from anon, authenticated;

-- ───── هاریکار (نە بۆ دەرڤە) ─────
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
    'xp', coalesce((select sum(a.xp) from public.activity a
                    where a.learner_id = l.id and a.day >= date_trunc('week', public._asp_today())::date), 0))
  from public.learners l left join public.social_profiles s on s.learner_id = l.id
  where l.id = p
$$;

-- ───── هەمی تشت ب ئێک داخوازێ ─────
create or replace function public.social_state(p_char text default null) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := auth.uid();
  wk date := date_trunc('week', public._asp_today())::date;
  t public.teams;
  c text;
  tries int := 0;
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
  select tt.* into t from public.teams tt join public.team_members m on m.team_id = tt.id where m.learner_id = me;
  return jsonb_build_object(
    'code', c,
    'me', public._asp_person(me),
    'week', wk,
    'friends', coalesce((
      select jsonb_agg(public._asp_person(x.f) || jsonb_build_object('nudged',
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
  return jsonb_build_object('ok', true, 'dinar', 30);
end $$;

revoke all on function public._asp_today(), public._asp_code(int), public._asp_person(uuid) from public, anon, authenticated;
revoke all on function public.social_state(text), public.friend_add(text), public.friend_remove(uuid), public.nudge_send(uuid),
  public.team_create(text, text), public.team_join(text), public.team_leave(), public.team_claim() from public, anon;
grant execute on function public.social_state(text), public.friend_add(text), public.friend_remove(uuid), public.nudge_send(uuid),
  public.team_create(text, text), public.team_join(text), public.team_leave(), public.team_claim() to authenticated;
