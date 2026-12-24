// 🧠 کی، کەنگی، چ نامە؟ — بڕیار ب تنێ (بێ تۆڕ) دا بهێتە تاقیکرن
export interface Learner {
  id: string;
  name?: string | null;
  native_lang?: string | null;
  streak?: number | null;
  last_study_date?: string | null;
  created_at?: string | null;
}
export interface Note { kind: "streak" | "back"; slot: string; title: string; body: string; ttl: number; icon: string }

export const TZ = 3; // دهۆک: UTC+3، بێ گوهۆڕینا هاڤین/زڤستانێ
/** 🔥 ٣ جار ل ئێڤاری (خولەک ژ نیڤا شەڤێ): 19:00 · 21:30 · 23:00 */
export const SLOTS = [19 * 60, 21 * 60 + 30, 23 * 60];
const LATE = 80; // ئەگەر سێرڤەر گیرۆ بوو، هێشتا هەتا ٨٠ خولەکان
/** 🦜 ڕۆژێن نەهاتنێ کو تێدا جارەکێ گازی دکەین */
export const STAGES = [2, 3, 5, 7, 10, 14, 21, 30, 45, 60, 90];
const BACK_FROM = 17 * 60, BACK_TO = 20 * 60 + 30;

export function local(now: Date) {
  const d = new Date(now.getTime() + TZ * 3600e3);
  return { day: d.toISOString().slice(0, 10), min: d.getUTCHours() * 60 + d.getUTCMinutes() };
}
const days = (a: string, b: string) => Math.round((Date.parse(b + "T00:00:00Z") - Date.parse(a.slice(0, 10) + "T00:00:00Z")) / 864e5);
const say = (l: Learner, ku: string, de: string, en: string) => l.native_lang === "de" ? de : l.native_lang === "en" ? en : ku;

/** نامەیا نوکە بۆ ڤی فێرخوازی، یان null. freezes = قەشا وی؛ sent = "kind|slot" یێن کو هاتینە هنارتن */
export function plan(l: Learner, now: Date, freezes: number, sent: Set<string>): Note | null {
  const { day, min } = local(now);
  const n = (l.name ?? "").trim(), hi = n ? n + "، " : "", hx = n ? n + ", " : "";
  const last = l.last_study_date, gap = last ? days(last, day) : -1, st = l.streak ?? 0;
  if (gap === 0) return null; // ئەڤرۆ خواندییە 👏

  // 🔥 ئاگر هێشتا یێ زیندییە؟ دوهی خواندبیت، یان قەشا وی هەمی ڕۆژان دگریت
  if (last && st >= 1 && gap >= 1 && gap - 1 <= freezes) {
    let k = -1;
    SLOTS.forEach((s, i) => { if (min >= s && min < s + LATE) k = i; });
    if (k < 0) return null;
    const slot = `${day}#${k}`;
    if (sent.has("streak|" + slot)) return null;
    const left = Math.max(1, Math.floor((1440 - min) / 60 + 0.25));
    const title = [
      say(l, `🔥 ${hi}ئاگرێ تە ل هیڤیا تەیە!`, `🔥 ${hx}dein Feuer wartet!`, `🔥 ${hx}your fire is waiting!`),
      say(l, `⏰ ${hi}تنێ ${left} دەمژمێر ماینە!`, `⏰ ${hx}nur noch ${left} Stunden!`, `⏰ ${hx}only ${left} hours left!`),
      say(l, `🚨 ${hi}دەرفەتا دویماهیێ!`, `🚨 ${hx}letzte Chance!`, `🚨 ${hx}last chance!`),
    ][k];
    const ice = freezes > 0;
    const body = [
      say(l, `تە ${st} ڕۆژ ل دویڤ ئێک خواندییە. وانەیەکا ٥ خولەکان بەسە.`, `${st} Tage in Folge! 5 Minuten genügen.`, `${st} days in a row! 5 minutes is enough.`),
      say(l, `پیکۆ ل هیڤیا تەیە 🦜 وەرە ئێک وانە بخوینە دا ئاگرێ تە یێ ${st} ڕۆژان بمینیت.`, `Piko wartet 🦜 Eine Lektion rettet dein ${st}-Tage-Feuer.`, `Piko is waiting 🦜 One lesson saves your ${st}-day fire.`),
      say(l,
        `ل دەمژمێر ١٢ێ شەڤێ ${ice ? "دێ قەشایەکا تە 🧊 هێتە ب کارئینان" : `ئاگرێ تە یێ ${st} ڕۆژان دێ ڤەمریت`}. وانەیەکا کورت، نوکە!`,
        `Um Mitternacht ${ice ? "wird ein Eis 🧊 verbraucht" : `erlischt dein ${st}-Tage-Feuer`}. Eine kurze Lektion, jetzt!`,
        `At midnight ${ice ? "a freeze 🧊 will be used" : `your ${st}-day fire goes out`}. One short lesson, now!`),
    ][k];
    return { kind: "streak", slot, title, body, ttl: (1440 - min) * 60, icon: k === 2 ? "sad" : "fire" };
  }

  // 🦜 ژمێژە نەهاتییە
  if (min < BACK_FROM || min >= BACK_TO) return null;
  const from = last ?? l.created_at?.slice(0, 10);
  if (!from) return null;
  const away = days(from, day);
  let s = 0;
  for (const x of STAGES) if (away >= x) s = x;
  if (!s || away > 97) return null;
  const slot = `${from}#${s}`;
  if (sent.has("back|" + slot)) return null;
  const title = say(l, `🦜 ${hi}پیکۆ بیریا تە دکەت!`, `🦜 ${hx}Piko vermisst dich!`, `🦜 ${hx}Piko misses you!`);
  let body: string;
  if (!last) {
    body = say(l, "هێشتا تە وانەیا ئێکێ نەخواندییە. وەرە، پێنج خولەک بەسن!", "Deine erste Lektion wartet. 5 Minuten genügen!", "Your first lesson is waiting. 5 minutes is enough!");
  } else if (s <= 3) {
    body = say(l, `${s === 2 ? "دو" : "سێ"} ڕۆژە تە نەخواندییە. ئەڤرۆ ٥ خولەک بەسن دا دیسا دەستپێبکەی.`, `${s} Tage Pause. 5 Minuten bringen dich zurück.`, `${s} days off. 5 minutes gets you back.`);
  } else if (s <= 7) {
    body = say(l, "پەیڤێن کو تو فێر بووی ل هیڤیا تە نە. وەرە دا ژ بیر نەکەی 💪", "Deine Wörter warten. Wiederhole sie, bevor du sie vergisst 💪", "Your words are waiting. Review them before they fade 💪");
  } else if (s <= 21) {
    body = say(l, "تو گەلەک باش دچووی! وانەیا تە ل وی جهی مایە یێ تە هێلای 📖", "Du warst so gut! Deine Lektion ist noch da 📖", "You were doing so well! Your lesson is right where you left it 📖");
  } else {
    body = say(l, "دەرگەهێ ASP هەردەم یێ ڤەکریە. ئێک وانەیا کورت، و تو یێ زڤڕی 🌱", "Die Tür ist immer offen. Eine kurze Lektion, und du bist zurück 🌱", "The door is always open. One short lesson and you're back 🌱");
  }
  return { kind: "back", slot, title, body, ttl: 10 * 3600, icon: s >= 14 ? "sad" : "wave" };
}
