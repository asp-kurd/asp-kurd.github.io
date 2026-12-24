-- 📬 ئاگەهداریێن زوو: نامە ئێکسەر، بیرئینان هەر ٥ خولەکان (بێ ل هیڤیبوونا GitHub)
-- ژ خشتەیێن هەیی چ ناهێتە گوهۆڕین؛ تنێ یێن نوو. ڤەگەڕاندن ل بنی.
-- پێش ڤێ: function ـا «notify» (backend/functions/notify، verify_jwt = false) دڤێت هاتبیتە دانان.
create extension if not exists pg_net;
create extension if not exists pg_cron;

create table if not exists public.push_log (
  learner_id uuid not null references public.learners(id) on delete cascade,
  kind text not null,
  slot text not null,
  at timestamptz not null default now(),
  primary key (learner_id, kind, slot)
);
alter table public.push_log enable row level security; -- بێ policy: تنێ سێرڤەر

insert into public.app_secrets(key, value)
values ('notify_key', encode(extensions.gen_random_bytes(24), 'hex'))
on conflict (key) do nothing;

create or replace function public.asp_notify(body jsonb) returns void
language plpgsql security definer set search_path = '' as $$
begin
  perform net.http_post(
    url := 'https://pecnuohpxraoxvfjsngm.supabase.co/functions/v1/notify',
    headers := jsonb_build_object('Content-Type', 'application/json',
      'x-notify-key', (select value from public.app_secrets where key = 'notify_key')),
    body := body,
    timeout_milliseconds := 20000);
exception when others then
  null; -- ئەگەر هنارتن نەشیا، نامە هەر دهێتە پاراستن
end $$;
revoke all on function public.asp_notify(jsonb) from public, anon, authenticated;

create or replace function public.asp_message_push() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.pushed_at is null then
    perform public.asp_notify(jsonb_build_object('type', 'message', 'id', new.id));
  end if;
  return new;
end $$;
revoke all on function public.asp_message_push() from public, anon, authenticated;
drop trigger if exists asp_message_push on public.messages;
create trigger asp_message_push after insert on public.messages
  for each row execute function public.asp_message_push();

select cron.schedule('asp-notify', '*/5 * * * *', $$select public.asp_notify('{"type":"cron"}'::jsonb)$$);

-- ↩️ ڤەگەڕاندن:
-- select cron.unschedule('asp-notify');
-- drop trigger asp_message_push on public.messages;
-- drop function public.asp_message_push(); drop function public.asp_notify(jsonb); drop table public.push_log;
