// 📬 ASP notify — Supabase Edge Function
//  • {type:"message", id}   ژ trigger ـا خشتەیێ messages ➔ نامە د چەند چرکان دا دگەهیت
//  • {type:"cron"}          هەر ٥ خولەکان ➔ ئاگر (19:00، 21:30، 23:00) و «پیکۆ بیریا تە دکەت»
//  • {type:"cron",dry:true} تنێ دبێژیت کی دێ چ وەرگریت، بێ هنارتن
import { local, plan } from "./plan.ts";
import { send, type Sub, vapidKeys } from "./webpush.ts";

const BASE = Deno.env.get("SUPABASE_URL")!, KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
const H = { apikey: KEY, Authorization: `Bearer ${KEY}`, "Content-Type": "application/json" };
const CONTACT = "https://asp-poya.com"; // بۆ Apple/Google: خودانێ ئاگەهداریان
// کلیلا گشتی (هەمان یا lib/config.dart)
const PUB = "BKA7MxlgyAAeqpH2XfLsbFtw2qRCdqwJB0InMLm3i8o8Kcux8O55-G5N9dHO8x5GwZA0ewGzia18f8yqWd6yERo";
const COLS = "id,name,push_sub,native_lang,streak,last_study_date,created_at";

async function rest(path: string, init: RequestInit = {}) {
  const r = await fetch(`${BASE}/rest/v1/${path}`, { ...init, headers: { ...H, ...(init.headers ?? {}) } });
  const t = await r.text();
  if (!r.ok) throw new Error(`${path.split("?")[0]} ${r.status} ${t.slice(0, 200)}`);
  return t ? JSON.parse(t) : null;
}

type Row = { id: string; name: string | null; push_sub: Sub | null; native_lang: string | null; streak: number | null; last_study_date: string | null; created_at: string | null };
let vapid: Awaited<ReturnType<typeof vapidKeys>> | null = null;

async function push(l: Row, p: { title: string; body: string; tag: string; icon?: string }, ttl: number): Promise<boolean> {
  if (!l.push_sub?.endpoint) return false;
  const body = (p.body ?? "").replace(/⟦asp:[\s\S]*?⟧/g, "").trim() || "🎁 ASP"; // کارێن ئەدمینی دیار نابن
  const topic = p.tag.replace(/[^A-Za-z0-9_-]/g, "").slice(0, 32);
  for (let k = 0; k < 2; k++) {
    try {
      const s = await send(l.push_sub, { ...p, body: body.slice(0, 900) }, vapid!, { ttl, topic, contact: CONTACT });
      if (s >= 200 && s < 300) return true;
      if (s === 404 || s === 410) {
        await rest(`learners?id=eq.${l.id}`, { method: "PATCH", body: JSON.stringify({ push_sub: null }) });
        return false;
      }
      console.log("push status", s);
      if (s < 500 && s !== 429) return false;
    } catch (e) {
      console.log("push error", String(e).slice(0, 200));
    }
    await new Promise((r) => setTimeout(r, 700)); // جارەکا دی
  }
  return false;
}

async function pool<T>(xs: T[], n: number, f: (x: T) => Promise<unknown>) {
  let i = 0;
  await Promise.all(Array.from({ length: Math.min(n, xs.length) }, async () => { while (i < xs.length) await f(xs[i++]); }));
}

async function messages(only?: number) {
  // PATCH + return: هەر نامەیەک تنێ جارەکێ دهێتە گرتن. یێن کەڤنتر ژ ٣ ڕۆژان ناهێنە هنارتن
  const since = new Date(Date.now() - 3 * 864e5).toISOString();
  const f = only ? `id=eq.${only}` : `created_at=gte.${since}`;
  const ms = await rest(`messages?${f}&pushed_at=is.null`, {
    method: "PATCH", headers: { Prefer: "return=representation" }, body: JSON.stringify({ pushed_at: new Date().toISOString() }),
  }) ?? [];
  let n = 0;
  for (const m of ms) {
    let to: Row[], title = m.title ?? "ASP", tag = "msg" + m.id;
    if (m.from_learner) {
      // 💬 نامەیا فێرخوازی ➔ مۆبایلێن ئەدمینان
      const ad = (await rest("admins?select=email")).map((a: { email: string }) => a.email.toLowerCase());
      const all = await rest(`learners?select=${COLS},email&push_sub=not.is.null`);
      const who = await rest(`learners?id=eq.${m.learner_id}&select=name`);
      to = all.filter((l: { email?: string }) => ad.includes((l.email ?? "").toLowerCase()));
      title = `💬 ${who?.[0]?.name ?? ""}`;
    } else {
      to = await rest(`learners?select=${COLS}&push_sub=not.is.null${m.learner_id ? `&id=eq.${m.learner_id}` : ""}`);
      if (m.kind === "chat") { title = "🦜 بەرسڤا ئەدمینێ ASP"; tag = "chat"; }
    }
    await pool(to, 12, async (l) => { if (await push(l, { title, body: m.body, tag, icon: "wave" }, 3 * 86400)) n++; });
  }
  return { messages: ms.length, pushed: n };
}

async function reminders(dry: boolean) {
  const now = new Date();
  const ls: Row[] = await rest(`learners?select=${COLS}&push_sub=not.is.null`);
  const fz = new Map<string, number>(), sent = new Map<string, Set<string>>();
  for (const r of await rest("progress?select=user_id,fz:data->>freezes") ?? []) fz.set(r.user_id, Number(r.fz) || 0);
  const since = new Date(Date.now() - 120 * 864e5).toISOString();
  for (const r of await rest(`push_log?select=learner_id,kind,slot&at=gte.${since}`) ?? []) {
    if (!sent.has(r.learner_id)) sent.set(r.learner_id, new Set());
    sent.get(r.learner_id)!.add(`${r.kind}|${r.slot}`);
  }
  let n = 0;
  const list: unknown[] = [];
  await pool(ls, 12, async (l) => {
    const p = plan(l, now, fz.get(l.id) ?? 0, sent.get(l.id) ?? new Set());
    if (!p) return;
    if (dry) { list.push({ last: l.last_study_date, streak: l.streak, kind: p.kind, slot: p.slot }); return; }
    // primary key (learner, kind, slot): ئەگەر دو جاران پێکڤە کار بکەت، تنێ ئێک دهنێریت
    const r = await rest("push_log?on_conflict=learner_id,kind,slot", {
      method: "POST", headers: { Prefer: "resolution=ignore-duplicates,return=representation" },
      body: JSON.stringify({ learner_id: l.id, kind: p.kind, slot: p.slot }),
    });
    if (!r?.length) return;
    if (await push(l, { title: p.title, body: p.body, tag: p.kind, icon: p.icon }, p.ttl)) { n++; return; }
    // نەگەهشت ➔ تۆمارێ ژێببە دا پشتی ٥ خولەکان دیسا هەول بدەت
    const q = new URLSearchParams({ learner_id: `eq.${l.id}`, kind: `eq.${p.kind}`, slot: `eq.${p.slot}` });
    await rest(`push_log?${q}`, { method: "DELETE" });
  });
  return dry ? { day: local(now).day, would: list } : { reminders: n };
}

Deno.serve(async (req) => {
  try {
    const sec: { key: string; value: string }[] = await rest("app_secrets?key=in.(vapid_private,notify_key)&select=key,value");
    const get = (k: string) => sec.find((s) => s.key === k)?.value;
    if (!get("notify_key") || req.headers.get("x-notify-key") !== get("notify_key")) return new Response("no", { status: 401 });
    vapid ??= await vapidKeys(get("vapid_private")!, PUB);
    const q = await req.json().catch(() => ({}));
    if (q.type === "message") return Response.json(await messages(Number(q.id)));
    if (q.dry) return Response.json(await reminders(true));
    const out = { ...(await messages()), ...(await reminders(false)) };
    // 💓 دا GitHub بزانیت ئەڤە کار دکەت و دو جاران نەهنێریت
    await rest("app_secrets?on_conflict=key", {
      method: "POST", headers: { Prefer: "resolution=merge-duplicates" }, body: JSON.stringify({ key: "notify_beat", value: new Date().toISOString() }),
    });
    return Response.json(out);
  } catch (e) {
    console.error(String(e));
    return Response.json({ error: "failed" }, { status: 500 });
  }
});
