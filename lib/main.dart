import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Color tfcGreen = Color(0xFF064B2D);
const Color tfcDeepGreen = Color(0xFF032719);
const Color tfcGold = Color(0xFFD9AE24);
const Color tfcLightGold = Color(0xFFFFE49A);
const Color tfcSurface = Color(0xFF0D3825);
const Color tfcBackground = Color(0xFF041B11);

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

  String tr(String en, String ur) => urdu ? ur : en;

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: tfcGold,
      brightness: Brightness.dark,
      primary: tfcGold,
      secondary: tfcLightGold,
      surface: tfcSurface,
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TFC Official',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: scheme,
        scaffoldBackgroundColor: tfcBackground,
        appBarTheme: const AppBarTheme(
          backgroundColor: tfcDeepGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: tfcSurface,
          elevation: 3,
          shadowColor: Colors.black45,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: tfcGold.withValues(alpha: 0.25)),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: tfcDeepGreen,
          indicatorColor: tfcGold.withValues(alpha: 0.20),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            return TextStyle(
              color: states.contains(WidgetState.selected)
                  ? tfcLightGold
                  : Colors.white60,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            );
          }),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            return IconThemeData(
              color: states.contains(WidgetState.selected)
                  ? tfcLightGold
                  : Colors.white60,
            );
          }),
        ),
      ),
      home: Directionality(
        textDirection: urdu ? TextDirection.rtl : TextDirection.ltr,
        child: TfcHome(urdu: urdu, tr: tr, onLanguage: toggleLanguage),
      ),
    );
  }
}

class TfcHome extends StatefulWidget {
  const TfcHome({
    super.key,
    required this.urdu,
    required this.tr,
    required this.onLanguage,
  });

  final bool urdu;
  final String Function(String, String) tr;
  final VoidCallback onLanguage;

  @override
  State<TfcHome> createState() => _TfcHomeState();
}

class _TfcHomeState extends State<TfcHome> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final tr = widget.tr;
    final labels = [
      tr('Home', 'ہوم'),
      tr('News', 'خبریں'),
      tr('Matches', 'میچز'),
      tr('Clubs', 'کلبز'),
      tr('More', 'مزید'),
    ];
    final pages = [
      _home(tr),
      _placeholder(
        Icons.newspaper_rounded,
        tr('Official News', 'سرکاری خبریں'),
        tr(
          'Committee-approved announcements will appear here.',
          'کمیٹی سے منظور شدہ اعلانات یہاں دکھائے جائیں گے۔',
        ),
      ),
      _placeholder(
        Icons.sports_soccer_rounded,
        tr('Fixtures & Results', 'میچ شیڈول اور نتائج'),
        tr(
          'Upcoming fixtures, results and league tables.',
          'آنے والے میچز، نتائج اور لیگ ٹیبل۔',
        ),
      ),
      _placeholder(
        Icons.groups_rounded,
        tr('Club Directory', 'کلب ڈائریکٹری'),
        tr(
          'Registered club profiles will appear here.',
          'رجسٹرڈ کلبز کے پروفائل یہاں دکھائے جائیں گے۔',
        ),
      ),
      _more(tr),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            _crest(size: 38),
            const SizedBox(width: 10),
            const Text(
              'TFC',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                letterSpacing: 2.5,
                fontSize: 21,
              ),
            ),
            const Spacer(),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: tfcGold.withValues(alpha: 0.55)),
                borderRadius: BorderRadius.circular(30),
                color: Colors.white.withValues(alpha: 0.04),
              ),
              child: TextButton(
                onPressed: widget.onLanguage,
                style: TextButton.styleFrom(
                  foregroundColor: tfcLightGold,
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(widget.urdu ? 'English' : 'اردو'),
              ),
            ),
          ],
        ),
      ),
      body: IndexedStack(index: tab, children: pages),
      bottomNavigationBar: NavigationBar(
        height: 70,
        selectedIndex: tab,
        onDestinationSelected: (value) => setState(() => tab = value),
        destinations: [
          for (var i = 0; i < labels.length; i++)
            NavigationDestination(
              icon: Icon([
                Icons.home_rounded,
                Icons.newspaper_rounded,
                Icons.sports_soccer_rounded,
                Icons.groups_rounded,
                Icons.grid_view_rounded,
              ][i]),
              label: labels[i],
            ),
        ],
      ),
    );
  }

  Widget _home(String Function(String, String) tr) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 26),
      children: [
        _hero(tr),
        const SizedBox(height: 24),
        _sectionHeading(
          tr('Explore TFC', 'ٹی ایف سی کی معلومات'),
          tr('Your football community', 'آپ کی فٹبال کمیونٹی'),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final count = constraints.maxWidth > 520 ? 4 : 2;
            return GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: count,
              childAspectRatio: count == 2 ? 1.48 : 1.12,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: [
                _featureTile(
                  Icons.emoji_events_rounded,
                  tr('Tournaments', 'ٹورنامنٹس'),
                  tr('Leagues & cups', 'لیگ اور کپ'),
                ),
                _featureTile(
                  Icons.scoreboard_rounded,
                  tr('Live Scores', 'لائیو اسکور'),
                  tr('Match updates', 'میچ اپڈیٹس'),
                ),
                _featureTile(
                  Icons.person_rounded,
                  tr('Players', 'کھلاڑی'),
                  tr('Player profiles', 'کھلاڑیوں کے پروفائل'),
                ),
                _featureTile(
                  Icons.app_registration_rounded,
                  tr('Registration', 'رجسٹریشن'),
                  tr('Clubs & players', 'کلب اور کھلاڑی'),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        _sectionHeading(
          tr('Official Updates', 'سرکاری اپڈیٹس'),
          tr('News from the committee', 'کمیٹی کی جانب سے خبریں'),
        ),
        const SizedBox(height: 12),
        _announcementCard(tr),
        const SizedBox(height: 12),
        _internationalCard(tr),
        const SizedBox(height: 20),
        Center(
          child: Text(
            tr('Tandlianwala Football Committee', 'تاندلیانوالہ فٹبال کمیٹی'),
            style: TextStyle(
              color: tfcLightGold.withValues(alpha: 0.65),
              fontSize: 11,
              letterSpacing: 0.5,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _hero(String Function(String, String) tr) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF176641), Color(0xFF0A3A25), tfcDeepGreen],
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: tfcGold.withValues(alpha: 0.85), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: tfcGold.withValues(alpha: 0.12),
            blurRadius: 24,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -24,
            top: -30,
            child: Icon(
              Icons.sports_soccer_rounded,
              size: 170,
              color: Colors.white.withValues(alpha: 0.045),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: _crest(size: 126)),
                const SizedBox(height: 16),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
                    decoration: BoxDecoration(
                      color: tfcGold.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: tfcGold.withValues(alpha: 0.55)),
                    ),
                    child: Text(
                      tr('OFFICIAL DIGITAL PLATFORM', 'آفیشل ڈیجیٹل پلیٹ فارم'),
                      style: const TextStyle(
                        color: tfcLightGold,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(height: 13),
                Center(
                  child: Text(
                    tr('TANDLIANWALA FOOTBALL COMMITTEE', 'تاندلیانوالہ فٹبال کمیٹی'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      height: 1.3,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 7),
                Center(
                  child: Text(
                    tr(
                      'Football • Community • Development',
                      'فٹبال • کمیونٹی • ترقی',
                    ),
                    style: const TextStyle(
                      color: tfcLightGold,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    tr(
                      'Welcome to the official TFC digital platform.',
                      'ٹی ایف سی کے آفیشل ڈیجیٹل پلیٹ فارم پر خوش آمدید۔',
                    ),
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _crest({required double size}) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.07),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFFFFE9A8), tfcGold, Color(0xFF9C7411)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: tfcGold.withValues(alpha: 0.25),
            blurRadius: size * 0.22,
            spreadRadius: 1,
          ),
        ],
      ),
      child: ClipOval(
        child: Container(
          color: tfcDeepGreen,
          padding: EdgeInsets.all(size * 0.035),
          child: Image.asset(
            'assets/images/tfc_official_logo.png',
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => Icon(
              Icons.shield_rounded,
              color: tfcLightGold,
              size: size * 0.64,
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionHeading(String title, String subtitle) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 38,
          decoration: BoxDecoration(
            color: tfcGold,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(color: Colors.white54, fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _featureTile(IconData icon, String title, String subtitle) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF145638), tfcSurface],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tfcGold.withValues(alpha: 0.30)),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 9, offset: Offset(0, 4)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: tfcGold.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: tfcGold.withValues(alpha: 0.35)),
              ),
              child: Icon(icon, color: tfcLightGold, size: 24),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white60, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  Widget _announcementCard(String Function(String, String) tr) {
    return Container(
      decoration: BoxDecoration(
        color: tfcSurface,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: tfcGold.withValues(alpha: 0.25)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: tfcGold.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.campaign_rounded, color: tfcLightGold),
        ),
        title: Text(
          tr('Latest Announcements', 'تازہ اعلانات'),
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
        ),
        subtitle: Text(
          tr(
            'Official notices will appear here.',
            'سرکاری اعلانات یہاں دکھائے جائیں گے۔',
          ),
          style: const TextStyle(color: Colors.white60, fontSize: 11),
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 15, color: tfcLightGold),
      ),
    );
  }

  Widget _internationalCard(String Function(String, String) tr) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF173E31), Color(0xFF102B22)],
        ),
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          const Icon(Icons.public_rounded, color: tfcLightGold, size: 30),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('International Football', 'انٹرنیشنل فٹبال'),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 3),
                Text(
                  tr('World football news and competitions', 'دنیا بھر کی فٹبال خبریں اور مقابلے'),
                  style: const TextStyle(color: Colors.white60, fontSize: 10),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: tfcLightGold),
        ],
      ),
    );
  }

  Widget _placeholder(IconData icon, String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 94,
              height: 94,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: tfcSurface,
                border: Border.all(color: tfcGold.withValues(alpha: 0.45)),
              ),
              child: Icon(icon, size: 48, color: tfcLightGold),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }

  Widget _more(String Function(String, String) tr) {
    final items = [
      ('Committee & Staff Login', 'کمیٹی اور اسٹاف لاگ اِن', Icons.login_rounded),
      ('Referee Center', 'ریفری سینٹر', Icons.sports_rounded),
      ('Player Transfers', 'پلیئر ٹرانسفر', Icons.swap_horiz_rounded),
      ('Rules & Discipline', 'قواعد و ضوابط', Icons.gavel_rounded),
      ('Gallery', 'تصاویر', Icons.photo_library_rounded),
      ('Contact TFC', 'ٹی ایف سی سے رابطہ', Icons.contact_phone_rounded),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _sectionHeading(
          tr('TFC Services', 'ٹی ایف سی سروسز'),
          tr('Official committee services', 'کمیٹی کی آفیشل سروسز'),
        ),
        const SizedBox(height: 16),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              decoration: BoxDecoration(
                color: tfcSurface,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: tfcGold.withValues(alpha: 0.22)),
              ),
              child: ListTile(
                leading: Icon(item.$3, color: tfcLightGold),
                title: Text(
                  tr(item.$1, item.$2),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                trailing: const Icon(Icons.chevron_right_rounded, color: tfcLightGold),
                onTap: () => showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    backgroundColor: tfcSurface,
                    title: Text(tr(item.$1, item.$2)),
                    content: Text(
                      tr(
                        'This section will be activated in the next development phase.',
                        'یہ سیکشن اگلے مرحلے میں فعال کیا جائے گا۔',
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(tr('Close', 'بند کریں')),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
