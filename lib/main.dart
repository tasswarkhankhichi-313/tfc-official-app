import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'TFC Official',
    theme: ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF071B12),
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFD4AF37), brightness: Brightness.dark, primary: const Color(0xFFD4AF37), surface: const Color(0xFF123326)),
      appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF06150F)),
      cardTheme: CardThemeData(color: const Color(0xFF123326), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
    ),
    home: Directionality(
      textDirection: urdu ? TextDirection.rtl : TextDirection.ltr,
      child: TfcHome(urdu: urdu, tr: tr, onLanguage: toggleLanguage),
    ),
  );
}

class TfcHome extends StatefulWidget {
  const TfcHome({super.key, required this.urdu, required this.tr, required this.onLanguage});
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
    final labels = [tr('Home','ہوم'),tr('News','خبریں'),tr('Matches','میچز'),tr('Clubs','کلبز'),tr('More','مزید')];
    final pages = [
      _home(tr),
      _placeholder(Icons.newspaper, tr('Official News','سرکاری خبریں'), tr('Committee-approved announcements will appear here.','کمیٹی سے منظور شدہ اعلانات یہاں دکھائے جائیں گے۔')),
      _placeholder(Icons.sports_soccer, tr('Fixtures & Results','میچ شیڈول اور نتائج'), tr('Upcoming fixtures, results and league tables.','آنے والے میچز، نتائج اور لیگ ٹیبل۔')),
      _placeholder(Icons.groups, tr('Club Directory','کلب ڈائریکٹری'), tr('Registered club profiles will appear here.','رجسٹرڈ کلبز کے پروفائل یہاں دکھائی دیں گے۔')),
      _more(tr),
    ];
    return Scaffold(
      appBar: AppBar(title: Row(children: [
        Image.asset('assets/images/tfc_official_logo.png', width: 38, height: 38, errorBuilder: (_,__,___) => const Icon(Icons.shield, color: Color(0xFFD4AF37), size: 34)),
        const SizedBox(width: 10),
        const Text('TFC', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2)),
        const Spacer(),
        TextButton(onPressed: widget.onLanguage, child: Text(widget.urdu ? 'English' : 'اردو')),
      ])),
      body: pages[tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        backgroundColor: const Color(0xFF04110C),
        destinations: [for (var i=0;i<labels.length;i++) NavigationDestination(icon: Icon([Icons.home,Icons.newspaper,Icons.sports_soccer,Icons.groups,Icons.grid_view][i]), label: labels[i])],
      ),
    );
  }

  Widget _home(String Function(String,String) tr) => ListView(padding: const EdgeInsets.all(16), children: [
    Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(gradient: const LinearGradient(colors:[Color(0xFF17603D),Color(0xFF09251A)]), borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFFD4AF37))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Center(child: Image.asset('assets/images/tfc_official_logo.png', height: 150, errorBuilder: (_,__,___) => const Icon(Icons.shield, size: 100, color: Color(0xFFD4AF37)))),
      Text(tr('TANDLIANWALA FOOTBALL COMMITTEE','تاندلیانوالہ فٹبال کمیٹی'), style: const TextStyle(color: Color(0xFFFFDF83),fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Text(tr('Football • Community • Development','فٹبال • کمیونٹی • ترقی'), style: const TextStyle(fontSize: 23,fontWeight: FontWeight.w900)),
      Text(tr('Welcome to the official TFC digital platform.','ٹی ایف سی کے آفیشل ڈیجیٹل پلیٹ فارم پر خوش آمدید۔')),
    ])),
    const SizedBox(height: 18),
    Text(tr('Explore TFC','ٹی ایف سی کی معلومات'), style: const TextStyle(fontSize: 20,fontWeight: FontWeight.bold)),
    const SizedBox(height: 10),
    GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:2,childAspectRatio:1.5,mainAxisSpacing:10,crossAxisSpacing:10,children:[
      _tile(Icons.emoji_events,tr('Tournaments','ٹورنامنٹس'),tr('Leagues & cups','لیگ اور کپ')),
      _tile(Icons.scoreboard,tr('Live Scores','لائیو اسکور'),tr('Match updates','میچ اپڈیٹس')),
      _tile(Icons.person,tr('Players','کھلاڑی'),tr('Player profiles','کھلاڑیوں کے پروفائل')),
      _tile(Icons.app_registration,tr('Registration','رجسٹریشن'),tr('Clubs & players','کلب اور کھلاڑی')),
    ]),
    const SizedBox(height: 12),
    _infoCard(Icons.campaign,tr('Latest Announcements','تازہ اعلانات'),tr('Official notices will appear here.','سرکاری اعلانات یہاں دکھائے جائیں گے۔')),
  ]);

  Widget _tile(IconData icon,String title,String sub)=>Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.center,children:[Icon(icon,color:const Color(0xFFFFDF83),size:28),const SizedBox(height:8),Text(title,style:const TextStyle(fontWeight:FontWeight.bold)),Text(sub,style:const TextStyle(color:Colors.white60,fontSize:12))])));
  Widget _infoCard(IconData icon,String title,String sub)=>Card(child:ListTile(leading:Icon(icon,color:const Color(0xFFFFDF83)),title:Text(title),subtitle:Text(sub)));
  Widget _placeholder(IconData icon,String title,String sub)=>Center(child:Padding(padding:const EdgeInsets.all(28),child:Column(mainAxisSize:MainAxisSize.min,children:[Icon(icon,size:60,color:const Color(0xFFFFDF83)),const SizedBox(height:14),Text(title,style:const TextStyle(fontSize:22,fontWeight:FontWeight.bold)),const SizedBox(height:8),Text(sub,textAlign:TextAlign.center,style:const TextStyle(color:Colors.white70))])));
  Widget _more(String Function(String,String) tr)=>ListView(padding:const EdgeInsets.all(16),children:[
    Text(tr('TFC Services','ٹی ایف سی سروسز'),style:const TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
    for(final item in [('Committee & Staff Login','کمیٹی اور اسٹاف لاگ اِن',Icons.login),('Referee Center','ریفری سینٹر',Icons.sports),('Player Transfers','پلیئر ٹرانسفر',Icons.swap_horiz),('Rules & Discipline','قواعد و ضوابط',Icons.gavel),('Gallery','تصاویر',Icons.photo_library),('Contact TFC','ٹی ایف سی سے رابطہ',Icons.contact_phone)])
      Card(child:ListTile(leading:Icon(item.$3,color:const Color(0xFFFFDF83)),title:Text(tr(item.$1,item.$2)),trailing:const Icon(Icons.chevron_right),onTap:()=>showDialog(context:context,builder:(_)=>AlertDialog(title:Text(tr(item.$1,item.$2)),content:Text(tr('This section will be activated in the next development phase.','یہ سیکشن اگلے مرحلے میں فعال کیا جائے گا۔')),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:Text(tr('Close','بند کریں')))])))),
  ]);
}
