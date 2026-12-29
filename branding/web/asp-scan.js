/* 📷 سکانەرێ QR یێ پەرتووکێ د ناڤ ئەپی دا (iPhone BarcodeDetector نینە ➔ jsQR، Apache-2.0: asp-jsqr.js).
   aspScan({title, hint, manual, photo, denied, wrong}) ➔ Promise: ژمارا وانێ "1".."40" · "manual" · "" (هاتە داخستن) */
(function () {
  var lib = null;
  function load() {
    return lib || (lib = new Promise(function (ok, no) {
      if (window.jsQR) return ok();
      var s = document.createElement('script');
      s.src = '/asp-jsqr.js'; s.onload = ok; s.onerror = function () { lib = null; no(); };
      document.head.appendChild(s);
    }));
  }
  function lesson(t) {
    var m = /[?&]b=([a-z]?(?:\d-)?)(\d{1,2}q?)(?:&|#|$)/i.exec(t || '');
    return m && /asp-poya\.com|localhost|127\.0\.0\.1/.test(t) && ((n) => (n >= 1 && n <= 41) || (n > 50 && n < 80))(parseInt(m[2], 10)) ? (m[1] + m[2]).toLowerCase() : null;
  }
  window.aspScanLesson = lesson;
  window.aspScan = function (L) {
    return new Promise(function (done) {
      var stream = null, live = true, busy = false, timer = 0;
      var root = document.createElement('div');
      root.id = 'asp-scan'; root.dir = 'rtl';
      root.innerHTML =
        '<style>@font-face{font-family:AspSc;src:url(/assets/assets/fonts/Shasenem.ttf)}' +
        '#asp-scan{position:fixed;inset:0;z-index:99999;background:#040c20;color:#fff;font:700 17px/1.7 AspSc,Roboto,sans-serif;display:flex;flex-direction:column;-webkit-user-select:none;user-select:none}' +
        '#asp-scan video{position:absolute;inset:0;width:100%;height:100%;object-fit:cover}' +
        '#asp-scan .sh{position:absolute;left:50%;top:46%;width:min(70vw,300px);height:min(70vw,300px);transform:translate(-50%,-50%);border-radius:28px;box-shadow:0 0 0 200vmax rgba(4,12,32,.62)}' +
        '#asp-scan .sh:before{content:"";position:absolute;inset:-3px;border-radius:30px;border:4px solid #ffc531}' +
        '#asp-scan .ln{position:absolute;left:8%;right:8%;height:3px;border-radius:3px;background:#ffc531;box-shadow:0 0 16px #ffc531;animation:aspln 2.2s ease-in-out infinite alternate}' +
        '@keyframes aspln{from{top:10%}to{top:88%}}' +
        '#asp-scan .top{position:relative;padding:calc(env(safe-area-inset-top) + 14px) 18px 0;display:flex;align-items:center;justify-content:space-between;font-size:20px}' +
        '#asp-scan .x{width:44px;height:44px;border:0;border-radius:50%;background:rgba(255,255,255,.16);color:#fff;font-size:22px;line-height:1}' +
        '#asp-scan .bot{position:relative;margin-top:auto;padding:0 20px calc(env(safe-area-inset-bottom) + 20px);text-align:center}' +
        '#asp-scan .msg{min-height:58px;padding:0 6px 10px}' +
        '#asp-scan .row{display:flex;gap:10px;max-width:460px;margin:0 auto}' +
        '#asp-scan .b{flex:1;border:0;border-radius:16px;padding:13px 8px;font:inherit;font-size:16px;background:rgba(255,255,255,.16);color:#fff;text-align:center}' +
        '#asp-scan .b.g{background:#ffc531;color:#2a1c00}</style>' +
        '<video playsinline muted autoplay></video><div class="sh"><div class="ln"></div></div>' +
        '<div class="top"><span class="t"></span><button class="x" aria-label="×">✕</button></div>' +
        '<div class="bot"><div class="msg"></div><div class="row"><label class="b p"><span></span><input type="file" accept="image/*" capture="environment" hidden></label><button class="b g m"></button></div></div>';
      function q(s) { return root.querySelector(s); }
      var v = q('video'), msg = q('.msg'), cv = document.createElement('canvas'), cx = cv.getContext('2d', { willReadFrequently: true });
      q('.t').textContent = L.title; msg.textContent = L.hint; q('.p span').textContent = L.photo; q('.m').textContent = L.manual;
      function end(r) {
        if (!live) return;
        live = false; clearTimeout(timer);
        if (stream) stream.getTracks().forEach(function (t) { t.stop(); });
        document.removeEventListener('visibilitychange', hid);
        root.remove(); done(r);
      }
      function hid() { if (document.hidden) end(''); }
      function read(src, w, h, max) {
        var k = Math.min(1, max / Math.max(w, h)); cv.width = Math.round(w * k); cv.height = Math.round(h * k);
        cx.drawImage(src, 0, 0, cv.width, cv.height);
        var d = cx.getImageData(0, 0, cv.width, cv.height), r = window.jsQR(d.data, d.width, d.height, { inversionAttempts: 'dontInvert' });
        return r && r.data;
      }
      function found(t) {
        var n = lesson(t);
        if (n) { if (navigator.vibrate) navigator.vibrate(60); end(n); return true; }
        msg.textContent = L.wrong; return false;
      }
      function tick() {
        if (!live) return;
        try { if (window.jsQR && v.readyState >= 2 && v.videoWidth) { var t = read(v, v.videoWidth, v.videoHeight, 720); if (t && found(t)) return; } } catch (e) {}
        timer = setTimeout(tick, 130);
      }
      q('.x').onclick = function () { end(''); };
      q('.m').onclick = function () { end('manual'); };
      q('input').onchange = function (e) {
        var f = e.target.files && e.target.files[0]; if (!f || busy) return; busy = true;
        var u = URL.createObjectURL(f), im = new Image();
        im.onload = function () { load().then(function () { var t = read(im, im.width, im.height, 1400) || read(im, im.width, im.height, 800); if (!t || !found(t)) msg.textContent = L.wrong; }).catch(function () {}).then(function () { busy = false; URL.revokeObjectURL(u); }); };
        im.onerror = function () { busy = false; }; im.src = u; e.target.value = '';
      };
      document.addEventListener('visibilitychange', hid);
      document.body.appendChild(root);
      load().catch(function () { msg.textContent = L.denied; });
      if (!navigator.mediaDevices || !navigator.mediaDevices.getUserMedia) { msg.textContent = L.denied; return; }
      navigator.mediaDevices.getUserMedia({ audio: false, video: { facingMode: { ideal: 'environment' }, width: { ideal: 1280 }, height: { ideal: 720 } } }).then(function (s) {
        if (!live) { s.getTracks().forEach(function (t) { t.stop(); }); return; }
        stream = s; v.srcObject = s; var p = v.play(); if (p) p.catch(function () {}); tick();
      }).catch(function () { if (live) msg.textContent = L.denied; });
    });
  };
})();
