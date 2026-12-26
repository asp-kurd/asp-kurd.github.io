part of 'kurs_screen.dart';

/// 🛒 کتێبا کڕی: ئیمەیل و پاسوورد (ژ فرۆشیاری) ➔ تنێ ئەو کتێب ڤەدبیت. نە Super.

/// نیشانا بچویک: قفلکرییە. (Super ڤەکری ➔ Super، دەنا تنێ قفل)
class BookLock extends StatelessWidget {
  const BookLock({super.key});
  @override
  Widget build(BuildContext context) => Pro.shown || Pro.test == false ? const ProBadge() : Icon(Icons.lock_rounded, size: 21, color: AppColors.goldText);
}

/// 🔓 true ئەگەر ڤەکری بیت؛ دەنا کارتا «کتێبا خۆ ڤەکە» دیار دکەت
bool bookGate(BuildContext context, bool allowed) {
  if (allowed) return true;
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.bg,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (c) => Directionality(textDirection: _ui.direction, child: const SafeArea(child: Padding(padding: EdgeInsets.fromLTRB(16, 18, 16, 14), child: BuyCard(sheet: true)))),
  );
  return false;
}

class BuyCard extends StatelessWidget {
  /// وانا QR ـێ (دا پشتی چوونا ژوور ل هەمان وانێ بمینیت)
  final int? n;
  final WidgetBuilder? exit;

  /// کارتەکا بچویک: وانە ڤەکرییە، تنێ بیر دئینیت
  final bool slim, sheet;
  const BuyCard({super.key, this.n, this.exit, this.slim = false, this.sheet = false});

  void _login(BuildContext context) {
    if (sheet) Navigator.pop(context);
    Navigator.push(context, MaterialPageRoute(builder: (_) => BookLoginScreen(n: n, exit: exit)));
  }

  @override
  Widget build(BuildContext context) {
    final bk = Kurs.book, b = Backend.instance;
    if (slim) {
      return GlowCard(
        margin: const EdgeInsets.only(bottom: 12),
        color: AppColors.gold,
        radius: 18,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        onTap: () => _login(context),
        child: Row(children: [
          const EmojiPic('🔑', size: 30),
          const SizedBox(width: 11),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr(_ui, 'کتێبا من ڤەکە', 'Mein Buch öffnen', 'Open my book'), style: TextStyle(fontFamily: 'Sarchia', fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.goldText)),
              Text(tr(_ui, 'ب ئیمەیل و پاسووردێ یێ دگەل کتێبێ', 'Mit E-Mail und Passwort vom Kauf', 'With the e-mail and password from your purchase'),
                  style: TextStyle(fontSize: 13.5, height: 1.5, fontWeight: FontWeight.w700, color: AppColors.fg70)),
            ]),
          ),
          Icon(Icons.chevron_right_rounded, color: AppColors.goldText, size: 28),
        ]),
      );
    }
    final wa = Pro.waLink(Cfg.text('pro_wa'), 'سلاڤ، ئەز کتێبا ${bk.title} ${bk.level} دخوازم 📗');
    final other = b.registered && b.hasEmail && Books.any;
    final box = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        ClipRRect(borderRadius: BorderRadius.circular(9), child: Image.asset(bk.cover, width: 66, height: 94, fit: BoxFit.cover)),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr(_ui, 'ئەڤ کتێبە قفلکرییە', 'Dieses Buch ist gesperrt', 'This book is locked'), style: TextStyle(fontFamily: 'Sarchia', fontSize: 20, height: 1.4, fontWeight: FontWeight.w900, color: AppColors.goldText)),
            Text(
                other
                    ? tr(_ui, 'کتێبێن تە ب \u2066${b.email}\u2069 ڤەکرینە، بەلێ ئەڤە نە ئێک ژ وانە.', 'Mit ${b.email} sind andere Bücher offen, dieses nicht.', '${b.email} has other books, but not this one.')
                    : tr(_ui, 'کتێب تە کڕییە؟ ب ئیمەیل و پاسووردێ خۆ ڤەکە.', 'Schon gekauft? Öffne es mit deiner E-Mail und deinem Passwort.', 'Bought it? Open it with your e-mail and password.'),
                style: TextStyle(fontSize: 14.5, height: 1.6, fontWeight: FontWeight.w700, color: AppColors.fg70)),
          ]),
        ),
      ]),
      const SizedBox(height: 14),
      if (!other) BigButton(label: tr(_ui, 'کتێبا من ڤەکە', 'Mein Buch öffnen', 'Open my book'), icon: Icons.key_rounded, onPressed: () => _login(context)),
      if (wa.isNotEmpty) ...[
        const SizedBox(height: 9),
        BigButton(label: tr(_ui, 'کتێبێ ل واتسابێ بخوازە', 'Auf WhatsApp bestellen', 'Order on WhatsApp'), icon: Icons.chat_rounded, color: const Color(0xFF1FAF55), onPressed: () => openExternal(wa)),
      ],
      if (Pro.shown)
        TextButton.icon(
          onPressed: () {
            if (sheet) Navigator.pop(context);
            proGate(context, false);
          },
          icon: const SuperCrown(size: 24),
          label: Text(tr(_ui, 'یان هەمی کتێب ب Super ASP', 'Oder alle Bücher mit Super ASP', 'Or all books with Super ASP'), style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900, color: AppColors.goldText)),
        ),
    ]);
    if (sheet) return SingleChildScrollView(child: box);
    return Container(
      margin: const EdgeInsets.only(top: 4, bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.gold, width: 2)),
      child: box,
    );
  }
}

/// 📲 کڕیار د براوزەری دا دخوینیت: ئەپ ل سەر شاشێ ساناهیترە، نە فەرە
class InstallHint extends StatelessWidget {
  const InstallHint({super.key});
  @override
  Widget build(BuildContext context) => GlowCard(
        margin: const EdgeInsets.only(bottom: 14),
        color: AppColors.accent,
        radius: 18,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InstallGateScreen(closable: true))),
        child: Row(children: [
          const EmojiPic('📲', size: 30),
          const SizedBox(width: 11),
          Expanded(
            child: Text(tr(_ui, 'ASP دانە سەر شاشا مۆبایلێ، دێ ساناهیتر بیت.', 'Leg ASP auf deinen Startbildschirm, dann geht es leichter.', 'Add ASP to your Home Screen to make it easier.'),
                style: TextStyle(fontSize: 14.5, height: 1.6, fontWeight: FontWeight.w800, color: AppColors.fg)),
          ),
          Icon(Icons.chevron_right_rounded, color: AppColors.fg60),
        ]),
      );
}

// ═════════════════════════ 🔑 چوونا ژوور ب کتێبێ ═════════════════════════
class BookLoginScreen extends StatefulWidget {
  final int? n;
  final WidgetBuilder? exit;
  const BookLoginScreen({super.key, this.n, this.exit});
  @override
  State<BookLoginScreen> createState() => _BookLoginScreenState();
}

class _BookLoginScreenState extends State<BookLoginScreen> {
  final email = TextEditingController(), pass = TextEditingController();
  bool busy = false, show = false;
  String? error;

  @override
  void dispose() {
    email.dispose();
    pass.dispose();
    super.dispose();
  }

  /// یێ نوکە ب ئیمەیلەکێ د ژوور دا یە
  bool get _inside => Backend.instance.registered && Backend.instance.hasEmail;

  Widget _next() => widget.exit != null && widget.n != null ? kursPage(widget.n!, exit: widget.exit) : (needsInstall ? const KursScreen(home: true) : const HomeScreen());

  Future<void> _go() async {
    final v = validateEmailPass(email.text, pass.text);
    if (v != null) return setState(() => error = v);
    setState(() {
      busy = true;
      error = null;
    });
    final err = await Backend.instance.loginEmail(email.text, pass.text);
    final fresh = err == Backend.noProfile; // جارا ئێکێ: ناڤ، رەگەز و دەنگ دمینن
    if (err == null || fresh) {
      await Books.refresh();
      Kurs.fitOwned();
      if (!ProgressService.instance.onboarded) await ProgressService.instance.setLanguages(_ui, Kurs.book.lang);
    }
    if (err == null) await ProgressService.instance.syncFromCloud(preferServer: true).catchError((_) => false);
    if (!mounted) return;
    if (err != null && !fresh) {
      setState(() {
        busy = false;
        error = err;
      });
      return;
    }
    final nav = Navigator.of(context);
    if (widget.exit == null && !fresh) {
      // د ناڤ ئەپی دا: ل هەمان جهی بمینە، کتێب ڤەبوو
      nav.pop();
      return;
    }
    if (widget.exit == null) {
      nav.pushReplacement(MaterialPageRoute(builder: (_) => RegisterScreen(next: _next())));
      return;
    }
    nav.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => fresh ? RegisterScreen(next: _next()) : (SetupScreen.needed() ? SetupScreen(next: _next()) : _next())), (_) => false);
  }

  Future<void> _again() async {
    setState(() => busy = true);
    await Books.refresh();
    if (!mounted) return;
    setState(() {
      busy = false;
      error = Books.open(Kurs.book.lock) ? null : 'هێشتا ئەڤ کتێبە ل سەر ڤێ ئیمەیلێ نەهاتییە ڤەکرن.';
    });
    if (Books.open(Kurs.book.lock)) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bk = Kurs.book, wa = Pro.waLink(Cfg.text('pro_wa'), 'سلاڤ، من کتێبا ${bk.title} ${bk.level} کڕییە. ئیمەیلا من: ${Backend.instance.email ?? ''}');
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('کتێبا من', style: TextStyle(fontFamily: 'Sarchia', fontWeight: FontWeight.w900))),
        body: ListView(padding: const EdgeInsets.fromLTRB(22, 8, 22, 30), children: [
          Center(
            child: Container(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 22, offset: Offset(0, 10))]),
              child: ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.asset(bk.cover, width: 148, height: 210, fit: BoxFit.cover)),
            ),
          ),
          const SizedBox(height: 18),
          if (_inside) ...[
            Text('تو یێ ب \u2066${Backend.instance.email}\u2069 د ژوور دا', textAlign: TextAlign.center, style: TextStyle(fontSize: 17, height: 1.6, fontWeight: FontWeight.w900, color: AppColors.fg)),
            const SizedBox(height: 6),
            Text('بێژە فرۆشیاری دا کتێبێ ل سەر ڤێ ئیمەیلێ ڤەکەت. پاشی ل «نوی بکە» بدە.\nئەگەر فرۆشیاری ئیمەیلەکا دی دابیتە تە، ژ پرۆفایلێ «دەرکەفتن» بکە و ب وێ بچە ژوور.',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 15, height: 1.75, color: AppColors.fg70)),
            const SizedBox(height: 20),
            if (error != null) Padding(padding: const EdgeInsets.only(bottom: 14), child: Text(error!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.red, fontWeight: FontWeight.w700))),
            busy ? const Center(child: CircularProgressIndicator()) : BigButton(label: 'نوی بکە', icon: Icons.refresh_rounded, onPressed: _again),
            if (wa.isNotEmpty) ...[
              const SizedBox(height: 10),
              BigButton(label: 'بۆ فرۆشیاری بنڤیسە', icon: Icons.chat_rounded, color: const Color(0xFF1FAF55), onPressed: () => openExternal(wa)),
            ],
          ] else ...[
            Text('ئەو ئیمەیل و پاسوورد بنڤیسە یێن دەمێ کڕینێ بۆ تە هاتینە دان.', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, height: 1.7, fontWeight: FontWeight.w700, color: AppColors.fg70)),
            const SizedBox(height: 18),
            TextField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              textDirection: TextDirection.ltr,
              textInputAction: TextInputAction.next,
              decoration: authDec('ئیمەیل', Icons.alternate_email_rounded),
            ),
            const SizedBox(height: 13),
            TextField(
              controller: pass,
              obscureText: !show,
              autocorrect: false,
              textDirection: TextDirection.ltr,
              onSubmitted: (_) => busy ? null : _go(),
              decoration: authDec('پاسوورد', Icons.lock_rounded).copyWith(
                suffixIcon: IconButton(icon: Icon(show ? Icons.visibility_off_rounded : Icons.visibility_rounded), onPressed: () => setState(() => show = !show)),
              ),
            ),
            if (error != null) Padding(padding: const EdgeInsets.only(top: 13), child: Text(error!, style: const TextStyle(color: AppColors.red, fontWeight: FontWeight.w700))),
            const SizedBox(height: 20),
            busy ? const Center(child: CircularProgressIndicator()) : BigButton(label: 'ڤەکە', icon: Icons.menu_book_rounded, onPressed: _go),
          ],
        ]),
      ),
    );
  }
}
