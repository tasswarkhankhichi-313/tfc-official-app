import 'package:flutter/material.dart';
import '../data/tfc_local_store.dart';
import '../models/tfc_annual_records.dart';

const _ag = Color(0xFF0B281C), _ac = Color(0xFF10271D), _gold = Color(0xFFD4AF37);
const _pale = Color(0xFFE8CB75), _muted = Color(0xFF9EADA4);

class TfcAnnualTournamentArchiveScreen extends StatefulWidget {
  const TfcAnnualTournamentArchiveScreen({super.key, required this.urdu});
  final bool urdu;
  @override
  State<TfcAnnualTournamentArchiveScreen> createState() => _TfcAnnualTournamentArchiveScreenState();
}

class _TfcAnnualTournamentArchiveScreenState extends State<TfcAnnualTournamentArchiveScreen> {
  final _store = TfcLocalStore();
  late Future<List<TfcAnnualTournamentRecord>> _records = _store.annualTournamentRecords();
  String tr(String en, String ur) => widget.urdu ? ur : en;

  Future<void> _add() async {
    final saved = await Navigator.of(context).push<bool>(MaterialPageRoute(
      builder: (_) => _TfcAnnualRecordForm(urdu: widget.urdu),
    ));
    if (saved == true) setState(() => _records = _store.annualTournamentRecords());
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: widget.urdu ? TextDirection.rtl : TextDirection.ltr,
    child: Scaffold(
      appBar: AppBar(
        backgroundColor: _ag,
        title: Text(tr('Annual Tournament Archive', 'سالانہ ٹورنامنٹ ریکارڈ')),
        actions: [IconButton(onPressed: () => setState(() => _records = _store.annualTournamentRecords()), icon: const Icon(Icons.refresh_rounded))],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add, backgroundColor: _gold, foregroundColor: _ag,
        icon: const Icon(Icons.add_rounded), label: Text(tr('Add result', 'نتیجہ شامل کریں')),
      ),
      body: FutureBuilder<List<TfcAnnualTournamentRecord>>(
        future: _records,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          final records = [...?snapshot.data]..sort((a,b) => b.seasonYear.compareTo(a.seasonYear));
          return ListView(
            padding: const EdgeInsets.fromLTRB(16,16,16,100),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF174D35),_ag]),
                  borderRadius: BorderRadius.circular(20), border: Border.all(color: _gold.withValues(alpha:.5)),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(tr('TFC SEASON HISTORY','ٹی ایف سی سالانہ ریکارڈ'),style: const TextStyle(color:_pale,fontWeight:FontWeight.w900,letterSpacing:1)),
                  const SizedBox(height:8),
                  Text('${records.length}',style: const TextStyle(color:Colors.white,fontSize:32,fontWeight:FontWeight.w900)),
                  Text(tr('Tournament records saved','ٹورنامنٹ ریکارڈ محفوظ'),style: const TextStyle(color:_muted)),
                ]),
              ),
              const SizedBox(height:16),
              if(records.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(color:_ac,borderRadius:BorderRadius.circular(18)),
                  child: Column(children:[
                    const Icon(Icons.emoji_events_outlined,color:_pale,size:42),
                    const SizedBox(height:10),
                    Text(tr('No tournament results yet','ابھی کوئی ٹورنامنٹ نتیجہ محفوظ نہیں'),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w800)),
                    const SizedBox(height:5),
                    Text(tr('Add a completed tournament to start the annual archive.','سالانہ ریکارڈ شروع کرنے کے لیے مکمل ٹورنامنٹ کا نتیجہ شامل کریں۔'),textAlign:TextAlign.center,style:const TextStyle(color:_muted)),
                  ]),
                )
              else
                for(final record in records) _recordCard(record),
              const SizedBox(height:12),
              Container(
                padding:const EdgeInsets.all(12),
                decoration:BoxDecoration(color:_ac,borderRadius:BorderRadius.circular(14)),
                child:Text(tr('Development version: records are saved only on this device. Official committee approval, shared access and public publishing are not connected yet.','ڈیولپمنٹ ورژن: ریکارڈ صرف اسی موبائل میں محفوظ ہوتا ہے۔ کمیٹی کی آفیشل منظوری، مشترکہ رسائی اور پبلشنگ ابھی منسلک نہیں۔'),style:const TextStyle(color:_muted,fontSize:11,height:1.5)),
              ),
            ],
          );
        },
      ),
    ),
  );

  Widget _recordCard(TfcAnnualTournamentRecord r) => Container(
    margin:const EdgeInsets.only(bottom:12),padding:const EdgeInsets.all(15),
    decoration:BoxDecoration(color:_ac,borderRadius:BorderRadius.circular(17),border:Border.all(color:_gold.withValues(alpha:.22))),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[
        Expanded(child:Text(r.tournamentName,style:const TextStyle(color:Colors.white,fontSize:16,fontWeight:FontWeight.w900))),
        Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:5),decoration:BoxDecoration(color:_gold.withValues(alpha:.14),borderRadius:BorderRadius.circular(20)),child:Text('${r.seasonYear}',style:const TextStyle(color:_pale,fontWeight:FontWeight.w900))),
      ]),
      if(r.finalScore?.isNotEmpty==true)...[
        const SizedBox(height:8),
        Text('${tr('Final score','فائنل اسکور')}: ${r.finalScore}',style:const TextStyle(color:_pale,fontWeight:FontWeight.w700)),
      ],
      const Divider(color:Color(0x334A6B58),height:22),
      _detail(Icons.emoji_events_rounded,tr('Winner','ونر'),r.winnerClubName),
      _detail(Icons.workspace_premium_rounded,tr('Runner-up','رنر اَپ'),r.runnerUpClubName),
      if((r.topScorerName??'').isNotEmpty)_detail(Icons.sports_soccer_rounded,tr('Top scorer','ٹاپ اسکورر'),'${r.topScorerName} ${r.topScorerGoals==null?'':'(${r.topScorerGoals} ${tr('goals','گول')})'}'),
    ]),
  );

  Widget _detail(IconData icon,String label,String? value)=>Padding(
    padding:const EdgeInsets.only(bottom:7),
    child:Row(children:[Icon(icon,color:_gold,size:17),const SizedBox(width:9),Text('$label: ',style:const TextStyle(color:_muted,fontSize:12)),Expanded(child:Text(value?.isNotEmpty==true?value!:'—',style:const TextStyle(color:Colors.white,fontSize:13,fontWeight:FontWeight.w700)))]),
  );
}

class _TfcAnnualRecordForm extends StatefulWidget {
  const _TfcAnnualRecordForm({required this.urdu});
  final bool urdu;
  @override
  State<_TfcAnnualRecordForm> createState()=>_TfcAnnualRecordFormState();
}

class _TfcAnnualRecordFormState extends State<_TfcAnnualRecordForm>{
  final _key=GlobalKey<FormState>();
  final _name=TextEditingController(),_year=TextEditingController(text:DateTime.now().year.toString()),
    _winner=TextEditingController(),_runner=TextEditingController(),_scorer=TextEditingController(),
    _goals=TextEditingController(),_score=TextEditingController();
  bool _saving=false;
  String tr(String en,String ur)=>widget.urdu?ur:en;
  @override
  void dispose(){_name.dispose();_year.dispose();_winner.dispose();_runner.dispose();_scorer.dispose();_goals.dispose();_score.dispose();super.dispose();}

  Future<void> _save() async {
    if(!_key.currentState!.validate())return;
    setState(()=>_saving=true);
    try{
      final store=TfcLocalStore(); final records=await store.annualTournamentRecords();
      final id=DateTime.now().microsecondsSinceEpoch.toString();
      records.add(TfcAnnualTournamentRecord(
        id:'annual-$id',seasonYear:int.parse(_year.text.trim()),tournamentId:'archive-$id',
        tournamentName:_name.text.trim(),winnerClubName:_winner.text.trim(),runnerUpClubName:_runner.text.trim(),
        topScorerName:_scorer.text.trim().isEmpty?null:_scorer.text.trim(),
        topScorerGoals:_goals.text.trim().isEmpty?null:int.tryParse(_goals.text.trim()),
        finalScore:_score.text.trim().isEmpty?null:_score.text.trim(),isPublished:false,
      ));
      await store.saveAnnualTournamentRecords(records);
      if(!mounted)return; Navigator.pop(context,true);
    }catch(e){
      if(!mounted)return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(tr('Could not save record: $e','ریکارڈ محفوظ نہیں ہو سکا: $e'))));
    }finally{if(mounted)setState(()=>_saving=false);}
  }

  @override
  Widget build(BuildContext context)=>Directionality(
    textDirection:widget.urdu?TextDirection.rtl:TextDirection.ltr,
    child:Scaffold(
      appBar:AppBar(backgroundColor:_ag,title:Text(tr('Add tournament result','ٹورنامنٹ کا نتیجہ شامل کریں'))),
      body:Form(key:_key,child:ListView(padding:const EdgeInsets.all(18),children:[
        _field(_name,tr('Tournament name *','ٹورنامنٹ کا نام *')),
        const SizedBox(height:12),_field(_year,tr('Season year *','سال *'),numeric:true),
        const SizedBox(height:12),_field(_winner,tr('Winner team *','ونر ٹیم *')),
        const SizedBox(height:12),_field(_runner,tr('Runner-up team *','رنر اَپ ٹیم *')),
        const SizedBox(height:12),_field(_score,tr('Final score (e.g. 2-1)','فائنل اسکور (مثلاً 2-1)')),
        const SizedBox(height:12),_field(_scorer,tr('Top scorer name','ٹاپ اسکورر کا نام')),
        const SizedBox(height:12),_field(_goals,tr('Top scorer goals','ٹاپ اسکورر کے گول'),numeric:true),
        const SizedBox(height:22),
        SizedBox(height:52,child:FilledButton.icon(
          onPressed:_saving?null:_save,
          icon:_saving?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.save_rounded),
          label:Text(tr('Save record','ریکارڈ محفوظ کریں')),
          style:FilledButton.styleFrom(backgroundColor:_gold,foregroundColor:_ag),
        )),
      ])),
    ),
  );

  Widget _field(TextEditingController c,String label,{bool numeric=false})=>TextFormField(
    controller:c,keyboardType:numeric?TextInputType.number:TextInputType.text,
    decoration:InputDecoration(labelText:label,filled:true,fillColor:_ac,border:OutlineInputBorder(borderRadius:BorderRadius.circular(14))),
    validator:(v){
      if(label.contains('*')&&(v==null||v.trim().isEmpty))return tr('This field is required','یہ خانہ پُر کرنا ضروری ہے');
      if(numeric&&(v?.trim().isNotEmpty??false)&&int.tryParse(v!.trim())==null)return tr('Enter a valid number','درست عدد درج کریں');
      return null;
    },
  );
}
