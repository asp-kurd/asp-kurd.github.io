import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'mascot.dart';

// 🎭 کاراکتەرێن زیندی: وێنە ل سەر تۆڕەکا نەرم (mesh) دهێنە کێشان و ب «سپرینگ»ان دلڤن —
// سەر دزڤڕیت و خوار دبیت، سینگ بێهنێ ددەت، پرچ ل دویف دهێت، دەڤ و چاڤ ب نەرمی دگوهۆڕن.

double _ss(double a, double b, double v) {
  final t = ((v - a) / (b - a)).clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

class _Spring {
  final double k, c;
  double x = 0, v = 0, t = 0;
  _Spring(this.k, this.c);
  void step(double dt) {
    for (var i = 0; i < 2; i++) {
      v += (k * (t - x) - c * v) * dt / 2;
      x += v * dt / 2;
    }
  }
}

/// جهێ ملی (ژ بلنداهیا وێنەی): سینگ و لەشێ تەمام
const _neck = <String, (double, double)>{
  'hawraz': (.71, .37), 'shaho': (.63, .33), 'poya': (.68, .21), 'abusafin': (.69, .37), 'safin': (.72, .46), //
  'nazdar': (.57, .30), 'hani': (.72, .34), 'banu': (.61, .31), 'shahyan': (.64, .32), 'warxaz': (.72, .59), //
  'hene': (.64, .35), 'dile': (.68, .39), 'avin': (.61, .31), 'hajya': (.68, .37),
};

class LiveRig extends ChangeNotifier {
  final bool full;
  final double nk, hy, rx, ry;
  final Random _r = Random();
  LiveRig(String id, {this.full = false})
      : nk = full ? (_neck[id]?.$2 ?? .35) : (_neck[id]?.$1 ?? .67),
        hy = full ? (_neck[id]?.$2 ?? .35) * .52 : (_neck[id]?.$1 ?? .67) - .24,
        rx = full ? (_neck[id]?.$2 ?? .35) * .5 : .33,
        ry = full ? (_neck[id]?.$2 ?? .35) * .6 : .36;

  final _yaw = _Spring(55, 11), _pitch = _Spring(60, 11), _tilt = _Spring(45, 9), _hair = _Spring(80, 5.5), _sq = _Spring(230, 13), _mouth = _Spring(500, 40);
  double _t = Random().nextDouble() * 9, _hop = 0, _hv = 0, _wait = 0, _next = 0, _blink = 1.2, _mt = 0, _loop = 0;
  double enter = 0;
  String pose = 'base', prev = 'base';
  double mix = 1;

  double get hop => _hop;
  double get mouth => _mouth.x.clamp(0.0, 1.0);
  double get blink => _blink < 0 && _mouth.x < .5 ? ((1 - (-_blink / .17 * 2 - 1).abs()) * 2.2).clamp(0.0, 1.0) : 0;

  /// بازدانەک (بەرسڤا دروست، دەست لێدان)
  void jump() {
    _sq.v -= 3.2;
    _wait = .09;
  }

  void nod() => _pitch.v += 7;

  void tick(double dt, {required String want, bool talking = false, bool listening = false, bool loop = false}) {
    dt = dt.clamp(0.0, 1 / 20);
    _t += dt;
    enter = min(1, enter + dt / .4);
    if (want != pose) {
      prev = pose;
      pose = want;
      mix = 0;
      if (want == 'happy' || want == 'happy_full') {
        jump();
      } else {
        _sq.v -= 1.6;
      }
      if (want == 'sad') {
        _pitch.v += 5;
        _yaw.v += 9;
      }
    }
    if (loop && pose.startsWith('happy')) {
      _loop += dt;
      if (_loop > 1.7) {
        _loop = 0;
        jump();
      }
    }
    _next -= dt;
    if (_next < 0) {
      _next = talking ? .5 + _r.nextDouble() * .6 : 1.3 + _r.nextDouble() * 1.9;
      _yaw.t = (_r.nextDouble() * 2 - 1) * (talking ? .75 : 1);
      _pitch.t = (_r.nextDouble() * 2 - 1) * .7;
      _tilt.t = _yaw.t * .022 + (_r.nextDouble() * 2 - 1) * .03;
    }
    if (pose == 'sad') {
      _pitch.t = max(_pitch.t, .5);
      _tilt.t = -.05;
    } else if (listening) {
      _tilt.t = .06;
    }
    if (talking) {
      _mt -= dt;
      if (_mt < 0) {
        _mt = .07 + _r.nextDouble() * .07;
        _mouth.t = const [1.0, .6, .15, .9, 0.0, .5, 1.0][_r.nextInt(7)];
        _pitch.t = (_mouth.t - .5) * .5;
      }
    } else {
      _mouth.t = 0;
    }
    for (final s in [_yaw, _pitch, _tilt, _mouth]) {
      s.step(dt);
    }
    _hair.t = -(_yaw.v * .12 + _tilt.v * 3);
    _hair.step(dt);
    if (_wait > 0) {
      _wait -= dt;
      if (_wait <= 0) _hv = 1.9;
    }
    if (_hv != 0 || _hop > 0) {
      _hv -= 7.5 * dt;
      _hop += _hv * dt;
      if (_hop <= 0) {
        _hop = 0;
        _sq.v -= min(4, -_hv * 2.2);
        _hv = _hv < -1.5 ? .9 : 0;
      }
    }
    _sq.t = _hop > 0 ? min(.06, _hv.abs() * .05) : 0;
    _sq.step(dt);
    mix = min(1, mix + dt / .16);
    _blink -= dt;
    if (_blink < -.17) _blink = _r.nextInt(6) == 0 ? .1 : 1.8 + _r.nextDouble() * 2.4;
    notifyListeners();
  }

  static const _c = 12, _n = 16;
  static final Uint16List _idx = () {
    final o = Uint16List(_c * _n * 6);
    var k = 0;
    for (var y = 0; y < _n; y++) {
      for (var x = 0; x < _c; x++) {
        final a = y * (_c + 1) + x, b = a + 1, d = a + _c + 1, e = d + 1;
        o.setAll(k, [a, b, d, b, e, d]);
        k += 6;
      }
    }
    return o;
  }();

  /// تۆڕا وێنەی د ڤێ چرکێ دا. [flap]: کەپێ فڕینێ (‎-1 ل چەپێ، ‎1 ل راستێ، 0 نە)
  ui.Vertices mesh(double iw, double ih, double h, Offset o, {int flap = 0}) {
    final asp = iw / ih, cx = asp / 2;
    final pos = Float32List((_c + 1) * (_n + 1) * 2), tex = Float32List(pos.length);
    final b = sin(_t * 2 * pi / 3.6), sy = 1 + _sq.x, sx = 1 - _sq.x * .7;
    final ca = cos(_tilt.x) - 1, sa = sin(_tilt.x);
    final amp = full ? nk / .67 : 1.0; // سەرێ بچووکتر ➔ لڤینا کێمتر
    var i = 0;
    for (var r = 0; r <= _n; r++) {
      for (var c = 0; c <= _c; c++) {
        final x = asp * c / _c, y = r / _n;
        var dx = 0.0, dy = 0.0;
        if (flap == 0) {
          final w = _ss(nk + .08 * amp, nk - .05 * amp, y), X = x - cx, Y = y - nk;
          dx += w * (X * ca - Y * sa);
          dy += w * (X * sa + Y * ca);
          final e = 1 - pow(X / rx, 2) - pow((y - hy) / ry, 2);
          if (e > 0) {
            final z = sqrt(e);
            dx += _yaw.x * .024 * amp * z;
            dy += _pitch.x * .014 * amp * z;
          }
          final body = _ss(1.02, nk, y);
          dy -= b * .0065 * body;
          dx += b * .02 * X * body * (1 - w);
          if (!full) {
            dx += _hair.x * .03 * _ss(.13, .32, X.abs()) * _ss(hy - .1, nk, y) * _ss(1.05, .85, y);
          } else {
            dx += _yaw.x * .006 * (1 - y); // کێشا لەشی
          }
        } else {
          final d = flap < 0 ? 1 - x / asp : x / asp, k = _ss(.45, 1, d);
          dy += sin(_t * 11 - d * 7) * .022 * k + b * .008;
          dx += cos(_t * 9 - y * 5) * .010 * k;
        }
        pos[i] = o.dx + (cx + (x + dx - cx) * sx - cx) * h;
        pos[i + 1] = o.dy + (1 - (1 - y - dy) * sy - _hop * .6 - 1) * h;
        tex[i] = iw * c / _c;
        tex[i + 1] = ih * r / _n;
        i += 2;
      }
    }
    return ui.Vertices.raw(ui.VertexMode.triangles, pos, textureCoordinates: tex, indices: _idx);
  }
}

/// 🖼️ وێنەیێن بارکری (هەر کاراکتەرەک یێن خۆ)
class _Pics {
  final VoidCallback onLoad;
  final Map<String, (ImageStream, ImageStreamListener, ImageProvider)> _s = {};
  final Map<String, ImageInfo> info = {};
  final Map<String, ui.ImageShader> _sh = {};
  _Pics(this.onLoad);

  void load(MascotChar ch, Iterable<String> kinds, ImageConfiguration cfg) {
    for (final k in kinds) {
      final p = ch.img(k);
      if (_s[k]?.$3 == p) continue;
      final st = p.resolve(cfg);
      final l = ImageStreamListener((i, _) {
        info[k]?.dispose();
        _sh.remove(k)?.dispose();
        info[k] = i;
        onLoad();
      }, onError: (_, __) {});
      final old = _s[k];
      _s[k] = (st, l, p);
      st.addListener(l);
      old?.$1.removeListener(old.$2);
    }
  }

  ui.ImageShader shader(String k) => _sh[k] ??=
      ui.ImageShader(info[k]!.image, TileMode.clamp, TileMode.clamp, Matrix4.identity().storage, filterQuality: FilterQuality.medium);

  void dispose() {
    for (final (s, l, _) in _s.values) {
      s.removeListener(l);
    }
    for (final s in _sh.values) {
      s.dispose();
    }
    for (final i in info.values) {
      i.dispose();
    }
  }
}

class _LivePainter extends CustomPainter {
  final LiveRig rig;
  final _Pics pics;
  final bool shadow;
  final int flap;
  _LivePainter(this.rig, this.pics, {this.shadow = false, this.flap = 0}) : super(repaint: rig);

  String? _have(String k) => pics.info.containsKey(k) ? k : (pics.info.containsKey(rig.full ? 'full' : 'base') ? (rig.full ? 'full' : 'base') : null);

  @override
  void paint(Canvas canvas, Size s) {
    final base = _have(rig.pose);
    if (base == null) return;
    final im = pics.info[base]!.image;
    final h = min(s.height, s.width * im.height / im.width);
    final foot = Offset(s.width / 2, s.height);
    if (shadow) {
      final q = 1 - .9 * rig.hop.clamp(0.0, .6), w = h * (rig.full ? .36 : .55) * q;
      final r = Rect.fromCenter(center: foot + const Offset(0, 1), width: w, height: max(6, h * .06));
      canvas.save();
      canvas.translate(r.center.dx, r.center.dy);
      canvas.scale(1, r.height / r.width);
      canvas.drawCircle(
          Offset.zero,
          r.width / 2,
          Paint()
            ..shader = RadialGradient(colors: [Colors.black.withValues(alpha: .34 * q), Colors.black.withValues(alpha: 0)])
                .createShader(Rect.fromCircle(center: Offset.zero, radius: r.width / 2)));
      canvas.restore();
    }
    void one(String k, double a, [BlendMode m = BlendMode.srcOver]) {
      if (a <= .01) return;
      final i = pics.info[k]!.image;
      final v = rig.mesh(i.width.toDouble(), i.height.toDouble(), h, foot, flap: flap);
      canvas.drawVertices(
          v,
          BlendMode.srcOver,
          Paint()
            ..shader = pics.shader(k)
            ..color = Color.fromRGBO(0, 0, 0, a.clamp(0.0, 1.0))
            ..blendMode = m);
      v.dispose();
    }

    void pose(String k) {
      one(k, 1);
      if (k == 'base') {
        if (pics.info.containsKey('talk')) one('talk', rig.mouth);
        if (pics.info.containsKey('blink')) one('blink', rig.blink);
      }
    }

    final from = _have(rig.prev);
    if (rig.mix >= 1 || from == null || from == base) {
      pose(base);
    } else {
      // گوهۆڕینەکا نەرم د ناڤبەرا دوو حالەتان دا (بێ رۆنبوون)
      final k = _ss(0, 1, rig.mix);
      canvas.saveLayer(null, Paint());
      one(from, 1 - k);
      one(base, k, BlendMode.plus);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_LivePainter o) => o.rig != rig || o.pics != pics || o.flap != flap;
}

/// 🎭 کاراکتەرەکێ زیندی. [pose]: base · happy · sad · think | full · happy_full · fly_full
class LiveChar extends StatefulWidget {
  final MascotChar char;
  final String pose;
  final double? height;
  final bool talking, listening, loop, shadow;

  /// هەر بگوهۆڕیت ➔ بازدان
  final int jump;
  const LiveChar({super.key, required this.char, this.pose = 'base', this.height, this.talking = false, this.listening = false, this.loop = false, this.shadow = false, this.jump = 0});

  @override
  State<LiveChar> createState() => _LiveCharState();
}

class _LiveCharState extends State<LiveChar> with SingleTickerProviderStateMixin {
  late LiveRig rig = _rig();
  late _Pics pics = _Pics(_loaded);
  late final Ticker _tk = createTicker(_tick);
  Duration _last = Duration.zero;

  bool get _full => widget.pose.endsWith('full');
  LiveRig _rig() => LiveRig(widget.char.id, full: _full)
    ..pose = widget.pose
    ..prev = widget.pose;

  void _loaded() {
    if (mounted) setState(() {});
  }

  void _tick(Duration t) {
    final dt = (t - _last).inMicroseconds / 1e6;
    _last = t;
    rig.tick(dt, want: widget.pose, talking: widget.talking, listening: widget.listening, loop: widget.loop);
  }

  void _load() => pics.load(widget.char, _full ? {'full', widget.pose} : {'base', 'blink', 'talk', widget.pose, 'happy', 'sad'}, createLocalImageConfiguration(context));

  @override
  void initState() {
    super.initState();
    _tk.start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  @override
  void didUpdateWidget(LiveChar old) {
    super.didUpdateWidget(old);
    if (old.char.id != widget.char.id || old.pose.endsWith('full') != _full) {
      final p = pics, r = rig;
      pics = _Pics(_loaded);
      rig = _rig();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        p.dispose();
        r.dispose();
      });
    }
    if (old.jump != widget.jump) rig.jump();
    _load();
  }

  @override
  void dispose() {
    _tk.dispose();
    pics.dispose();
    rig.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final i = (pics.info[widget.pose] ?? pics.info[_full ? 'full' : 'base'])?.image;
    final asp = i == null ? (_full ? .5 : .9) : i.width / i.height;
    const left = {'abusafin', 'warxaz', 'dile'}; // بەرەڤ چەپێ دفڕن
    final p = CustomPaint(
      size: Size.infinite,
      painter: _LivePainter(rig, pics, shadow: widget.shadow, flap: widget.pose == 'fly_full' ? (left.contains(widget.char.id) ? 1 : -1) : 0),
    );
    return RepaintBoundary(child: widget.height == null ? p : SizedBox(height: widget.height, width: widget.height! * asp, child: p));
  }
}
