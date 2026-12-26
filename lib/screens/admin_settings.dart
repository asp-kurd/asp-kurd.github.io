import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;

import '../data/kurs.dart' show Kurs;
import '../services/app_settings.dart';
import '../services/backend.dart';
import '../services/push_stub.dart' if (dart.library.js_interop) '../services/push_web.dart' show openExternal;
import '../ui.dart';

part 'admin_buyers.dart';

// ⚙️ ڕێکخستنێن ئەدمینی: مال، ژمارە (خەلات / دل / هەڤال)، و Pro

class AdminTile {
  final String emoji, title, sub;
  final VoidCallback onTap;
  final int badge;
  const AdminTile(this.emoji, this.title, this.sub, this.onTap, {this.badge = 0});
}

class AdminHome extends StatelessWidget {
  final bool loading;
  final String? error;
  final List<(int, String, Color)> stats;
  final List<(String, List<AdminTile>)> groups;
  final int unread;
  const AdminHome({super.key, required this.loading, this.error, required this.stats, required this.groups, this.unread = 0});

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (_, c) {
        final cols = c.maxWidth > 900 ? 4 : (c.maxWidth > 600 ? 3 : 2);
        return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 40), children: [
          if (error != null) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text('⚠️ $error', style: const TextStyle(color: AppColors.red))),
          Row(children: [
            for (final (k, (v, t, col)) in stats.indexed) ...[
              if (k > 0) const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(color: col.withValues(alpha: .15), borderRadius: BorderRadius.circular(16)),
                  child: Column(children: [
                    Text(loading ? '…' : '$v', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: col)),
                    Text(t, style: TextStyle(fontSize: 12.5, color: AppColors.fg70)),
                  ]),
                ),
              ),
            ],
          ]),
          for (final (title, tiles) in groups) ...[
            Padding(
              padding: const EdgeInsets.only(top: 22, bottom: 10),
              child: Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.goldText)),
            ),
            GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, mainAxisSpacing: 10, crossAxisSpacing: 10, mainAxisExtent: 124),
              children: [for (final t in tiles) _tile(t)],
            ),
          ],
        ]);
      });

  Widget _tile(AdminTile t) => Pressable(
        onTap: t.onTap,
        face: AppColors.card,
        lip: AppColors.optionLip,
        border: AppColors.fg12,
        radius: 20,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
        alignment: AlignmentDirectional.topStart,
        child: Stack(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            EmojiPic(t.emoji, size: 38),
            const SizedBox(height: 6),
            Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: AppColors.fg)),
            Text(t.sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: AppColors.fg60)),
          ]),
          if (t.badge > 0)
            PositionedDirectional(
              top: 0,
              end: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: AppColors.red, borderRadius: BorderRadius.circular(12)),
                child: Text('${t.badge}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13)),
              ),
            ),
        ]),
      );
}

void _snack(BuildContext c, String? err) => ScaffoldMessenger.of(c).showSnackBar(SnackBar(
    backgroundColor: err == null ? AppColors.green : AppColors.red,
    content: Text(err == null ? 'هاتە پاراستن ✓ دەمێ فێرخواز ئەپێ ڤەدکەت دگەهیتێ.' : 'نەهاتە پاراستن: $err',
        textDirection: TextDirection.rtl, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800))));

/// 🔢 ڕێزەکا ژمارەیێ: − ژمارە + (ل ژمارەیێ بدە دا بنڤیسی)
class CfgRow extends StatelessWidget {
  final CfgItem c;
  final int value;
  final ValueChanged<int> onChanged;
  const CfgRow({super.key, required this.c, required this.value, required this.onChanged});

  Future<void> _type(BuildContext context) async {
    final t = TextEditingController(text: '$value');
    final v = await showDialog<int>(
      context: context,
      builder: (x) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text(c.ku),
          content: TextField(
            controller: t,
            autofocus: true,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
            decoration: InputDecoration(helperText: '\u2066${c.min} – ${c.max}\u2069 ${c.unit}'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(x), child: const Text('بەردان')),
            FilledButton(onPressed: () => Navigator.pop(x, int.tryParse(t.text.trim())), child: const Text('باشە')),
          ],
        ),
      ),
    );
    if (v != null) onChanged(v.clamp(c.min, c.max));
  }

  @override
  Widget build(BuildContext context) {
    final changed = value != c.def;
    Widget b(IconData i, int d) {
      final to = (value + d).clamp(c.min, c.max);
      return SizedBox(
        width: 42,
        height: 42,
        child: Pressable(
          onTap: to == value ? null : () => onChanged(to),
          face: AppColors.cardAlt,
          lip: AppColors.optionLip,
          border: AppColors.fg12,
          radius: 13,
          depth: 3,
          padding: EdgeInsets.zero,
          alignment: Alignment.center,
          child: Icon(i, color: to == value ? AppColors.fg30 : AppColors.accent),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: changed ? AppColors.accent : AppColors.fg12, width: changed ? 2 : 1.4)),
      child: Row(children: [
        EmojiPic(c.emoji, size: 30),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c.ku, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, height: 1.4, color: AppColors.fg)),
            if (c.hint.isNotEmpty) Text(c.hint, style: TextStyle(fontSize: 12, color: AppColors.fg54)),
            if (changed)
              GestureDetector(
                onTap: () => onChanged(c.def),
                child: Text('بنەڕەت: ${c.def} ↺', style: TextStyle(fontSize: 12.5, color: AppColors.accent, fontWeight: FontWeight.w700)),
              ),
          ]),
        ),
        const SizedBox(width: 8),
        b(Icons.remove_rounded, -c.step),
        GestureDetector(
          onTap: () => _type(context),
          child: SizedBox(
            width: 62,
            child: Column(children: [
              FittedBox(child: Text('$value', textDirection: TextDirection.ltr, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: AppColors.fg))),
              if (c.unit.isNotEmpty) Text(c.unit, style: TextStyle(fontSize: 10.5, color: AppColors.fg54)),
            ]),
          ),
        ),
        b(Icons.add_rounded, c.step),
      ]),
    );
  }
}

class _Switch extends StatelessWidget {
  final String emoji, title, sub;
  final bool v;
  final ValueChanged<bool> on;
  const _Switch(this.emoji, this.title, this.sub, this.v, this.on);
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 9),
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: v ? AppColors.green : AppColors.fg12, width: v ? 2 : 1.4)),
        child: Material(
          color: Colors.transparent,
          child: SwitchListTile(
            value: v,
            onChanged: on,
            secondary: EmojiPic(emoji, size: 32),
            title: Text(title, style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.fg)),
            subtitle: sub.isEmpty ? null : Text(sub, style: TextStyle(fontSize: 12.5, color: AppColors.fg60)),
          ),
        ),
      );
}

class _SaveBar extends StatelessWidget {
  final bool dirty, busy;
  final VoidCallback onSave;
  const _SaveBar({required this.dirty, required this.busy, required this.onSave});
  @override
  Widget build(BuildContext context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
          child: SizedBox(width: double.infinity, child: BigButton(label: busy ? '…' : (dirty ? 'بپارێزە' : 'هاتییە پاراستن ✓'), onPressed: dirty && !busy ? onSave : null)),
        ),
      );
}

/// 🔢 لاپەڕێ ژمارەیان
class SettingsPage extends StatefulWidget {
  final String title;
  final List<(String, List<CfgItem>)> groups;
  final bool hearts;
  const SettingsPage({super.key, required this.title, required this.groups, this.hearts = false});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final Map<String, int> v = {for (final (_, g) in widget.groups) for (final c in g) c.key: Cfg.i(c.key)};
  bool free = Cfg.flag('hearts_free');
  bool dirty = false, busy = false;

  Future<void> _save() async {
    setState(() => busy = true);
    final e = await Cfg.save({...v, if (widget.hearts) 'hearts_free': free});
    if (!mounted) return;
    setState(() {
      busy = false;
      dirty = e != null;
    });
    _snack(context, e);
  }

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(title: Text(widget.title)),
          bottomNavigationBar: _SaveBar(dirty: dirty, busy: busy, onSave: _save),
          body: ListView(padding: const EdgeInsets.fromLTRB(16, 10, 16, 20), children: [
            if (widget.hearts) ...[
              _Switch('❤️', 'دل بێ سنۆر بۆ هەمییان', 'کەس ناراوەستیت', free, (x) => setState(() {
                    free = x;
                    dirty = true;
                  })),
              const SizedBox(height: 6),
            ],
            for (final (t, g) in widget.groups)
              Opacity(
                opacity: widget.hearts && free ? .4 : 1,
                child: IgnorePointer(
                  ignoring: widget.hearts && free,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Padding(padding: const EdgeInsets.only(top: 6, bottom: 9), child: Text(t, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: AppColors.goldText))),
                    for (final c in g)
                      CfgRow(
                          c: c,
                          value: v[c.key]!,
                          onChanged: (n) => setState(() {
                                v[c.key] = n;
                                dirty = true;
                              })),
                  ]),
                ),
              ),
            if (widget.hearts && !free)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('هەر پرسیارەک ١ دل دبەت. د رۆژێ دا دل نوو نابن، تنێ دیاریا پیکۆی. رۆژا پاشتر هەمی تژی دبن. یاری، پەرتووک و هەڤال دلان نابەن.', style: TextStyle(color: AppColors.fg60, height: 1.6)),
              ),
          ]),
        ),
      );
}

String _date(DateTime d) => '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';

/// چەند هەیڤ؟ ➔ بەروار (null = بەردان)
Future<String?> _pickMonths(BuildContext context, String name, DateTime? from) {
  final now = DateTime.now(), base = from != null && from.isAfter(now) ? from : now;
  return showDialog<String>(
    context: context,
    builder: (c) => Directionality(
      textDirection: TextDirection.rtl,
      child: SimpleDialog(title: Text('👑 Super ASP بۆ $name'), children: [
        for (final (m, t) in const [(1, 'هەیڤەک'), (3, '٣ هەیڤ'), (6, '٦ هەیڤ'), (12, 'سالەک'), (1200, 'هەر و هەر')])
          SimpleDialogOption(
              onPressed: () => Navigator.pop(c, m == 1200 ? '2099-12-31' : _date(DateTime(base.year, base.month + m, min(base.day, 28)))),
              child: Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(t, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)))),
      ]),
    ),
  );
}

/// ⭐ Pro: ڤەکرن/گرتن، بها، رێکا پارەدانێ، تایبەتمەندی، ئەندام
class ProAdminPage extends StatefulWidget {
  final List<Map<String, dynamic>> learners;
  final bool demo;
  const ProAdminPage({super.key, required this.learners, this.demo = false});
  @override
  State<ProAdminPage> createState() => _ProAdminPageState();
}

class _ProAdminPageState extends State<ProAdminPage> {
  bool on = Pro.shown, freeHearts = Cfg.flag('pro_hearts', true), dirty = false, busy = false;
  int mult = Cfg.i('pro_mult');
  late final price = TextEditingController(text: Cfg.text('pro_price')),
      pay = TextEditingController(text: Cfg.text('pro_pay')),
      wa = TextEditingController(text: Cfg.text('pro_wa'));
  final Map<String, int> free = {for (final c in Cfg.free) c.key: Cfg.i(c.key)};
  List<Map<String, dynamic>>? members;
  String? err;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (widget.demo) return setState(() => members = [{'learner_id': 'x', 'until': '2027-03-24'}]);
    try {
      members = await Backend.instance.adminPros();
      err = null;
    } catch (e) {
      err = '$e';
    }
    if (mounted) setState(() {});
  }

  Future<void> _save() async {
    if (on && wa.text.trim().isNotEmpty && Pro.waNumber(wa.text).isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ژمارا واتسابێ دروست نینە. بۆ نموونە: 0750 000 0000')));
      return;
    }
    setState(() => busy = true);
    // 🤝 جارا ئێکێ: ئەوێن نوکە هەین هەر Pro دمینن (بەری قفل دهێتە دانان)
    String? e, since = Cfg.text('pro_since');
    int? kept;
    if (on && since.isEmpty) {
      kept = await Backend.instance.adminKeepExisting();
      if (kept == null) {
        e = 'keep';
      } else {
        since = DateTime.now().toUtc().toIso8601String();
      }
    }
    e ??= await Cfg.save({
      'pro_on': on,
      'pro_since': since,
      'pro_hearts': freeHearts,
      'pro_mult': mult,
      'pro_price': price.text.trim(),
      'pro_pay': pay.text.trim(),
      'pro_wa': wa.text.trim(),
      ...free,
    });
    if (!mounted) return;
    if (kept != null && e == null) _load();
    setState(() {
      busy = false;
      dirty = e != null;
    });
    _snack(context, e);
  }

  String _name(String id) => '${widget.learners.where((l) => l['id'] == id).firstOrNull?['name'] ?? '؟'}';

  Future<void> _add() async {
    final have = {for (final m in members ?? const []) m['learner_id']};
    var q = '';
    final l = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      builder: (c) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (c, set) => SizedBox(
            height: MediaQuery.sizeOf(c).height * .8,
            child: Column(children: [
              Padding(
                  padding: const EdgeInsets.all(14),
                  child: TextField(onChanged: (v) => set(() => q = v), decoration: const InputDecoration(hintText: 'ناڤی بنڤیسە…', prefixIcon: Icon(Icons.search)))),
              Expanded(
                child: ListView(children: [
                  for (final x in widget.learners)
                    if (!have.contains(x['id']) && '${x['name']}'.toLowerCase().contains(q.toLowerCase()))
                      ListTile(title: Text('${x['name']}'), subtitle: Text('${x['city'] ?? ''}'), onTap: () => Navigator.pop(c, x)),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
    if (l == null || !mounted) return;
    final d = await _pickMonths(context, '${l['name']}', null);
    if (d == null || !mounted) return;
    final e = await Backend.instance.adminSetPro('${l['id']}', d);
    if (mounted) _snack(context, e);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    void ch(VoidCallback f) => setState(() {
          f();
          dirty = true;
        });
    Widget field(String label, String hint, TextEditingController c, int lines) => Padding(
          padding: const EdgeInsets.only(bottom: 11),
          child: TextField(
            controller: c,
            maxLines: lines,
            onChanged: (_) => dirty ? null : setState(() => dirty = true),
            decoration: InputDecoration(labelText: label, hintText: hint, filled: true, fillColor: AppColors.card, border: OutlineInputBorder(borderRadius: BorderRadius.circular(16))),
          ),
        );
    Widget head(String t) => Padding(padding: const EdgeInsets.only(top: 14, bottom: 9), child: Text(t, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: AppColors.goldText)));
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('Super ASP')),
        bottomNavigationBar: _SaveBar(dirty: dirty, busy: busy, onSave: _save),
        body: ListView(padding: const EdgeInsets.fromLTRB(16, 10, 16, 20), children: [
          _Switch('⭐', 'Super ASP و قفل', on ? 'ڤەکرییە: کەسێن نوو تنێ پشکا بێ پارە دبینن' : 'گرتییە: هەمی تشت بۆ هەمییان ڤەکرییە', on, (x) => ch(() => on = x)),
          Text('ئەو کەسێن بەری ڤەکرنێ د ئەپی دا بوون، هەر و هەر Super دمینن.', style: TextStyle(fontSize: 13, color: AppColors.fg60, height: 1.6)),
          head('ئەپێ وەکی … ببینە'),
          SegmentedButton<int>(
            segments: const [ButtonSegment(value: 2, label: Text('وەکی خۆ')), ButtonSegment(value: 0, label: Text('ئاسایی')), ButtonSegment(value: 1, label: Text('Super'))],
            selected: {Pro.test == null ? 2 : Pro.test! ? 1 : 0},
            onSelectionChanged: (x) async {
              await Pro.view(x.first == 2 ? null : x.first == 1);
              if (mounted) setState(() {});
            },
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text('تنێ ل سەر ڤێ مۆبایلێ: دا تو ببینی کەسێ ئاسایی و کەسێ Super چ دبینن. پاشی بزڤڕینە «وەکی خۆ».', style: TextStyle(fontSize: 13, color: AppColors.fg60, height: 1.6)),
          ),
          head('واتساب'),
          field('ژمارا واتسابێ', '0750 000 0000', wa, 1),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              icon: const Icon(Icons.chat_rounded, color: Color(0xFF1FAF55)),
              label: const Text('تاقی بکە'),
              onPressed: () {
                final l = Pro.waLink(wa.text, 'سلاڤ، ئەز Super ASP دخوازم ⭐');
                l.isEmpty ? ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('پێشی ژمارەکا دروست بنڤیسە.'))) : openExternal(l);
              },
            ),
          ),
          head('بێ Super چەند ڤەکرییە؟'),
          for (final c in Cfg.free) CfgRow(c: c, value: free[c.key]!, onChanged: (x) => ch(() => free[c.key] = x)),
          head('Super چ ددەت؟'),
          _Switch('❤️', 'دل بێ سنۆر', '', freeHearts, (x) => ch(() => freeHearts = x)),
          CfgRow(c: Cfg.pro.first, value: mult, onChanged: (x) => ch(() => mult = x)),
          Text('+ هەمی وانە، کتێب، یاری، رێزمان و ئەزموون، هەمی کاراکتەر، جلکێن پیکۆی، قەشا، دەنگ ل سەر مۆبایلێ، و تاجا 👑 ل رەخ ناڤی.', style: TextStyle(fontSize: 13, color: AppColors.fg60, height: 1.6)),
          head('پارەدان'),
          field('بها', 'بۆ نموونە: ٥٬٠٠٠ دینار / هەیڤ', price, 1),
          field('چاوا پارە بدەن؟', 'بۆ نموونە: FastPay بۆ ژمارا … بهنێرە، و وێنەیێ وەسلێ بۆ مە فرێکە.', pay, 3),
          Text('فێرخواز ل دوگمەیێ ددەت، واتساب ب نامەیەکا بەرهەڤ ڤەدبیت، و داخواز ل «گفتوگۆ» ژی دیار دبیت. پاشی تو ل ڤێرێ Super ددەیێ.', style: TextStyle(fontSize: 13, color: AppColors.fg60, height: 1.6)),
          head('ئەندامێن Super${members == null ? '' : ' (${members!.length})'}'),
          if (err != null) const Text('ئەندام نەهاتنە خواندن.', style: TextStyle(color: AppColors.red)),
          for (final m in members ?? const <Map<String, dynamic>>[])
            Card(
              color: AppColors.card,
              child: ListTile(
                leading: const EmojiPic('⭐', size: 30),
                title: Text(widget.demo ? 'ئاڤین' : _name('${m['learner_id']}'), style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text('${m['until']}'.startsWith('2099') ? 'هەر و هەر' : 'هەتا \u2066${m['until']}\u2069'),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(
                      tooltip: 'درێژ بکە',
                      icon: const Icon(Icons.more_time_rounded),
                      onPressed: () async {
                        final d = await _pickMonths(context, _name('${m['learner_id']}'), DateTime.tryParse('${m['until']}'));
                        if (d == null) return;
                        final e = await Backend.instance.adminSetPro('${m['learner_id']}', d);
                        if (context.mounted) _snack(context, e);
                        _load();
                      }),
                  IconButton(
                      tooltip: 'ژێببە',
                      icon: const Icon(Icons.close_rounded, color: AppColors.red),
                      onPressed: () async {
                        final e = await Backend.instance.adminRemovePro('${m['learner_id']}');
                        if (context.mounted) _snack(context, e);
                        _load();
                      }),
                ]),
              ),
            ),
          const SizedBox(height: 8),
          BigButton(label: 'Super بدە فێرخوازەکێ', icon: Icons.person_add_rounded, color: AppColors.gold, onPressed: _add),
        ]),
      ),
    );
  }
}

/// ⭐ د لاپەڕێ فێرخوازی دا
class ProLearnerCard extends StatefulWidget {
  final String id, name;
  const ProLearnerCard({super.key, required this.id, required this.name});
  @override
  State<ProLearnerCard> createState() => _ProLearnerCardState();
}

class _ProLearnerCardState extends State<ProLearnerCard> {
  String? until;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final l = await Backend.instance.adminPros();
      until = l.where((m) => m['learner_id'] == widget.id).firstOrNull?['until'] as String?;
    } catch (_) {}
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => Card(
        color: AppColors.card,
        child: ListTile(
          leading: const EmojiPic('⭐', size: 34),
          title: const Text('Super ASP'),
          subtitle: Text(until == null ? 'نینە' : (until!.startsWith('2099') ? 'هەر و هەر' : 'هەتا \u2066$until\u2069')),
          trailing: FilledButton(
            onPressed: () async {
              final d = await _pickMonths(context, widget.name, until == null ? null : DateTime.tryParse(until!));
              if (d == null) return;
              final e = await Backend.instance.adminSetPro(widget.id, d);
              if (context.mounted) _snack(context, e);
              _load();
            },
            child: Text(until == null ? 'بدە' : 'درێژ بکە'),
          ),
        ),
      );
}
