import 'package:flutter/material.dart';
import '../data/tfc_local_store.dart';
import '../models/tfc_season_standings.dart';

const _sg = Color(0xFF08291D), _sc = Color(0xFF10271D), _sGold = Color(0xFFD7B45A);
const _sMuted = Color(0xFF9EADA5);

class TfcSeasonStandingsScreen extends StatefulWidget {
  const TfcSeasonStandingsScreen({super.key, required this.urdu});
  final bool urdu;
  @override
  State<TfcSeasonStandingsScreen> createState() => _TfcSeasonStandingsScreenState();
}

class _TfcSeasonStandingsScreenState extends State<TfcSeasonStandingsScreen> {
  final _store = TfcLocalStore();
  int _year = DateTime.now().year;
  late Future<List<TfcSeasonMatchRecord>> _future = _store.seasonMatches();
  String tr(String en,String ur)=>widget.urdu?ur:en;

  Future<void> _reload() async { setState(()=>_future=_store.seasonMatches()); }

  Future<void> _confirmResult(TfcSeasonMatchRecord record) async {
    final all = await _store.seasonMatches();
    final updated = all.map((item) => item.id == record.id
        ? TfcSeasonMatchRecord(
            id: item.id,
            seasonYear: item.seasonYear,
            tournamentName: item.tournamentName,
            homeTeamId: item.homeTeamId,
            homeTeamName: item.homeTeamName,
            awayTeamId: item.awayTeamId,
            awayTeamName: item.awayTeamName,
            homeGoals: item.homeGoals,
            awayGoals: item.awayGoals,
            matchDate: item.matchDate,
            isConfirmed: true,
          )
        : item).toList();
    await _store.saveSeasonMatches(updated);
    if (mounted) setState(() => _future = _store.seasonMatches());
  }

  Future<void> _addResult() async {
    final added=await showDialog<bool>(
      context:context,
      builder:(_)=>_AddSeasonMatchDialog(urdu:widget.urdu,year:_year),
    );
    if(added==true) _reload();
  }

  @override
  Widget build(BuildContext context)=>Directionality(
    textDirection:widget.urdu?TextDirection.rtl:TextDirection.ltr,
    child:Scaffold(
      appBar:AppBar(
        backgroundColor:_sg,
        title:Text(tr('Season Team Rankings','سالانہ ٹیم رینکنگ')),
        actions:[IconButton(onPressed:_reload,icon:const Icon(Icons.refresh_rounded))],
      ),
      floatingActionButton:FloatingActionButton.extended(
        onPressed:_addResult,backgroundColor:_sGold,foregroundColor:_sg,
        icon:const Icon(Icons.add_rounded),label:Text(tr('Add match result','میچ رزلٹ شامل کریں')),
      ),
      body:FutureBuilder<List<TfcSeasonMatchRecord>>(
        future:_future,
        builder:(context,snapshot){
          if(snapshot.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
          final all=snapshot.data??<TfcSeasonMatchRecord>[];
          final years=<int>{DateTime.now().year,...all.map((m)=>m.seasonYear)}.toList()..sort((a,b)=>b.compareTo(a));
          if(!years.contains(_year))_year=years.first;
          final matches=all.where((m)=>m.seasonYear==_year).toList();
          final table=TfcSeasonStandingsCalculator.calculate(matches,_year);
          return ListView(padding:const EdgeInsets.fromLTRB(16,16,16,100),children:[
            Container(
              padding:const EdgeInsets.all(17),
              decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF174D35),_sg]),borderRadius:BorderRadius.circular(18),border:Border.all(color:_sGold.withValues(alpha:.5))),
              child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                Text(tr('TFC SEASON TABLE','ٹی ایف سی سالانہ پوائنٹس ٹیبل'),style:const TextStyle(color:Color(0xFFF2D995),fontWeight:FontWeight.w900,letterSpacing:1)),
                const SizedBox(height:10),
                Row(children:[
                  Expanded(child:Text(tr('Season','سیزن'),style:const TextStyle(color:_sMuted))),
                  DropdownButton<int>(
                    value:_year,dropdownColor:_sg,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w800),
                    items:years.map((y)=>DropdownMenuItem(value:y,child:Text('$y'))).toList(),
                    onChanged:(v){if(v!=null)setState(()=>_year=v);},
                  ),
                ]),
                Text('${table.length} ${tr('teams ranked','ٹیموں کی رینکنگ')}',style:const TextStyle(color:_sMuted)),
              ]),
            ),
            const SizedBox(height:14),
            if(table.isEmpty)
              Container(padding:const EdgeInsets.all(22),decoration:BoxDecoration(color:_sc,borderRadius:BorderRadius.circular(16)),child:Column(children:[
                const Icon(Icons.leaderboard_rounded,color:Color(0xFFF2D995),size:42),
                const SizedBox(height:9),
                Text(tr('No confirmed match results for this season','اس سیزن کے کوئی تصدیق شدہ میچ رزلٹ موجود نہیں'),textAlign:TextAlign.center,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w800)),
                const SizedBox(height:6),
                Text(tr('Add completed match scores to calculate the table.','پوائنٹس ٹیبل بنانے کے لیے مکمل میچوں کے اسکور درج کریں۔'),textAlign:TextAlign.center,style:const TextStyle(color:_sMuted)),
              ]))
            else
              Container(
                decoration:BoxDecoration(color:_sc,borderRadius:BorderRadius.circular(15),border:Border.all(color:_sGold.withValues(alpha:.2))),
                clipBehavior:Clip.antiAlias,
                child:Column(children:[
                  SingleChildScrollView(scrollDirection:Axis.horizontal,child:DataTable(
                    headingRowColor:WidgetStateProperty.all(const Color(0xFF174D35)),
                    dataRowMinHeight:48,dataRowMaxHeight:58,
                    columns:[
                      DataColumn(label:Text(tr('POS','پوزیشن'))),
                      DataColumn(label:Text(tr('TEAM','ٹیم'))),
                      const DataColumn(label:Text('P')),
                      const DataColumn(label:Text('W')),
                      const DataColumn(label:Text('D')),
                      const DataColumn(label:Text('L')),
                      const DataColumn(label:Text('GD')),
                      const DataColumn(label:Text('PTS')),
                    ],
                    rows:[
                      for(var i=0;i<table.length;i++)
                        DataRow(cells:[
                          DataCell(Text('${i+1}',style:const TextStyle(color:Color(0xFFF2D995),fontWeight:FontWeight.w900))),
                          DataCell(ConstrainedBox(constraints:const BoxConstraints(maxWidth:130),child:Text(table[i].teamName,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w700)))),
                          DataCell(Text('${table[i].played}')),
                          DataCell(Text('${table[i].wins}')),
                          DataCell(Text('${table[i].draws}')),
                          DataCell(Text('${table[i].losses}')),
                          DataCell(Text('${table[i].goalDifference}')),
                          DataCell(Text('${table[i].points}',style:const TextStyle(color:Color(0xFFF2D995),fontWeight:FontWeight.w900))),
                        ]),
                    ],
                  )),
                ]),
              ),
            const SizedBox(height:12),
            Container(padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:_sc,borderRadius:BorderRadius.circular(13)),child:Text(
              tr('Points: Win 3, Draw 1, Loss 0. Tie-break order: points, goal difference, goals scored, wins. This is a standard league table convention, not an official FIFA club ranking. TFC can set competition-specific rules before publishing.','پوائنٹس: جیت 3، ڈرا 1، ہار 0۔ برابر پوائنٹس پر ترتیب: گول فرق، کیے گئے گول، پھر جیت۔ یہ عام لیگ ٹیبل کا طریقہ ہے، FIFA کی آفیشل کلب رینکنگ نہیں۔ پبلش کرنے سے پہلے TFC اپنے مقابلے کے مخصوص قواعد مقرر کر سکتی ہے۔'),
              style:const TextStyle(color:_sMuted,fontSize:11,height:1.55),
            )),
            const SizedBox(height:14),
            if(matches.any((m)=>!m.isConfirmed)) ...[
              const SizedBox(height:18),
              Text(tr('Pending result verification','زیرِ تصدیق نتائج'),style:const TextStyle(color:Color(0xFFF2D995),fontWeight:FontWeight.w900)),
              const SizedBox(height:6),
              Text(tr('Review these locally entered full-time scores before including them in the official season table.','ان مقامی طور پر درج شدہ فل ٹائم اسکورز کا جائزہ لیں؛ تصدیق کے بعد ہی پوائنٹس ٹیبل میں شامل ہوں گے۔'),style:const TextStyle(color:_sMuted,fontSize:11)),
              for(final pending in matches.where((m)=>!m.isConfirmed))
                Card(color:_sc,child:ListTile(
                  title:Text('${pending.homeTeamName}  ${pending.homeGoals} - ${pending.awayGoals}  ${pending.awayTeamName}',style:const TextStyle(fontSize:12,fontWeight:FontWeight.w700)),
                  subtitle:Text('${pending.tournamentName} • ${pending.matchDate}'),
                  trailing:TextButton(onPressed:()=>_confirmResult(pending),child:Text(tr('Confirm','تصدیق کریں'))),
                )),
            ],
                        Text(tr('Recorded matches','درج شدہ میچز'),style:const TextStyle(color:Color(0xFFF2D995),fontWeight:FontWeight.w900)),
            for(final m in matches)
              ListTile(
                contentPadding:const EdgeInsets.symmetric(horizontal:8),
                title:Text('${m.homeTeamName}  ${m.homeGoals} - ${m.awayGoals}  ${m.awayTeamName}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w700,fontSize:13)),
                subtitle:Text('${m.tournamentName} • ${m.matchDate}',style:const TextStyle(color:_sMuted,fontSize:11)),
                leading:const Icon(Icons.sports_soccer_rounded,color:_sGold),
              ),
            Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:_sc,borderRadius:BorderRadius.circular(13)),child:Text(
              tr('Development mode: results are stored on this device. Only committee-confirmed results should be published. Online referee/organizer permissions and shared database are not connected yet.','ڈیولپمنٹ موڈ: رزلٹ اسی موبائل میں محفوظ ہوتے ہیں۔ صرف کمیٹی سے تصدیق شدہ رزلٹ شائع ہونے چاہئیں۔ آن لائن ریفری/آرگنائزر اجازتیں اور مشترکہ ڈیٹابیس ابھی منسلک نہیں۔'),
              style:const TextStyle(color:_sMuted,fontSize:11,height:1.5),
            )),
          ]);
        },
      ),
    ),
  );
}

class _AddSeasonMatchDialog extends StatefulWidget{
  const _AddSeasonMatchDialog({required this.urdu,required this.year});
  final bool urdu;final int year;
  @override State<_AddSeasonMatchDialog> createState()=>_AddSeasonMatchDialogState();
}
class _AddSeasonMatchDialogState extends State<_AddSeasonMatchDialog>{
  final _key=GlobalKey<FormState>();
  final _tournament=TextEditingController(),_home=TextEditingController(),_away=TextEditingController(),_hg=TextEditingController(),_ag=TextEditingController();
  bool _saving=false;
  String tr(String en,String ur)=>widget.urdu?ur:en;
  @override void dispose(){_tournament.dispose();_home.dispose();_away.dispose();_hg.dispose();_ag.dispose();super.dispose();}
  String _id(String name)=>name.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9ء-ی]+'),'_');
  Future<void> _save()async{
    if(!_key.currentState!.validate())return;
    if(_home.text.trim().toLowerCase()==_away.text.trim().toLowerCase()){
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(tr('Home and away teams must be different','دونوں ٹیموں کے نام مختلف ہونے چاہئیں'))));return;
    }
    setState(()=>_saving=true);
    try{
      final store=TfcLocalStore();final list=await store.seasonMatches();
      final h=_home.text.trim(),a=_away.text.trim();
      list.add(TfcSeasonMatchRecord(
        id:'match-${DateTime.now().microsecondsSinceEpoch}',seasonYear:widget.year,
        tournamentName:_tournament.text.trim(),homeTeamId:_id(h),homeTeamName:h,
        awayTeamId:_id(a),awayTeamName:a,homeGoals:int.parse(_hg.text.trim()),
        awayGoals:int.parse(_ag.text.trim()),matchDate:DateTime.now().toIso8601String().substring(0,10),
      ));
      await store.saveSeasonMatches(list);
      if(mounted)Navigator.pop(context,true);
    }catch(e){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(tr('Save failed: $e','محفوظ نہیں ہو سکا: $e'))));
    }finally{if(mounted)setState(()=>_saving=false);}
  }
  @override Widget build(BuildContext context)=>AlertDialog(
    backgroundColor:_sg,
    title:Text(tr('Add completed match','مکمل میچ درج کریں'),style:const TextStyle(color:Colors.white)),
    content:Form(key:_key,child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
      _field(_tournament,tr('Tournament name','ٹورنامنٹ کا نام')),
      _field(_home,tr('Home team','پہلی ٹیم')),
      _field(_away,tr('Away team','دوسری ٹیم')),
      Row(children:[Expanded(child:_field(_hg,tr('Home goals','گول'),numeric:true)),const SizedBox(width:8),Expanded(child:_field(_ag,tr('Away goals','گول'),numeric:true))]),
    ]))),
    actions:[
      TextButton(onPressed:_saving?null:()=>Navigator.pop(context,false),child:Text(tr('Cancel','واپس'))),
      FilledButton(onPressed:_saving?null:_save,style:FilledButton.styleFrom(backgroundColor:_sGold,foregroundColor:_sg),child:_saving?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):Text(tr('Save result','محفوظ کریں'))),
    ],
  );
  Widget _field(TextEditingController c,String label,{bool numeric=false})=>Padding(
    padding:const EdgeInsets.only(bottom:9),
    child:TextFormField(controller:c,keyboardType:numeric?TextInputType.number:TextInputType.text,
      style:const TextStyle(color:Colors.white),
      decoration:InputDecoration(labelText:label,labelStyle:const TextStyle(color:_sMuted),filled:true,fillColor:_sc,border:OutlineInputBorder(borderRadius:BorderRadius.circular(12))),
      validator:(v){if(v==null||v.trim().isEmpty)return tr('Required','ضروری ہے');if(numeric&&int.tryParse(v.trim())==null)return tr('Enter a number','عدد درج کریں');return null;},
    ),
  );
}
