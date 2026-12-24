import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../services/backend.dart';
import '../../services/progress_service.dart';
import '../../services/voice_service.dart';
import '../../data/cast.dart';
import '../../ui.dart';
import 'piko.dart';

/// 🧑‍🏫 کاریکاتێرێن ASP — وەکی Duolingo: چاڤان دقوچینن، دەڤێ خۆ دلڤینن دەمێ دئاخڤن،
/// و ب بازدان / هەژاندنێ بەرسڤێ ددەن.
enum MascotMood { ask, listen, speak, happy, sad, think }

class MascotChar {
  final String id, baseName, note, gender; // gender: 'm' / 'f'
  /// کاراکتەرێ نوو یێ ئەدمینی (وێنە ژ سێرڤەری)
  final bool custom;
  const MascotChar(this.id, this.baseName, this.note, this.gender, {this.custom = false});

  /// ناڤ (ئەدمین دشێت بگوهۆڕیت)
  String get name => CastStore.nameOverride(id) ?? (custom ? (CastStore.customById(id)?.name ?? baseName) : baseName);

  String get base => 'assets/mascot/${id}_base.webp';
  String get blink => 'assets/mascot/${id}_blink.webp';
  String get talk => 'assets/mascot/${id}_talk.webp';
  String get happy => 'assets/mascot/${id}_happy.webp';
  String get sad => 'assets/mascot/${id}_sad.webp';
  String get think => 'assets/mascot/${id}_think.webp';
  String get full => 'assets/mascot/${id}_full.webp';
  String get happyFull => 'assets/mascot/${id}_happy_full.webp';
  String get flyFull => 'assets/mascot/${id}_fly_full.webp';
  String get landFull => 'assets/mascot/${id}_land_full.webp';
  List<String> get all => [base, blink, talk, happy, sad, think];

  /// وێنە ب جۆری: base · blink · talk · happy · sad · think · full · happy_full · fly_full · land_full
  ImageProvider img(String kind) => castImage(id, custom, kind);

  // 🦸 کاراکتەرێن ASP
  static const hawraz = MascotChar('hawraz', 'هەوراز', 'ئەوێ سمبێل', 'm');
  static const shaho = MascotChar('shaho', 'شاهۆ', 'ئەوێ کەچەل', 'm');
  static const nazdar = MascotChar('nazdar', 'نازدار', 'جزیری — کراسێ شین', 'f');
  static const hani = MascotChar('hani', 'هانی', 'کچکا سەرسپی', 'f');
  static const banu = MascotChar('banu', 'بانو', 'کچکا قاتێ رەش', 'f');
  static const shahyan = MascotChar('shahyan', 'شەهیان', 'کچکا قاتێ شین', 'f');
  static const poya = MascotChar('poya', 'پویا', 'زەلامێ قاتێ رەش', 'm');
  static const abusafin = MascotChar('abusafin', 'ئەبو سەفین', 'زەلامێ جلکێن کوردی', 'm');
  static const safin = MascotChar('safin', 'سەفین', 'کوڕکێ بچووک', 'm');
  static const warxaz = MascotChar('warxaz', 'وارخاز', 'کچکا سەرملێن زیڤ', 'f');
  static const hene = MascotChar('hene', 'هێنێ', 'جلکێن کوردی یێن سۆر', 'f');
  static const dile = MascotChar('dile', 'دلێ', 'کراسێ گول گول', 'f');
  static const avin = MascotChar('avin', 'ئەڤین', 'کچکا پرچ سۆر', 'f');
  static const hajya = MascotChar('hajya', 'حجیا', 'کچکا حیجاب', 'f');
  static const builtIn = [
    hawraz, shaho, poya, abusafin, safin, //
    nazdar, hani, banu, shahyan, warxaz, hene, dile, avin, hajya,
  ];

  /// هەمی کاراکتەر: یێن ئەپێ + یێن نوو یێن ئەدمینی (بێ یێن ڤەشارتی)
  static List<MascotChar> get values => [
        for (final c in builtIn)
          if (!CastStore.hidden(c.id)) c,
        for (final c in CastStore.custom)
          if (!CastStore.hidden(c.id)) MascotChar(c.id, c.name, '', c.gender, custom: true),
      ];

  /// هەمی (دگەل یێن ڤەشارتی) — بۆ ئەدمینی
  static List<MascotChar> get everyone => [
        ...builtIn,
        for (final c in CastStore.custom) MascotChar(c.id, c.name, '', c.gender, custom: true),
      ];

  static MascotChar byId(String? id) =>
      everyone.firstWhere((c) => c.id == id, orElse: () => hawraz);

  /// کاراکتەرێ بکارهێنەری: یێ وی هەلبژارتی، یان ل دویف ڕەگەزی
  static MascotChar forUser() {
    final id = ProgressService.instance.mascotId;
    if (id != null) return byId(id);
    return Backend.instance.gender == 'f' ? nazdar : hawraz;
  }

  static const _female = {
    'Dilhin', 'Frau', 'Frau Samad', 'Kundin', 'Dilin', 'Lehrerin', 'Lina', 'Mina', 'Avin', 'Huda', 'Lana', 'Oma', 'Mitarbeiterin', 'Verkäuferin', 'Ärztin', 'Rezeption'
  };
  static bool _isFemale(String who) => _female.contains(who) || who.startsWith('Frau') || CastStore.isFemaleName(who);

  /// بۆ دیالۆگان: هەر ئاخفتنکەرەکی کاراکتەرەکێ جودا ل دویف ڕەگەزی
  static Map<String, MascotChar> castFor(List<String> speakers) {
    final extra = [for (final c in values) if (c.custom) c];
    final men = [
      for (final c in [hawraz, abusafin, poya, shaho]) if (!CastStore.hidden(c.id)) c,
      for (final c in extra) if (c.gender != 'f') c,
    ];
    final women = [
      for (final c in [nazdar, hene, banu, dile, shahyan, avin, warxaz, hani, hajya]) if (!CastStore.hidden(c.id)) c,
      for (final c in extra) if (c.gender == 'f') c,
    ];
    if (men.isEmpty) men.add(hawraz);
    if (women.isEmpty) women.add(nazdar);
    var mi = 0, wi = 0;
    return {
      for (final s in speakers) s: _isFemale(s) ? women[wi++ % women.length] : men[mi++ % men.length],
    };
  }

  static MascotChar forSpeaker(String who) => _isFemale(who) ? nazdar : hawraz;

  /// هەمی وێنەیان پێشوەخت بار بکە دا لڤین نەڕاوەستیت
  static void precache(BuildContext context, [MascotChar? only]) {
    for (final c in only != null ? [only] : values) {
      for (final k in const ['base', 'blink', 'talk', 'happy', 'sad', 'think']) {
        precacheImage(c.img(k), context);
      }
    }
  }
}

const _praise = ['دەستخۆش! 👏', 'گەلەک باشە! 🌟', 'تو قارەمانی! 💪', 'نایاب! 🎉', 'هەر وەسا بەردەوام بە! 🚀', 'ئافەرین! ✨'];
const _comfort = ['نە خەم، جارا بێت! 💪', 'نێزیک بوو! 🙂', 'هێدی هێدی فێر دبین 🌱', 'دیسا تاقی بکە، تو دشێی!'];
String randomPraise() => _praise[Random().nextInt(_praise.length)];
String randomComfort() => _comfort[Random().nextInt(_comfort.length)];

/// 🎭 کاریکاتێرێ زیندی (تنێ وێنە، بێ بالۆن)
/// 🦜 پیکۆ د جهێ کاراکتەری دا (وانە، ئەنجام، ئاگر …). ل ڕێکخستنێ دهێتە گرتن/ڤەکرن.
bool get pikoOn => ProgressService.instance.piko;

/// پیکۆ ل دویف حالەتێ وانێ: پرسیار ➔ هیڤی (٥چ ➔ هزردکەت، ٣٥چ ➔ دنڤیت)، دروست ➔ بازدان، خەلەت ➔ خەمگین (٣ ل دویڤ ئێک ➔ گێژ)
class PikoMascot extends StatefulWidget {
  final MascotMood mood;
  final double height;
  const PikoMascot({super.key, required this.mood, required this.height});
  @override
  State<PikoMascot> createState() => _PikoMascotState();
}

class _PikoMascotState extends State<PikoMascot> {
  static int _wrongRun = 0, _n = 0;
  PikoClip clip = PikoClip.idle, then = PikoClip.idle;
  int seq = 0;
  Timer? _think, _sleep;

  @override
  void initState() {
    super.initState();
    _set(first: true);
    Piko.warm(const [PikoClip.idle, PikoClip.jump, PikoClip.sad, PikoClip.happy, PikoClip.think]);
  }

  @override
  void didUpdateWidget(PikoMascot old) {
    super.didUpdateWidget(old);
    if (old.mood != widget.mood) _set();
  }

  void _set({bool first = false}) {
    _think?.cancel();
    _sleep?.cancel();
    seq++;
    then = PikoClip.idle;
    switch (widget.mood) {
      case MascotMood.happy:
        _wrongRun = 0;
        final c = ProgressService.instance.combo;
        clip = c > 0 && c % 10 == 0 ? PikoClip.fire : (_n++ % 3 == 2 ? PikoClip.happy : PikoClip.jump);
      case MascotMood.sad:
        clip = ++_wrongRun % 3 == 0 ? PikoClip.dizzy : PikoClip.sad;
      case MascotMood.think:
        clip = PikoClip.think;
      case MascotMood.speak:
        clip = PikoClip.talk;
      default:
        clip = PikoClip.idle;
        _think = Timer(const Duration(seconds: 6), () => _go(PikoClip.think));
        _sleep = Timer(const Duration(seconds: 40), () => _go(PikoClip.sleep, PikoClip.sleep));
    }
  }

  void _go(PikoClip c, [PikoClip next = PikoClip.idle]) {
    if (!mounted) return;
    setState(() {
      clip = c;
      then = next;
      seq++;
    });
  }

  @override
  void dispose() {
    _think?.cancel();
    _sleep?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Piko(clip: clip, then: then, seq: seq, size: widget.height * .94);
}

class MascotView extends StatefulWidget {
  final MascotChar char;
  final MascotMood mood;
  final double height;

  /// ئەگەر true بیت، دەمێ دەنگ دهێتە لێدان دەڤێ خۆ دلڤینیت
  final bool lipSync;

  /// 🦜 ئەگەر پیکۆ ڤەکری بیت، ئەو ل جهێ کاراکتەری دهێت
  final bool piko;
  const MascotView({super.key, required this.char, this.mood = MascotMood.ask, this.height = 150, this.lipSync = true, this.piko = false});

  @override
  State<MascotView> createState() => _MascotViewState();
}

class _MascotViewState extends State<MascotView> with TickerProviderStateMixin {
  final _rng = Random();
  late final AnimationController _idle =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..repeat(reverse: true);
  late final AnimationController _react = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  late final AnimationController _enter = AnimationController(vsync: this, duration: const Duration(milliseconds: 450))..forward();

  bool _blinking = false;
  bool _thinking = false; // پشتی چەند چرکەیان بێ بەرسڤ: هزر دکەت 🤔
  Timer? _thinkTimer;

  void _armThink() {
    _thinkTimer?.cancel();
    if (mounted && _thinking) setState(() => _thinking = false);
    if (widget.mood == MascotMood.ask) {
      _thinkTimer = Timer(const Duration(seconds: 5), () {
        if (mounted && widget.mood == MascotMood.ask) setState(() => _thinking = true);
      });
    }
  }
  int _mouth = 0; // 0 گرتی · 1 نیڤ · 2 ڤەکری
  Timer? _blinkTimer, _talkTimer, _cheerTimer;
  bool _cheering = false; // پشتی بەرسڤا دروست کورتەکێ دئاخڤیت

  VoiceService get _voice => VoiceService.instance;

  @override
  void initState() {
    super.initState();
    _scheduleBlink();
    _armThink();
    if (widget.mood == MascotMood.happy) _react.repeat(period: const Duration(milliseconds: 1400));
    if (widget.lipSync) _voice.speaking.addListener(_onSpeaking);
    CastStore.changed.addListener(_onCast);
    if (widget.mood == MascotMood.speak) _startTalk();
  }

  void _onCast() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(MascotView old) {
    super.didUpdateWidget(old);
    if (old.mood != widget.mood) _armThink();
    if (old.mood != widget.mood && widget.mood == MascotMood.speak) _startTalk();
    if (old.mood == MascotMood.speak && widget.mood != MascotMood.speak && !_voice.speaking.value) _stopTalk();
    if (old.mood != widget.mood) {
      if (widget.mood == MascotMood.happy || widget.mood == MascotMood.sad) {
        _react.forward(from: 0);
      }
      if (widget.mood == MascotMood.happy) {
        // وەکی کو دبێژیت «دەستخۆش!»
        _cheering = true;
        _startTalk();
        _cheerTimer?.cancel();
        _cheerTimer = Timer(const Duration(milliseconds: 900), () {
          _cheering = false;
          if (!_voice.speaking.value) _stopTalk();
        });
      }
      if (old.mood == MascotMood.happy || old.mood == MascotMood.sad) _enter.forward(from: 0.4);
    }
  }

  void _onSpeaking() {
    if (_voice.speaking.value) {
      _startTalk();
    } else if (!_cheering && widget.mood != MascotMood.speak) {
      _stopTalk();
    }
  }

  void _startTalk() {
    if (!mounted || _talkTimer != null) return;
    _talkTimer = Timer.periodic(const Duration(milliseconds: 115), (_) {
      if (!mounted) return;
      // ڤەبوونا دەڤی ب شێوەیەکێ سروشتی (نە هەردەم وەکی ئێک)
      final next = const [1, 2, 1, 0, 2, 1, 2, 0][_rng.nextInt(8)];
      setState(() => _mouth = next);
    });
  }

  void _stopTalk() {
    _talkTimer?.cancel();
    _talkTimer = null;
    if (mounted) setState(() => _mouth = 0);
  }

  void _scheduleBlink() {
    _blinkTimer = Timer(Duration(milliseconds: 2200 + _rng.nextInt(3200)), () async {
      if (!mounted) return;
      final twice = _rng.nextInt(5) == 0;
      for (var k = 0; k < (twice ? 2 : 1); k++) {
        setState(() => _blinking = true);
        await Future.delayed(const Duration(milliseconds: 120));
        if (!mounted) return;
        setState(() => _blinking = false);
        if (twice) await Future.delayed(const Duration(milliseconds: 140));
      }
      _scheduleBlink();
    });
  }

  @override
  void dispose() {
    _voice.speaking.removeListener(_onSpeaking);
    CastStore.changed.removeListener(_onCast);
    _blinkTimer?.cancel();
    _thinkTimer?.cancel();
    _talkTimer?.cancel();
    _cheerTimer?.cancel();
    _idle.dispose();
    _react.dispose();
    _enter.dispose();
    super.dispose();
  }

  String get _frame {
    if (_mouth > 0) return 'talk';
    switch (widget.mood) {
      case MascotMood.happy:
        return 'happy';
      case MascotMood.sad:
        return 'sad';
      case MascotMood.think:
        return 'think';
      default:
        if (_thinking) return 'think';
    }
    if (_blinking) return 'blink';
    return 'base';
  }

  /// 🧪 ?demo=…&nm=1 — بێ کاراکتەر (بۆ نموونەیان)
  static final bool _hide = Uri.base.queryParameters['demo'] != null && Uri.base.queryParameters['nm'] == '1';

  @override
  Widget build(BuildContext context) => _hide ? Opacity(opacity: 0, child: _body(context)) : _body(context);

  Widget _body(BuildContext context) {
    if (widget.piko && pikoOn) return PikoMascot(mood: widget.mood, height: widget.height);
    final h = widget.height;
    final happy = widget.mood == MascotMood.happy;
    final sad = widget.mood == MascotMood.sad;

    return AnimatedBuilder(
      animation: Listenable.merge([_idle, _react, _enter]),
      builder: (_, __) {
        final i = Curves.easeInOut.transform(_idle.value);
        final t = _react.value;
        final e = Curves.easeOutBack.transform(_enter.value);
        var dy = (1 - e) * 40 - 2 * i; // هاتنا ژۆر + بێهنکێشان
        var dx = 0.0, rot = (i - 0.5) * 0.025, sx = 1.0, sy = 1.0 + 0.012 * i;
        if (t > 0 && t < 1) {
          if (happy) {
            // بازدان دگەل squash & stretch
            final jump = sin(pi * min(1, t * 1.6));
            dy -= h * 0.16 * jump;
            sy *= 1 + 0.06 * jump;
            sx *= 1 - 0.04 * jump;
            if (t > 0.6) {
              final land = sin(pi * (t - 0.6) / 0.4);
              sy *= 1 - 0.07 * land;
              sx *= 1 + 0.05 * land;
            }
          } else if (sad) {
            dx = 7 * sin(t * pi * 7) * (1 - t);
            rot += -0.06 * sin(t * pi) ;
            dy += 4 * sin(t * pi);
          }
        }
        if (sad && t >= 1) {
          rot -= 0.03; // سەری کەمەکێ خوار دمینیت
        }
        return Opacity(
          opacity: _enter.value.clamp(0.0, 1.0),
          child: SizedBox(
            height: h,
            child: Stack(clipBehavior: Clip.none, alignment: Alignment.bottomCenter, children: [
              // سیبەر
              Positioned(
                bottom: -4,
                child: SoftShadow(width: h * 0.55 * (1 - 0.25 * (-dy / (h * 0.16)).clamp(0.0, 1.0)), height: 9, alpha: 0.28),
              ),
              Transform.translate(
                offset: Offset(dx, dy),
                child: Transform(
                  alignment: Alignment.bottomCenter,
                  transform: Matrix4.identity()
                    ..rotateZ(rot)
                    ..scale(sx, sy),
                  child: Image(image: widget.char.img(_frame), height: h, gaplessPlayback: true, filterQuality: FilterQuality.medium),
                ),
              ),
              if (widget.mood == MascotMood.listen)
                Positioned(top: h * 0.12, right: -h * 0.12, child: _SoundWaves(anim: _idle, size: h * 0.22)),
              if (happy && t > 0 && t < 1) ..._sparkles(h, t),
            ]),
          ),
        );
      },
    );
  }

  List<Widget> _sparkles(double h, double t) {
    const n = 7;
    return [
      for (var k = 0; k < n; k++)
        Positioned(
          left: h * 0.3 + cos(k / n * 2 * pi - pi / 2) * h * 0.55 * Curves.easeOut.transform(t),
          top: h * 0.3 + sin(k / n * 2 * pi - pi / 2) * h * 0.5 * Curves.easeOut.transform(t),
          child: Opacity(
            opacity: (1 - t).clamp(0.0, 1.0),
            child: Icon(k.isEven ? Icons.star_rounded : Icons.auto_awesome, size: h * 0.11, color: k.isEven ? const Color(0xFFFFC800) : Colors.white),
          ),
        ),
    ];
  }
}

/// 🔊 شەپۆلێن دەنگی ل تەنشت گوهێ کاریکاتێری (دەمێ گوهداریێ)
class _SoundWaves extends StatelessWidget {
  final Animation<double> anim;
  final double size;
  const _SoundWaves({required this.anim, required this.size});

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _WavePainter(anim.value));
}

class _WavePainter extends CustomPainter {
  final double v;
  _WavePainter(this.v);
  @override
  void paint(Canvas canvas, Size s) {
    for (var k = 0; k < 3; k++) {
      final p = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF1CB0F6).withValues(alpha: (0.9 - k * 0.25) * (0.5 + 0.5 * ((v + k * 0.33) % 1)));
      final r = s.width * (0.3 + k * 0.25);
      canvas.drawArc(Rect.fromCircle(center: Offset(0, s.height / 2), radius: r), -0.7, 1.4, false, p);
    }
  }

  @override
  bool shouldRepaint(_WavePainter o) => o.v != v;
}

/// کاریکاتێر + بالۆنا ئاخفتنێ (وەکی Duolingo)
class MascotSays extends StatelessWidget {
  final MascotMood mood;
  final String text;
  final double height;
  final MascotChar char;
  final TextDirection textDirection;
  final bool _piko;

  /// دا پیکۆ د ناڤبەرا پرسیاران دا نەهێتە بڕین
  final Key? viewKey;
  MascotSays({
    super.key,
    required this.mood,
    required this.text,
    this.height = 150,
    MascotChar? char,
    this.textDirection = TextDirection.rtl,
    this.viewKey,
  })  : _piko = char == null,
        char = char ?? MascotChar.forUser();

  Color get _bubble => switch (mood) {
        MascotMood.happy => AppColors.dark ? const Color(0xFF1F4D1A) : const Color(0xFFE5F7D6),
        MascotMood.sad => AppColors.dark ? const Color(0xFF4D1F23) : const Color(0xFFFFE4E4),
        _ => AppColors.dark ? AppColors.chip : Colors.white,
      };
  Color get _border => switch (mood) {
        MascotMood.happy => const Color(0xFF58CC02),
        MascotMood.sad => const Color(0xFFFF4B4B),
        _ => AppColors.fg24,
      };

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        MascotView(key: viewKey, char: char, mood: mood, height: height, piko: _piko),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: height * 0.42),
            child: CustomPaint(
              painter: _BubbleTail(color: _bubble, border: _border, rtl: Directionality.of(context) == TextDirection.rtl),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsetsDirectional.only(start: 10),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: _bubble,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: _border, width: 2),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  transitionBuilder: (c, a) => FadeTransition(
                    opacity: a,
                    child: ScaleTransition(scale: Tween(begin: 0.92, end: 1.0).animate(a), child: c),
                  ),
                  child: Text(
                    text,
                    key: ValueKey(text),
                    textDirection: textDirection,
                    style: TextStyle(fontSize: 18, color: AppColors.fg, fontWeight: FontWeight.w600, height: 1.35),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// دوچکا بالۆنێ کو بەرەڤ کاریکاتێری دچیت
class _BubbleTail extends CustomPainter {
  final Color color, border;
  final bool rtl;
  _BubbleTail({required this.color, required this.border, required this.rtl});

  @override
  void paint(Canvas canvas, Size s) {
    final y = s.height * 0.62;
    final edge = rtl ? s.width - 10 : 10.0;
    final tip = rtl ? s.width + 1 : -1.0;
    final path = Path()
      ..moveTo(edge, y - 9)
      ..lineTo(tip, y + 4)
      ..lineTo(edge, y + 9)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
        path,
        Paint()
          ..color = border
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
    // ڕێکا هەڤبەش ب رەنگێ بالۆنێ دا خەت دیار نەبیت
    canvas.drawRect(Rect.fromLTWH(rtl ? edge - 3 : edge, y - 7, 4, 14), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_BubbleTail o) => o.color != color || o.border != border || o.rtl != rtl;
}

/// وێنەیێ بازنەیی (سەر و ملان) بۆ دیالۆگان — دەمێ دئاخڤیت دەڤ دلڤیت
class MascotAvatar extends StatelessWidget {
  final MascotChar char;
  final double size;
  final Color ring;
  final bool talking;
  const MascotAvatar({super.key, required this.char, this.size = 46, this.ring = Colors.white24, this.talking = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.chip, border: Border.all(color: ring, width: 2.5)),
      child: ClipOval(
        child: OverflowBox(
          alignment: Alignment.topCenter,
          maxWidth: size * 1.35,
          maxHeight: size * 1.35 * 1.12,
          child: talking
              ? MascotView(char: char, height: size * 1.35 * 1.12, mood: MascotMood.speak)
              : Image(image: char.img('base'), height: size * 1.35 * 1.12, fit: BoxFit.fitHeight),
        ),
      ),
    );
  }
}
