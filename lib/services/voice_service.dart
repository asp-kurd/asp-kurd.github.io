import 'dart:convert';
import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models.dart';
import 'audio_out_native.dart' if (dart.library.js_interop) 'audio_out_web.dart';

/// ژێدەرێ دەنگێ پەیڤەکێ
enum VoiceSource { mine, cloned, pack, ai, tts, none }

/// دەنگێ نوکە دهێتە لێدان
class SpokenNow {
  final String text;
  final double seconds;
  final DateTime at;

  /// 🐢 خواندنا پەیڤ ب پەیڤ: جهێ پەیڤا نوکە د دەقی دا (null = هەمی رستە)
  final int? offset;
  const SpokenNow(this.text, this.seconds, this.at, {this.offset});
}

/// سیستەمێ دەنگی — ل سەر iPhone (Safari/وێب) و Android ژی کار دکەت.
///
/// هەمی دەنگ وەکی bytes د Hive دا (IndexedDB ل وێبێ) پاشەکەفت دبن، نە وەکی فایل.
/// «path» / «key» ل ڤێرێ ناڤێ تۆمارێیە د Hive دا، بۆ نموونە `mine/ku_g1`.
///
/// رێزا گرنگیێ بۆ هەر پەیڤەکێ:
///   ١. mine   — دەنگێ تە یێ ب دەست تۆمارکری
///   ٢. cloned — دەنگێ تە یێ کلۆنکری (ژ سێرڤەری یان voice_pack.zip)
///   ٣. pack   — assets/voices/ (د ناڤ ئەپی دا)
///   ٤. tts    — دەنگێ ئۆتۆماتیک (ئەلمانی/ئینگلیزی)
class VoiceService {
  VoiceService._();
  static final VoiceService instance = VoiceService._();

  static const sampleRate = 22050;

  final AudioRecorder _recorder = AudioRecorder();
  final AudioOut _out = AudioOut();
  final AudioOut _fx = AudioOut(); // دەنگێن یاریێ (جودا ژ دەنگێ پەیڤان)
  final FlutterTts _tts = FlutterTts();

  /// 🗣️ ئایا نوکە دەنگ دهێتە لێدان؟ (کاریکاتێر دەڤێ خۆ دلڤینیت)
  final ValueNotifier<bool> speaking = ValueNotifier(false);
  Timer? _talkTimer;

  /// 🎤 (دەق، چرکەیێن دەنگی، دەمێ دەستپێکێ) — بۆ رۆهنکرنا پەیڤان دەمێ دهێنە خواندن
  final ValueNotifier<SpokenNow?> now = ValueNotifier(null);
  String _nowText = '';
  void _talkFor(double seconds, {bool exact = false}) {
    _talkTimer?.cancel();
    if (seconds <= 0) return;
    if (exact) now.value = SpokenNow(_nowText, seconds, DateTime.now());
    speaking.value = true;
    _talkTimer = Timer(Duration(milliseconds: (seconds * 1000).round()), () {
      speaking.value = false;
      now.value = null;
    });
  }

  double _estimate(String text, double rate) => (0.5 + text.length * 0.075) / rate;

  // 🔊 دەنگێ TTS یێ زەلال
  double ttsRate = 0.42;
  final Map<String, String> _preferredVoice = {}; // 'de' ➔ ناڤێ دەنگی کو بکارهێنەری هەلبژارتی
  final Map<String, Map<String, String>> _chosenVoice = {};
  final Map<String, Uint8List> _fxCache = {};
  SharedPreferences? _prefs;

  late LazyBox<dynamic> _box;
  Set<String> _packAssets = {};
  /// assets/tts/<فۆلدەر>/<hash>.mp3 — دەنگێ AI: فۆلدەر ➔ hash ێن هەین (ژ tts_index.bin)
  final Map<String, Set<int>> _ai = {};
  bool _aiHas(String folder, String text) => _ai[folder]?.contains(int.parse(textKey(text), radix: 16)) ?? false;
  final Map<String, Uint8List> _refCache = {}; // بۆ Share ا ب لەز (iOS)
  bool _ready = false;

  // تۆمارکرن
  String? _recordingKey;
  StreamSubscription<Uint8List>? _pcmSub;
  BytesBuilder? _pcm;
  final _levels = StreamController<double>.broadcast();

  bool get isRecording => _recordingKey != null;

  /// tts_index.bin ➔ کیژ دەنگ د کیژ فۆلدەری دا هەنە
  void loadIndex(Uint8List b) {
    final nl = b.indexOf(10);
    final head = jsonDecode(utf8.decode(b.sublist(0, nl))) as Map<String, dynamic>;
    final bd = ByteData.sublistView(b, nl + 1);
    var o = 0;
    for (final e in head.entries) {
      final n = (e.value as num).toInt();
      _ai[e.key] = {for (var i = 0; i < n; i++) bd.getUint32(o + i * 4)};
      o += n * 4;
    }
  }

  Future<void> init() async {
    if (_ready) return;
    await Hive.initFlutter('zimanpro');
    _box = await Hive.openLazyBox<dynamic>('audio');
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final all = manifest.listAssets();
      _packAssets = all.where((a) => a.startsWith('assets/voices/')).toSet();
    } catch (_) {
      _packAssets = {};
    }
    try {
      final d = await rootBundle.load('assets/tts_index.bin');
      loadIndex(d.buffer.asUint8List(d.offsetInBytes, d.lengthInBytes));
    } catch (_) {}
    for (final l in AppLanguage.values) {
      final b = await _box.get(referencePath(l));
      if (b is Uint8List) _refCache[referencePath(l)] = b;
    }
    _out.installUnlock();
    _fx.installUnlock();
    _prefs = await SharedPreferences.getInstance();
    ttsRate = _prefs!.getDouble('tts_rate') ?? 0.42;
    aiGender = _prefs!.getString('ai_gender') ?? 'm';
    kuOn = _prefs!.getBool('ku_teacher') ?? true;
    for (final l in AppLanguage.values) {
      final v = _prefs!.getString('voice_${l.code}');
      if (v != null) _preferredVoice[l.code] = v;
    }
    try {
      await _tts.setSpeechRate(ttsRate);
      await _tts.awaitSpeakCompletion(false);
    } catch (_) {}
    _ready = true;
  }

  // ───────── کلیل (keys) ─────────
  String pathFor(AppLanguage lang, String id) => 'mine/${lang.code}_$id';
  String clonedPathFor(AppLanguage lang, String id) => 'cloned/${lang.code}_$id';
  String _packAsset(AppLanguage lang, String id) => 'assets/voices/${lang.code}_$id.mp3';
  String referencePath(AppLanguage lang) => 'ref/${lang.code}';
  static const _practiceKey = 'practice';
  String? get practiceRecording => _box.containsKey(_practiceKey) ? _practiceKey : null;

  bool hasRecording(AppLanguage lang, String id) => _box.containsKey(pathFor(lang, id));
  bool hasCloned(AppLanguage lang, String id) => _box.containsKey(clonedPathFor(lang, id));
  bool hasReference(AppLanguage lang) => _refCache.containsKey(referencePath(lang));
  Uint8List? referenceBytes(AppLanguage lang) => _refCache[referencePath(lang)];

  /// FNV-1a 32-bit ل سەر UTF-8 — هەمان یێ voice_lab/make_ai_voices.py
  static String textKey(String text) {
    var h = 0x811c9dc5;
    for (final b in utf8.encode(text)) {
      h = (h ^ b) & 0xFFFFFFFF;
      // h * 0x01000193 بێ تێپەڕینا 2^53 (بۆ وێبێ)
      h = (((h << 24) & 0xFFFFFFFF) + ((h << 8) & 0xFFFFFFFF) + h * 0x93) & 0xFFFFFFFF;
    }
    return h.toRadixString(16).padLeft(8, '0');
  }

  // ───────── 👨/👩 دەنگێ AI ─────────
  /// رەگەزێ دەنگێ سەرەکی د هەر فۆلدەرەکی دا: de = 👨 thorsten، en = 👩 lessac
  static const _baseGender = {'de': 'm', 'en': 'f', 'ku': 'm'};

  /// 'm' یان 'f' — بکارهێنەر د رێکخستنان دا هەلدبژێریت
  String aiGender = 'm';
  Future<void> setAiGender(String g) async {
    aiGender = g;
    await _prefs?.setString('ai_gender', g);
  }

  /// ئایا دەنگێ AI ب ڤی رەگەزی بۆ ڤی زمانی هەیە؟
  bool hasGender(AppLanguage lang, String g) =>
      _baseGender[lang.code] == g || (_ai['${lang.code}_$g']?.isNotEmpty ?? false);

  String aiAsset(String text, AppLanguage lang, [String? gender]) {
    var g = gender ?? aiGender;
    // 🎭 m2 / f2: دەنگێ دووێ یێ هەمان رەگەزی (دیالۆگا دوو ژنان یان دوو زەلامان)
    if (g.length > 1) {
      if (_aiHas('${lang.code}_$g', text)) return 'assets/tts/${lang.code}_$g/${textKey(text)}.mp3';
      g = g[0];
    }
    final base = 'assets/tts/${lang.code}/${textKey(text)}.mp3';
    if (_baseGender[lang.code] == g) return base;
    final alt = 'assets/tts/${lang.code}_$g/${textKey(text)}.mp3';
    return _aiHas('${lang.code}_$g', text) ? alt : base;
  }

  bool hasAi(String text, AppLanguage lang) => _aiHas(lang.code, text) || _aiHas('${lang.code}_$aiGender', text);

  VoiceSource sourceFor(WordConcept c, AppLanguage lang) {
    if (hasRecording(lang, c.id)) return VoiceSource.mine;
    if (hasCloned(lang, c.id)) return VoiceSource.cloned;
    if (_packAssets.contains(_packAsset(lang, c.id))) return VoiceSource.pack;
    if (hasAi(c.text(lang), lang)) return VoiceSource.ai;
    if (lang.ttsCode != null) return VoiceSource.tts;
    return VoiceSource.none;
  }

  bool canSpeak(WordConcept c, AppLanguage lang) => sourceFor(c, lang) != VoiceSource.none;

  bool inMyVoice(WordConcept c, AppLanguage lang) {
    final s = sourceFor(c, lang);
    return s == VoiceSource.mine || s == VoiceSource.cloned || s == VoiceSource.pack;
  }

  int countRecordings(AppLanguage lang, Iterable<WordConcept> cs) => cs.where((c) => hasRecording(lang, c.id)).length;
  int countMyVoice(AppLanguage lang, Iterable<WordConcept> cs) => cs.where((c) => inMyVoice(c, lang)).length;

  Future<void> putCloned(AppLanguage lang, String id, Uint8List mp3) => _box.put(clonedPathFor(lang, id), mp3);

  // ───────── 💾 پاشەکەفتکرنا تۆمارێن من ─────────
  List<String> get myRecordingKeys => _box.keys.map((k) => '$k').where((k) => k.startsWith('mine/')).toList();
  Future<Uint8List?> rawRecording(String key) async {
    final b = await _box.get(key);
    return b is Uint8List ? b : null;
  }

  Future<void> putRawRecording(String key, Uint8List wav) => _box.put(key, wav);

  // ───────── تۆمارکرن (PCM ➔ WAV) ─────────
  Future<bool> hasPermission() => _recorder.hasPermission();

  /// [path] = کلیلا پاشەکەفتکرنێ (بۆ نموونە referencePath(lang))
  Future<bool> startRecording({AppLanguage? lang, String? conceptId, bool practice = false, String? path}) async {
    await init();
    if (!await _recorder.hasPermission()) return false;
    await stopPlayback();
    final key = path ?? (practice ? _practiceKey : pathFor(lang!, conceptId!));
    _pcm = BytesBuilder(copy: false);
    final stream = await _recorder.startStream(const RecordConfig(
      encoder: AudioEncoder.pcm16bits,
      sampleRate: sampleRate,
      numChannels: 1,
    ));
    _pcmSub = stream.listen((chunk) {
      _pcm?.add(chunk);
      _levels.add(_level(chunk));
    });
    _recordingKey = key;
    return true;
  }

  /// بلندیا دەنگی 0..1 ژ PCM
  double _level(Uint8List chunk) {
    final n = chunk.length ~/ 2;
    if (n == 0) return 0;
    final bd = ByteData.sublistView(chunk);
    var sum = 0.0;
    for (var i = 0; i < n; i++) {
      final s = bd.getInt16(i * 2, Endian.little) / 32768.0;
      sum += s * s;
    }
    final rms = math.sqrt(sum / n);
    final db = 20 * math.log(rms + 1e-9) / math.ln10; // -inf..0
    return ((db + 50) / 50).clamp(0.0, 1.0);
  }

  Stream<double> levelStream() => _levels.stream;

  /// راوەستاندن و پاشەکەفتکرن. کلیلێ دزڤڕینیت، یان null ئەگەر تۆمار زۆر کورت بیت.
  Future<String?> stopRecording() async {
    final key = _recordingKey;
    _recordingKey = null;
    await _recorder.stop();
    await Future.delayed(const Duration(milliseconds: 150)); // دووماهیک پارچە
    await _pcmSub?.cancel();
    _pcmSub = null;
    final pcm = _pcm?.takeBytes();
    _pcm = null;
    if (key == null || pcm == null || pcm.length < sampleRate * 2 * 0.3) return null; // < ٠.٣ چرکە
    final wav = _wav(pcm);
    await _box.put(key, wav);
    if (key.startsWith('ref/')) _refCache[key] = wav;
    return key;
  }

  Future<void> cancelRecording() async {
    _recordingKey = null;
    await _recorder.cancel();
    await _pcmSub?.cancel();
    _pcmSub = null;
    _pcm = null;
  }

  Uint8List _wav(Uint8List pcm) {
    const channels = 1, bits = 16;
    final h = ByteData(44);
    void str(int o, String s) {
      for (var i = 0; i < s.length; i++) {
        h.setUint8(o + i, s.codeUnitAt(i));
      }
    }

    str(0, 'RIFF');
    h.setUint32(4, 36 + pcm.length, Endian.little);
    str(8, 'WAVE');
    str(12, 'fmt ');
    h.setUint32(16, 16, Endian.little);
    h.setUint16(20, 1, Endian.little); // PCM
    h.setUint16(22, channels, Endian.little);
    h.setUint32(24, sampleRate, Endian.little);
    h.setUint32(28, sampleRate * channels * bits ~/ 8, Endian.little);
    h.setUint16(32, channels * bits ~/ 8, Endian.little);
    h.setUint16(34, bits, Endian.little);
    str(36, 'data');
    h.setUint32(40, pcm.length, Endian.little);
    return (BytesBuilder(copy: false)
          ..add(h.buffer.asUint8List())
          ..add(pcm))
        .takeBytes();
  }

  Future<void> deleteRecording(AppLanguage lang, String id) => _box.delete(pathFor(lang, id));

  Future<void> deleteAllCloned() async {
    final keys = _box.keys.where((k) => k.toString().startsWith('cloned/')).toList();
    await _box.deleteAll(keys);
  }

  /// ئینانا voice_pack.zip (ژ Colab). ژمارا دەنگێن هاوردەکری دزڤڕینیت.
  Future<int> importPack(Uint8List zipBytes) async {
    await init();
    final archive = ZipDecoder().decodeBytes(zipBytes);
    final valid = RegExp(r'^(ku|de|en)_([A-Za-z0-9_]+)\.mp3$');
    var count = 0;
    for (final f in archive) {
      if (!f.isFile) continue;
      final m = valid.firstMatch(f.name.split('/').last);
      if (m == null) continue;
      await _box.put('cloned/${m.group(1)}_${m.group(2)}', Uint8List.fromList(f.content as List<int>));
      count++;
    }
    return count;
  }

  // ───────── لێدان ─────────
  Future<bool> speak(WordConcept c, AppLanguage lang, {double rate = 1.0}) async {
    await init();
    if (!await _afterCheer()) return false;
    await stopPlayback();
    _nowText = c.text(lang);
    _talkFor(_estimate(c.text(lang), rate));
    switch (sourceFor(c, lang)) {
      case VoiceSource.mine:
        return _playKey(pathFor(lang, c.id), rate);
      case VoiceSource.cloned:
        return _playKey(clonedPathFor(lang, c.id), rate, mime: 'audio/mpeg');
      case VoiceSource.pack:
        final g = _gen;
        final data = await rootBundle.load(_packAsset(lang, c.id));
        if (g != _gen) return false;
        _talkFor(await _out.play(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes), rate: rate, mime: 'audio/mpeg'), exact: true);
        return true;
      case VoiceSource.ai:
        if (rate < 0.9 && await _playWords(c.text(lang), lang, null)) return true;
        return _playAsset(aiAsset(c.text(lang), lang), rate);
      case VoiceSource.tts:
        if (await _playWords(c.text(lang), lang, null, gapK: rate < 0.9 ? 1 : 0.3)) return true;
        try {
          await _applyVoice(lang);
          await _tts.setSpeechRate(ttsRate * rate);
          await _tts.speak(c.text(lang).replaceAll('...', ''));
          return true;
        } catch (_) {
          return false;
        }
      case VoiceSource.none:
        return false;
    }
  }

  /// خواندنا دەقەکێ ئازاد ب TTS (بۆ پەرتووکا رێزمانێ)
  /// [gender]: 'm'/'f' بۆ دیالۆگان (ئافرەت ب دەنگێ ئافرەتی)؛ null = هەلبژارتنا بکارهێنەری
  Future<void> speakText(String text, AppLanguage lang, {double rate = 1.0, String? gender}) async {
    if (text.trim().isEmpty) return;
    await init();
    if (!await _afterCheer()) return;
    final ps = listParts(text);
    if (ps.isEmpty) return _speakOne(text, lang, rate, gender);
    // 📃 لیست: هەر پەیڤەک ب تنێ و بێهنەک د ناڤبەرێ دا
    final me = _sayRun;
    for (final (i, p) in ps.indexed) {
      await _speakOne(p, lang, rate, gender);
      if (me != _sayRun || i == ps.length - 1) return;
      final g = _gen;
      await Future.delayed(const Duration(milliseconds: 220));
      while (g == _gen && speaking.value) {
        await Future.delayed(const Duration(milliseconds: 60));
      }
      await Future.delayed(Duration(milliseconds: rate < .9 ? 750 : 430));
      if (g != _gen || me != _sayRun) return; // دەنگەکێ دی هات یان هاتە راوەستاندن
    }
  }

  /// «mit, aus, bei» ➔ [mit، aus، bei]؛ رستە ➔ []. هەمان list_parts د voice_lab/make_ai_voices.py دا
  static List<String> listParts(String text) {
    final s = text.trim().replaceFirst(RegExp(r'\s*…\s*$'), '');
    if (s.isEmpty || '.?!:'.contains(s[s.length - 1])) return const [];
    final ps = [for (final x in s.split(RegExp(', | / | · '))) x.trim()];
    if (ps.length < 2) return const [];
    final start = RegExp("^[A-Za-zÄÖÜäöüß’'(]"), bad = RegExp(r'[.?!:;…=+]|\d');
    for (final x in ps) {
      if (x.split(RegExp(r'\s+')).length > 3 || !start.hasMatch(x) || bad.hasMatch(x)) return const [];
    }
    if (!s.contains('/') && !s.contains('·') && ps.length == 2 && _sentence(ps)) return const [];
    return ps;
  }

  static final _pron = RegExp(r"(?:^| )(?:ich|du|er|es|wir|man|I|he|she|it|we|you|they|let's|we'd)(?: |$)");

  /// «Hätte ich Zeit, würde ich kommen» · «der Mann, den ich kenne» ➔ رستەیە، نە لیست (هەمان _sent د make_ai_voices.py دا)
  static bool _sentence(List<String> ps) {
    if (ps.any((x) => x.contains(' ') && _pron.hasMatch(x))) return true;
    final w = ps[1].split(RegExp(r'\s+')), z = w.last[0];
    return w.length > 1 &&
        const {'der', 'die', 'das', 'den', 'dem', 'who', 'which', 'that'}.contains(w.first) &&
        z == z.toLowerCase() &&
        z != z.toUpperCase() &&
        !w.contains('ein') &&
        !ps[0].startsWith('the ') &&
        !ps[0].startsWith('a ');
  }

  Future<void> _speakOne(String text, AppLanguage lang, double rate, String? gender) async {
    await stopPlayback();
    _nowText = text;
    _talkFor(_estimate(text, rate));
    if (hasAi(text, lang)) {
      if (rate < 0.9 && await _playWords(text, lang, gender)) return;
      await _playAsset(aiAsset(text, lang, gender), rate);
      return;
    }
    // 🧩 دەنگێ تەمام نینە ➔ ژ پەیڤێن مە (هەمان دەنگ)؛ دەنگێ ئامیرێ تنێ چارەیا دووماهیێ یە
    if (await _playWords(text, lang, gender, gapK: rate < 0.9 ? 1 : 0.3)) return;
    if (lang.ttsCode == null) return;
    try {
      await _applyVoice(lang);
      await _tts.setSpeechRate(ttsRate * rate);
      await _tts.speak(text);
    } catch (_) {}
  }

  // ───────── 🎙️ مامۆستا ب بادینی ─────────
  /// assets/tts/ku_t/<hash>.mp3 — هەر دەقەکێ کوردی یێ کو دەنگێ وی هەیە (voice_lab/ku_teacher.py)
  bool kuOn = true;
  Future<void> setKu(bool on) async {
    kuOn = on;
    if (!on) await stopPlayback();
    await _prefs?.setBool('ku_teacher', on);
  }

  /// ئەڤ وانە ب تەمامی ب کوردی هاتییە تۆمارکرن؟ — دا وانەیێن نیڤە نەئاخڤن (kurs_screen: _kuReady)
  bool kuLesson = false;

  bool hasKu(String text) => (kuLesson || kuCheers.contains(text)) && _aiHas('ku_t', text);

  /// 👏 رستێن مەدحکرنێ: ل هەمی ئەپی دهێنە بکارئینان (نە بتنێ د وانەیێن ب کوردی تەمام دا)
  static const kuCheers = {
    'دەستخۆش!',
    'تەمام!',
    'گەلەک باشە!',
    'تەمام! گەلەک باشە',
    'گەلەک باشە! دا بچینە پێش.',
    'دەستخۆش! وانە تەمامە.',
    'بێ خەلەتی! ئەز پێ سەربلندم',
    'خەم نینە.',
  };
  Future<void>? _cheering;
  int _sayRun = 0;

  /// 👏 مەدحکرنەکا کورت؛ دەنگێ بەرسڤێ (speak / speakText) ل هیڤیێ دبیت هەتا خلاس دبیت
  void cheer(String text, {int delay = 280}) {
    if (!_aiHas('ku_t', text)) return;
    late final Future<void> me;
    me = _cheer(text, delay).whenComplete(() {
      if (identical(_cheering, me)) _cheering = null;
    });
    _cheering = me;
  }

  Future<void> _cheer(String text, int delay) async {
    final g0 = _gen;
    await Future.delayed(Duration(milliseconds: delay));
    if (g0 != _gen) return; // د ڤی دەمی دا دەنگ هاتە گرتن (شاشە هاتە گوهۆڕین)
    await stopPlayback();
    final g = _gen;
    _nowText = text;
    if (!await _playAsset('assets/tts/ku_t/${textKey(text)}.mp3', 1)) return;
    for (var i = 0; i < 50 && g == _gen && speaking.value; i++) {
      await Future.delayed(const Duration(milliseconds: 60));
    }
  }

  /// false = د دەمێ چاڤەرێبوونێ دا دەنگەکێ نویتر هات
  Future<bool> _afterCheer() async {
    final me = ++_sayRun;
    final c = _cheering;
    if (c != null) await c;
    return me == _sayRun;
  }

  Future<bool> speakKu(String text) async {
    await init();
    if (!await _afterCheer()) return false;
    await stopPlayback();
    if (!hasKu(text)) return false;
    _nowText = text;
    _talkFor(_estimate(text, 1));
    return _playAsset('assets/tts/ku_t/${textKey(text)}.mp3', 1);
  }

  // ───────── 🔊 هەلبژارتنا باشترین دەنگێ TTS ─────────
  static const _novelty = [
    'albert', 'bad news', 'bahh', 'bells', 'boing', 'bubbles', 'cellos', 'good news', 'jester', 'organ',
    'superstar', 'trinoids', 'whisper', 'wobble', 'zarvox', 'ralph', 'fred', 'junior', 'kathy', 'grandma',
    'grandpa', 'eddy', 'flo', 'reed', 'rocko', 'sandy', 'shelley',
  ];

  static int _score(Map<String, String> v, String locale) {
    final name = (v['name'] ?? '').toLowerCase();
    final loc = (v['locale'] ?? '').replaceAll('_', '-').toLowerCase();
    final quality = (v['quality'] ?? '').toLowerCase();
    if (_novelty.any(name.contains)) return -100;
    var s = 0;
    if (loc == locale.toLowerCase()) s += 20;
    for (final k in ['premium', 'enhanced', 'neural', 'natural', 'online']) {
      if (name.contains(k) || quality.contains(k)) s += 30;
    }
    if (quality.contains('high') || quality == '500') s += 15;
    if (name.contains('google')) s += 12;
    for (final k in ['anna', 'helena', 'markus', 'petra', 'yannick', 'katja', 'conrad', 'samantha', 'ava', 'daniel']) {
      if (name.contains(k)) s += 8;
    }
    return s;
  }

  /// هەمی دەنگێن ئێک زمانی، باشترین ل پێشیێ
  Future<List<Map<String, String>>> voicesFor(AppLanguage lang) async {
    if (lang.ttsCode == null) return [];
    final prefix = lang.ttsCode!.split('-').first.toLowerCase();
    List<dynamic> raw = const [];
    try {
      raw = ((await _tts.getVoices) as List?) ?? const [];
    } catch (_) {}
    final list = <Map<String, String>>[];
    for (final e in raw) {
      if (e is! Map) continue;
      final m = e.map((k, v) => MapEntry('$k', '$v'));
      final loc = (m['locale'] ?? '').replaceAll('_', '-').toLowerCase();
      if (loc.startsWith(prefix)) list.add(m);
    }
    list.sort((a, b) => _score(b, lang.ttsCode!).compareTo(_score(a, lang.ttsCode!)));
    return list;
  }

  String? preferredVoice(AppLanguage lang) => _preferredVoice[lang.code];

  Future<void> setPreferredVoice(AppLanguage lang, String? name) async {
    if (name == null) {
      _preferredVoice.remove(lang.code);
      await _prefs?.remove('voice_${lang.code}');
    } else {
      _preferredVoice[lang.code] = name;
      await _prefs?.setString('voice_${lang.code}', name);
    }
    _chosenVoice.remove(lang.code);
  }

  Future<void> setRate(double r) async {
    ttsRate = r;
    await _prefs?.setDouble('tts_rate', r);
  }

  Future<void> _applyVoice(AppLanguage lang) async {
    await _tts.setLanguage(lang.ttsCode!);
    var v = _chosenVoice[lang.code];
    if (v == null) {
      final all = await voicesFor(lang);
      if (all.isEmpty) return; // هێشتا دەنگ بار نەبووینە (وێب)
      final want = _preferredVoice[lang.code];
      v = all.firstWhere((x) => x['name'] == want, orElse: () => all.first);
      _chosenVoice[lang.code] = v;
    }
    try {
      await _tts.setVoice({'name': v['name'] ?? '', 'locale': v['locale'] ?? lang.ttsCode!});
    } catch (_) {}
  }

  // ───────── 🎵 دەنگێن یاریێ ─────────
  static const _mp3 = {'v3_done', 'v3_perfect', 'v3_star', 'v3_streak', 'v3_gift', 'v3_whoosh'}; // درێژ ➔ سڤک
  static String _fxFile(String n) => 'assets/sfx/$n.${_mp3.contains(n) ? 'mp3' : 'wav'}';

  /// [name]: v3_correct, v3_wrong, v3_done, v4_tap, v3_funny, v3_notify …
  Future<void> playFx(String name, {double rate = 1}) async {
    try {
      await init();
      var b = _fxCache[name];
      if (b == null) {
        final data = await rootBundle.load(_fxFile(name));
        b = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
        _fxCache[name] = b;
      }
      await _fx.play(b, rate: rate, keepPitch: false);
    } catch (_) {}
  }

  /// ⚡ دەنگێن بارکری (٤٠ یێن دووماهیێ) + یێن پرسیارا بهێت ➔ دەنگ ئێکسەر دەستپێدکەت
  final Map<String, Future<Uint8List>> _bytes = {};
  Future<Uint8List> _assetBytes(String asset) {
    final hit = _bytes.remove(asset);
    final f = hit ??
        rootBundle.load(asset).then((d) => d.buffer.asUint8List(d.offsetInBytes, d.lengthInBytes)).catchError((Object e) {
          _bytes.remove(asset);
          throw e;
        });
    _bytes[asset] = f;
    while (_bytes.length > 60) {
      _bytes.remove(_bytes.keys.first);
    }
    return f;
  }

  void preload(String text, AppLanguage lang, {String? gender}) {
    if (!_ready || !hasAi(text, lang)) return;
    unawaited(_assetBytes(aiAsset(text, lang, gender)).then((_) {}, onError: (_) {}));
  }

  /// 📥 فایلێن دەنگی یێن ڤان تێکستان (تنێ یێن هەین)
  Set<String> filesFor(Iterable<String> texts, AppLanguage lang) => {for (final t in texts) if (hasAi(t, lang)) aiAsset(t, lang)};

  /// 📥 هەمی فایلێن کو speakText بۆ ڤێ رستێ دلەیزیت: دەنگێ تەمام، یان پەیڤ ب پەیڤ ئەگەر دەنگێ تەمام نەبیت
  Iterable<String> filesOf(String text, AppLanguage lang, [String? gender]) sync* {
    final ps = listParts(text);
    for (final t in ps.isEmpty ? [text] : ps) {
      if (hasAi(t, lang)) {
        yield aiAsset(t, lang, gender);
        continue;
      }
      final g = (gender ?? aiGender)[0], folder = '${_baseGender[lang.code] == g ? lang.code : '${lang.code}_$g'}_w';
      final ws = [for (final m in tokenRe.allMatches(t)) m.group(0)!];
      if (ws.length < 2 || ws.any((w) => !_aiHas(folder, w))) continue;
      yield* [for (final w in ws) 'assets/tts/$folder/${textKey(w)}.mp3'];
    }
  }

  /// 🎙️ فایلێ دەنگێ مامۆستای بۆ ڤی دەقێ کوردی (null = نینە)
  String? kuFile(String text) => _aiHas('ku_t', text) ? 'assets/tts/ku_t/${textKey(text)}.mp3' : null;

  /// 📥 دەنگەک ل سەر مۆبایلێ دهێتە دانان (service worker دپارێزیت)
  Future<bool> keep(String asset) async {
    try {
      await rootBundle.load(asset);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// دەنگێن یاریێ ل پشتێ بار بکە دا جارا ئێکێ ژی بێ راوەستیان بن
  Future<void> warmFx() async {
    for (final n in const ['v4_tap', 'v4_pick', 'v3_correct', 'v3_wrong', 'v3_pair', 'v3_done', 'v3_whoosh', 'v3_star', 'v3_coin']) {
      try {
        final d = await rootBundle.load(_fxFile(n));
        _fxCache[n] ??= d.buffer.asUint8List(d.offsetInBytes, d.lengthInBytes);
      } catch (_) {}
    }
  }

  // ───────── 🐢 هێدی: پەیڤ ب پەیڤ ─────────
  static final tokenRe = RegExp(r"[A-Za-zÀ-ÿ]+(?:['’-][A-Za-zÀ-ÿ]+)*|\d+(?:[.,:]\d+)*");

  /// هەر پەیڤەک بتنێ و ب زەلالی دهێتە خواندن، ب بێهنڤەدانەکا کورت د ناڤبەرێ دا.
  /// false ➔ دەنگێ هەمی پەیڤان نینە (هنگێ رستە ب هێدی دهێتە لێدان)
  Future<bool> _playWords(String text, AppLanguage lang, String? gender, {double gapK = 1}) async {
    final g = (gender ?? aiGender)[0];
    final folder = '${_baseGender[lang.code] == g ? lang.code : '${lang.code}_$g'}_w';
    final ws = tokenRe.allMatches(text).toList();
    if (ws.length < 2 || ws.any((m) => !_aiHas(folder, m.group(0)!))) return false;
    final gen = _gen;
    final files = [for (final m in ws) _assetBytes('assets/tts/$folder/${textKey(m.group(0)!)}.mp3')];
    try {
      await Future.wait(files);
    } catch (_) {
      return false;
    }
    for (var k = 0; k < ws.length; k++) {
      if (gen != _gen) return true;
      final secs = await _out.play(await files[k], mime: 'audio/mpeg');
      if (gen != _gen) return true;
      // پشتی «،» و «.» کەمەکێ پتر رادوەستیت
      final after = text.substring(ws[k].end, k + 1 < ws.length ? ws[k + 1].start : text.length);
      final gap = RegExp(r'[.,!?;:–]').hasMatch(after) ? 0.42 : 0.20 * gapK;
      final last = k == ws.length - 1;
      _talkTimer?.cancel();
      now.value = SpokenNow(text, secs, DateTime.now(), offset: ws[k].start);
      speaking.value = true;
      await Future.delayed(Duration(milliseconds: ((secs + (last ? 0 : gap)) * 1000).round()));
    }
    if (gen == _gen) {
      speaking.value = false;
      now.value = null;
    }
    return true;
  }

  Future<bool> _playAsset(String asset, double rate) async {
    final g = _gen;
    try {
      final data = await _assetBytes(asset);
      if (g != _gen) return false; // پرسیار هاتە گوهۆڕین
      final secs = await _out.play(data, rate: rate, mime: 'audio/mpeg');
      if (secs > 0) _talkFor(secs, exact: true);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _playKey(String key, double rate, {String mime = 'audio/wav'}) async {
    final g = _gen;
    final b = await _box.get(key);
    if (g != _gen) return false;
    if (b is! Uint8List) return false;
    final secs = await _out.play(b, rate: rate, mime: mime);
    if (secs > 0) _talkFor(secs, exact: true);
    return true;
  }

  /// لێدانا تۆمارەکێ ب کلیلێ وێ
  Future<void> playFile(String key) async {
    await stopPlayback();
    await _playKey(key, 1.0, mime: key.startsWith('cloned/') ? 'audio/mpeg' : 'audio/wav');
  }

  /// هەر جارا دەنگ دهێتە راوەستاندن زێدە دبیت؛ دەنگەکێ کەڤن (ب درەنگی بار بوو) ئێدی لێنادەت
  int _gen = 0;
  int get playGen => _gen;

  Future<void> stopPlayback() async {
    _gen++;
    _talkTimer?.cancel();
    speaking.value = false;
    now.value = null;
    await _out.stop();
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
