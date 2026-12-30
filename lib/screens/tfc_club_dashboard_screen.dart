import 'dart:io';
import 'package:flutter/material.dart';
import '../data/tfc_local_store.dart';
import '../models/tfc_models.dart';

class TfcClubDashboardScreen extends StatefulWidget {
  const TfcClubDashboardScreen({super.key, required this.club, required this.urdu});
  final TfcClub club;
  final bool urdu;
  @override
  State<TfcClubDashboardScreen> createState() => _State();
}
class _State extends State<TfcClubDashboardScreen> {
  final store = TfcLocalStore();
  late TfcClub club = widget.club;
  List<TfcPlayer> players=[];
  List<TfcMatch> matches=[];
  List<TfcTournament> tournaments=[];
  bool loading=true;
  String tr(String en,String ur)=>widget.urdu?ur:en;
  @override
  void initState(){super.initState();load();}
  Future<void> load() async {
    final p=await store.players(); final m=await store.matches(); final t=await store.tournaments();
    if(!mounted)return;
    setState((){
      players=p.where((x)=>x.clubId==club.id||x.clubId==club.name).toList();
      matches=m.where((x)=>x.homeClubId==club.id||x.awayClubId==club.id||x.homeClubId==club.name||x.awayClubId==club.name).toList();
      tournaments=t.where((x)=>x.teamNames.contains(club.name)).toList(); loading=false;
    });
  }
  ImageProvider? photo(String? p)=>p!=null&&File(p).existsSync()?FileImage(File(p)):null;
  Widget panel(String title,Widget child)=>Container(width:double.infinity,margin:const EdgeInsets.only(bottom:14),padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:const Color(0xFF10271D),borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0x55D7B45A))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(color:Color(0xFFF2D995),fontSize:17,fontWeight:FontWeight.bold)),const SizedBox(height:12),child]));
  Widget detail(String label,String? value)=>Padding(padding:const EdgeInsets.only(bottom:9),child:Row(children:[Expanded(child:Text(label)),Expanded(child:Text(value?.isNotEmpty==true?value!:'—',textAlign:TextAlign.end))]));
  Widget stat(int n,String label)=>Expanded(child:Column(children:[Text('$n',style:const TextStyle(color:Color(0xFFF2D995),fontSize:24,fontWeight:FontWeight.bold)),Text(label,textAlign:TextAlign.center)]));
  Widget person(String title,String? name,String? path)=>ListTile(contentPadding:EdgeInsets.zero,leading:CircleAvatar(backgroundImage:photo(path),child:photo(path)==null?const Icon(Icons.person):null),title:Text(title),subtitle:Text(name?.isNotEmpty==true?name!:'—'));
  Future<void> edit() async {
    final data=club.toJson();
    final keys=['name','ownerName','chairmanName','managerName','contactPhone','address','foundedOn'];
    final labels=[tr('Club name','کلب کا نام'),tr('Owner','اونر'),tr('Chairman','چیئرمین'),tr('Manager','منیجر'),tr('Phone','رابطہ نمبر'),tr('Address','پتہ'),tr('Founded date','قیام کی تاریخ')];
    final c=[for(final k in keys)TextEditingController(text:(data[k]??'') as String)];
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>Directionality(textDirection:widget.urdu?TextDirection.rtl:TextDirection.ltr,child:AlertDialog(title:Text(tr('Edit club','کلب کی معلومات تبدیل کریں')),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[for(var i=0;i<c.length;i++)TextField(controller:c[i],decoration:InputDecoration(labelText:labels[i]))])),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:Text(tr('Cancel','منسوخ'))),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:Text(tr('Save','محفوظ کریں')))])));
    if(ok==true&&c.first.text.trim().isNotEmpty){
      for(var i=0;i<keys.length;i++){data[keys[i]]=c[i].text.trim();}
      data['updatedAt']=DateTime.now().toUtc().toIso8601String();
      final updated=TfcClub.fromJson(data); final clubs=await store.clubs(); final index=clubs.indexWhere((x)=>x.id==club.id);
      if(index>=0){clubs[index]=updated;await store.saveClubs(clubs);if(mounted){setState(()=>club=updated);await load();}}
    }
    for(final x in c){x.dispose();}
  }
  @override
  Widget build(BuildContext context){
    final d=club.toJson();
    return Directionality(textDirection:widget.urdu?TextDirection.rtl:TextDirection.ltr,child:Scaffold(backgroundColor:const Color(0xFF06130F),appBar:AppBar(title:Text(tr('Club Dashboard','کلب ڈیش بورڈ')),actions:[IconButton(onPressed:edit,icon:const Icon(Icons.edit))]),body:loading?const Center(child:CircularProgressIndicator()):RefreshIndicator(onRefresh:load,child:ListView(padding:const EdgeInsets.all(18),children:[
      panel(club.name,Column(children:[CircleAvatar(radius:42,backgroundImage:photo(club.logoPath),child:photo(club.logoPath)==null?const Icon(Icons.shield,size:42):null),const SizedBox(height:12),Text(club.name,textAlign:TextAlign.center,style:const TextStyle(fontSize:22,fontWeight:FontWeight.bold)),const SizedBox(height:8),Text(club.status.name,style:const TextStyle(color:Color(0xFFF2D995))),Text(tr('Local record only','صرف اس موبائل کا ریکارڈ'))])),
      panel(tr('Overview','خلاصہ'),Row(children:[stat(players.length,tr('Players','کھلاڑی')),stat(matches.length,tr('Matches','میچز')),stat(tournaments.length,tr('Tournaments','ٹورنامنٹس'))])),
      panel(tr('Club officials','کلب عہدیداران'),Column(children:[person(tr('Owner','اونر'),club.ownerName,club.ownerPhotoPath),person(tr('Chairman','چیئرمین'),club.chairmanName,d['chairmanPhotoPath'] as String?),person(tr('Manager','منیجر'),d['managerName'] as String?,club.managerPhotoPath)])),
      panel(tr('Club information','کلب کی معلومات'),Column(children:[detail(tr('Contact','رابطہ'),club.contactPhone),detail(tr('Address','پتہ'),club.address),detail(tr('Founded','قیام'),club.foundedOn)])),
      panel(tr('Players','کھلاڑی'),players.isEmpty?Text(tr('No linked players yet','ابھی کوئی کھلاڑی منسلک نہیں')):Column(children:[for(final p in players)person(p.fullName,p.status.name,p.photoPath)])),
      panel(tr('Fixtures and results','میچز اور نتائج'),matches.isEmpty?Text(tr('No club matches yet','ابھی کوئی میچ موجود نہیں')):Column(children:[for(final m in matches)ListTile(contentPadding:EdgeInsets.zero,title:Text('${m.homeClubId}  ${m.homeScore} – ${m.awayScore}  ${m.awayClubId}'),subtitle:Text(m.kickoff??m.status.name))])),
      panel(tr('Tournaments','ٹورنامنٹس'),tournaments.isEmpty?Text(tr('No linked tournaments yet','ابھی کوئی ٹورنامنٹ منسلک نہیں')):Column(children:[for(final t in tournaments)ListTile(contentPadding:EdgeInsets.zero,title:Text(t.name),subtitle:Text(t.season??t.status.name))])),
      panel(tr('Registration fee','رجسٹریشن فیس'),detail(tr('Payment status','ادائیگی کی حیثیت'),tr('Not verified','تصدیق نہیں ہوئی'))),
    ]))));
  }
}
