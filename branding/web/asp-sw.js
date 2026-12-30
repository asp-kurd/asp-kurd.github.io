// ASP — 📶 کار کرن بێ ئینتەرنێت و ب ئینتەرنێتا لاواز
// - دەنگ، وێنە، فۆنت و CanvasKit: ئێک جار ژ ئینتەرنێتێ ➔ پاشی ژ سەر مۆبایلێ (بێ بارکرنەکا دی)
// - پەڕ، کۆد و JSON: ⚡ ئێکسەر ژ سەر مۆبایلێ (ئەپ بێ ل هیڤیبوونێ ڤەدبیت). ل پشتێ build_id.txt دهێتە پشکنین:
//   وەشانەکا نوو هەبیت ➔ یا کەڤن دهێتە ژێبرن؛ updater ئێکسەر یا نوو بار دکەت (و ئەگەر نەشیا: جارا بهێت)
// - Supabase و مالپەڕێن دی: دەست لێ نادەین
const V = 'asp-v1';
// دەنگ: ئێک جار دهێنە داگرتن و ل سەر مۆبایلێ دمینن. ناڤێ کاشی چ جاران ناهێتە گوهۆڕین (ئەگەر نە هەمی دەنگ دووبارە بار دبن).
// دەمێ دەنگێ فۆلدەرەکێ (de، en_m، …) دهێتە گوهۆڕین، .version ـا وی دهێتە گوهۆڕین ➔ بتنێ ئەو فۆلدەر دهێتە ژێبرن (freshVoices).
const MEDIA = 'asp-media-92db5e95';
const VOICES = {}; // post_build_web.py تژی دکەت: {"de":"5-st3", …}
const VOICES_0 = '5-st3'; // وەشانا وان دەنگێن کو بەری ڤێ گوهۆڕینێ ل سەر مۆبایلان بوون
const VOICES_KEY = '/__voices';
const PICS = 'asp-pics-v1'; // وێنە (دبیت بهێنە گوهۆڕین ➔ ل پشتێ نوو دبن)
const SHELL = 'asp-shell-v2'; // index.html, main.dart.js, JSON …
const META = 'asp-meta-v1'; // ناسناما وەشانێ
const MAX_MEDIA = 14000; // ~١٩٠ MB: دەنگ ل سەر مۆبایلێ دمینن، دا سێرڤەر سڤک بیت

self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', (e) => {
  e.waitUntil((async () => {
    const keep = [MEDIA, PICS, SHELL, META];
    for (const k of await caches.keys()) if (!keep.includes(k)) await caches.delete(k);
    await freshVoices().catch(() => {});
    await self.clients.claim();
  })());
});

// 🔊 بتنێ دەنگێن فۆلدەرێن گوهۆڕی ژێببە؛ یێن دی دمینن
async function freshVoices() {
  const names = Object.keys(VOICES);
  if (!names.length) return;
  const c = await caches.open(MEDIA);
  const saved = await c.match(VOICES_KEY);
  const old = saved ? await saved.json() : null;
  const was = (f) => (old ? old[f] : f === 'ku' ? '4-clean' : VOICES_0);
  const changed = names.filter((f) => was(f) && was(f) !== VOICES[f]);
  if (changed.length) {
    for (const k of await c.keys()) {
      const m = /\/assets\/tts\/([^/]+)\//.exec(new URL(k.url).pathname);
      if (m && changed.includes(m[1])) await c.delete(k);
    }
  }
  await c.put(VOICES_KEY, new Response(JSON.stringify(VOICES)));
}

function kind(url) {
  const p = url.pathname;
  // 👥 وێنەیێن کاراکتەرێن ئەدمینی (Supabase) — ب وەشان ➔ ئێک جار
  if (p.endsWith('/rest/v1/content') && url.search.includes('charimg_') && url.search.includes('neq.__v')) return 'media';
  if (url.origin !== self.location.origin) {
    // CanvasKit (Flutter) ژ gstatic
    if (url.hostname.endsWith('gstatic.com') && p.includes('canvaskit')) return 'media';
    if (url.hostname === 'fonts.gstatic.com') return 'media';
    return null;
  }
  if (p.endsWith('.pdf') || p.startsWith('/books/')) return null; // 📗 پەرتووک (١٠ MB) د کاشی دا جهێ دەنگان نەگریت
  if (p.endsWith('/build_id.txt')) return null; // هەردەم ژ ئینتەرنێتێ
  if (p.startsWith('/asp-sw.js') || p.startsWith('/push-sw.js') || p.includes('/push/')) return null;
  // فۆنتا ئایکۆنان و CanvasKit ـا ناڤخۆیی دگەل هەر وەشانەکێ دگوهۆڕن (هەمان ناڤ) ➔ هەردەم یا نوو
  if (p.includes('MaterialIcons') || p.includes('/canvaskit/')) return 'shell';
  if (p.includes('/assets/assets/tts/') || p.includes('/assets/assets/sfx/') || p.includes('/assets/assets/piko/') ||
      p.includes('/assets/fonts/') || p.includes('/assets/assets/fonts/') || p.includes('/assets/packages/')) return 'media';
  if (p.includes('/assets/assets/') && /\.(webp|png|jpg|jpeg|gif|svg)$/i.test(p)) return 'pics';
  return 'shell';
}

async function trim(cache) {
  const keys = (await cache.keys()).filter((k) => !k.url.endsWith(VOICES_KEY));
  if (keys.length > MAX_MEDIA) for (const k of keys.slice(0, keys.length - MAX_MEDIA + 300)) await cache.delete(k);
}

async function cacheFirst(req) {
  const c = await caches.open(MEDIA);
  const hit = await c.match(req);
  if (hit) return hit;
  const res = await fetch(req);
  if (res.ok || res.type === 'opaque') {
    c.put(req, res.clone()).then(() => (Math.random() < 0.05 ? trim(c) : null)).catch(() => {});
  }
  return res;
}

async function staleWhileRevalidate(req) {
  const c = await caches.open(PICS);
  const hit = await c.match(req);
  const net = fetch(req).then((res) => {
    if (res.ok) c.put(req, res.clone()).catch(() => {});
    return res;
  }).catch(() => hit);
  return hit || net;
}

// پەڕ ب ناڤێ خۆ دهێتە پاراستن (?f=… ?h=… گرنگ نینن)؛ ?v=… = داخوازا وەشانا نوو ➔ ئینتەرنێت
function shellKey(req, url) {
  return req.mode === 'navigate' ? url.origin + url.pathname : req;
}

async function shell(req, url) {
  const c = await caches.open(SHELL);
  const key = shellKey(req, url);
  const force = req.mode === 'navigate' && url.searchParams.has('v');
  const hit = await c.match(key);
  if (hit && !force) return hit;
  try {
    // no-cache: پشتڕاست ب کو یا نوویە (دا یا کەڤن ژ کاشێ وەبگەڕی نەهێتە پاراستن)
    const res = req.mode === 'navigate'
      ? await fetch(url.href, { cache: 'no-cache', credentials: 'same-origin' })
      : await fetch(req, { cache: 'no-cache' });
    if (res.ok && res.status === 200 && !res.redirected) c.put(key, res.clone()).catch(() => {});
    return res;
  } catch (e) {
    if (hit) return hit;
    const home = req.mode === 'navigate' ? await c.match(url.origin + '/') : null;
    if (home) return home;
    throw e;
  }
}

// 🔄 ل پشتێ: ئایا وەشانەکا نوو هەیە؟ ➔ کاشێ کەڤن ژێببە (دا جارا بهێت پشتڕاست یا نوو بهێت)
async function checkBuild() {
  try {
    const r = await fetch('/build_id.txt?sw=' + Date.now(), { cache: 'no-store' });
    if (!r.ok) return;
    const id = (await r.text()).trim();
    if (!id || id.length > 64) return;
    const c = await caches.open(META);
    const old = await c.match('/__build');
    const prev = old ? await old.text() : '';
    if (prev !== id) {
      if (prev) await caches.delete(SHELL);
      await c.put('/__build', new Response(id));
    }
  } catch (_) {}
}

self.addEventListener('fetch', (e) => {
  const req = e.request;
  if (req.method !== 'GET') return;
  let url;
  try { url = new URL(req.url); } catch (_) { return; }
  const k = kind(url);
  if (!k) return;
  if (k === 'media') e.respondWith(cacheFirst(req));
  else if (k === 'pics') e.respondWith(staleWhileRevalidate(req));
  else {
    e.respondWith(shell(req, url));
    if (req.mode === 'navigate') e.waitUntil(checkBuild());
  }
});
