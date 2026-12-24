/* 📗 پەرتووکێن قفلکری: داگرتن ➔ ڤەکرن ب کلیلا سێرڤەری ➔ پاشەکەفتکرن */
(function () {
  var file = null;
  function hex(s) { var a = new Uint8Array(s.length / 2); for (var i = 0; i < a.length; i++) a[i] = parseInt(s.substr(i * 2, 2), 16); return a; }
  // on(٠..١٠٠) — 'ok' یان خەلەتی
  window.aspBookLoad = async function (url, key, name, on) {
    try {
      file = null;
      var r = await fetch(url, { cache: 'no-cache' });
      if (!r.ok) return 'net';
      var total = +r.headers.get('content-length') || 0, buf;
      if (r.body && r.body.getReader && total) {
        var rd = r.body.getReader(), parts = [], n = 0, last = -1;
        for (;;) { var x = await rd.read(); if (x.done) break; parts.push(x.value); n += x.value.length; var p = Math.min(99, Math.round(n * 100 / total)); if (p !== last) { last = p; on(p); } }
        buf = new Uint8Array(await new Blob(parts).arrayBuffer());
      } else buf = new Uint8Array(await r.arrayBuffer());
      // ASPB1 + iv(12) + AES-256-GCM
      if (String.fromCharCode.apply(null, buf.subarray(0, 5)) !== 'ASPB1') return 'bad';
      var k = await crypto.subtle.importKey('raw', hex(key), 'AES-GCM', false, ['decrypt']);
      var pdf = await crypto.subtle.decrypt({ name: 'AES-GCM', iv: buf.subarray(5, 17) }, k, buf.subarray(17));
      file = new File([pdf], name, { type: 'application/pdf' });
      on(100);
      return 'ok';
    } catch (e) { return e && e.name === 'OperationError' ? 'bad' : 'net'; }
  };
  // دڤێت ئێکسەر د کلیکێ دا بهێتە گازیکرن (iPhone)
  window.aspBookSave = function () {
    if (!file) return false;
    var ios = /iPad|iPhone|iPod/.test(navigator.userAgent) || (navigator.platform === 'MacIntel' && navigator.maxTouchPoints > 1);
    if (ios && navigator.canShare && navigator.canShare({ files: [file] })) { navigator.share({ files: [file] }).catch(function () {}); return true; }
    var u = URL.createObjectURL(file), a = document.createElement('a');
    a.href = u; a.download = file.name; document.body.appendChild(a); a.click(); a.remove();
    setTimeout(function () { URL.revokeObjectURL(u); }, 60000);
    return true;
  };
})();
