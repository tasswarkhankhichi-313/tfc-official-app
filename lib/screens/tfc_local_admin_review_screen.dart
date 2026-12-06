import 'package:flutter/material.dart';
import '../data/tfc_local_store.dart';
import '../models/tfc_models.dart';

class TfcLocalAdminReviewScreen extends StatefulWidget {
  const TfcLocalAdminReviewScreen({super.key, required this.urdu});
  final bool urdu;
  @override
  State<TfcLocalAdminReviewScreen> createState() => _TfcLocalAdminReviewScreenState();
}

class _TfcLocalAdminReviewScreenState extends State<TfcLocalAdminReviewScreen> with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: 2, vsync: this);
  final _store = TfcLocalStore();
  List<TfcPlayer> _players = [];
  List<TfcClub> _clubs = [];
  bool _loading = true;
  String tr(String en, String ur) => widget.urdu ? ur : en;

  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { _tabs.dispose(); super.dispose(); }

  Future<void> _load() async {
    final values = await Future.wait([_store.players(), _store.clubs()]);
    if (!mounted) return;
    setState(() { _players = values[0] as List<TfcPlayer>; _clubs = values[1] as List<TfcClub>; _loading = false; });
  }

  Future<void> _setPlayer(TfcPlayer p, TfcApprovalStatus status) async {
    final updated = _players.map((x) => x.id == p.id ? TfcPlayer(
      id:x.id, fullName:x.fullName, dateOfBirth:x.dateOfBirth, bloodGroup:x.bloodGroup,
      photoPath:x.photoPath, clubId:x.clubId, position:x.position, shirtNumber:x.shirtNumber,
      registrationNumber:x.registrationNumber, status:status, createdAt:x.createdAt,
      updatedAt:DateTime.now().toUtc().toIso8601String(),
    ) : x).toList();
    await _store.savePlayers(updated);
    if (mounted) setState(() => _players = updated);
  }

  Future<void> _setClub(TfcClub c, TfcApprovalStatus status) async {
    final updated = _clubs.map((x) => x.id == c.id ? TfcClub(
      id:x.id, name:x.name, logoPath:x.logoPath, address:x.address, chairmanName:x.chairmanName,
      contactPhone:x.contactPhone, status:status, foundedOn:x.foundedOn,
      createdAt:x.createdAt, updatedAt:DateTime.now().toUtc().toIso8601String(),
    ) : x).toList();
    await _store.saveClubs(updated);
    if (mounted) setState(() => _clubs = updated);
  }

  String _status(TfcApprovalStatus s) => switch(s) {
    TfcApprovalStatus.approved || TfcApprovalStatus.active => tr('Approved','منظور شدہ'),
    TfcApprovalStatus.rejected => tr('Rejected','مسترد'),
    _ => tr('Pending','زیرِ التوا'),
  };

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: widget.urdu ? TextDirection.rtl : TextDirection.ltr,
    child: Scaffold(
      backgroundColor: const Color(0xFF06130F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF08291D),
        title: Text(tr('Local Admin Review','مقامی ایڈمن جائزہ')),
        bottom: TabBar(controller:_tabs, indicatorColor:const Color(0xFFD7B45A), tabs:[
          Tab(text:tr('Players','کھلاڑی')),
          Tab(text:tr('Clubs','کلبز')),
        ]),
      ),
      body: _loading ? const Center(child:CircularProgressIndicator()) : Column(children:[
        Container(margin:const EdgeInsets.all(12), padding:const EdgeInsets.all(12),
          decoration:BoxDecoration(color:const Color(0x22D7B45A), borderRadius:BorderRadius.circular(12), border:Border.all(color:const Color(0x66D7B45A))),
          child:Text(tr('Development-only local review. These buttons do not provide secure committee authorization or publish records to other devices.','یہ صرف ڈویلپمنٹ کے لیے مقامی جائزہ ہے۔ یہ بٹن محفوظ کمیٹی اجازت یا دوسرے موبائلز پر ریکارڈ شائع نہیں کرتے۔'),style:const TextStyle(color:Color(0xFFF2D995),fontSize:12,height:1.4))),
        Expanded(child:TabBarView(controller:_tabs,children:[
          _playerList(), _clubList(),
        ])),
      ]),
    ),
  );

  Widget _playerList() {
    if (_players.isEmpty) return Center(child:Text(tr('No player drafts found','کھلاڑیوں کے مسودے موجود نہیں')));
    return ListView(padding:const EdgeInsets.all(12),children:_players.map((p)=>Card(
      color:const Color(0xFF10271D), child:ListTile(
        title:Text(p.fullName,style:const TextStyle(fontWeight:FontWeight.bold)),
        subtitle:Text('${p.position.name} • ${_status(p.status)}'),
        trailing:PopupMenuButton<TfcApprovalStatus>(
          icon:const Icon(Icons.more_vert,color:Color(0xFFD7B45A)),
          onSelected:(s)=>_setPlayer(p,s),
          itemBuilder:(_)=>[
            PopupMenuItem(value:TfcApprovalStatus.approved,child:Text(tr('Approve','منظور کریں'))),
            PopupMenuItem(value:TfcApprovalStatus.rejected,child:Text(tr('Reject','مسترد کریں'))),
            PopupMenuItem(value:TfcApprovalStatus.underReview,child:Text(tr('Under review','زیرِ جائزہ'))),
          ],
        ),
      ),
    )).toList());
  }

  Widget _clubList() {
    if (_clubs.isEmpty) return Center(child:Text(tr('No club drafts found','کلبوں کے مسودے موجود نہیں')));
    return ListView(padding:const EdgeInsets.all(12),children:_clubs.map((c)=>Card(
      color:const Color(0xFF10271D), child:ListTile(
        title:Text(c.name,style:const TextStyle(fontWeight:FontWeight.bold)),
        subtitle:Text('${c.address ?? ''} • ${_status(c.status)}'),
        trailing:PopupMenuButton<TfcApprovalStatus>(
          icon:const Icon(Icons.more_vert,color:Color(0xFFD7B45A)),
          onSelected:(s)=>_setClub(c,s),
          itemBuilder:(_)=>[
            PopupMenuItem(value:TfcApprovalStatus.approved,child:Text(tr('Approve','منظور کریں'))),
            PopupMenuItem(value:TfcApprovalStatus.rejected,child:Text(tr('Reject','مسترد کریں'))),
            PopupMenuItem(value:TfcApprovalStatus.underReview,child:Text(tr('Under review','زیرِ جائزہ'))),
          ],
        ),
      ),
    )).toList());
  }
}
