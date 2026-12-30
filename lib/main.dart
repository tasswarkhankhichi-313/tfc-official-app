import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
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
import 'screens/tfc_club_dashboard_screen.dart';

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

class _StadiumPainter extends CustomPainter {
  _StadiumPainter({this.night = false});
  final bool night;

  @override
  void paint(Canvas canvas, Size size) {
    final sky = Paint()..shader = LinearGradient(
      begin: Alignment.topCenter, end: Alignment.bottomCenter,
      colors: night
          ? const [Color(0xFF061D31), Color(0xFF123D42), Color(0xFF17452D)]
          : const [Color(0xFFB16B45), Color(0xFF376B4B), Color(0xFF0A2A1B)],
    ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, sky);
    final light = Paint()..color = const Color(0xFFFFF4C6).withValues(alpha: .65);
    for (final x in [size.width * .12, size.width * .78]) {
      canvas.drawCircle(Offset(x, size.height * .18), 3.2, light);
      for (var i = 0; i < 5; i++) {
        canvas.drawLine(Offset(x - 9 + i * 4.5, size.height * .18), Offset(x - 15 + i * 7, size.height * .42), Paint()..color = light.color.withValues(alpha: .08)..strokeWidth = 1);
      }
    }
    final stands = Paint()..color = const Color(0xFF061B19).withValues(alpha: .48);
    canvas.drawRect(Rect.fromLTWH(0, size.height * .49, size.width, size.height * .17), stands);
    final field = Path()
      ..moveTo(size.width * .08, size.height * .65)
      ..lineTo(size.width * .92, size.height * .65)
      ..lineTo(size.width * 1.18, size.height * 1.12)
      ..lineTo(-size.width * .18, size.height * 1.12)
      ..close();
    canvas.drawPath(field, Paint()..shader = const LinearGradient(colors: [Color(0xFF3D8A43), Color(0xFF0C4C2B)]).createShader(Offset.zero & size));
    final lines = Paint()..color = Colors.white.withValues(alpha: .38)..style = PaintingStyle.stroke..strokeWidth = 1;
    canvas.drawLine(Offset(size.width * .5, size.height * .65), Offset(size.width * .5, size.height), lines);
    canvas.drawOval(Rect.fromCenter(center: Offset(size.width * .5, size.height * .77), width: size.width * .16, height: size.height * .12), lines);
    canvas.drawRect(Rect.fromLTWH(size.width * .34, size.height * .66, size.width * .32, size.height * .08), lines);
    final shade = Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black.withValues(alpha: .05), Colors.black.withValues(alpha: .42)]).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, shade);
  }

  @override
  bool shouldRepaint(covariant _StadiumPainter oldDelegate) => oldDelegate.night != night;
}

class _CardArtPainter extends CustomPainter {
  _CardArtPainter(this.kind);
  final int kind;

  @override
  void paint(Canvas canvas, Size size) {
    final goldPaint = Paint()..color = const Color(0xFFFFD66E).withValues(alpha: .65);
    final soft = Paint()..color = Colors.white.withValues(alpha: .10);
    final cx = size.width * .73;
    final cy = size.height * .43;
    if (kind == 0) {
      final cup = Path()
        ..moveTo(cx - 13, cy - 20)..lineTo(cx + 13, cy - 20)
        ..lineTo(cx + 9, cy + 5)..lineTo(cx + 4, cy + 13)
        ..lineTo(cx + 4, cy + 22)..lineTo(cx - 4, cy + 22)
        ..lineTo(cx - 4, cy + 13)..lineTo(cx - 9, cy + 5)..close();
      canvas.drawPath(cup, goldPaint);
      canvas.drawArc(Rect.fromCircle(center: Offset(cx - 14, cy - 7), radius: 10), 1.2, 4.2, false, Paint()..color = goldPaint.color..style = PaintingStyle.stroke..strokeWidth = 4);
      canvas.drawArc(Rect.fromCircle(center: Offset(cx + 14, cy - 7), radius: 10), -1.2, 4.2, false, Paint()..color = goldPaint.color..style = PaintingStyle.stroke..strokeWidth = 4);
      canvas.drawRect(Rect.fromCenter(center: Offset(cx, cy + 27), width: 25, height: 5), goldPaint);
    } else if (kind == 1) {
      canvas.drawCircle(Offset(cx, cy), 25, soft);
      for (var i = -2; i <= 2; i++) {
        canvas.drawLine(Offset(cx - 25, cy + i * 10), Offset(cx + 25, cy + i * 10), goldPaint..strokeWidth = 1.2);
        canvas.drawLine(Offset(cx + i * 10, cy - 25), Offset(cx + i * 10, cy + 25), goldPaint..strokeWidth = 1.2);
      }
      canvas.drawCircle(Offset(cx, cy), 13, Paint()..color = Colors.white.withValues(alpha: .5));
    } else if (kind == 2) {
      for (var i = 0; i < 3; i++) {
        final p = Paint()..color = const Color(0xFFB7D0B8).withValues(alpha: .25 + i * .08);
        canvas.drawRect(Rect.fromLTWH(cx - 31 + i * 26, cy - 9 + (i % 2) * 4, 19, 38 - (i % 2) * 8), p);
        canvas.drawRect(Rect.fromLTWH(cx - 27 + i * 26, cy - 18 + (i % 2) * 4, 11, 9), p);
      }
    } else if (kind == 3) {
      canvas.drawCircle(Offset(cx, cy + 4), 24, Paint()..color = const Color(0xFF0B2117).withValues(alpha: .35));
      canvas.drawCircle(Offset(cx, cy - 16), 12, goldPaint);
      final body = Path()..moveTo(cx - 23, cy + 25)..quadraticBezierTo(cx - 20, cy - 5, cx, cy - 4)..quadraticBezierTo(cx + 20, cy - 5, cx + 23, cy + 25)..close();
      canvas.drawPath(body, goldPaint);
      canvas.drawCircle(Offset(cx + 27, cy + 25), 12, Paint()..color = Colors.white.withValues(alpha: .7));
    } else if (kind == 4) {
      canvas.drawRect(Rect.fromLTWH(cx - 31, cy - 5, 62, 38), soft);
      canvas.drawLine(Offset(cx - 31, cy + 12), Offset(cx + 31, cy + 12), goldPaint..strokeWidth = 1);
      canvas.drawLine(Offset(cx, cy - 5), Offset(cx, cy + 33), goldPaint..strokeWidth = 1);
      canvas.drawCircle(Offset(cx, cy + 12), 9, Paint()..color = goldPaint.color..style = PaintingStyle.stroke..strokeWidth = 1.5);
    } else {
      for (var i = 0; i < 4; i++) {
        canvas.drawRect(Rect.fromLTWH(cx - 30 + i * 17, cy + 22 - i * 12, 11, 24 + i * 12), goldPaint);
      }
      final arrow = Path()..moveTo(cx - 29, cy + 3)..lineTo(cx - 3, cy - 14)..lineTo(cx + 8, cy - 3)..lineTo(cx + 30, cy - 29);
      canvas.drawPath(arrow, Paint()..color = Colors.white.withValues(alpha: .75)..style = PaintingStyle.stroke..strokeWidth = 3..strokeCap = StrokeCap.round);
    }
  }

  @override
  bool shouldRepaint(covariant _CardArtPainter oldDelegate) => oldDelegate.kind != kind;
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
      body: SafeArea(top: true, child: page),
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
    physics: const BouncingScrollPhysics(),
    slivers: [
      SliverToBoxAdapter(child: _topBar()),
      SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 0), child: _hero())),
      SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(18, 15, 18, 9), child: _sectionTitle(tr('MATCHDAY CENTRE','میچ ڈے سینٹر'), tr('The home of TFC football','ٹی ایف سی فٹبال کا مرکز')))),
      SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: _matchCard())),
      SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(18, 14, 18, 9), child: _sectionTitle(tr('EXPLORE THE COMMITTEE','کمیٹی کی معلومات'), tr('Everything TFC, in one place','ٹی ایف سی کی تمام معلومات ایک جگہ')))),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        sliver: SliverGrid.count(
          crossAxisCount: 3,
          mainAxisSpacing: 9,
          crossAxisSpacing: 9,
          childAspectRatio: 1.22,
          children: [
            _actionCard(Icons.person_add_alt_1_rounded, tr('Player Registration','کھلاڑیوں کی رجسٹریشن'), tr('Apply to join a club','کلب میں شمولیت کی درخواست'), 'assets/images/tfc_card_player_registration.jpg', () => _openPlayerHub()),
            _actionCard(Icons.add_business_rounded, tr('Club Registration','کلب رجسٹریشن'), tr('Register your club','اپنا کلب رجسٹر کریں'), 'assets/images/tfc_card_club_registration.jpg', () => _openClubRegistration()),
            _actionCard(Icons.scoreboard_rounded, tr('Live scores','لائیو اسکور'), tr('Match centre','میچ سینٹر'), 'assets/images/tfc_card_live_scores.jpg', () => setState(() => selected = 2)),
            _actionCard(Icons.emoji_events_rounded, tr('Tournaments','ٹورنامنٹس'), tr('Leagues & cups','لیگ اور کپ'), 'assets/images/tfc_card_tournaments.jpg', () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TfcTournamentsScreen()))),
            _actionCard(Icons.groups_rounded, tr('Our clubs','ہمارے کلبز'), tr('Club directory','کلب ڈائریکٹری'), 'assets/images/tfc_card_our_clubs.jpg', () => setState(() => selected = 3)),
            _actionCard(Icons.analytics_rounded, tr('Annual Overview','سالانہ جائزہ'), tr('Season stats & reports','سیزن کے اعدادوشمار'), 'assets/images/tfc_card_annual_overview.jpg', () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TfcAnnualOverviewScreen(urdu: widget.urdu)))),
          ],
        ),
      ),
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
        child: Column(children: [
          _sectionTitle(tr('INTERNATIONAL FOOTBALL','بین الاقوامی فٹبال'), tr('Live international matches','بین الاقوامی میچز کے لائیو اسکورز')),
          const SizedBox(height: 9),
          _quickLinkCard(Icons.public_rounded, tr('International Live Matches','بین الاقوامی لائیو میچز'), tr('Follow international fixtures and live scores','بین الاقوامی میچز اور لائیو اسکور دیکھیں'), () => setState(() => selected = 2)),
        ]),
      )),
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
        child: Column(children: [
          _sectionTitle(tr('NATIONAL FOOTBALL','قومی فٹبال'), tr('Pakistan football news and matches','پاکستانی فٹبال خبریں اور میچز')),
          const SizedBox(height: 9),
          _quickLinkCard(Icons.newspaper_rounded, tr('National Football News & Matches','قومی فٹبال خبریں اور میچز'), tr('News, fixtures and match updates','خبریں، شیڈول اور میچ اپڈیٹس'), () => setState(() => selected = 1)),
        ]),
      )),
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 22),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Image.asset('assets/images/Zarar_Digital_Art_Logo.png', width: 28, height: 28, fit: BoxFit.contain),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(tr('Powered by','بذریعہ'), style: const TextStyle(color: Color(0xFFCAD6CE), fontSize: 9, fontWeight: FontWeight.w600)),
            const Text('ZARAR DIGITAL ART', style: TextStyle(color: paleGold, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .7)),
          ]),
        ]),
      )),
    ],
  );

  Widget _topBar() => Container(
    padding: const EdgeInsets.fromLTRB(17, 8, 17, 9),
    decoration: const BoxDecoration(
      gradient: LinearGradient(colors: [Color(0xFF063B29), Color(0xFF031C14)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
      border: Border(bottom: BorderSide(color: gold, width: 1)),
    ),
    child: Row(children: [
      _crest(48),
      const SizedBox(width: 10),
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('TFC', style: TextStyle(fontSize: 22, letterSpacing: 3.5, fontWeight: FontWeight.w900, color: Colors.white)),
        Text('OFFICIAL • TANDLIANWALA', style: TextStyle(fontSize: 9, letterSpacing: 1.05, color: paleGold, fontWeight: FontWeight.w700)),
      ])),
      _roundHeaderButton(Icons.translate_rounded, widget.onLanguage),
      const SizedBox(width: 8),
      _roundHeaderButton(Icons.notifications_none_rounded, () => _notice(tr('Notifications','اطلاعات'))),
    ]),
  );

  Widget _roundHeaderButton(IconData icon, VoidCallback action) => SizedBox(
    width: 43, height: 43,
    child: IconButton(onPressed: action, style: IconButton.styleFrom(
      foregroundColor: paleGold, backgroundColor: const Color(0xFF0C3828),
      side: const BorderSide(color: gold, width: 1.2), padding: EdgeInsets.zero,
    ), icon: Icon(icon, size: 22)),
  );

  Widget _hero() => Container(
    height: 222,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(25),
      border: Border.all(color: gold, width: 1.5),
      boxShadow: [BoxShadow(color: emerald.withValues(alpha: .28), blurRadius: 18, offset: const Offset(0, 7))],
    ),
    child: Stack(children: [
      Positioned.fill(child: Image.asset('assets/images/tfc_hero_photo.jpg', fit: BoxFit.cover)),
      Positioned.fill(child: ColoredBox(color: Colors.black.withValues(alpha: .55))),
      Positioned(right: 13, top: 18, child: Image.asset('assets/icons/TFC_Official_Logo.png', width: 92, height: 92, fit: BoxFit.contain)),
      Padding(padding: const EdgeInsets.fromLTRB(18, 15, 112, 13), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(color: const Color(0xAA16472F), borderRadius: BorderRadius.circular(20), border: Border.all(color: gold)),
            child: Text(tr('OFFICIAL DIGITAL PLATFORM','آفیشل ڈیجیٹل پلیٹ فارم'), style: const TextStyle(color: paleGold, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: .5))),
          const SizedBox(height: 11),
          Text(tr('THE GAME.\nTHE COMMUNITY.\nTHE PRIDE.','کھیل۔\\nکمیونٹی۔\\nہماری پہچان۔'),
            style: const TextStyle(color: paleGold, fontSize: 22, height: 1.08, fontWeight: FontWeight.w900, letterSpacing: .1, shadows: [Shadow(color: Colors.black87, blurRadius: 8)])),
          const SizedBox(height: 7),
          Text(tr('Welcome to TFC','ٹی ایف سی میں خوش آمدید'), style: const TextStyle(color: paleGold, fontSize: 11, fontWeight: FontWeight.w700, shadows: [Shadow(color: Colors.black, blurRadius: 5)])),
          const SizedBox(height: 9),
          OutlinedButton(
            onPressed: () => setState(() => selected = 2),
            style: OutlinedButton.styleFrom(foregroundColor: paleGold, side: const BorderSide(color: gold), backgroundColor: const Color(0x66051D14), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), minimumSize: Size.zero),
            child: Text(tr('Explore TFC   →','ٹی ایف سی دیکھیں   ←'), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
          ),
        ],
      )),
      Positioned(left: 0, right: 0, bottom: 0, height: 5, child: Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF98721D), gold, Color(0xFFFFE9A8)])))),
    ]),
  );

  Widget _matchCard() => Container(
    height: 170,
    padding: const EdgeInsets.fromLTRB(15, 12, 15, 10),
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(23),
      border: Border.all(color: gold, width: 1.3),
    ),
    child: Stack(children: [
      Positioned.fill(child: Image.asset('assets/images/tfc_matchday_photo.jpg', fit: BoxFit.cover)),
      Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: Colors.black.withValues(alpha: .30)))),
      Column(children: [
        Row(children: [
          const Icon(Icons.calendar_month_rounded, color: gold, size: 19), const SizedBox(width: 7),
          Text(tr('UPCOMING FIXTURE','آنے والا میچ'), style: const TextStyle(color: paleGold, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: .6)),
          const Spacer(),
          Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), decoration: BoxDecoration(color: const Color(0xFF145B35), borderRadius: BorderRadius.circular(20), border: Border.all(color: gold.withValues(alpha: .6))), child: const Text('TFC', style: TextStyle(color: paleGold, fontWeight: FontWeight.w900, fontSize: 10))),
        ]),
        const Spacer(),
        Row(children: [
          Expanded(child: _teamBadge('TFC', Icons.shield_rounded)),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Text('VS', style: TextStyle(color: gold, fontSize: 23, fontWeight: FontWeight.w900, letterSpacing: 2))),
          Expanded(child: _teamBadge('OPPONENT', Icons.sports_soccer_rounded)),
        ]),
        const Spacer(),
        const Divider(color: Color(0x55FFFFFF), height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.info_outline_rounded, size: 14, color: Colors.white70), const SizedBox(width: 7),
          Flexible(child: Text(tr('Fixtures will appear when published by TFC','ٹی ایف سی کی جانب سے شیڈول جاری ہونے پر یہاں دکھایا جائے گا'), textAlign: TextAlign.center, style: const TextStyle(color: paleGold, fontSize: 9, fontWeight: FontWeight.w800))),
        ]),
      ]),
    ]),
  );

  Widget _teamBadge(String name, IconData icon) => Column(children: [
    Container(width: 62, height: 62, decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF0A4A31), border: Border.all(color: gold, width: 1.6), boxShadow: [BoxShadow(color: gold.withValues(alpha: .15), blurRadius: 10)]), child: Icon(icon, color: paleGold, size: 31)),
    const SizedBox(height: 4), Text(name, style: const TextStyle(color: paleGold, fontSize: 11, fontWeight: FontWeight.w900)),
  ]);

  Widget _sectionTitle(String title, String subtitle) => Row(children: [
    Container(width: 4, height: 36, decoration: BoxDecoration(color: gold, borderRadius: BorderRadius.circular(8))),
    const SizedBox(width: 9),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 15, color: paleGold, fontWeight: FontWeight.w900, letterSpacing: .4)),
      const SizedBox(height: 2), Text(subtitle, style: const TextStyle(fontSize: 11, color: Color(0xFFCAD6CE))),
    ])),
    const Icon(Icons.arrow_forward_rounded, color: gold, size: 21),
  ]);

  Widget _quickLinkCard(IconData icon, String title, String subtitle, VoidCallback action) => Material(
    color: const Color(0xFF0B2A1E),
    borderRadius: BorderRadius.circular(15),
    child: InkWell(
      onTap: action,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: gold.withValues(alpha: .8), width: 1),
        ),
        child: Row(children: [
          Container(width: 42, height: 42,
            decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF17442E), border: Border.all(color: gold)),
            child: Icon(icon, color: paleGold, size: 22)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(title, style: const TextStyle(color: paleGold, fontSize: 13, fontWeight: FontWeight.w900)),
            const SizedBox(height: 3),
            Text(subtitle, style: const TextStyle(color: paleGold, fontSize: 10, fontWeight: FontWeight.w700)),
          ])),
          const Icon(Icons.arrow_forward_ios_rounded, color: gold, size: 15),
        ]),
      ),
    ),
  );

  Widget _actionCard(IconData icon, String title, String subtitle, String imagePath, VoidCallback action) => Material(
    color: const Color(0xFF0B2A1E),
    borderRadius: BorderRadius.circular(19),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: action,
      borderRadius: BorderRadius.circular(19),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: gold, width: 1.2),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(imagePath, fit: BoxFit.cover),
            const DecoratedBox(decoration: BoxDecoration(color: Color(0x66000000))),
            Positioned(
              left: 10,
              top: 10,
              child: Container(
                width: 37,
                height: 37,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xDD08271B),
                  border: Border.all(color: gold, width: 1.2),
                ),
                child: Icon(icon, color: paleGold, size: 20),
              ),
            ),
            Positioned(
              left: 10,
              right: 7,
              bottom: 9,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: paleGold, fontWeight: FontWeight.w900, fontSize: 13, height: 1.08, shadows: [Shadow(color: Colors.black, blurRadius: 5)])),
                  const SizedBox(height: 4),
                  Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: paleGold, fontSize: 10, fontWeight: FontWeight.w700, height: 1.05, shadows: [Shadow(color: Colors.black, blurRadius: 4)])),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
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
    SliverToBoxAdapter(child: Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
      child: _sectionTitle(tr('TFC SERVICES','ٹی ایف سی سروسز'), tr('Everything TFC, in one place','ٹی ایف سی کی تمام سروسز ایک جگہ')),
    )),
    SliverPadding(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 20),
      sliver: SliverList(delegate: SliverChildListDelegate([
        _service(Icons.admin_panel_settings_rounded, tr('Committee & Staff','کمیٹی اور اسٹاف'), () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TfcLocalAdminReviewScreen(urdu: widget.urdu)))),
        _service(Icons.sports_rounded, tr('Referee Centre','ریفری سینٹر'), () => _openOfficialsAwards(0)),
        _service(Icons.workspace_premium_rounded, tr('Awards & Legends','اعزازات اور لیجنڈز'), () => _openOfficialsAwards(1)),
        _service(Icons.swap_horiz_rounded, tr('Player Transfers','پلیئر ٹرانسفر'), () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TfcPlayerTransfersScreen(urdu: widget.urdu)))),
        _service(Icons.contact_support_rounded, tr('Contact TFC','ٹی ایف سی سے رابطہ'), () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TfcContactScreen(urdu: widget.urdu)))),
        _service(Icons.gavel_rounded, tr('Rules & Regulations 2026','قواعد و ضوابط 2026'), () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TfcRules2026Screen(urdu: widget.urdu)))),
        _service(Icons.emoji_events_rounded, tr('Annual Tournament Archive','سالانہ ٹورنامنٹ ریکارڈ'), () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TfcAnnualTournamentArchiveScreen(urdu: widget.urdu)))),
        _service(Icons.leaderboard_rounded, tr('Season Team Rankings','سالانہ ٹیم رینکنگ'), () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TfcSeasonStandingsScreen(urdu: widget.urdu)))),
        _service(Icons.photo_library_rounded, tr('Media Gallery','میڈیا گیلری'), () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TfcMediaGalleryScreen(urdu: widget.urdu)))),
      ])),
    ),
  ]);

  Widget _serviceCard(IconData icon, String title, String imagePath, VoidCallback tap) => Material(
    color: const Color(0xFF0B2A1E),
    borderRadius: BorderRadius.circular(17),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: tap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: gold, width: 1.15),
        ),
        child: Stack(children: [
          Positioned.fill(child: Image.asset(imagePath, fit: BoxFit.cover)),
          Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [Colors.black.withValues(alpha: .04), Colors.black.withValues(alpha: .72)]),
          ))),
          Positioned(left: 9, top: 9, child: Container(
            width: 34, height: 34,
            decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xCC08271B), border: Border.all(color: gold)),
            child: Icon(icon, color: paleGold, size: 18),
          )),
          Positioned(left: 9, right: 7, bottom: 9, child: Text(title,
            maxLines: 3, overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11, height: 1.08))),
        ]),
      ),
    ),
  );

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
  final _shirtNumber = TextEditingController();
  List<TfcClub> _availableClubs = [];
  String? _selectedClubId;
  String? _bloodGroup;
  TfcPlayerPosition _position = TfcPlayerPosition.unknown;
  bool _saving = false;
  String? _photoPath;
  final ImagePicker _photoPicker = ImagePicker();
  String tr(String en, String ur) => widget.urdu ? ur : en;

  @override
  void initState() {
    super.initState();
    _loadAvailableClubs();
  }

  Future<void> _loadAvailableClubs() async {
    final clubs = await TfcLocalStore().clubs();
    if (!mounted) return;
    setState(() {
      _availableClubs = clubs.where((c) =>
        c.status == TfcApprovalStatus.approved || c.status == TfcApprovalStatus.active
      ).toList();
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _dob.dispose();
    _phone.dispose();
    _club.dispose();
    _shirtNumber.dispose();
    super.dispose();
  }

  Future<void> _pickPlayerPhoto() async {
    try {
      final picked = await _photoPicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 88,
        maxWidth: 1200,
        maxHeight: 1200,
      );
      if (picked == null) return;
      final directory = await getApplicationDocumentsDirectory();
      final extension = picked.path.contains('.') ? picked.path.split('.').last.toLowerCase() : 'jpg';
      final destination = File('${directory.path}/player_photo_${DateTime.now().microsecondsSinceEpoch}.$extension');
      await File(picked.path).copy(destination.path);
      if (!mounted) return;
      setState(() => _photoPath = destination.path);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(tr('Could not select player photo: $e', 'کھلاڑی کی تصویر منتخب نہیں ہو سکی: $e')),
      ));
    }
  }

  Widget _playerPhotoPicker() {
    final hasPhoto = _photoPath != null && File(_photoPath!).existsSync();
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF10271D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: gold.withValues(alpha: .55)),
      ),
      child: Row(children: [
        CircleAvatar(
          radius: 39,
          backgroundColor: forest,
          backgroundImage: hasPhoto ? FileImage(File(_photoPath!)) : null,
          child: hasPhoto ? null : const Icon(Icons.person_rounded, color: paleGold, size: 38),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr('Player Photo', 'کھلاڑی کی تصویر'), style: const TextStyle(color: paleGold, fontWeight: FontWeight.w900, fontSize: 14)),
            const SizedBox(height: 4),
            Text(tr('Add a clear player profile photo (optional)', 'کھلاڑی کی واضح پروفائل تصویر لگائیں (اختیاری)'), style: const TextStyle(color: muted, fontSize: 11)),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _saving ? null : _pickPlayerPhoto,
              icon: const Icon(Icons.photo_library_outlined, size: 17),
              label: Text(hasPhoto ? tr('Change Photo', 'تصویر تبدیل کریں') : tr('Upload Photo', 'تصویر اپلوڈ کریں')),
              style: OutlinedButton.styleFrom(foregroundColor: paleGold, side: const BorderSide(color: gold), visualDensity: VisualDensity.compact),
            ),
          ],
        )),
      ]),
    );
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
        photoPath: _photoPath,
        bloodGroup: _bloodGroup,
        clubId: _selectedClubId,
        shirtNumber: int.tryParse(_shirtNumber.text.trim()),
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
                _playerPhotoPicker(),
                const SizedBox(height: 16),
                _field(_name, tr('Player full name *', 'کھلاڑی کا پورا نام *'), required: true),
                const SizedBox(height: 14),
                _field(_dob, tr('Date of birth (YYYY-MM-DD)', 'تاریخ پیدائش (سال-مہینہ-دن)'), hint: '2005-08-21'),
                const SizedBox(height: 14),
                _field(_phone, tr('Contact phone (optional)', 'رابطہ نمبر (اختیاری)'), keyboard: TextInputType.phone),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: _selectedClubId,
                  decoration: InputDecoration(
                    labelText: tr('Select affiliated club', 'اپنا رجسٹرڈ کلب منتخب کریں'),
                    helperText: tr('Only TFC-approved clubs are listed.', 'فہرست میں صرف TFC سے منظور شدہ کلب شامل ہیں۔'),
                    filled: true,
                    fillColor: const Color(0xFF10271D),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  dropdownColor: forest,
                  items: _availableClubs.map((club) => DropdownMenuItem<String>(
                    value: club.id,
                    child: Text(club.name, overflow: TextOverflow.ellipsis),
                  )).toList(),
                  onChanged: (value) => setState(() => _selectedClubId = value),
                ),
                const SizedBox(height: 14),
                _field(_shirtNumber, tr('Shirt number (optional)', 'شرٹ نمبر (اختیاری)'), keyboard: TextInputType.number),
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
  final _chairman = TextEditingController();
  final _clubManager = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _founded = TextEditingController();
  final ImagePicker _logoPicker = ImagePicker();
  bool _saving = false;
  String? _logoPath;
  String? _managerPhotoPath;
  String tr(String en, String ur) => widget.urdu ? ur : en;

  @override
  void dispose() {
    _clubName.dispose();
    _manager.dispose();
    _chairman.dispose();
    _clubManager.dispose();
    _phone.dispose();
    _address.dispose();
    _founded.dispose();
    super.dispose();
  }

  Future<void> _pickClubLogo() async {
    try {
      final picked = await _logoPicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 88,
        maxWidth: 1200,
        maxHeight: 1200,
      );
      if (picked == null) return;
      final directory = await getApplicationDocumentsDirectory();
      final extension = picked.path.contains('.')
          ? picked.path.split('.').last.toLowerCase()
          : 'jpg';
      final destination = File(
        '${directory.path}/club_logo_${DateTime.now().microsecondsSinceEpoch}.$extension',
      );
      await File(picked.path).copy(destination.path);
      if (!mounted) return;
      setState(() => _logoPath = destination.path);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(tr('Could not select club logo: $e', 'کلب کا لوگو منتخب نہیں ہو سکا: $e')),
      ));
    }
  }

  Future<void> _pickManagerPhoto() async {
    try {
      final picked = await _logoPicker.pickImage(source: ImageSource.gallery, imageQuality: 88, maxWidth: 1200, maxHeight: 1200);
      if (picked == null) return;
      final directory = await getApplicationDocumentsDirectory();
      final extension = picked.path.contains('.') ? picked.path.split('.').last.toLowerCase() : 'jpg';
      final destination = File('${directory.path}/club_manager_${DateTime.now().microsecondsSinceEpoch}.$extension');
      await File(picked.path).copy(destination.path);
      if (!mounted) return;
      setState(() => _managerPhotoPath = destination.path);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('Could not select manager photo: $e', 'مینیجر کی تصویر منتخب نہیں ہو سکی: $e'))));
    }
  }

  Widget _managerPhotoPicker() {
    final hasPhoto = _managerPhotoPath != null && File(_managerPhotoPath!).existsSync();
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: const Color(0xFF10271D), borderRadius: BorderRadius.circular(16), border: Border.all(color: gold.withValues(alpha: .55))),
      child: Row(children: [
        CircleAvatar(radius: 38, backgroundColor: forest, backgroundImage: hasPhoto ? FileImage(File(_managerPhotoPath!)) : null,
          child: hasPhoto ? null : const Icon(Icons.person_pin_rounded, color: paleGold, size: 38)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tr('Club Owner Photo', 'کلب اونر کی تصویر'), style: const TextStyle(color: paleGold, fontWeight: FontWeight.w900, fontSize: 14)),
          const SizedBox(height: 4),
          Text(tr('The registered club owner will appear on the club profile (optional)', 'رجسٹرڈ کلب اونر کی تصویر کلب پروفائل پر دکھائی جائے گی (اختیاری)'), style: const TextStyle(color: muted, fontSize: 11)),
          const SizedBox(height: 8),
          OutlinedButton.icon(onPressed: _saving ? null : _pickManagerPhoto,
            icon: const Icon(Icons.photo_library_outlined, size: 17),
            label: Text(hasPhoto ? tr('Change Photo', 'تصویر تبدیل کریں') : tr('Upload Photo', 'تصویر اپلوڈ کریں')),
            style: OutlinedButton.styleFrom(foregroundColor: paleGold, side: const BorderSide(color: gold), visualDensity: VisualDensity.compact)),
        ])),
      ]),
    );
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
        logoPath: _logoPath,
        managerPhotoPath: _managerPhotoPath,
        ownerName: _manager.text.trim(),
        ownerPhotoPath: _managerPhotoPath,
        chairmanName: _chairman.text.trim(),
        managerName: _clubManager.text.trim(),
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
                _clubLogoPicker(),
                const SizedBox(height: 14),
                _managerPhotoPicker(),
                const SizedBox(height: 16),
                _clubField(_clubName, tr('Club name *', 'کلب کا نام *'), required: true),
                const SizedBox(height: 13),
                _clubField(_manager, tr('Club Owner Full Name *', 'کلب اونر کا پورا نام *'), required: true),
                const SizedBox(height: 13),
                _clubField(_chairman, tr('Chairman name', 'چیئرمین کا نام')),
                const SizedBox(height: 13),
                _clubField(_clubManager, tr('Club manager name', 'کلب منیجر کا نام')),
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

  Widget _clubLogoPicker() {
    final hasLogo = _logoPath != null && File(_logoPath!).existsSync();
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF10271D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: gold.withValues(alpha: .55)),
      ),
      child: Row(children: [
        Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            color: forest,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: gold.withValues(alpha: .7)),
          ),
          clipBehavior: Clip.antiAlias,
          child: hasLogo
              ? Image.file(File(_logoPath!), fit: BoxFit.contain)
              : const Icon(Icons.shield_outlined, color: paleGold, size: 38),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr('Club Logo','کلب کا لوگو'),
              style: const TextStyle(color: paleGold, fontWeight: FontWeight.w900, fontSize: 14)),
            const SizedBox(height: 4),
            Text(tr('Upload your club badge or logo (optional)','اپنے کلب کا بیج یا لوگو اپلوڈ کریں (اختیاری)'),
              style: const TextStyle(color: muted, fontSize: 11)),
            const SizedBox(height: 9),
            OutlinedButton.icon(
              onPressed: _saving ? null : _pickClubLogo,
              icon: const Icon(Icons.upload_rounded, size: 17),
              label: Text(hasLogo ? tr('Change Logo','لوگو تبدیل کریں') : tr('Upload Logo','لوگو اپلوڈ کریں')),
              style: OutlinedButton.styleFrom(
                foregroundColor: paleGold,
                side: const BorderSide(color: gold),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ],
        )),
      ]),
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
  final TextEditingController _search = TextEditingController();
  List<TfcClub> _clubs = [];
  bool _loading = true;
  String _filter = 'all';
  String tr(String en, String ur) => widget.urdu ? ur : en;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final clubs = await _store.clubs();
    if (!mounted) return;
    setState(() {
      _clubs = clubs;
      _loading = false;
    });
  }

  bool _approved(TfcClub c) =>
      c.status == TfcApprovalStatus.approved ||
      c.status == TfcApprovalStatus.active;

  String _status(TfcApprovalStatus status) => switch (status) {
    TfcApprovalStatus.draft => tr('Draft', 'ابتدائی مسودہ'),
    TfcApprovalStatus.submitted => tr('Submitted', 'جمع شدہ'),
    TfcApprovalStatus.underReview => tr('Under review', 'زیرِ جائزہ'),
    TfcApprovalStatus.moreInfoRequired => tr('More information required', 'مزید معلومات درکار'),
    TfcApprovalStatus.approved || TfcApprovalStatus.active => tr('Approved', 'منظور شدہ'),
    TfcApprovalStatus.rejected => tr('Rejected', 'مسترد'),
    TfcApprovalStatus.suspended => tr('Suspended', 'معطل'),
  };

  List<TfcClub> get _visible {
    final q = _search.text.trim().toLowerCase();
    return _clubs.where((c) {
      final matches = q.isEmpty ||
          c.name.toLowerCase().contains(q) ||
          (c.address ?? '').toLowerCase().contains(q) ||
          (c.chairmanName ?? '').toLowerCase().contains(q);
      final approved = _approved(c);
      return matches &&
          (_filter == 'all' || (_filter == 'approved' && approved) ||
              (_filter == 'pending' && !approved));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: widget.urdu ? TextDirection.rtl : TextDirection.ltr,
      child: CustomScrollView(slivers: [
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
            IconButton(onPressed: _load, icon: const Icon(Icons.refresh_rounded, color: paleGold)),
          ]),
        )),
        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
          child: TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: tr('Search club, area or manager', 'کلب، علاقہ یا مینیجر تلاش کریں'),
              prefixIcon: const Icon(Icons.search_rounded, color: gold),
              filled: true, fillColor: const Color(0xFF10271D),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        )),
        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Wrap(spacing: 7, children: [
            _filterChip('all', tr('All clubs', 'تمام کلبز')),
            _filterChip('approved', tr('Approved', 'منظور شدہ')),
            _filterChip('pending', tr('Pending', 'زیرِ التوا')),
          ]),
        )),
        if (_loading)
          const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
        else if (_visible.isEmpty)
          SliverFillRemaining(hasScrollBody: false, child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Text(
                tr('No matching club records are saved on this device yet.', 'اس موبائل میں تلاش کے مطابق کوئی کلب ریکارڈ موجود نہیں۔'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: muted),
              ),
            ),
          ))
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
            sliver: SliverList(delegate: SliverChildBuilderDelegate(
              (context, index) {
                final club = _visible[index];
                final hasLogo = club.logoPath != null && File(club.logoPath!).existsSync();
                return Card(
                  color: const Color(0xFF10271D),
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: gold.withValues(alpha: .18)),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    leading: CircleAvatar(
                      radius: 27,
                      backgroundColor: green,
                      backgroundImage: hasLogo ? FileImage(File(club.logoPath!)) : null,
                      child: hasLogo ? null : const Icon(Icons.shield_rounded, color: paleGold, size: 27),
                    ),
                    title: Text(club.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        [if ((club.address ?? '').isNotEmpty) club.address!, if ((club.chairmanName ?? '').isNotEmpty) club.chairmanName!].join(' • ').isEmpty
                            ? tr('Details not provided', 'تفصیلات درج نہیں')
                            : [if ((club.address ?? '').isNotEmpty) club.address!, if ((club.chairmanName ?? '').isNotEmpty) club.chairmanName!].join(' • '),
                        style: const TextStyle(color: muted, fontSize: 11),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                      decoration: BoxDecoration(
                        color: (_approved(club) ? emerald : gold).withValues(alpha: .18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(_status(club.status), style: const TextStyle(color: paleGold, fontSize: 9, fontWeight: FontWeight.w700)),
                    ),
                    onTap: () async { await Navigator.of(context).push(MaterialPageRoute(builder: (_) => TfcClubDashboardScreen(club: club, urdu: widget.urdu))); if (mounted) await _load(); },
                  ),
                );
              },
              childCount: _visible.length,
            )),
          ),
        const SliverToBoxAdapter(child: Padding(
          padding: EdgeInsets.fromLTRB(18, 0, 18, 18),
          child: Text(
            'Local records only. Club applications and approval decisions are not yet synced between devices.',
            textAlign: TextAlign.center,
            style: TextStyle(color: muted, fontSize: 10),
          ),
        )),
      ]),
    );
  }

  Widget _filterChip(String value, String label) => ChoiceChip(
    label: Text(label),
    selected: _filter == value,
    onSelected: (_) => setState(() => _filter = value),
    selectedColor: gold,
    backgroundColor: const Color(0xFF10271D),
    labelStyle: TextStyle(
      color: _filter == value ? ink : Colors.white,
      fontSize: 11,
      fontWeight: FontWeight.w700,
    ),
  );

  Future<void> _showClubDetails(TfcClub club) async {
    final players = await _store.players();
    if (!mounted) return;
    final squad = players.where((p) {
      final sameClub = (p.clubId ?? '').trim().toLowerCase() == club.id.toLowerCase() ||
          (p.clubId ?? '').trim().toLowerCase() == club.name.trim().toLowerCase();
      final approved = p.status == TfcApprovalStatus.approved || p.status == TfcApprovalStatus.active;
      return sameClub && approved;
    }).toList()
      ..sort((a, b) => (a.shirtNumber ?? 999).compareTo(b.shirtNumber ?? 999));
    final hasLogo = club.logoPath != null && File(club.logoPath!).existsSync();
    final ownerPhoto = club.ownerPhotoPath ?? club.managerPhotoPath;
    final hasOwnerPhoto = ownerPhoto != null && File(ownerPhoto).existsSync();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF10271D),
      isScrollControlled: true,
      builder: (ctx) => Directionality(
        textDirection: widget.urdu ? TextDirection.rtl : TextDirection.ltr,
        child: SafeArea(child: FractionallySizedBox(
          heightFactor: .88,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Column(children: [
                  CircleAvatar(radius: 38, backgroundColor: green,
                    backgroundImage: hasLogo ? FileImage(File(club.logoPath!)) : null,
                    child: hasLogo ? null : const Icon(Icons.shield_rounded, color: paleGold, size: 38)),
                  const SizedBox(height: 5),
                  Text(tr('Club Logo', 'کلب لوگو'), style: const TextStyle(color: muted, fontSize: 10)),
                ]),
                const SizedBox(width: 26),
                Column(children: [
                  CircleAvatar(radius: 38, backgroundColor: green,
                    backgroundImage: hasOwnerPhoto ? FileImage(File(ownerPhoto!)) : null,
                    child: hasOwnerPhoto ? null : const Icon(Icons.person_pin_rounded, color: paleGold, size: 38)),
                  const SizedBox(height: 5),
                  Text(tr('Club Owner', 'کلب اونر'), style: const TextStyle(color: muted, fontSize: 10)),
                ]),
              ]),
              const SizedBox(height: 12),
              Text(club.name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
              const SizedBox(height: 14),
              _clubDetail(tr('Approval status', 'منظوری کی حیثیت'), _status(club.status)),
              _clubDetail(tr('Club Owner', 'کلب اونر'), club.ownerName ?? club.chairmanName ?? '—'),
              _clubDetail(tr('Contact number', 'رابطہ نمبر'), club.contactPhone ?? '—'),
              _clubDetail(tr('Address', 'پتہ'), club.address ?? '—'),
              _clubDetail(tr('Founded', 'قیام'), club.foundedOn ?? '—'),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: Text(tr('OFFICIAL SQUAD', 'مکمل اسکواڈ'), style: const TextStyle(color: paleGold, fontWeight: FontWeight.w900, fontSize: 15))),
                Text('${squad.length} ${tr('Players', 'کھلاڑی')}', style: const TextStyle(color: muted, fontSize: 11)),
              ]),
              const SizedBox(height: 10),
              if (squad.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(color: forest, borderRadius: BorderRadius.circular(14), border: Border.all(color: gold.withValues(alpha: .25))),
                  child: Text(
                    tr('No approved players are linked to this club yet. Approved player registrations will appear here automatically.',
                       'ابھی اس کلب کے ساتھ کوئی منظور شدہ کھلاڑی منسلک نہیں۔ کھلاڑیوں کی منظور شدہ رجسٹریشن یہاں خود ظاہر ہوگی۔'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: muted, fontSize: 11, height: 1.5),
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: squad.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4, crossAxisSpacing: 8, mainAxisSpacing: 10, childAspectRatio: .76,
                  ),
                  itemBuilder: (context, index) {
                    final player = squad[index];
                    final hasPhoto = player.photoPath != null && File(player.photoPath!).existsSync();
                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => _showClubSquadPlayer(player, club),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(color: forest, borderRadius: BorderRadius.circular(12), border: Border.all(color: gold.withValues(alpha: .22))),
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          CircleAvatar(radius: 27, backgroundColor: green,
                            backgroundImage: hasPhoto ? FileImage(File(player.photoPath!)) : null,
                            child: hasPhoto ? null : const Icon(Icons.person, color: paleGold, size: 25)),
                          const SizedBox(height: 5),
                          Text(player.fullName, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 3),
                          Text('#${player.shirtNumber ?? '—'}', style: const TextStyle(color: paleGold, fontSize: 10, fontWeight: FontWeight.w900)),
                        ]),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 12),
              Text(
                tr('Only approved players are shown in the official squad.', 'آفیشل اسکواڈ میں صرف منظور شدہ کھلاڑی دکھائے جاتے ہیں۔'),
                style: const TextStyle(color: muted, fontSize: 10),
                textAlign: TextAlign.center,
              ),
            ]),
          ),
        )),
      ),
    );
  }

  void _showClubSquadPlayer(TfcPlayer player, TfcClub club) {
    final hasPhoto = player.photoPath != null && File(player.photoPath!).existsSync();
    showDialog<void>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: widget.urdu ? TextDirection.rtl : TextDirection.ltr,
        child: AlertDialog(
          backgroundColor: const Color(0xFF10271D),
          title: Text(player.fullName, textAlign: TextAlign.center),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            CircleAvatar(radius: 48, backgroundColor: green,
              backgroundImage: hasPhoto ? FileImage(File(player.photoPath!)) : null,
              child: hasPhoto ? null : const Icon(Icons.person, color: paleGold, size: 45)),
            const SizedBox(height: 12),
            _clubDetail(tr('Club', 'کلب'), club.name),
            _clubDetail(tr('Position', 'پوزیشن'), player.position.name),
            _clubDetail(tr('Shirt Number', 'شرٹ نمبر'), player.shirtNumber?.toString() ?? '—'),
            _clubDetail(tr('Registration ID', 'رجسٹریشن نمبر'), player.registrationNumber ?? '—'),
            _clubDetail(tr('Date of Birth', 'تاریخ پیدائش'), player.dateOfBirth ?? '—'),
          ]),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('Close', 'بند کریں')))],
        ),
      ),
    );
  }

  Widget _clubDetail(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(children: [
      SizedBox(width: 125, child: Text(label, style: const TextStyle(color: muted, fontSize: 12))),
      Expanded(child: Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
    ]),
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
