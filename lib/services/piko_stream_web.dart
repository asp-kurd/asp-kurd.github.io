import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:ui_web' as ui_web;

import 'package:web/web.dart' as web;

/// 🎞️ لڤینەکا پیکۆی: H.264 ب WebCodecs وێنە ب وێنە دهێتە ڤەکرن (٤٨ وێنە د چرکێ دا).
/// - بێ <video>: iPhone د «Low Power Mode» دا ڤیدیۆیان ڕادوەستینیت؛ ئەڤە نە.
/// - تنێ چەند وێنەیەک پێشوەخت دهێنە ئامادەکرن ➔ مۆبایل گران نابیت.
/// فایل (PK1): 'PK1\0' · u16 ژمارە، پانی، بلندی، fps · u32 قەبارێ هەر وێنەیەکێ · H.264 (Annex B)
class PikoStream {
  static bool? _ok;
  static bool get supported => _ok ??= globalContext.has('VideoDecoder') && globalContext.has('EncodedVideoChunk');

  static const _ahead = 7; // وێنەیێن ئامادە
  static const _fly = 14; // هەمی یێن د ڕێ دا (بەری کو یێ ئێکێ بهێت)

  final Uint8List _d;
  late final int count, _w, _h, _fps;
  late final List<int> _off;
  web.VideoDecoder? _dec;
  final Map<int, ui.Image> _img = {};
  int _fed = 0, _out = 0, _shown = 0, last = -1;
  bool failed = false, _dead = false, _flushed = false;

  PikoStream(this._d) {
    final b = ByteData.sublistView(_d);
    count = b.getUint16(4, Endian.little);
    _w = b.getUint16(6, Endian.little);
    _h = b.getUint16(8, Endian.little);
    _fps = b.getUint16(10, Endian.little);
    var o = 12 + 4 * count;
    _off = [o];
    for (var i = 0; i < count; i++) {
      o += b.getUint32(12 + 4 * i, Endian.little);
      _off.add(o);
    }
    try {
      final d = web.VideoDecoder(web.VideoDecoderInit(
        output: ((web.VideoFrame f) => _onFrame(f)).toJS,
        error: ((JSAny e) => _fail(e)).toJS,
      ));
      d.configure(web.VideoDecoderConfig(
        codec: 'avc1.640020',
        codedWidth: _w * 2,
        codedHeight: _h,
        optimizeForLatency: true,
      ));
      _dec = d;
      _feed();
    } catch (e) {
      _fail(e);
    }
  }

  void _fail(Object? e) {
    if (_dead) return;
    failed = true;
    _ok = false; // جارا دی ئێکسەر وێنەیێ ڕاوەستیای
    // ignore: avoid_print
    print('piko: $e');
  }

  bool get ready => _img.isNotEmpty || last >= 0;

  void _feed() {
    final d = _dec;
    if (d == null || failed || _dead) return;
    try {
      while (_fed < count && _fed - _out < _fly && _fed - _shown < _ahead + _fly) {
        if (_out - _shown > _ahead) break;
        final i = _fed++;
        d.decode(web.EncodedVideoChunk(web.EncodedVideoChunkInit(
          type: i == 0 ? 'key' : 'delta',
          timestamp: i * 1000000 ~/ _fps,
          duration: 1000000 ~/ _fps,
          data: Uint8List.sublistView(_d, _off[i], _off[i + 1]).toJS,
        )));
      }
      if (_fed >= count && !_flushed) {
        _flushed = true;
        d.flush().toDart.then((_) {}, onError: (_) {});
      }
    } catch (e) {
      _fail(e);
    }
  }

  Future<void> _onFrame(web.VideoFrame f) async {
    final k = _out++;
    if (_dead) {
      f.close();
      return;
    }
    try {
      JSAny bmp;
      try {
        bmp = await web.window.createImageBitmap(f).toDart;
      } catch (_) {
        // براوزەرێن کو ئێکسەر نەشێن: ب ڕێکا canvas
        final c = web.OffscreenCanvas(_w * 2, _h);
        (c.getContext('2d') as web.OffscreenCanvasRenderingContext2D).drawImage(f, 0, 0);
        bmp = c.transferToImageBitmap();
      }
      f.close();
      final im = await ui_web.createImageFromImageBitmap(bmp);
      if (_dead) {
        im.dispose();
        return;
      }
      _img[k] = im;
      if (k > last) last = k;
      _feed();
    } catch (e) {
      try {
        f.close();
      } catch (_) {}
      _fail(e);
    }
  }

  /// وێنەیێ [k] (یان نێزیکترین یێ بەردەست بەری وێ)؛ یێن کەڤنتر دهێنە ژێبرن
  ui.Image? at(int k) {
    int? best;
    for (final i in _img.keys) {
      if (i <= k && (best == null || i > best)) best = i;
    }
    if (best == null) return _img.isEmpty ? null : _img[_img.keys.reduce((a, b) => a < b ? a : b)];
    _img.removeWhere((i, im) {
      if (i < best!) {
        im.dispose();
        return true;
      }
      return false;
    });
    if (best > _shown) {
      _shown = best;
    }
    _feed();
    return _img[best];
  }

  void dispose() {
    if (_dead) return;
    _dead = true;
    try {
      if (_dec?.state != 'closed') _dec?.close();
    } catch (_) {}
    _dec = null;
    // پشتی فرەیمێ نوکە (دا وێنەیەکێ ژێبری نەهێتە کێشان)
    Timer(const Duration(milliseconds: 80), () {
      for (final im in _img.values) {
        im.dispose();
      }
      _img.clear();
    });
  }
}
