import 'package:flutter/material.dart';
import '../data/tfc_local_store.dart';
import '../models/tfc_models.dart';

class TfcNewsScreen extends StatefulWidget {
  const TfcNewsScreen({super.key, required this.urdu});
  final bool urdu;
  @override
  State<TfcNewsScreen> createState() => _TfcNewsScreenState();
}

class _TfcNewsScreenState extends State<TfcNewsScreen> {
  final _store = TfcLocalStore();
  List<TfcNewsItem> _items = [];
  bool _loading = true;
  String tr(String en,String ur)=>widget.urdu?ur:en;

  @override
  void initState(){super.initState();_load();}
  Future<void> _load() async {
    final items=await _store.news();
    if(!mounted)return;
    setState(()=>_items=items..sort((a,b)=>(b.publishedAt??'').compareTo(a.publishedAt??'')));
    setState(()=>_loading=false);
  }

  Future<void> _addNotice() async {
    final title=TextEditingController();
    final body=TextEditingController();
    final category=ValueNotifier<String>('Official Notice');
    final saved=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
      backgroundColor:const Color(0xFF10271D),
      title:Text(tr('New TFC announcement','نیا TFC اعلان')),
      content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
        TextField(controller:title,decoration:InputDecoration(labelText:tr('Title','عنوان'))),
        const SizedBox(height:12),
        TextField(controller:body,minLines:3,maxLines:6,decoration:InputDecoration(labelText:tr('Announcement details','اعلان کی تفصیل'))),
        const SizedBox(height:12),
        ValueListenableBuilder<String>(valueListenable:category,builder:(context,value,_)=>DropdownButtonFormField<String>(
          value:value,decoration:InputDecoration(labelText:tr('Category','کیٹیگری')),
          items:['Official Notice','Local Football','National Football','International Football'].map((e)=>DropdownMenuItem(value:e,child:Text(e))).toList(),
          onChanged:(v){if(v!=null)category.value=v;},
        )),
      ])),
      actions:[
        TextButton(onPressed:()=>Navigator.pop(ctx,false),child:Text(tr('Cancel','منسوخ'))),
        FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:Text(tr('Save draft','مسودہ محفوظ کریں'))),
      ],
    ));
    if(saved==true&&title.text.trim().isNotEmpty&&body.text.trim().isNotEmpty){
      final item=TfcNewsItem(id:'news-${DateTime.now().microsecondsSinceEpoch}',title:title.text.trim(),body:body.text.trim(),category:category.value,language:widget.urdu?'ur':'en',source:'TFC',publishedAt:DateTime.now().toUtc().toIso8601String(),isOfficial:true);
      final updated=[item,..._items];
      await _store.saveNews(updated);
      if(mounted)setState(()=>_items=updated);
    }
    title.dispose();body.dispose();category.dispose();
  }

  @override
  Widget build(BuildContext context)=>Directionality(
    textDirection:widget.urdu?TextDirection.rtl:TextDirection.ltr,
    child:Scaffold(
      backgroundColor:const Color(0xFF06130F),
      appBar:AppBar(title:Text(tr('TFC News & Notices','ٹی ایف سی خبریں اور نوٹس')),backgroundColor:const Color(0xFF08291D)),
      floatingActionButton:FloatingActionButton.extended(onPressed:_addNotice,backgroundColor:const Color(0xFFD7B45A),foregroundColor:const Color(0xFF06130F),icon:const Icon(Icons.add),label:Text(tr('Add notice','نوٹس شامل کریں'))),
      body:_loading?const Center(child:CircularProgressIndicator()):_items.isEmpty
      ?Center(child:Padding(padding:const EdgeInsets.all(28),child:Column(mainAxisSize:MainAxisSize.min,children:[
        const Icon(Icons.newspaper_rounded,size:58,color:Color(0xFFD7B45A)),
        const SizedBox(height:14),
        Text(tr('No TFC announcements yet','ابھی کوئی ٹی ایف سی اعلان موجود نہیں'),style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold),textAlign:TextAlign.center),
        const SizedBox(height:8),
        Text(tr('Official notices added on this device will appear here. External football news feeds will be connected separately through a server.','اس موبائل پر شامل کیے گئے سرکاری نوٹس یہاں دکھائی دیں گے۔ بیرونی فٹبال نیوز فیڈ الگ سے سرور کے ذریعے منسلک ہوگی۔'),style:const TextStyle(color:Colors.white70),textAlign:TextAlign.center),
      ])))
      :ListView.builder(padding:const EdgeInsets.fromLTRB(14,14,14,90),itemCount:_items.length,itemBuilder:(ctx,i){
        final item=_items[i];
        return Card(color:const Color(0xFF10271D),margin:const EdgeInsets.only(bottom:10),child:Padding(padding:const EdgeInsets.all(15),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Row(children:[const Icon(Icons.verified_rounded,color:Color(0xFFD7B45A),size:17),const SizedBox(width:6),Text(item.category,style:const TextStyle(color:Color(0xFFF2D995),fontSize:11,fontWeight:FontWeight.bold)),const Spacer(),Text(item.publishedAt?.split('T').first??'',style:const TextStyle(color:Colors.white54,fontSize:10))]),
          const SizedBox(height:10),
          Text(item.title,style:const TextStyle(fontSize:17,fontWeight:FontWeight.w800)),
          const SizedBox(height:7),
          Text(item.body,style:const TextStyle(color:Colors.white70,height:1.45)),
          const SizedBox(height:8),
          Text(tr('Source: TFC • Local draft','ماخذ: TFC • مقامی مسودہ'),style:const TextStyle(color:Color(0xFFD7B45A),fontSize:10)),
        ])));
      }),
    ),
  );
}
