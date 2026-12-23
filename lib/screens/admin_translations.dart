import 'package:flutter/material.dart';

import '../data/tr_fixes.dart';
import '../models.dart';
import '../services/voice_service.dart';
import '../ui.dart';

/// ✅ پشکنینا وەرگێڕانێ (ئەدمین): ئەلمانی + کوردی ➔ ب ئێک تبل «دروستە» یان چاک بکە
class TranslationReviewTab extends StatefulWidget {
  final bool offline; // تاقیکرن (بێ سێرڤەر)
  const TranslationReviewTab({super.key, this.offline = false});

  @override
  State<TranslationReviewTab> createState() => _TranslationReviewTabState();
}

class _TranslationReviewTabState extends State<TranslationReviewTab> with AutomaticKeepAliveClientMixin {
  List<TrItem>? all;
  int filter = 0; // ٠ دوودلی · ١ نەهاتینە دیتن · ٢ چاککری · ٣ هەمی
  String? group;
  String query = '';
  String? editing;
  final ctrl = TextEditingController();
  final busy = <String>{};

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!widget.offline) await TrFixes.load(fresh: true);
    final l = await loadTrItems();
    if (mounted) setState(() => all = l);
  }

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  Future<void> _save(TrItem t, String text) async {
    final v = text.trim() == t.ku ? '' : text.trim();
    final old = TrFixes.items[t.id];
    setState(() {
      busy.add(t.id);
      editing = null;
    });
    String? err;
    if (widget.offline) {
      TrFixes.items[t.id] = [v, 1];
    } else {
      try {
        err = await TrFixes.set(t.id, v, ok: true);
      } catch (e) {
        err = '$e';
      }
    }
    if (!mounted) return;
    setState(() => busy.remove(t.id));
    if (err != null) {
      setState(() => old == null ? TrFixes.items.remove(t.id) : TrFixes.items[t.id] = old);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: AppColors.red, content: Text('نەهاتە پاراستن: $err')));
    }
  }

  bool _fixed(TrItem t) => TrFixes.apply(t.id, t.ku) != t.ku;

  List<TrItem> get _shown {
    final q = query.trim().toLowerCase();
    return [
      for (final t in all ?? const <TrItem>[])
        if (group == null || t.group == group)
          if (q.isEmpty || t.de.toLowerCase().contains(q) || TrFixes.apply(t.id, t.ku).contains(q))
            if (switch (filter) { 0 => t.doubt && !TrFixes.approved(t.id), 1 => !TrFixes.approved(t.id), 2 => _fixed(t), _ => true }) t
    ];
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final a = all;
    if (a == null) return const Center(child: CircularProgressIndicator());
    final ok = a.where((t) => TrFixes.approved(t.id)).length;
    final doubt = a.where((t) => t.doubt && !TrFixes.approved(t.id)).length;
    final groups = <String>{for (final t in a) t.group}.toList();
    final list = _shown;
    Widget chip(int k, String label) => Padding(
          padding: const EdgeInsetsDirectional.only(end: 8),
          child: Pressable(
            onTap: () => setState(() => filter = k),
            face: filter == k ? AppColors.accent : AppColors.card,
            lip: filter == k ? lipOf(AppColors.accent) : AppColors.optionLip,
            border: filter == k ? null : AppColors.fg12,
            radius: 12,
            depth: 3,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            child: Text(label, style: TextStyle(fontWeight: FontWeight.w800, color: filter == k ? Colors.white : AppColors.fg70)),
          ),
        );
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(value: a.isEmpty ? 0 : ok / a.length, minHeight: 12, color: AppColors.green, backgroundColor: AppColors.chip),
              ),
            ),
            const SizedBox(width: 10),
            Text('\u2066$ok/${a.length}\u2069', style: const TextStyle(fontWeight: FontWeight.w900)),
          ]),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [chip(0, 'دوودلی \u2066$doubt\u2069'), chip(1, 'نەهاتینە دیتن \u2066${a.length - ok}\u2069'), chip(2, 'چاککری'), chip(3, 'هەمی')]),
          ),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(
              child: TextField(
                decoration: const InputDecoration(isDense: true, prefixIcon: Icon(Icons.search_rounded), hintText: 'لێگەڕیان…', border: OutlineInputBorder()),
                onChanged: (v) => setState(() => query = v),
              ),
            ),
            const SizedBox(width: 8),
            DropdownButton<String?>(
              value: group,
              hint: const Text('هەمی بابەت'),
              items: [
                const DropdownMenuItem(value: null, child: Text('هەمی بابەت')),
                for (final g in groups) DropdownMenuItem(value: g, child: Text(g)),
              ],
              onChanged: (v) => setState(() => group = v),
            ),
          ]),
        ]),
      ),
      Expanded(
        child: list.isEmpty
            ? const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [EmojiPic('🎉', size: 90), SizedBox(height: 10), Text('چ نەمایە ل ڤێرێ', style: TextStyle(fontSize: 18))]))
            : ListView.builder(padding: const EdgeInsets.fromLTRB(16, 6, 16, 60), itemCount: list.length, itemBuilder: (_, k) => _card(list[k])),
      ),
    ]);
  }

  Widget _card(TrItem t) {
    final ku = TrFixes.apply(t.id, t.ku);
    final ok = TrFixes.approved(t.id);
    final edit = editing == t.id;
    return Container(
      key: ValueKey(t.id),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ok ? AppColors.green : (t.doubt ? AppColors.orange : AppColors.fg12), width: 2),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(children: [
            SoundButton(size: 36, onTap: () => VoiceService.instance.speakText(t.de, AppLanguage.german)),
            const SizedBox(width: 10),
            Expanded(child: Text(t.de, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
            Text(t.group, style: TextStyle(fontSize: 11.5, color: AppColors.fg54)),
          ]),
        ),
        const SizedBox(height: 8),
        if (edit)
          TextField(
            controller: ctrl,
            autofocus: true,
            minLines: 1,
            maxLines: 4,
            textDirection: TextDirection.rtl,
            style: const TextStyle(fontSize: 18),
            decoration: const InputDecoration(border: OutlineInputBorder()),
          )
        else
          Text(ku, textDirection: TextDirection.rtl, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, height: 1.6, color: AppColors.fg)),
        if (_fixed(t) && !edit)
          Text('یا بەرێ: ${t.ku}', style: TextStyle(fontSize: 13, color: AppColors.fg54, decoration: TextDecoration.lineThrough)),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
            child: BigButton(
              label: edit ? 'پاراستن' : (ok ? 'پەسەندکری ✓' : 'دروستە ✓'),
              color: AppColors.green,
              onPressed: busy.contains(t.id) || (ok && !edit) ? null : () => _save(t, edit ? ctrl.text : ku),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: BigButton(
              label: edit ? 'بەردان' : 'بگوهۆڕە',
              icon: edit ? Icons.close_rounded : Icons.edit_rounded,
              color: edit ? AppColors.red : AppColors.blue,
              onPressed: () => setState(() {
                if (edit) {
                  editing = null;
                } else {
                  editing = t.id;
                  ctrl.text = ku;
                }
              }),
            ),
          ),
        ]),
      ]),
    );
  }
}
