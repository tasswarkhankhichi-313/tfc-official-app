import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/tfc_models.dart';
import 'data/tfc_local_store.dart';
import 'data/tfc_rules_2026.dart';
import 'screens/tfc_annual_tournament_archive_screen.dart';
import 'screens/tfc_season_standings_screen.dart';
import 'screens/tfc_annual_overview_screen.dart';
import 'screens/tfc_tournaments_screen.dart';
import 'screens/tfc_match_centre_screen.dart';
import 'screens/tfc_officials_awards_screen.dart';
import 'screens/tfc_player_transfers_screen.dart';
import 'screens/tfc_local_admin_review_screen.dart';
import 'screens/tfc_news_screen.dart';
import 'screens/tfc_contact_screen.dart';
import 'screens/tfc_media_gallery_screen.dart';
import 'screens/tfc_player_directory_screen.dart';

const Color ink = Color(0xFF06130F);
const Color forest = Color(0xFF08291D);
const Color green = Color(0xFF0E4932);
const Color emerald = Color(0xFF176B49);
const Color gold = Color(0xFFD7B45A);
const Color paleGold = Color(0xFFF2D995);
const Color paper = Color(0xFFF5F2E9);
const Color muted = Color(0xFF9EADA5);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(TfcApp(urdu: prefs.getBool('urdu') ?? false));
}

class TfcApp extends StatefulWidget {
  const TfcApp({super.key, required this.urdu});
  final bool urdu;
  @override
  State<TfcApp> createState() => _TfcAppState();
}

class _TfcAppState extends State<TfcApp> {
  late bool urdu = widget.urdu;
  Future<void> toggleLanguage() async {
    setState(() => urdu = !urdu);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('urdu', urdu);
  }
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TFC Official',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: ink,
        colorScheme: ColorScheme.fromSeed(seedColor: gold, brightness: Brightness.dark, primary: gold, surface: forest),
        fontFamily: 'Roboto',
      ),
      home: Directionality(
        textDirection: urdu ? TextDirection.rtl : TextDirection.ltr,
        child: TfcSplashGate(urdu: urdu, onLanguage: toggleLanguage),
      ),
    );
  }
}

class TfcSplashGate extends StatefulWidget {
  const TfcSplashGate({super.key, required this.urdu, required this.onLanguage});
  final bool urdu;
  final VoidCallback onLanguage;

  @override
  State<TfcSplashGate> createState() => _TfcSplashGateState();
}

class _TfcSplashGateState extends State<TfcSplashGate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  late final Animation<double> _scale = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutBack,
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeIn,
  );
  bool _showHome = false;

  @override
  void initState() {
    super.initState();
    _controller.forward();
    Future<void>.delayed(const Duration(milliseconds: 2600), () {
      if (mounted) setState(() => _showHome = true);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_showHome) {
      return TfcShell(urdu: widget.urdu, onLanguage: widget.onLanguage);
    }
    return Scaffold(
      backgroundColor: ink,
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.0,
                  colors: [Color(0xFF174D35), ink],
                ),
              ),
            ),
          ),
          Positioned(
            top: -90,
            right: -80,
            child: _splashRing(270),
          ),
          Positioned(
            bottom: -120,
            left: -95,
            child: _splashRing(310),
          ),
          Center(
            child: FadeTransition(
              opacity: _fade,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ScaleTransition(
                    scale: _scale,
                    child: Container(
                      width: 190,
                      height: 190,
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFE9A8), gold, Color(0xFF98721D)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: gold.withValues(alpha: .28),
                            blurRadius: 38,
                            spreadRadius: 3,
                          ),
                        ],
                      ),
                      child: Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: forest,
                        ),
                        padding: const EdgeInsets.all(8),
                        child: Image.asset(
                          'assets/icons/TFC_Official_Logo.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'TFC',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 9,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'TANDLIANWALA FOOTBALL COMMITTEE',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: paleGold,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 26),
                  Container(
                    width: 74,
                    height: 2,
                    decoration: BoxDecoration(
                      color: gold,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 28,
            left: 0,
            right: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/Zarar_Digital_Art_Logo.png',
                  width: 74,
                  height: 74,
                  fit: BoxFit.contain,
                ),
                SizedBox(height: 5),
                Text(
                  'Designed & Developed by',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: muted,
                    fontSize: 9,
                    letterSpacing: .3,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'ZARAR DIGITAL ART',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: paleGold,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _splashRing(double size) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: gold.withValues(alpha: .08), width: 18),
        ),
      );
}

class TfcShell extends StatefulWidget {
  const TfcShell({super.key, required this.urdu, required this.onLanguage});
  final bool urdu;
  final VoidCallback onLanguage;
  @override
  State<TfcShell> createState() => _TfcShellState();
}

class _TfcShellState extends State<TfcShell> {
  int selected = 0;
  String tr(String en, String ur) => widget.urdu ? ur : en;
  final pages = const ['Home', 'News', 'Matches', 'Clubs', 'More'];
  @override
  Widget build(BuildContext context) {
    final page = switch (selected) {
      0 => _dashboard(),
      1 => TfcNewsScreen(urdu: widget.urdu),
      2 => TfcMatchCentreScreen(urdu: widget.urdu),
      3 => ClubDirectoryScreen(urdu: widget.urdu),
      _ => _morePage(),
    };
    return Scaffold(
      body: SafeArea(top: false, child: page),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(color: Color(0xFF091D15), border: Border(top: BorderSide(color: Color(0x2ED7B45A)))),
        child: NavigationBar(
          height: 72,
          backgroundColor: const Color(0xFF091D15),
          indicatorColor: gold.withValues(alpha: .18),
          selectedIndex: selected,
          onDestinationSelected: (i) => setState(() => selected = i),
          destinations: [
            _nav(Icons.grid_view_rounded, tr('Home','ہوم')),
            _nav(Icons.article_rounded, tr('News','خبریں')),
            _nav(Icons.sports_soccer_rounded, tr('Matches','میچز')),
            _nav(Icons.shield_rounded, tr('Clubs','کلبز')),
            _nav(Icons.apps_rounded, tr('More','مزید')),
          ],
        ),
      ),
    );
  }
  NavigationDestination _nav(IconData icon, String label) => NavigationDestination(icon: Icon(icon), selectedIcon: Icon(icon, color: paleGold), label: label);

  Widget _dashboard() => CustomScrollView(
    slivers: [
      SliverToBoxAdapter(child: _topBar()),
      SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(18, 12, 18, 0), child: _hero())),
      SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(20, 28, 20, 13), child: _sectionTitle(tr('MATCHDAY CENTRE','میچ ڈے سینٹر'), tr('The home of TFC football','ٹی ایف سی فٹبال کا مرکز')))),
      SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: _matchCard())),
      SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(20, 28, 20, 13), child: _sectionTitle(tr('EXPLORE THE COMMITTEE','کمیٹی کی معلومات'), tr('Everything TFC, in one place','ٹی ایف سی کی تمام معلومات ایک جگہ')))),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        sliver: SliverGrid.count(
          crossAxisCount: 3,
          mainAxisSpacing: 9,
          crossAxisSpacing: 9,
          childAspectRatio: .78,
          children: [
            _actionCard(Icons.emoji_events_rounded, tr('Tournaments','ٹورنامنٹس'), tr('Leagues & cups','لیگ اور کپ'), () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TfcTournamentsScreen()))),
            _actionCard(Icons.scoreboard_rounded, tr('Live Scores','لائیو اسکور'), tr('Match centre','میچ سینٹر'), () => setState(() => selected = 2)),
            _actionCard(Icons.groups_rounded, tr('Our Clubs','ہمارے کلبز'), tr('Club directory','کلب ڈائریکٹری'), () => setState(() => selected = 3)),
            _actionCard(Icons.people_alt_rounded, tr('Players','کھلاڑی'), tr('Registration & directory','رجسٹریشن اور ڈائریکٹری'), () => _openPlayerHub()),
            _actionCard(Icons.add_business_rounded, tr('Club Registration','کلب رجسٹریشن'), tr('Register club','کلب رجسٹر کریں'), () => _openClubRegistration()),
            _actionCard(Icons.analytics_rounded, tr('Annual Overview','سالانہ جائزہ'), tr('Stats & reports','اعداد و شمار'), () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TfcAnnualOverviewScreen(urdu: widget.urdu)))),
            _actionCard(Icons.military_tech_rounded, tr('Officials & Honours','آفیشلز اور اعزازات'), tr('Referees, coaches & legends','ریفریز، کوچز اور لیجنڈز'), () => _openOfficialsAwards(0)),
            _actionCard(Icons.gavel_rounded, tr('Rules & Regulations','قواعد و ضوابط'), tr('TFC Rules 2026','TFC قوانین 2026'), () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TfcRules2026Screen(urdu: widget.urdu)))),
                        _actionCard(Icons.photo_library_rounded, tr('Media Gallery','میڈیا گیلری'), tr('Match photos & videos','میچز کی تصاویر اور ویڈیوز'), () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TfcMediaGalleryScreen(urdu: widget.urdu)))),

          ],
        ),
      ),
      SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(20, 28, 20, 13), child: _sectionTitle(tr('OFFICIAL DESK','آفیشل ڈیسک'), tr('News, notices & announcements','خبریں، نوٹس اور اعلانات')))),
      SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: _newsCard())),
      SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(18, 14, 18, 28), child: _internationalCard())),
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
        child: Column(children: [
          const Text('TANDLIANWALA FOOTBALL COMMITTEE', style: TextStyle(color: paleGold, fontWeight: FontWeight.w800, fontSize: 10, letterSpacing: 1.1)),
          const SizedBox(height: 10),
          Image.asset('assets/images/Zarar_Digital_Art_Logo.png', width: 76, height: 42, fit: BoxFit.contain),
          const SizedBox(height: 4),
          const Text('ZARAR DIGITAL ART', style: TextStyle(color: paleGold, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
        ]),
      )),
    ],
  );

  Widget _topBar() => Container(
    padding: const EdgeInsets.fromLTRB(20, 52, 20, 16),
    decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF123F2C), Color(0xFF071B13)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
    child: Row(children: [
      _crest(48),
      const SizedBox(width: 12),
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('TFC', style: TextStyle(fontSize: 21, letterSpacing: 3.5, fontWeight: FontWeight.w900, color: Colors.white)),
        Text('OFFICIAL • TANDLIANWALA', style: TextStyle(fontSize: 9, letterSpacing: 1.15, color: paleGold, fontWeight: FontWeight.w700)),
      ])),
      IconButton(onPressed: widget.onLanguage, style: IconButton.styleFrom(backgroundColor: Colors.white.withValues(alpha: .07), side: const BorderSide(color: Color(0x66D7B45A))), icon: const Icon(Icons.translate_rounded, color: paleGold)),
      IconButton(onPressed: () => _notice(tr('Notifications','اطلاعات')), style: IconButton.styleFrom(backgroundColor: Colors.white.withValues(alpha: .07)), icon: const Icon(Icons.notifications_none_rounded, color: Colors.white)),
    ]),
  );

  Widget _hero() => Container(
    height: 250,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(28),
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF176342), Color(0xFF0B3525), Color(0xFF061A12)]),
      border: Border.all(color: gold.withValues(alpha: .72)),
      boxShadow: [BoxShadow(color: emerald.withValues(alpha: .23), blurRadius: 28, offset: const Offset(0, 12))],
    ),
    child: Stack(children: [
      Positioned(right: -30, top: -46, child: Icon(Icons.sports_soccer_rounded, size: 210, color: Colors.white.withValues(alpha: .055))),
      Positioned(right: 115, bottom: -28, child: Transform.rotate(angle: -.22, child: Icon(Icons.directions_run_rounded, size: 190, color: paleGold.withValues(alpha: .075)))),
      Positioned(left: 170, top: -18, child: Icon(Icons.groups_rounded, size: 150, color: Colors.white.withValues(alpha: .035))),
      Positioned.fill(child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(gradient: RadialGradient(center: const Alignment(0.72, 0.2), radius: .9, colors: [Color(0x443DBB82), Colors.transparent, Color(0x22000000)]))))),
      Positioned(left: -38, bottom: -85, child: Container(width: 210, height: 210, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: gold.withValues(alpha: .12), width: 22)))),
      Padding(padding: const EdgeInsets.fromLTRB(22, 18, 22, 18), child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: gold.withValues(alpha: .15), borderRadius: BorderRadius.circular(30), border: Border.all(color: gold.withValues(alpha: .55))), child: Text(tr('OFFICIAL DIGITAL PLATFORM','آفیشل ڈیجیٹل پلیٹ فارم'), style: const TextStyle(color: paleGold, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: .8))),
          const SizedBox(height: 15),
          Text(tr('''THE GAME.
THE COMMUNITY.
THE PRIDE.''','''کھیل۔
کمیونٹی۔
ہماری پہچان۔'''), style: const TextStyle(fontSize: 23, height: 1.14, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: .2)),
          const SizedBox(height: 10),
          Text(tr('Welcome to TFC','ٹی ایف سی میں خوش آمدید'), style: const TextStyle(color: paleGold, fontSize: 12, fontWeight: FontWeight.w700)),
          const SizedBox(height: 13),
          OutlinedButton(onPressed: () => setState(() => selected = 2), style: OutlinedButton.styleFrom(foregroundColor: paleGold, side: const BorderSide(color: gold), padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7), minimumSize: Size.zero), child: Text(tr('Explore TFC  →','ٹی ایف سی دیکھیں  ←'), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800))),
        ])),
        const SizedBox(width: 8),
        SizedBox(width: 112, child: _crest(112)),
      ])),
    ]),
  );

  Widget _matchCard() => Container(
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(color: const Color(0xFF10271D), borderRadius: BorderRadius.circular(22), border: Border.all(color: Colors.white.withValues(alpha: .09))),
    child: Column(children: [
      Row(children: [const Icon(Icons.calendar_month_rounded, color: gold, size: 17), const SizedBox(width: 7), Text(tr('UPCOMING FIXTURE','آنے والا میچ'), style: const TextStyle(color: paleGold, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)), const Spacer(), Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4), decoration: BoxDecoration(color: gold.withValues(alpha: .12), borderRadius: BorderRadius.circular(20)), child: Text(tr('TFC','ٹی ایف سی'), style: const TextStyle(color: paleGold, fontSize: 9, fontWeight: FontWeight.bold)))]),
      const SizedBox(height: 18),
      Row(children: [
        Expanded(child: _teamBadge('TFC', Icons.shield_rounded)),
        const Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Text('VS', style: TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 2))),
        Expanded(child: _teamBadge('OPPONENT', Icons.sports_soccer_rounded)),
      ]),
      const SizedBox(height: 16),
      const Divider(color: Color(0x22FFFFFF)),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.info_outline_rounded, size: 14, color: muted), const SizedBox(width: 6), Text(tr('Fixtures will appear when published by TFC','ٹی ایف سی کی جانب سے شیڈول جاری ہونے پر یہاں دکھایا جائے گا'), style: const TextStyle(color: muted, fontSize: 9))]),
    ]),
  );
  Widget _teamBadge(String name, IconData icon) => Column(children: [Container(width: 56, height: 56, decoration: BoxDecoration(shape: BoxShape.circle, color: green, border: Border.all(color: gold.withValues(alpha: .6))), child: Icon(icon, color: paleGold, size: 29)), const SizedBox(height: 8), Text(name, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .8))]);

  Widget _sectionTitle(String title, String subtitle) => Row(children: [
    Container(width: 3, height: 34, decoration: BoxDecoration(color: gold, borderRadius: BorderRadius.circular(8))),
    const SizedBox(width: 10),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 12, color: paleGold, fontWeight: FontWeight.w900, letterSpacing: 1.05)), const SizedBox(height: 3), Text(subtitle, style: const TextStyle(fontSize: 11, color: muted))])),
    const Icon(Icons.arrow_forward_rounded, color: gold, size: 17),
  ]);

  Widget _actionCard(IconData icon, String title, String subtitle, VoidCallback action) => Material(
    color: const Color(0xFF102B20),
    borderRadius: BorderRadius.circular(21),
    child: InkWell(onTap: action, borderRadius: BorderRadius.circular(21), child: Container(
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(21), border: Border.all(color: gold.withValues(alpha: .26)), gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF15513A), Color(0xFF0D3023), Color(0xFF081D16)])),
      child: Stack(children: [
        Positioned(right: -20, top: 8, child: Icon(Icons.sports_soccer_rounded, size: 118, color: Colors.white.withValues(alpha: .045))),
        Positioned(right: 34, bottom: -30, child: Transform.rotate(angle: -.25, child: Icon(Icons.directions_run_rounded, size: 105, color: paleGold.withValues(alpha: .055)))),
        Positioned(left: 75, top: -34, child: Container(width: 120, height: 120, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [Color(0x333CBF83), Colors.transparent])))),
        Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(width: 39, height: 39, decoration: BoxDecoration(color: gold.withValues(alpha: .14), borderRadius: BorderRadius.circular(13), border: Border.all(color: gold.withValues(alpha: .35))), child: Icon(icon, color: paleGold, size: 21)),
        const Spacer(),
        Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13)),
        const SizedBox(height: 3),
        Text(subtitle, style: const TextStyle(color: Color(0xFFB7C9BF), fontSize: 10)),
      ]),
      ]),
    )),
  );

  Widget _newsCard() => Material(color: const Color(0xFF10271D), borderRadius: BorderRadius.circular(20), child: InkWell(onTap: () => setState(() => selected = 1), borderRadius: BorderRadius.circular(20), child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [
    Container(width: 48, height: 48, decoration: BoxDecoration(color: gold.withValues(alpha: .13), borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.campaign_rounded, color: paleGold, size: 25)),
    const SizedBox(width: 13),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(tr('LATEST ANNOUNCEMENTS','تازہ ترین اعلانات'), style: const TextStyle(color: paleGold, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .7)), const SizedBox(height: 5), Text(tr('Official notices from the committee','کمیٹی کے سرکاری نوٹس اور اعلانات'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)), const SizedBox(height: 3), Text(tr('No announcements published yet','ابھی کوئی اعلان شائع نہیں ہوا'), style: const TextStyle(color: muted, fontSize: 10))])),
    const Icon(Icons.chevron_right_rounded, color: gold),
  ]))));

  Widget _internationalCard() => Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: const LinearGradient(colors: [Color(0xFF1B3C31), Color(0xFF10251D)]), border: Border.all(color: Colors.white.withValues(alpha: .09))), child: Row(children: [
    Container(width: 44, height: 44, decoration: BoxDecoration(shape: BoxShape.circle, color: gold.withValues(alpha: .12)), child: const Icon(Icons.public_rounded, color: paleGold)),
    const SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(tr('WORLD FOOTBALL','عالمی فٹبال'), style: const TextStyle(color: paleGold, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .9)), const SizedBox(height: 4), Text(tr('International news & competitions','انٹرنیشنل خبریں اور مقابلے'), style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700))])),
    const Icon(Icons.arrow_outward_rounded, color: gold, size: 18),
  ]));

  Widget _simplePage(IconData icon, String title, String description) => CustomScrollView(slivers: [
    SliverToBoxAdapter(child: _topBar()),
    SliverFillRemaining(hasScrollBody: false, child: Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 104, height: 104, decoration: BoxDecoration(shape: BoxShape.circle, gradient: const LinearGradient(colors: [green, forest]), border: Border.all(color: gold, width: 1.5), boxShadow: [BoxShadow(color: gold.withValues(alpha: .12), blurRadius: 24)]), child: Icon(icon, color: paleGold, size: 48)),
      const SizedBox(height: 22),
      Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900), textAlign: TextAlign.center),
      const SizedBox(height: 9),
      Text(description, style: const TextStyle(color: muted, height: 1.5), textAlign: TextAlign.center),
      const SizedBox(height: 18),
      Text(tr('Content will appear here after official data is added.','آفیشل ڈیٹا شامل ہونے کے بعد مواد یہاں دکھایا جائے گا۔'), style: const TextStyle(color: paleGold, fontSize: 11), textAlign: TextAlign.center),
    ])))),
  ]);

  Widget _morePage() => CustomScrollView(slivers: [
    SliverToBoxAdapter(child: _topBar()),
    SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.all(20), child: _sectionTitle(tr('TFC SERVICES','ٹی ایف سی سروسز'), tr('Official committee platform','کمیٹی کا آفیشل پلیٹ فارم')))),
    SliverList(delegate: SliverChildListDelegate([
      _service(Icons.admin_panel_settings_rounded, tr('Committee & Staff','کمیٹی اور اسٹاف'), () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TfcLocalAdminReviewScreen(urdu: widget.urdu)))),

      _service(Icons.sports_rounded, tr('Referee Centre','ریفری سینٹر'), () => _openOfficialsAwards(0)),
      _service(Icons.workspace_premium_rounded, tr('Awards & Legends','اعزازات اور لیجنڈز'), () => _openOfficialsAwards(1)),
      _service(Icons.swap_horiz_rounded, tr('Player Transfers','پلیئر ٹرانسفر'), () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TfcPlayerTransfersScreen(urdu: widget.urdu)))),
      
      _service(Icons.contact_support_rounded, tr('Contact TFC','ٹی ایف سی سے رابطہ'), () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TfcContactScreen(urdu: widget.urdu)))),
      _service(Icons.gavel_rounded, tr('Rules & Regulations 2026','قواعد و ضوابط 2026'), () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TfcRules2026Screen(urdu: widget.urdu)))),
      _service(Icons.emoji_events_rounded, tr('Annual Tournament Archive','سالانہ ٹورنامنٹ ریکارڈ'), () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TfcAnnualTournamentArchiveScreen(urdu: widget.urdu)))),
      _service(Icons.leaderboard_rounded, tr('Season Team Rankings','سالانہ ٹیم رینکنگ'), () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TfcSeasonStandingsScreen(urdu: widget.urdu)))),
      const SizedBox(height: 25),
    ])),
  ]);
  Widget _service(IconData icon, String title, VoidCallback tap) => Padding(padding: const EdgeInsets.fromLTRB(18, 5, 18, 7), child: Material(color: const Color(0xFF10271D), borderRadius: BorderRadius.circular(17), child: ListTile(onTap: tap, leading: Icon(icon, color: paleGold), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)), trailing: const Icon(Icons.chevron_right_rounded, color: gold))));
  Widget _crest(double size) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size * .045),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: const LinearGradient(
        colors: [Color(0xFFFFE9A8), gold, Color(0xFF98721D)],
      ),
      boxShadow: [
        BoxShadow(color: gold.withValues(alpha: .22), blurRadius: size * .25),
      ],
    ),
    child: Container(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: forest,
      ),
      padding: EdgeInsets.all(size * .025),
      child: Image.asset(
        'assets/icons/TFC_Official_Logo.png',
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) =>
            Icon(Icons.shield_rounded, color: paleGold, size: size * .6),
      ),
    ),
  );
  void _openOfficialsAwards(int tab) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => TfcOfficialsAwardsScreen(urdu: widget.urdu, initialTab: tab),
    )).then((_) {});
  }

  Future<void> _openPlayerHub() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: forest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(tr('Players','کھلاڑی'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.person_add_alt_1_rounded, color: gold),
                title: Text(tr('Player Registration','کھلاڑی رجسٹریشن')),
                subtitle: Text(tr('Register or submit your player details','رجسٹریشن یا کھلاڑی کی معلومات جمع کریں')),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _openPlayerRegistration();
                },
              ),
              ListTile(
                leading: const Icon(Icons.groups_rounded, color: gold),
                title: Text(tr('Player Directory','کھلاڑیوں کی ڈائریکٹری')),
                subtitle: Text(tr('Search registered players and clubs','رجسٹرڈ کھلاڑی اور کلب تلاش کریں')),
                onTap: () {
                  Navigator.pop(sheetContext);
                  Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => TfcPlayerDirectoryScreen(urdu: widget.urdu),
                  ));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openPlayerRegistration() async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => PlayerRegistrationScreen(urdu: widget.urdu),
    ));
  }

  Future<void> _openClubRegistration() async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => ClubRegistrationScreen(urdu: widget.urdu),
    ));
  }

  void _notice(String title) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: forest,
        title: Text(title),
        content: Text(
          tr(
            'This section is part of the planned TFC platform and will be connected to official data in the next development phase.',
            'یہ سیکشن ٹی ایف سی پلیٹ فارم کا حصہ ہے اور اگلے مرحلے میں آفیشل ڈیٹا سے منسلک ہوگا۔',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(tr('Close', 'بند کریں')),
          ),
        ],
      ),
    );
  }
}


/// Local draft registration UI. This does not authenticate a player or submit
/// an official request to TFC; server-side approval will be connected later.
class PlayerRegistrationScreen extends StatefulWidget {
  const PlayerRegistrationScreen({super.key, required this.urdu});
  final bool urdu;
  @override
  State<PlayerRegistrationScreen> createState() => _PlayerRegistrationScreenState();
}

class _PlayerRegistrationScreenState extends State<PlayerRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _dob = TextEditingController();
  final _phone = TextEditingController();
  final _club = TextEditingController();
  String? _bloodGroup;
  TfcPlayerPosition _position = TfcPlayerPosition.unknown;
  bool _saving = false;
  String tr(String en, String ur) => widget.urdu ? ur : en;

  @override
  void dispose() {
    _name.dispose();
    _dob.dispose();
    _phone.dispose();
    _club.dispose();
    super.dispose();
  }

  Future<void> _saveDraft() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final store = TfcLocalStore();
      final players = await store.players();
      final now = DateTime.now().toUtc().toIso8601String();
      players.add(TfcPlayer(
        id: 'draft-${DateTime.now().microsecondsSinceEpoch}',
        fullName: _name.text.trim(),
        dateOfBirth: _dob.text.trim(),
        bloodGroup: _bloodGroup,
        clubId: _club.text.trim().isEmpty ? null : _club.text.trim(),
        position: _position,
        status: TfcApprovalStatus.draft,
        createdAt: now,
        updatedAt: now,
      ));
      await store.savePlayers(players);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(tr('Draft saved on this device. Official submission is not enabled yet.', 'ابتدائی درخواست اس موبائل میں محفوظ ہوگئی۔ سرکاری جمع کروانے کا عمل ابھی فعال نہیں۔')),
      ));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('Could not save draft: $e', 'درخواست محفوظ نہیں ہو سکی: $e'))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = widget.urdu;
    return Directionality(
      textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(tr('Player Registration', 'کھلاڑی کی رجسٹریشن')),
          backgroundColor: forest,
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: gold.withValues(alpha: .10),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: gold.withValues(alpha: .35)),
                  ),
                  child: Text(
                    tr('Player account and registration are FREE. Create your player profile draft. This information stays on this device for now; official club and TFC approval will be added with secure accounts and server sync.', 'کھلاڑی کا اکاؤنٹ اور رجسٹریشن بالکل مفت ہے۔ پروفائل کا ابتدائی مسودہ بنائیں۔ فی الحال معلومات اسی موبائل میں محفوظ ہوں گی؛ کلب اور TFC کی سرکاری منظوری محفوظ اکاؤنٹس اور سرور سنک کے بعد شامل ہوگی۔'),
                    style: const TextStyle(color: paleGold, height: 1.45, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 22),
                _field(_name, tr('Player full name *', 'کھلاڑی کا پورا نام *'), required: true),
                const SizedBox(height: 14),
                _field(_dob, tr('Date of birth (YYYY-MM-DD)', 'تاریخ پیدائش (سال-مہینہ-دن)'), hint: '2005-08-21'),
                const SizedBox(height: 14),
                _field(_phone, tr('Contact phone (optional)', 'رابطہ نمبر (اختیاری)'), keyboard: TextInputType.phone),
                const SizedBox(height: 14),
                _field(_club, tr('Club name / ID (optional)', 'کلب کا نام / شناخت (اختیاری)')),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: _bloodGroup,
                  decoration: InputDecoration(
                    labelText: tr('Blood group (optional / private)', 'بلڈ گروپ (اختیاری / نجی)'),
                    helperText: tr('Visible only to authorised TFC staff for emergencies.', 'صرف ہنگامی ضرورت کے لیے مجاز TFC انتظامیہ کو نظر آئے گا۔'),
                    filled: true,
                    fillColor: const Color(0xFF10271D),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  dropdownColor: forest,
                  items: const ['A+','A-','B+','B-','AB+','AB-','O+','O-','Unknown'].map((g) => DropdownMenuItem<String>(
                    value: g,
                    child: Text(g),
                  )).toList(),
                  onChanged: (v) => setState(() => _bloodGroup = v),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<TfcPlayerPosition>(
                  value: _position,
                  decoration: InputDecoration(
                    labelText: tr('Playing position', 'کھیلنے کی پوزیشن'),
                    filled: true,
                    fillColor: const Color(0xFF10271D),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  dropdownColor: forest,
                  items: TfcPlayerPosition.values.map((p) => DropdownMenuItem(
                    value: p,
                    child: Text(switch (p) {
                      TfcPlayerPosition.goalkeeper => tr('Goalkeeper', 'گول کیپر'),
                      TfcPlayerPosition.defender => tr('Defender', 'ڈیفنڈر'),
                      TfcPlayerPosition.midfielder => tr('Midfielder', 'مڈفیلڈر'),
                      TfcPlayerPosition.forward => tr('Forward', 'فارورڈ'),
                      TfcPlayerPosition.unknown => tr('Not selected', 'منتخب نہیں'),
                    }),
                  )).toList(),
                  onChanged: (v) => setState(() => _position = v ?? TfcPlayerPosition.unknown),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: _saving ? null : _saveDraft,
                    icon: _saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.save_rounded),
                    label: Text(tr('Save Draft', 'مسودہ محفوظ کریں')),
                    style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: ink),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController controller, String label, {bool required = false, String? hint, TextInputType keyboard = TextInputType.text}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFF10271D),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      validator: required ? (value) => value == null || value.trim().isEmpty ? tr('This field is required', 'یہ خانہ پُر کرنا ضروری ہے') : null : null,
    );
  }
}



/// Club owner/manager registration draft. TFC fee is shown as the proposed
/// Rs. 1,000 amount; online payment and official approval are not connected.
class ClubRegistrationScreen extends StatefulWidget {
  const ClubRegistrationScreen({super.key, required this.urdu});
  final bool urdu;
  @override
  State<ClubRegistrationScreen> createState() => _ClubRegistrationScreenState();
}

class _ClubRegistrationScreenState extends State<ClubRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _clubName = TextEditingController();
  final _manager = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _founded = TextEditingController();
  bool _saving = false;
  String tr(String en, String ur) => widget.urdu ? ur : en;

  @override
  void dispose() {
    _clubName.dispose();
    _manager.dispose();
    _phone.dispose();
    _address.dispose();
    _founded.dispose();
    super.dispose();
  }

  Future<void> _saveClubDraft() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final store = TfcLocalStore();
      final clubs = await store.clubs();
      final now = DateTime.now().toUtc().toIso8601String();
      clubs.add(TfcClub(
        id: 'club-draft-${DateTime.now().microsecondsSinceEpoch}',
        name: _clubName.text.trim(),
        chairmanName: _manager.text.trim(),
        contactPhone: _phone.text.trim(),
        address: _address.text.trim(),
        foundedOn: _founded.text.trim(),
        status: TfcApprovalStatus.draft,
        createdAt: now,
        updatedAt: now,
      ));
      await store.saveClubs(clubs);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(tr('Club draft saved on this device. Submit to TFC will be enabled with secure accounts.', 'کلب کی ابتدائی درخواست اس موبائل میں محفوظ ہوگئی۔ TFC کو باقاعدہ جمع کروانے کا عمل محفوظ اکاؤنٹس کے بعد فعال ہوگا۔')),
      ));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(tr('Could not save club draft: $e', 'کلب کی درخواست محفوظ نہیں ہو سکی: $e')),
      ));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: widget.urdu ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(tr('Club Registration', 'کلب رجسٹریشن')),
          backgroundColor: forest,
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: gold.withValues(alpha: .10),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: gold.withValues(alpha: .35)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tr('Register your football club with TFC', 'اپنے فٹبال کلب کو TFC کے ساتھ رجسٹر کروائیں'),
                        style: const TextStyle(color: paleGold, fontWeight: FontWeight.w900, fontSize: 15)),
                      const SizedBox(height: 8),
                      Text(tr('Club registration fee', 'صرف کلب کی رجسٹریشن فیس'),
                        style: const TextStyle(color: muted, fontSize: 11)),
                      const SizedBox(height: 3),
                      Text('Rs. 1,000', style: const TextStyle(color: paleGold, fontSize: 23, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 7),
                      Text(tr('This fee applies to club registration only. Player accounts and player registration are free. Online payment and final TFC approval are not active yet.', 'یہ فیس صرف کلب کی رجسٹریشن کے لیے ہے۔ کھلاڑیوں کے اکاؤنٹس اور رجسٹریشن مفت ہیں۔ آن لائن ادائیگی اور TFC کی حتمی منظوری کا نظام ابھی فعال نہیں ہے۔'),
                        style: const TextStyle(color: muted, fontSize: 11, height: 1.4)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _clubField(_clubName, tr('Club name *', 'کلب کا نام *'), required: true),
                const SizedBox(height: 13),
                _clubField(_manager, tr('Owner / club manager name *', 'مالک / کلب مینیجر کا نام *'), required: true),
                const SizedBox(height: 13),
                _clubField(_phone, tr('Contact phone *', 'رابطہ نمبر *'), required: true, keyboard: TextInputType.phone),
                const SizedBox(height: 13),
                _clubField(_address, tr('Club location / address', 'کلب کا مقام / پتہ')),
                const SizedBox(height: 13),
                _clubField(_founded, tr('Founded date (YYYY-MM-DD)', 'قیام کی تاریخ (سال-مہینہ-دن)'), hint: '2018-01-01'),
                const SizedBox(height: 22),
                SizedBox(
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: _saving ? null : _saveClubDraft,
                    icon: _saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.save_rounded),
                    label: Text(tr('Save Club Draft', 'کلب کا مسودہ محفوظ کریں')),
                    style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: ink),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _clubField(TextEditingController controller, String label, {bool required = false, String? hint, TextInputType keyboard = TextInputType.text}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFF10271D),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      validator: required ? (value) => value == null || value.trim().isEmpty ? tr('This field is required', 'یہ خانہ پُر کرنا ضروری ہے') : null : null,
    );
  }
}


/// Offline club directory and club services overview. It displays locally
/// saved drafts; only server-approved records can become official later.
class ClubDirectoryScreen extends StatefulWidget {
  const ClubDirectoryScreen({super.key, required this.urdu});
  final bool urdu;
  @override
  State<ClubDirectoryScreen> createState() => _ClubDirectoryScreenState();
}

class _ClubDirectoryScreenState extends State<ClubDirectoryScreen> {
  final TfcLocalStore _store = TfcLocalStore();
  late Future<List<TfcClub>> _clubs = _store.clubs();
  String tr(String en, String ur) => widget.urdu ? ur : en;

  String _status(TfcApprovalStatus status) => switch (status) {
    TfcApprovalStatus.draft => tr('Draft', 'ابتدائی مسودہ'),
    TfcApprovalStatus.submitted => tr('Submitted', 'جمع شدہ'),
    TfcApprovalStatus.underReview => tr('Under review', 'زیرِ جائزہ'),
    TfcApprovalStatus.moreInfoRequired => tr('More information required', 'مزید معلومات درکار'),
    TfcApprovalStatus.approved || TfcApprovalStatus.active => tr('Approved', 'منظور شدہ'),
    TfcApprovalStatus.rejected => tr('Rejected', 'مسترد'),
    TfcApprovalStatus.suspended => tr('Suspended', 'معطل'),
  };

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(slivers: [
      SliverToBoxAdapter(child: Container(
        padding: const EdgeInsets.fromLTRB(20, 52, 20, 20),
        decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF123F2C), Color(0xFF071B13)])),
        child: Row(children: [
          const Icon(Icons.shield_rounded, color: paleGold, size: 32),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr('CLUB DIRECTORY', 'کلب ڈائریکٹری'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
            Text(tr('TFC affiliated clubs', 'ٹی ایف سی سے منسلک کلبز'), style: const TextStyle(color: paleGold, fontSize: 11)),
          ])),
          IconButton(onPressed: () => setState(() => _clubs = _store.clubs()), icon: const Icon(Icons.refresh_rounded, color: paleGold)),
        ]),
      )),
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: const Color(0xFF102B20), borderRadius: BorderRadius.circular(18), border: Border.all(color: gold.withValues(alpha: .25))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr('BENEFITS OF TFC CLUB REGISTRATION', 'TFC کلب رجسٹریشن کی سہولیات'), style: const TextStyle(color: paleGold, fontWeight: FontWeight.w900, fontSize: 11)),
            const SizedBox(height: 12),
            _benefit(Icons.verified_user_rounded, tr('Official TFC club profile', 'TFC کا آفیشل کلب پروفائل')),
            _benefit(Icons.groups_rounded, tr('Manage player applications and club roster', 'کھلاڑیوں کی درخواستیں اور کلب روسٹر منظم کریں')),
            _benefit(Icons.emoji_events_rounded, tr('Apply for TFC tournaments', 'TFC ٹورنامنٹس میں شرکت کی درخواست')),
            _benefit(Icons.scoreboard_rounded, tr('View fixtures, results and club performance', 'میچ شیڈول، نتائج اور کلب کی کارکردگی دیکھیں')),
            _benefit(Icons.campaign_rounded, tr('Receive official TFC notices', 'TFC کے سرکاری نوٹس موصول کریں')),
            const SizedBox(height: 8),
            Text(tr('Club registration fee: Rs. 1,000. Player accounts and player registration are free.', 'کلب رجسٹریشن فیس: 1,000 روپے۔ کھلاڑیوں کے اکاؤنٹس اور رجسٹریشن مفت ہیں۔'), style: const TextStyle(color: muted, fontSize: 11, height: 1.4)),
          ]),
        ),
      )),
      SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(20, 18, 20, 8), child: Text(tr('SAVED CLUB APPLICATIONS', 'محفوظ کلب درخواستیں'), style: const TextStyle(color: paleGold, fontWeight: FontWeight.w900, letterSpacing: .7)))),
      SliverToBoxAdapter(child: FutureBuilder<List<TfcClub>>(
        future: _clubs,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()));
          final clubs = snapshot.data ?? [];
          if (clubs.isEmpty) return Padding(padding: const EdgeInsets.all(24), child: Center(child: Text(tr('No club applications saved on this device yet.', 'اس موبائل میں ابھی کوئی کلب درخواست محفوظ نہیں۔'), textAlign: TextAlign.center, style: const TextStyle(color: muted))));
          return Column(children: clubs.reversed.map((club) => Padding(
            padding: const EdgeInsets.fromLTRB(18, 5, 18, 7),
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(color: const Color(0xFF10271D), borderRadius: BorderRadius.circular(16), border: Border.all(color: gold.withValues(alpha: .18))),
              child: Row(children: [
                const CircleAvatar(backgroundColor: green, child: Icon(Icons.shield_rounded, color: paleGold)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(club.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                  Text(club.chairmanName ?? '', style: const TextStyle(color: muted, fontSize: 11)),
                ])),
                Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: gold.withValues(alpha: .12), borderRadius: BorderRadius.circular(20)), child: Text(_status(club.status), style: const TextStyle(color: paleGold, fontSize: 9, fontWeight: FontWeight.w700))),
              ]),
            ),
          )).toList());
        },
      )),
      const SliverToBoxAdapter(child: SizedBox(height: 28)),
    ]);
  }

  Widget _benefit(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Row(children: [Icon(icon, color: gold, size: 18), const SizedBox(width: 10), Expanded(child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 12)))]),
  );
}



/// Official TFC 2026 regulations. Text is displayed exactly as supplied.
class TfcRules2026Screen extends StatefulWidget {
  const TfcRules2026Screen({super.key, required this.urdu});
  final bool urdu;
  @override
  State<TfcRules2026Screen> createState() => _TfcRules2026ScreenState();
}

class _TfcRules2026ScreenState extends State<TfcRules2026Screen> {
  final TextEditingController _search = TextEditingController();
  String get _query => _search.text.trim();
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = <int>[
      for (var i = 0; i < tfcRules2026.length; i++)
        if (_query.isEmpty || tfcRules2026[i].contains(_query)) i,
    ];
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: forest,
          title: const Text('TFC کے قوانین 2026'),
        ),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF174D35), Color(0xFF0B281C)]),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: gold.withValues(alpha: .55)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('تاندلیانوالہ فٹبال کمیٹی (TFC)', style: TextStyle(color: paleGold, fontWeight: FontWeight.w900, fontSize: 16)),
                  SizedBox(height: 5),
                  Text('قواعد و ضوابط 2026', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20)),
                  SizedBox(height: 5),
                  Text('کل 57 قوانین', style: TextStyle(color: muted, fontSize: 11)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'قانون تلاش کریں...',
                  prefixIcon: const Icon(Icons.search_rounded, color: gold),
                  filled: true,
                  fillColor: const Color(0xFF10271D),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final ruleNumber = filtered[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 9),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10271D),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: gold.withValues(alpha: .18)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: gold.withValues(alpha: .15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text('${ruleNumber + 1}', style: const TextStyle(color: paleGold, fontWeight: FontWeight.w900)),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: SelectableText(
                            tfcRules2026[ruleNumber],
                            textAlign: TextAlign.justify,
                            style: const TextStyle(color: Colors.white, height: 1.65, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
