-- 🛒 کڕیارێن کتێبان: ئەدمین ئیمەیلەکێ ددەتە کڕیاری و کتێبێن وی هەلدبژێریت. (پاسوورد تنێ د Auth دا ب هێشکری دهێتە پاراستن)
create table if not exists public.book_buyers (
  user_id uuid primary key references auth.users(id) on delete cascade,
  email text not null,
  name text not null default '' check (length(name) <= 80),
  made boolean not null default false,          -- هەژمار ب خۆ ژ ئەدمینی هاتییە چێکرن
  created_at timestamptz not null default now()
);
create table if not exists public.book_access (
  user_id uuid not null references public.book_buyers(user_id) on delete cascade,
  book text not null references public.book_keys(book),
  until date not null default date '2099-12-31',
  created_at timestamptz not null default now(),
  primary key (user_id, book)
);
create index if not exists book_access_book on public.book_access(book);
alter table public.book_buyers enable row level security;
alter table public.book_access enable row level security;
revoke all on public.book_buyers, public.book_access from anon, authenticated;

-- کتێبێن من (تنێ یێن خۆ)
create or replace function public.my_books() returns jsonb
language sql stable security definer set search_path = '' as $$
  select case when (select auth.uid()) is null then jsonb_build_object('error', 'login')
    else jsonb_build_object('ok', true, 'books', coalesce(
      (select jsonb_object_agg(a.book, a.until) from public.book_access a where a.user_id = (select auth.uid()) and a.until >= current_date), '{}'::jsonb)) end
$$;

-- ئەڤ کەسە دشێت ڤێ کتێبێ ببینیت؟ (قفلێ کتێبان: Super ڤەکری یان «کتێب بتنێ بۆ کڕیاران»)
create or replace function public.can_book(b text) returns boolean
language sql stable security definer set search_path = '' as $$
  select (select auth.uid()) is not null and (
    not coalesce((select coalesce(c.value ->> 'pro_on', 'false') = 'true' or coalesce(c.value ->> 'books_lock', 'false') = 'true' from public.content c where c.key = 'settings'), false)
    or public.is_admin()
    or exists (select 1 from public.pro_members p where p.learner_id = (select auth.uid()) and p.until >= current_date)
    or exists (select 1 from public.book_access a where a.user_id = (select auth.uid()) and a.book = b and a.until >= current_date)
  )
$$;

create or replace function public.book_key(b text) returns jsonb
language sql stable security definer set search_path = '' as $$
  select case
    when not public.can_book(b) then jsonb_build_object('error', 'pro')
    else coalesce((select jsonb_build_object('ok', true, 'k', x.k) from public.book_keys x where x.book = b), jsonb_build_object('error', 'none'))
  end
$$;

-- ───────── ئەدمین ─────────
create or replace function public.admin_buyers() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.is_admin() then return jsonb_build_object('error', 'admin'); end if;
  return jsonb_build_object('ok', true, 'list', coalesce((
    select jsonb_agg(jsonb_build_object('id', b.user_id, 'email', b.email, 'name', b.name, 'made', b.made, 'created', b.created_at,
        'learner', l.name, 'seen', l.last_seen,
        'books', coalesce((select jsonb_object_agg(a.book, a.until) from public.book_access a where a.user_id = b.user_id), '{}'::jsonb)) order by b.created_at desc)
    from public.book_buyers b left join public.learners l on l.id = b.user_id), '[]'::jsonb));
end $$;

-- p_books: {"de-a1": "2099-12-31", …} = هەمی کتێبێن وی (یێن دی دهێنە ژێبرن)
create or replace function public.admin_buyer_set(p_id uuid, p_name text, p_books jsonb) returns jsonb
language plpgsql security definer set search_path = '' as $$
begin
  if not public.is_admin() then return jsonb_build_object('error', 'admin'); end if;
  if p_books is null or jsonb_typeof(p_books) <> 'object' then return jsonb_build_object('error', 'bad'); end if;
  update public.book_buyers set name = left(coalesce(trim(p_name), ''), 80) where user_id = p_id;
  if not found then return jsonb_build_object('error', 'none'); end if;
  delete from public.book_access where user_id = p_id and not (p_books ? book);
  insert into public.book_access (user_id, book, until)
    select p_id, e.key, e.value::date from jsonb_each_text(p_books) e join public.book_keys k on k.book = e.key
    on conflict (user_id, book) do update set until = excluded.until;
  return jsonb_build_object('ok', true);
end $$;

-- کتێب ژ وی دهێنە ستاندن؛ هەژمار و پێشکەفتنا وی دمینن
create or replace function public.admin_buyer_remove(p_id uuid) returns jsonb
language plpgsql security definer set search_path = '' as $$
begin
  if not public.is_admin() then return jsonb_build_object('error', 'admin'); end if;
  delete from public.book_buyers where user_id = p_id;
  return jsonb_build_object('ok', found);
end $$;

-- تنێ بۆ فەنکشنا سێرڤەری (book-account)
create or replace function public.book_buyer_find(p_email text) returns jsonb
language sql stable security definer set search_path = '' as $$
  select jsonb_build_object(
    'id', (select u.id from auth.users u where lower(u.email) = lower(trim(p_email)) limit 1),
    'made', coalesce((select u.raw_app_meta_data ->> 'asp_book' = 'true' from auth.users u where lower(u.email) = lower(trim(p_email)) limit 1), false),
    'admin', exists (select 1 from public.admins a where lower(a.email) = lower(trim(p_email))))
$$;
create or replace function public.book_buyer_add(p_id uuid, p_email text, p_name text, p_made boolean) returns void
language sql security definer set search_path = '' as $$
  insert into public.book_buyers (user_id, email, name, made) values (p_id, lower(trim(p_email)), left(coalesce(trim(p_name), ''), 80), p_made)
  on conflict (user_id) do update set email = excluded.email, name = excluded.name
$$;
create or replace function public.book_buyer_made(p_id uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.book_buyers b join auth.users u on u.id = b.user_id
    where b.user_id = p_id and b.made and not exists (select 1 from public.admins a where lower(a.email) = lower(u.email)))
$$;

-- ڤەکرنا ئێکێ یا Super: کڕیارێن کتێبان نابنە Super (ئەو هەژمارێن بۆ کتێبێ هاتینە چێکرن)
create or replace function public.pro_keep_existing() returns jsonb
language plpgsql security definer set search_path = '' as $$
declare n int;
begin
  if not public.is_admin() then return jsonb_build_object('error', 'admin'); end if;
  insert into public.pro_members (learner_id, until, note)
  select l.id, date '2099-12-31', 'early' from public.learners l
  where not exists (select 1 from public.book_buyers b where b.user_id = l.id and b.made)
  on conflict (learner_id) do nothing;
  get diagnostics n = row_count;
  return jsonb_build_object('ok', true, 'n', n);
end $$;

revoke all on function public.my_books(), public.can_book(text), public.admin_buyers(), public.admin_buyer_set(uuid, text, jsonb), public.admin_buyer_remove(uuid),
  public.book_buyer_find(text), public.book_buyer_add(uuid, text, text, boolean), public.book_buyer_made(uuid) from public, anon, authenticated;
grant execute on function public.my_books(), public.admin_buyers(), public.admin_buyer_set(uuid, text, jsonb), public.admin_buyer_remove(uuid) to authenticated;
grant execute on function public.book_buyer_find(text), public.book_buyer_add(uuid, text, text, boolean), public.book_buyer_made(uuid) to service_role;
