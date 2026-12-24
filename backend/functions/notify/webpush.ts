// 🔐 Web Push (RFC 8291 + VAPID) ب WebCrypto — بێ چ کتێبخانەیێن دەرەکی
const te = new TextEncoder();
export const b64u = (b: ArrayBuffer | Uint8Array) => {
  let s = "";
  for (const x of new Uint8Array(b as ArrayBuffer)) s += String.fromCharCode(x);
  return btoa(s).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
};
export const unb64u = (s: string) => {
  const t = atob(s.trim().replace(/-/g, "+").replace(/_/g, "/"));
  const o = new Uint8Array(t.length);
  for (let i = 0; i < t.length; i++) o[i] = t.charCodeAt(i);
  return o;
};
const cat = (...a: Uint8Array[]) => {
  const o = new Uint8Array(a.reduce((n, x) => n + x.length, 0));
  let i = 0;
  for (const x of a) { o.set(x, i); i += x.length; }
  return o;
};
async function hkdf(salt: Uint8Array, ikm: Uint8Array, info: Uint8Array, n: number) {
  const k = await crypto.subtle.importKey("raw", ikm as any, "HKDF", false, ["deriveBits"]);
  return new Uint8Array(await crypto.subtle.deriveBits({ name: "HKDF", hash: "SHA-256", salt, info } as any, k, n * 8));
}
const EC = { name: "ECDH", namedCurve: "P-256" };

export async function encrypt(payload: string, p256dh: string, auth: string) {
  const ua = unb64u(p256dh), secret = unb64u(auth), salt = crypto.getRandomValues(new Uint8Array(16));
  const me = await crypto.subtle.generateKey(EC, true, ["deriveBits"]) as CryptoKeyPair;
  const pub = new Uint8Array(await crypto.subtle.exportKey("raw", me.publicKey));
  const uaKey = await crypto.subtle.importKey("raw", ua as any, EC, false, []);
  const shared = new Uint8Array(await crypto.subtle.deriveBits({ name: "ECDH", public: uaKey } as any, me.privateKey, 256));
  const ikm = await hkdf(secret, shared, cat(te.encode("WebPush: info\0"), ua, pub), 32);
  const cek = await hkdf(salt, ikm, te.encode("Content-Encoding: aes128gcm\0"), 16);
  const nonce = await hkdf(salt, ikm, te.encode("Content-Encoding: nonce\0"), 12);
  const key = await crypto.subtle.importKey("raw", cek as any, "AES-GCM", false, ["encrypt"]);
  const data = cat(te.encode(payload), new Uint8Array([2]));
  const body = new Uint8Array(await crypto.subtle.encrypt({ name: "AES-GCM", iv: nonce } as any, key, data as any));
  return cat(salt, new Uint8Array([0, 0, 16, 0, pub.length]), pub, body);
}

/** کلیلا VAPID: ٣٢ بایت (base64url) یان PKCS8/SEC1 (PEM / DER ـا base64) */
export async function vapidKeys(priv: string) {
  let raw: Uint8Array = unb64u(priv.replace(/-----[^-]+-----/g, "").replace(/\s+/g, ""));
  if (raw.length !== 32) { // DER: … 02 01 01 04 20 <٣٢ بایت>
    let at = -1;
    for (let i = 0; i + 37 <= raw.length; i++) {
      if (raw[i] === 2 && raw[i + 1] === 1 && raw[i + 2] === 1 && raw[i + 3] === 4 && raw[i + 4] === 32) { at = i + 5; break; }
    }
    if (at < 0) throw new Error("vapid key format");
    raw = raw.slice(at, at + 32);
  }
  // PKCS8 یا بێ خالا گشتی: WebCrypto خالێ ب خۆ دروست دکەت
  const head = new Uint8Array([0x30, 0x41, 2, 1, 0, 0x30, 0x13, 6, 7, 0x2a, 0x86, 0x48, 0xce, 0x3d, 2, 1, 6, 8, 0x2a, 0x86, 0x48, 0xce, 0x3d, 3, 1, 7, 4, 0x27, 0x30, 0x25, 2, 1, 1, 4, 0x20]);
  const key = await crypto.subtle.importKey("pkcs8", cat(head, raw) as any, { name: "ECDSA", namedCurve: "P-256" }, true, ["sign"]);
  const j = await crypto.subtle.exportKey("jwk", key);
  return { key, pub: b64u(cat(new Uint8Array([4]), unb64u(j.x!), unb64u(j.y!))) };
}

export async function vapidHeader(endpoint: string, k: { key: CryptoKey; pub: string }, contact: string, now = Date.now()) {
  const j = (o: unknown) => b64u(te.encode(JSON.stringify(o)));
  const t = j({ typ: "JWT", alg: "ES256" }) + "." + j({ aud: new URL(endpoint).origin, exp: Math.floor(now / 1000) + 12 * 3600, sub: contact });
  const s = await crypto.subtle.sign({ name: "ECDSA", hash: "SHA-256" }, k.key, te.encode(t));
  return `vapid t=${t}.${b64u(s)}, k=${k.pub}`;
}

export interface Sub { endpoint: string; keys: { p256dh: string; auth: string } }
/** 201 = گەهشت؛ 404/410 = ئەو تۆمارکرن نەمایە */
export async function send(to: Sub, payload: unknown, k: { key: CryptoKey; pub: string }, o: { ttl: number; topic?: string; contact: string }) {
  const body = await encrypt(JSON.stringify(payload), to.keys.p256dh, to.keys.auth);
  const r = await fetch(to.endpoint, {
    method: "POST",
    body: body as any,
    headers: {
      Authorization: await vapidHeader(to.endpoint, k, o.contact),
      "Content-Encoding": "aes128gcm",
      "Content-Type": "application/octet-stream",
      TTL: String(Math.max(60, Math.floor(o.ttl))),
      Urgency: "high",
      ...(o.topic ? { Topic: o.topic } : {}),
    },
  });
  await r.body?.cancel();
  return r.status;
}
