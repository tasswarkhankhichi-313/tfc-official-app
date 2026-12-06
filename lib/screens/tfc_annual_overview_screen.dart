import 'package:flutter/material.dart';
import '../data/tfc_local_store.dart';
import '../models/tfc_annual_records.dart';
import '../models/tfc_models.dart';
import '../models/tfc_season_standings.dart';

const _og=Color(0xFF08291D),_oc=Color(0xFF10271D),_goldO=Color(0xFFD7B45A),_mutedO=Color(0xFF9EADA5);

class TfcAnnualOverviewScreen extends StatefulWidget{
  const TfcAnnualOverviewScreen({super.key,required this.urdu});
  final bool urdu;
  @override State<TfcAnnualOverviewScreen> createState()=>_TfcAnnualOverviewScreenState();
}
class _TfcAnnualOverviewScreenState extends State<TfcAnnualOverviewScreen>{
  final _store=TfcLocalStore();
  late Future<_OverviewData> _future=_load();
  String tr(String en,String ur)=>widget.urdu?ur:en;
  Future<_OverviewData> _load()async{
    final values=await Future.wait([
      _store.clubs(),_store.players(),_store.tournaments(),
      _store.annualTournamentRecords(),_store.seasonMatches(),
    ]);
    return _OverviewData(
      values[0] as List<TfcClub>,values[1] as List<TfcPlayer>,
      values[2] as List<TfcTournament>,values[3] as List<TfcAnnualTournamentRecord>,
      values[4] as List<TfcSeasonMatchRecord>,
    );
  }
  @override Widget build(BuildContext context)=>Directionality(
    textDirection:widget.urdu?TextDirection.rtl:TextDirection.ltr,
    child:Scaffold(
      appBar:AppBar(backgroundColor:_og,title:Text(tr('TFC Annual Overview','ٹی ایف سی مجموعی جائزہ')),actions:[IconButton(onPressed:()=>setState(()=>_future=_load()),icon:const Icon(Icons.refresh_rounded))]),
      body:FutureBuilder<_OverviewData>(
        future:_future,builder:(context,snapshot){
          if(snapshot.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
          if(!snapshot.hasData)return Center(child:Text(tr('Could not load overview','مجموعی ریکارڈ لوڈ نہیں ہو سکا')));
          final d=snapshot.data!;
          final year=DateTime.now().year;
          final table=TfcSeasonStandingsCalculator.calculate(d.matches,year);
          final records=d.records.where((r)=>r.seasonYear==year).toList();
          final approvedClubs=d.clubs.where((c)=>c.status==TfcApprovalStatus.approved||c.status==TfcApprovalStatus.active).length;
          final approvedPlayers=d.players.where((p)=>p.status==TfcApprovalStatus.approved||p.status==TfcApprovalStatus.active).length;
          final scorers=records.where((r)=>(r.topScorerName??'').isNotEmpty).toList()..sort((a,b)=>(b.topScorerGoals??0).compareTo(a.topScorerGoals??0));
          return ListView(padding:const EdgeInsets.all(17),children:[
            Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF176342),_og]),borderRadius:BorderRadius.circular(19),border:Border.all(color:_goldO.withValues(alpha:.5))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(tr('TFC FOOTBALL AT A GLANCE','ٹی ایف سی فٹبال ایک نظر میں'),style:const TextStyle(color:Color(0xFFF2D995),fontWeight:FontWeight.w900,letterSpacing:.8)),
              const SizedBox(height:8),Text('$year',style:const TextStyle(color:Colors.white,fontSize:29,fontWeight:FontWeight.w900)),
              Text(tr('Annual committee overview','سالانہ کمیٹی جائزہ'),style:const TextStyle(color:_mutedO)),
            ])),
            const SizedBox(height:15),
            GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:2,crossAxisSpacing:10,mainAxisSpacing:10,childAspectRatio:1.55,children:[
              _stat(Icons.shield_rounded,tr('Registered clubs','رجسٹرڈ کلبز'),d.clubs.length),
              _stat(Icons.verified_rounded,tr('Approved clubs','منظور شدہ کلبز'),approvedClubs),
              _stat(Icons.groups_rounded,tr('Player profiles','کھلاڑی پروفائلز'),d.players.length),
              _stat(Icons.person_rounded,tr('Approved players','منظور شدہ کھلاڑی'),approvedPlayers),
              _stat(Icons.emoji_events_rounded,tr('Annual tournaments','سالانہ ٹورنامنٹس'),records.length),
              _stat(Icons.sports_soccer_rounded,tr('Match results','میچ رزلٹس'),d.matches.where((m)=>m.seasonYear==year&&m.isConfirmed).length),
            ]),
            const SizedBox(height:20),
            _heading(tr('SEASON HIGHLIGHTS','سیزن کی نمایاں کارکردگی')),
            if(records.isEmpty&&table.isEmpty)
              _empty(tr('No annual results have been entered yet.','ابھی سالانہ نتائج درج نہیں کیے گئے۔'))
            else ...[
              for(final r in records)
                Container(margin:const EdgeInsets.only(top:9),padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:_oc,borderRadius:BorderRadius.circular(14)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  Text(r.tournamentName,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),
                  const SizedBox(height:7),
                  _line(tr('Winner','ونر'),r.winnerClubName),
                  _line(tr('Runner-up','رنر اَپ'),r.runnerUpClubName),
                  _line(tr('Top scorer','ٹاپ اسکورر'),r.topScorerName==null?null:'${r.topScorerName} (${r.topScorerGoals??0})'),
                ])),
              if(table.isNotEmpty)...[
                const SizedBox(height:14),_heading(tr('CURRENT TEAM TABLE','موجودہ ٹیم پوائنٹس ٹیبل')),
                for(var i=0;i<table.length&&i<5;i++)
                  ListTile(dense:true,leading:CircleAvatar(backgroundColor:_goldO.withValues(alpha:.15),child:Text('${i+1}',style:const TextStyle(color:Color(0xFFF2D995),fontWeight:FontWeight.w900))),title:Text(table[i].teamName,style:const TextStyle(color:Colors.white)),trailing:Text('${table[i].points} PTS',style:const TextStyle(color:Color(0xFFF2D995),fontWeight:FontWeight.w900))),
              ],
              if(scorers.isNotEmpty)...[
                const SizedBox(height:12),_heading(tr('TOP SCORER','ٹاپ اسکورر')),
                ListTile(leading:const Icon(Icons.workspace_premium_rounded,color:_goldO),title:Text(scorers.first.topScorerName!,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w800)),subtitle:Text(scorers.first.tournamentName,style:const TextStyle(color:_mutedO)),trailing:Text('${scorers.first.topScorerGoals??0} ${tr('goals','گول')}',style:const TextStyle(color:Color(0xFFF2D995),fontWeight:FontWeight.w900))),
              ],
            ],
            const SizedBox(height:18),
            Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:_oc,borderRadius:BorderRadius.circular(12)),child:Text(tr('This overview uses data saved on this device. Player and club totals are local records; online federation-wide totals and public profile access will be connected with the shared TFC database later.','یہ جائزہ اسی موبائل میں محفوظ ڈیٹا دکھاتا ہے۔ کھلاڑیوں اور کلبز کی تعداد مقامی ریکارڈ ہے؛ آن لائن مشترکہ ڈیٹا اور عوامی پروفائلز بعد میں منسلک ہوں گے۔'),style:const TextStyle(color:_mutedO,fontSize:11,height:1.5))),
          ]);
        },
      ),
    ),
  );
  Widget _stat(IconData icon,String title,int count)=>Container(padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:_oc,borderRadius:BorderRadius.circular(15),border:Border.all(color:_goldO.withValues(alpha:.22))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.center,children:[Icon(icon,color:_goldO,size:22),const SizedBox(height:7),Text('$count',style:const TextStyle(color:Colors.white,fontSize:23,fontWeight:FontWeight.w900)),Text(title,style:const TextStyle(color:_mutedO,fontSize:11,fontWeight:FontWeight.w700))]));
  Widget _heading(String title)=>Padding(padding:const EdgeInsets.only(bottom:5),child:Text(title,style:const TextStyle(color:Color(0xFFF2D995),fontWeight:FontWeight.w900,letterSpacing:.6)));
  Widget _empty(String text)=>Container(padding:const EdgeInsets.all(17),decoration:BoxDecoration(color:_oc,borderRadius:BorderRadius.circular(14)),child:Text(text,style:const TextStyle(color:_mutedO)));
  Widget _line(String label,String? value)=>Padding(padding:const EdgeInsets.only(top:4),child:Text('$label: ${value?.isNotEmpty==true?value:'—'}',style:const TextStyle(color:_mutedO,fontSize:12)));
}
class _OverviewData{
  const _OverviewData(this.clubs,this.players,this.tournaments,this.records,this.matches);
  final List<TfcClub> clubs;final List<TfcPlayer> players;final List<TfcTournament> tournaments;
  final List<TfcAnnualTournamentRecord> records;final List<TfcSeasonMatchRecord> matches;
}
