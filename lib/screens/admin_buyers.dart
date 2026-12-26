part of 'admin_settings.dart';

/// 🛒 کتێب کرین: ئیمەیل + پاسوورد + ناڤەک ژ دەڤ ئەدمینی + کیژ کتێب. تنێ ئەدمین دبینیت.
const _ever = '2099-12-31';
String _untilKu(String u) => u.startsWith('2099') ? 'هەر و هەر' : 'هەتا \u2066$u\u2069';
bool _over(String u) => DateTime.tryParse(u)?.isBefore(DateTime.now().subtract(const Duration(days: 1))) ?? false;

/// پاسووردەک ب ساناهی دهێتە خواندن (بێ 0/o، 1/l)
String _newPass() {
  const c = 'abcdefghjkmnpqrstuvwxyz', d = '23456789';
  final r = Random.secure();
  return [for (var i = 0; i < 5; i++) c[r.nextInt(c.length)], for (var i = 0; i < 4; i++) d[r.nextInt(d.length)]].join();
}

/// نامەیا بەرهەڤ بۆ کڕیاری (واتساب / کۆپی)
String buyerMessage({required String name, required String email, String? password, required Iterable<String> books}) {
  final mine = [for (final s in Kurs.shelf) if (books.contains(s.$1)) s];
  return [
    'سلاڤ${name.trim().isEmpty ? '' : ' ${name.trim()}'} 👋',
    'کتێبا تە ڤەکری یە: ${mine.map((s) => s.$3).join('، ')}',
    '',
    '١. ب کامیرا مۆبایلێ QR ـا ناڤ کتێبێ سکان بکە${mine.isEmpty ? '' : '، یان ڤێ لینکێ ڤەکە: ${mine.first.$4}'}',
    '٢. ل «کتێبا من ڤەکە» بدە',
    '٣. ڤان بنڤیسە:',
    'ئیمەیل: $email',
    password == null ? 'پاسوورد: یێ تە بەرێ هەی' : 'پاسوورد: $password',
    '',
    'پاشی ناڤ و دەنگێ خۆ هەلبژێرە و دەستپێبکە 📗',
  ].join('\n');
}

class BuyersPage extends StatefulWidget {
  final bool demo;
  const BuyersPage({super.key, this.demo = false});
  @override
  State<BuyersPage> createState() => _BuyersPageState();
}

class _BuyersPageState extends State<BuyersPage> {
  List<Map<String, dynamic>>? list;
  String? err;
  String q = '';
  bool lock = Cfg.flag('books_lock'), busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (widget.demo) {
      return setState(() => list = [
            {'id': '1', 'name': 'هەڤال، زاخۆ', 'email': 'heval@example.com', 'made': true, 'learner': 'Heval', 'books': {'de-a1': _ever, 'de-a2': _ever}},
            {'id': '2', 'name': 'دلین', 'email': 'dilin@example.com', 'made': true, 'learner': null, 'books': {'en-a1-uk': '2027-06-26'}},
            {'id': '3', 'name': 'سەمەد', 'email': 'samad@example.com', 'made': false, 'learner': 'Samad', 'books': {'de-b1': '2026-12-01'}},
          ]);
    }
    try {
      final l = await Backend.instance.adminBuyers();
      if (!mounted) return;
      setState(() {
        list = l;
        err = null;
      });
    } catch (e) {
      if (mounted) setState(() => err = '$e');
    }
  }

  Future<void> _setLock(bool v) async {
    setState(() {
      lock = v;
      busy = true;
    });
    final e = widget.demo ? null : await Cfg.save({'books_lock': v});
    if (!mounted) return;
    setState(() {
      busy = false;
      if (e != null) lock = !v;
    });
    _snack(context, e);
  }

  Future<void> _edit([Map<String, dynamic>? b]) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => BuyerEditPage(buyer: b)));
    _load();
  }

  Widget _card(Map<String, dynamic> b) {
    final books = Map<String, dynamic>.from(b['books'] as Map? ?? {});
    final name = '${b['name'] ?? ''}'.trim(), learner = '${b['learner'] ?? ''}'.trim();
    return Card(
      color: AppColors.card,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: AppColors.fg12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: widget.demo ? null : () => _edit(b),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 10, 13),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(child: Text(name.isEmpty ? (learner.isEmpty ? 'بێ ناڤ' : learner) : name, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: AppColors.fg))),
              Icon(Icons.edit_rounded, size: 20, color: AppColors.fg38),
            ]),
            Text('${b['email']}', textDirection: TextDirection.ltr, textAlign: TextAlign.right, style: TextStyle(fontSize: 14, color: AppColors.fg70)),
            const SizedBox(height: 3),
            Text(learner.isEmpty ? '⏳ هێشتا نەچوویە ژوور' : '✅ د ئەپی دا: $learner', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: learner.isEmpty ? AppColors.orange : AppColors.green)),
            const SizedBox(height: 8),
            Wrap(spacing: 7, runSpacing: 7, children: [
              for (final s in Kurs.shelf)
                if (books[s.$1] case final String u)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
                    decoration: BoxDecoration(color: (_over(u) ? AppColors.red : AppColors.gold).withValues(alpha: .15), borderRadius: BorderRadius.circular(14), border: Border.all(color: _over(u) ? AppColors.red : AppColors.gold)),
                    child: Text(u.startsWith('2099') ? s.$2 : '${s.$2} · ${_over(u) ? 'خلاس بوو' : _untilKu(u)}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.fg)),
                  ),
              if (books.isEmpty) Text('چ کتێب نینن', style: TextStyle(fontSize: 13, color: AppColors.fg54)),
            ]),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = [for (final b in list ?? const <Map<String, dynamic>>[]) if (q.isEmpty || '${b['name']} ${b['email']} ${b['learner']}'.toLowerCase().contains(q.toLowerCase())) b];
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('کتێب کرین')),
        body: RefreshIndicator(
          onRefresh: _load,
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 10, 16, 30), children: [
            BigButton(label: 'کڕیارەکێ زێدە بکە', icon: Icons.person_add_alt_1_rounded, onPressed: () => _edit()),
            const SizedBox(height: 14),
            AbsorbPointer(
              absorbing: busy,
              child: _Switch('🔒', 'کتێب تنێ بۆ کڕیاران',
                  Pro.shown ? 'Super ASP ڤەکرییە، لەوما کتێب هەر قفلکرینە' : (lock ? 'ڤەکرییە: کتێبێ تنێ کڕیار و Super دبینن. یێن دی ${Cfg.i('free_book')} وانێن ئێکێ دبینن' : 'گرتییە: نوکە هەمی کتێب بۆ هەمییان ڤەکرینە'), lock, _setLock),
            ),
            const SizedBox(height: 6),
            if ((list?.length ?? 0) > 5)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TextField(onChanged: (v) => setState(() => q = v), decoration: const InputDecoration(hintText: 'ناڤ یان ئیمەیل…', prefixIcon: Icon(Icons.search))),
              ),
            if (err != null) ...[
              Text(err!.contains('404') ? 'ئەڤ پشکە ل سێرڤەری هێشتا نەهاتییە ڤەکرن. هەتا هینگێ کڕیار ناهێنە زێدەکرن.' : 'لیست نەهاتە خواندن. ئینتەرنێتێ بپشکنە و دیسا تاقی بکە.', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.red, fontWeight: FontWeight.w700)),
              TextButton(onPressed: _load, child: const Text('دیسا')),
            ] else if (list == null)
              const Padding(padding: EdgeInsets.all(30), child: Center(child: CircularProgressIndicator()))
            else if (list!.isEmpty)
              Padding(padding: const EdgeInsets.all(26), child: Text('هێشتا چ کڕیار نینن.', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: AppColors.fg54))),
            for (final b in l) _card(b),
          ]),
        ),
      ),
    );
  }
}

class BuyerEditPage extends StatefulWidget {
  final Map<String, dynamic>? buyer;
  const BuyerEditPage({super.key, this.buyer});
  @override
  State<BuyerEditPage> createState() => _BuyerEditPageState();
}

class _BuyerEditPageState extends State<BuyerEditPage> {
  late final b = widget.buyer;
  late final name = TextEditingController(text: '${b?['name'] ?? ''}'), email = TextEditingController(text: '${b?['email'] ?? ''}'), pass = TextEditingController(text: b == null ? _newPass() : '');
  late final Map<String, String> books = {for (final e in ((b?['books'] as Map?) ?? const {}).entries) '${e.key}': '${e.value}'};
  int months = 0; // 0 = هەر و هەر
  bool busy = false;
  String? error;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    pass.dispose();
    super.dispose();
  }

  String get _until {
    if (months == 0) return _ever;
    final n = DateTime.now();
    return _date(DateTime(n.year, n.month + months, min(n.day, 28)));
  }

  Future<void> _save() async {
    if (b == null) {
      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$').hasMatch(email.text.trim())) return setState(() => error = 'ئیمەیلەکا دروست بنڤیسە');
      if (pass.text.length < 6) return setState(() => error = 'پاسوورد دڤێت ب کێمی ٦ پیت بیت');
    }
    if (books.isEmpty) return setState(() => error = 'کێمتر کتێبەکێ هەلبژێرە');
    setState(() {
      busy = true;
      error = null;
    });
    final api = Backend.instance;
    String? e;
    var existed = false;
    if (b == null) {
      (e, existed) = await api.adminBuyerAdd(email: email.text, password: pass.text, name: name.text, books: books);
    } else {
      e = await api.adminBuyerSet('${b!['id']}', name.text, books);
    }
    if (!mounted) return;
    setState(() {
      busy = false;
      error = e;
    });
    if (e != null) return;
    if (b == null) {
      await _message(existed ? null : pass.text, existed);
      if (mounted) Navigator.pop(context);
    } else {
      _snack(context, null);
      Navigator.pop(context);
    }
  }

  /// ✉️ نامەیا بەرهەڤ: کۆپی یان واتساب
  Future<void> _message(String? password, bool existed) {
    final t = buyerMessage(name: name.text, email: email.text.trim().toLowerCase(), password: password, books: books.keys);
    return showDialog<void>(
      context: context,
      builder: (c) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('بەرهەڤە ✓'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(
                  existed
                      ? 'ئەڤ ئیمەیلە بەری نوکە هەژمار هەبوو. کتێب لێ هاتنە ڤەکرن، و ب پاسووردێ خۆ یێ کەڤن دچیتە ژوور.'
                      : password == null
                          ? 'ڤێ نامەیێ بۆ کڕیاری بهنێرە:'
                          : 'ڤێ نامەیێ بۆ کڕیاری بهنێرە. پاسوورد پاشی ناهێتە دیتن، لەوما نوکە بهنێرە یان بنڤیسە.',
                  style: TextStyle(height: 1.7, fontWeight: FontWeight.w700, color: AppColors.fg)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.fg12)),
                child: SelectableText(t, style: TextStyle(fontSize: 14, height: 1.7, color: AppColors.fg)),
              ),
            ]),
          ),
          actions: [
            TextButton(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: t));
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('هاتە کۆپیکرن ✓')));
                },
                child: const Text('کۆپی')),
            TextButton(onPressed: () => openExternal('https://wa.me/?text=${Uri.encodeComponent(t)}'), child: const Text('واتساب')),
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('خلاس')),
          ],
        ),
      ),
    );
  }

  Future<void> _password() async {
    final c = TextEditingController(text: _newPass());
    final p = await showDialog<String>(
      context: context,
      builder: (d) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('پاسووردێ نوی'),
          content: TextField(controller: c, textDirection: TextDirection.ltr, autocorrect: false),
          actions: [TextButton(onPressed: () => Navigator.pop(d), child: const Text('نە')), TextButton(onPressed: () => Navigator.pop(d, c.text.trim()), child: const Text('بگوهۆڕە'))],
        ),
      ),
    );
    if (p == null || !mounted) return;
    setState(() => busy = true);
    final e = await Backend.instance.adminBuyerPassword('${b!['id']}', p);
    if (!mounted) return;
    setState(() {
      busy = false;
      error = e;
    });
    if (e == null) await _message(p, false);
  }

  Future<void> _remove() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('کتێبان ژێ بستینە؟'),
          content: const Text('ژ لیستا کڕیاران دەردکەڤیت و کتێبێن وی قفل دبن. هەژمار و پێشکەفتنا وی دمینن.'),
          actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('نە')), TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('بەلێ', style: TextStyle(color: AppColors.red)))],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => busy = true);
    final e = await Backend.instance.adminBuyerRemove('${b!['id']}');
    if (!mounted) return;
    if (e == null) return Navigator.pop(context);
    setState(() {
      busy = false;
      error = e;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget head(String t) => Padding(padding: const EdgeInsets.only(top: 16, bottom: 9), child: Text(t, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: AppColors.goldText)));
    InputDecoration dec(String l, String h, {Widget? end}) => InputDecoration(labelText: l, hintText: h, suffixIcon: end, filled: true, fillColor: AppColors.card, border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)));
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: Text(b == null ? 'کڕیارێ نوی' : 'کڕیار')),
        body: ListView(padding: const EdgeInsets.fromLTRB(16, 10, 16, 30), children: [
          TextField(controller: name, decoration: dec('ناڤ (تنێ بۆ تە، دا بزانی کییە)', 'بۆ نموونە: هەڤال، زاخۆ')),
          const SizedBox(height: 12),
          TextField(controller: email, readOnly: b != null, keyboardType: TextInputType.emailAddress, autocorrect: false, textDirection: TextDirection.ltr, decoration: dec('ئیمەیل', 'name@gmail.com')),
          if (b == null) ...[
            const SizedBox(height: 12),
            TextField(
              controller: pass,
              autocorrect: false,
              textDirection: TextDirection.ltr,
              decoration: dec('پاسوورد', '', end: IconButton(tooltip: 'ئێکێ دی', icon: const Icon(Icons.casino_rounded), onPressed: () => setState(() => pass.text = _newPass()))),
            ),
          ],
          head('کیژ کتێب؟'),
          for (final s in Kurs.shelf)
            Container(
              margin: const EdgeInsets.only(bottom: 7),
              decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: books.containsKey(s.$1) ? AppColors.green : AppColors.fg12, width: books.containsKey(s.$1) ? 2 : 1.3)),
              child: Material(
                color: Colors.transparent,
                child: CheckboxListTile(
                  value: books.containsKey(s.$1),
                  dense: true,
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: (v) => setState(() => v == true ? books[s.$1] = _until : books.remove(s.$1)),
                  title: Text(s.$2, style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900, color: AppColors.fg)),
                  subtitle: books.containsKey(s.$1) ? Text(_untilKu(books[s.$1]!), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _over(books[s.$1]!) ? AppColors.red : AppColors.green)) : null,
                ),
              ),
            ),
          head('هەتا کەنگی؟'),
          SegmentedButton<int>(
            showSelectedIcon: false,
            segments: const [ButtonSegment(value: 0, label: Text('هەر و هەر')), ButtonSegment(value: 6, label: Text('٦ هەیڤ')), ButtonSegment(value: 12, label: Text('سالەک'))],
            selected: {months},
            onSelectionChanged: (x) => setState(() {
              months = x.first;
              for (final k in books.keys.toList()) {
                books[k] = _until;
              }
            }),
          ),
          if (error != null) Padding(padding: const EdgeInsets.only(top: 14), child: Text(error!, style: const TextStyle(color: AppColors.red, fontWeight: FontWeight.w800))),
          const SizedBox(height: 18),
          busy ? const Center(child: CircularProgressIndicator()) : BigButton(label: b == null ? 'زێدە بکە' : 'بپارێزە', onPressed: _save),
          if (b != null && !busy) ...[
            const SizedBox(height: 12),
            if (b!['made'] == true) TextButton.icon(onPressed: _password, icon: const Icon(Icons.key_rounded), label: const Text('پاسووردەکێ نوی بدە')),
            TextButton.icon(onPressed: _remove, icon: const Icon(Icons.delete_outline_rounded, color: AppColors.red), label: const Text('کتێبان ژێ بستینە', style: TextStyle(color: AppColors.red))),
          ],
        ]),
      ),
    );
  }
}
