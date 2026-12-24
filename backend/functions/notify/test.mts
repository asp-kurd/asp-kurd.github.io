// node --experimental-strip-types backend/functions/notify/test.mts
import assert from "node:assert/strict";
import { createDecipheriv, createECDH, generateKeyPairSync, hkdfSync, verify } from "node:crypto";
import { b64u, encrypt, unb64u, vapidHeader, vapidKeys } from "./webpush.ts";
import { plan, SLOTS } from "./plan.ts";

// 🔐 نهێنیکرن: وەکی مۆبایلەکێ ڤەکە
const ua = createECDH("prime256v1");
ua.generateKeys();
const auth = crypto.getRandomValues(new Uint8Array(16));
const msg = JSON.stringify({ title: "🔥 سلاڤ", body: "پیکۆ" });
const c = Buffer.from(await encrypt(msg, b64u(ua.getPublicKey()), b64u(auth)));
const salt = c.subarray(0, 16), pub = c.subarray(21, 21 + c[20]), ct = c.subarray(21 + c[20]);
const hk = (s: Uint8Array, k: Uint8Array, i: Uint8Array | string, n: number) => Buffer.from(hkdfSync("sha256", k, s, i, n));
const ikm = hk(auth, ua.computeSecret(pub), Buffer.concat([Buffer.from("WebPush: info\0"), ua.getPublicKey(), pub]), 32);
const d = createDecipheriv("aes-128-gcm", hk(salt, ikm, "Content-Encoding: aes128gcm\0", 16), hk(salt, ikm, "Content-Encoding: nonce\0", 12));
d.setAuthTag(ct.subarray(-16));
const pt = Buffer.concat([d.update(ct.subarray(0, -16)), d.final()]);
assert.equal(pt.subarray(0, -1).toString(), msg);
assert.equal(pt.at(-1), 2);

// VAPID ب هەمی شێوێن کلیلێ
const kp = generateKeyPairSync("ec", { namedCurve: "prime256v1" });
const jwk = kp.privateKey.export({ format: "jwk" });
const der = (type: "pkcs8" | "sec1", format: "pem" | "der") => kp.privateKey.export({ type, format } as any);
for (const f of [jwk.d!, der("pkcs8", "pem") as string, der("sec1", "pem") as string, (der("pkcs8", "der") as Buffer).toString("base64")]) {
  const k = await vapidKeys(f, b64u(Buffer.concat([Buffer.from([4]), unb64u(jwk.x!), unb64u(jwk.y!)])));
  assert.equal(k.pub, b64u(Buffer.concat([Buffer.from([4]), unb64u(jwk.x!), unb64u(jwk.y!)])));
  const t = (await vapidHeader("https://web.push.apple.com/abc", k, "https://asp-poya.com")).match(/t=([^,]+)/)![1].split(".");
  assert.ok(verify("sha256", Buffer.from(t[0] + "." + t[1]), { key: kp.publicKey, dsaEncoding: "ieee-p1363" }, Buffer.from(t[2], "base64url")));
  assert.equal(JSON.parse(Buffer.from(t[1], "base64url").toString()).aud, "https://web.push.apple.com");
}

// 🧠 بڕیار
const at = (day: string, h: number, m = 0) => new Date(Date.parse(`${day}T00:00:00Z`) + (h * 60 + m - 180) * 6e4);
const D = "2026-12-24", none = new Set<string>();
const l = (last: string | null, streak = 5) => ({ id: "x", name: "Test", native_lang: "ku", streak, last_study_date: last, created_at: "2026-10-01T00:00:00Z" });
assert.equal(plan(l(D), at(D, 23, 5), 0, none), null, "ئەڤرۆ خواندییە");
assert.equal(plan(l("2026-12-23"), at(D, 12), 0, none), null, "نیڤرۆ چ نینە");
for (const s of SLOTS) {
  const p = plan(l("2026-12-23"), at(D, 0, s + 3), 0, none)!;
  assert.equal(p.kind, "streak");
  assert.equal(plan(l("2026-12-23"), at(D, 0, s + 8), 0, new Set(["streak|" + p.slot])), null, "دو جاران نە");
}
assert.match(plan(l("2026-12-23"), at(D, 21, 32), 0, none)!.title, /2 دەمژمێر/);
assert.equal(plan(l("2026-11-10"), at(D, 23, 5), 0, none), null, "یێ ژمێژە چووی: چ «ئاگر» نینە");
assert.equal(plan(l("2026-11-10"), at(D, 18), 0, none)!.slot, "2026-11-10#30");
assert.equal(plan(l("2026-11-10"), at(D, 18), 0, new Set(["back|2026-11-10#30"])), null);
assert.equal(plan(l("2026-12-22"), at(D, 19, 5), 1, none)!.kind, "streak", "ب قەشایێ هێشتا یێ زیندییە");
assert.equal(plan(l("2026-12-22"), at(D, 18), 0, none)!.slot, "2026-12-22#2");
assert.equal(plan(l("2026-08-01"), at(D, 18), 0, none), null, "پشتی ٩٧ ڕۆژان بێدەنگ");
assert.match(plan(l(null, 0), at("2026-10-04", 18), 0, none)!.body, /ئێکێ/);

// ل درێژیا ١٢٠ ڕۆژان: هەر قۆناغەک ئێک جار، چ ڕۆژەکێ پتر ژ ئێکێ
const sent = new Set<string>();
let n = 0;
for (let i = 1; i < 120; i++) {
  const day = new Date(Date.parse("2026-12-01T00:00:00Z") + i * 864e5).toISOString().slice(0, 10);
  let k = 0;
  for (let m = 0; m < 1440; m += 5) {
    const p = plan(l("2026-12-01", 0), at(day, 0, m), 0, sent);
    if (p) { sent.add(`${p.kind}|${p.slot}`); k++; n++; }
  }
  assert.ok(k <= 1);
}
assert.equal(n, 11);
console.log("ok", n);
