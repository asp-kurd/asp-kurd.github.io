// 🛒 ASP book-account — تنێ ئەدمین: هەژمارا کڕیارێ کتێبێ چێدکەت (ئیمەیل + پاسوورد)
//  • {action:"add", email, password, name, books:{ "de-a1":"2099-12-31" }} ➔ {ok, id, existed}
//  • {action:"password", id, password} تنێ بۆ هەژمارێن ژ ئەدمینی هاتینە چێکرن
const BASE = Deno.env.get("SUPABASE_URL")!, KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, ANON = Deno.env.get("SUPABASE_ANON_KEY")!;
const CORS = { "Access-Control-Allow-Origin": "*", "Access-Control-Allow-Headers": "authorization, apikey, content-type, x-client-info", "Access-Control-Allow-Methods": "POST, OPTIONS" };
const out = (j: unknown, status = 200) => new Response(JSON.stringify(j), { status, headers: { ...CORS, "Content-Type": "application/json" } });

async function call(path: string, body: unknown, auth: string, apikey: string, method = "POST") {
  const r = await fetch(`${BASE}${path}`, { method, headers: { apikey, Authorization: auth, "Content-Type": "application/json" }, body: JSON.stringify(body) });
  const t = await r.text();
  let j = null;
  try { j = t ? JSON.parse(t) : null; } catch { /* نە JSON */ }
  return { ok: r.ok, status: r.status, j };
}
const svc = (path: string, body: unknown, method = "POST") => call(path, body, `Bearer ${KEY}`, KEY, method);

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: CORS });
  if (req.method !== "POST") return out({ error: "method" }, 405);
  try {
    const auth = req.headers.get("Authorization") ?? "";
    if (!auth.startsWith("Bearer ")) return out({ error: "admin" }, 401);
    // داتابەیس ب خۆ تۆکنێ پشتراست دکەت و دبێژیت ئەدمینە یان نە
    const adm = await call("/rest/v1/rpc/is_admin", {}, auth, ANON);
    if (!adm.ok || adm.j !== true) return out({ error: "admin" }, 403);

    const b = await req.json().catch(() => ({}));
    const pw = typeof b.password === "string" ? b.password : "";
    if (b.action === "password") {
      if (pw.length < 6 || pw.length > 72) return out({ error: "weak" });
      if (typeof b.id !== "string" || !/^[0-9a-f-]{36}$/i.test(b.id)) return out({ error: "bad" });
      const made = await svc("/rest/v1/rpc/book_buyer_made", { p_id: b.id });
      if (made.j !== true) return out({ error: "own" });
      const r = await svc(`/auth/v1/admin/users/${b.id}`, { password: pw }, "PUT");
      return r.ok ? out({ ok: true }) : out({ error: "auth", status: r.status });
    }
    if (b.action !== "add") return out({ error: "bad" });

    const email = String(b.email ?? "").trim().toLowerCase(), name = String(b.name ?? "").trim().slice(0, 80);
    if (email.length > 200 || !/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(email)) return out({ error: "email" });
    const f = await svc("/rest/v1/rpc/book_buyer_find", { p_email: email });
    if (!f.ok) return out({ error: "db" });
    if (f.j.admin) return out({ error: "isadmin" });
    let id: string | null = f.j.id, existed = true;
    if (!id) {
      if (pw.length < 6 || pw.length > 72) return out({ error: "weak" });
      const r = await svc("/auth/v1/admin/users", { email, password: pw, email_confirm: true, app_metadata: { asp_book: true } });
      if (!r.ok || !r.j?.id) return out({ error: r.status === 422 ? "email" : "auth", status: r.status });
      id = r.j.id as string;
      existed = false;
    }
    const a = await svc("/rest/v1/rpc/book_buyer_add", { p_id: id, p_email: email, p_name: name, p_made: !existed || f.j.made === true });
    if (!a.ok) return out({ error: "db" });
    const s = await call("/rest/v1/rpc/admin_buyer_set", { p_id: id, p_name: name, p_books: b.books ?? {} }, auth, ANON);
    if (!s.ok || !s.j?.ok) return out({ error: "db" });
    return out({ ok: true, id, existed });
  } catch (e) {
    console.log("book-account", String(e).slice(0, 200));
    return out({ error: "server" }, 500);
  }
});
