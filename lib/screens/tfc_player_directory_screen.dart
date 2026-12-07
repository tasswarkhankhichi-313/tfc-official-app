import 'dart:io';
import 'package:flutter/material.dart';
import '../data/tfc_local_store.dart';
import '../models/tfc_models.dart';

class TfcPlayerDirectoryScreen extends StatefulWidget{
  const TfcPlayerDirectoryScreen({super.key,required this.urdu});
  final bool urdu;
  @override
  State<TfcPlayerDirectoryScreen> createState()=>_TfcPlayerDirectoryScreenState();
}
class _TfcPlayerDirectoryScreenState extends State<TfcPlayerDirectoryScreen>{
  final _store=TfcLocalStore();
  final _search=TextEditingController();
  List<TfcPlayer> _players=[];
  List<TfcClub> _clubs=[];
  bool _loading=true;
  String _filter='all';
  String tr(String en,String ur)=>widget.urdu?ur:en;
  @override
  void initState(){super.initState();_load();}
  @override
  void dispose(){_search.dispose();super.dispose();}
  Future<void> _load()async{
    final values=await Future.wait([_store.players(),_store.clubs()]);
    if(!mounted)return;
    setState((){_players=values[0] as List<TfcPlayer>;_clubs=values[1] as List<TfcClub>;_loading=false;});
  }
  String _club(String? id){
    if(id==null)return tr('No club assigned','کلب مقرر نہیں');
    for(final c in _clubs){if(c.id==id)return c.name;}
    return tr('Unknown club','نامعلوم کلب');
  }
  String _position(TfcPlayerPosition p)=>switch(p){
    TfcPlayerPosition.goalkeeper=>tr('Goalkeeper','گول کیپر'),
    TfcPlayerPosition.defender=>tr('Defender','ڈیفنڈر'),
    TfcPlayerPosition.midfielder=>tr('Midfielder','مڈفیلڈر'),
    TfcPlayerPosition.forward=>tr('Forward','فارورڈ'),
    _=>tr('Not specified','درج نہیں'),
  };
  String _status(TfcApprovalStatus s)=>switch(s){
    TfcApprovalStatus.approved||TfcApprovalStatus.active=>tr('Approved','منظور شدہ'),
    TfcApprovalStatus.rejected=>tr('Rejected','مسترد'),
    TfcApprovalStatus.suspended=>tr('Suspended','معطل'),
    TfcApprovalStatus.underReview=>tr('Under review','زیرِ جائزہ'),
    _=>tr('Pending','زیرِ التوا'),
  };
  List<TfcPlayer> get _visible=>_players.where((p){
    final q=_search.text.trim().toLowerCase();
    final matches=q.isEmpty||p.fullName.toLowerCase().contains(q)||_club(p.clubId).toLowerCase().contains(q)||(p.registrationNumber??'').toLowerCase().contains(q);
    final approved=p.status==TfcApprovalStatus.approved||p.status==TfcApprovalStatus.active;
    return matches&&(_filter=='all'||(_filter=='approved'&&approved)||(_filter=='pending'&&!approved));
  }).toList();
  @override
  Widget build(BuildContext context)=>Directionality(
    textDirection:widget.urdu?TextDirection.rtl:TextDirection.ltr,
    child:Scaffold(
      backgroundColor:const Color(0xFF06130F),
      appBar:AppBar(title:Text(tr('Player Directory','کھلاڑیوں کی ڈائریکٹری')),backgroundColor:const Color(0xFF08291D),actions:[IconButton(onPressed:_load,icon:const Icon(Icons.refresh_rounded))]),
      body:_loading?const Center(child:CircularProgressIndicator()):Column(children:[
        Padding(padding:const EdgeInsets.fromLTRB(14,14,14,8),child:TextField(controller:_search,onChanged:(_)=>setState((){}),decoration:InputDecoration(hintText:tr('Search player, club or registration no.','کھلاڑی، کلب یا رجسٹریشن نمبر تلاش کریں'),prefixIcon:const Icon(Icons.search),filled:true,fillColor:const Color(0xFF10271D),border:OutlineInputBorder(borderRadius:BorderRadius.circular(13))))),
        Padding(padding:const EdgeInsets.symmetric(horizontal:14,vertical:5),child:Row(children:[
          _chip('all',tr('All','تمام')),_chip('approved',tr('Approved','منظور شدہ')),_chip('pending',tr('Pending','زیرِ التوا')),
        ])),
        Expanded(child:_visible.isEmpty?Center(child:Text(tr('No matching player records on this device.','اس موبائل میں کوئی متعلقہ کھلاڑی ریکارڈ موجود نہیں۔'),style:const TextStyle(color:Colors.white70),textAlign:TextAlign.center)):ListView.builder(
          padding:const EdgeInsets.all(12),itemCount:_visible.length,itemBuilder:(ctx,i){
            final p=_visible[i];
            return Card(color:const Color(0xFF10271D),margin:const EdgeInsets.only(bottom:9),child:ListTile(
              leading:CircleAvatar(backgroundColor:const Color(0xFF174D35),backgroundImage:p.photoPath!=null && File(p.photoPath!).existsSync()?FileImage(File(p.photoPath!)):null,child:p.photoPath==null || !File(p.photoPath!).existsSync()?const Icon(Icons.person,color:Color(0xFFD7B45A)):null),
              title:Text(p.fullName,style:const TextStyle(fontWeight:FontWeight.w800)),
              subtitle:Text('${_club(p.clubId)}\n${_position(p.position)} • ${_status(p.status)}',style:const TextStyle(color:Colors.white70,fontSize:11),maxLines:2),
              isThreeLine:true,
              trailing:p.shirtNumber==null?null:Text('#${p.shirtNumber}',style:const TextStyle(color:Color(0xFFD7B45A),fontWeight:FontWeight.w900,fontSize:17)),
              onTap:()=>_details(p),
            ));
          },
        )),
        Padding(padding:const EdgeInsets.all(10),child:Text(tr('Local records only. Emergency details such as blood group are intentionally not shown.','صرف مقامی ریکارڈ۔ بلڈ گروپ جیسی ہنگامی معلومات یہاں ظاہر نہیں کی جاتیں۔'),style:const TextStyle(color:Color(0xFFF2D995),fontSize:10),textAlign:TextAlign.center)),
      ]),
    ),
  );
  Widget _chip(String value,String label)=>Padding(padding:const EdgeInsets.only(right:6),child:ChoiceChip(label:Text(label),selected:_filter==value,onSelected:(_)=>setState(()=>_filter=value),selectedColor:const Color(0xFFD7B45A),backgroundColor:const Color(0xFF10271D),labelStyle:TextStyle(color:_filter==value?const Color(0xFF06130F):Colors.white,fontSize:11)));
  void _details(TfcPlayer p) {
    final hasPhoto = p.photoPath != null && File(p.photoPath!).existsSync();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF10271D),
      isScrollControlled: true,
      builder: (ctx) => Directionality(
        textDirection: widget.urdu ? TextDirection.rtl : TextDirection.ltr,
        child: SafeArea(child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            CircleAvatar(
              radius: 42,
              backgroundColor: const Color(0xFF174D35),
              backgroundImage: hasPhoto ? FileImage(File(p.photoPath!)) : null,
              child: hasPhoto ? null : const Icon(Icons.person, color: Color(0xFFD7B45A), size: 42),
            ),
            const SizedBox(height: 12),
            Text(p.fullName, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 14),
            _detail(tr('Club','کلب'),_club(p.clubId)),
            _detail(tr('Date of birth','تاریخ پیدائش'),p.dateOfBirth??'—'),
            _detail(tr('Position','پوزیشن'),_position(p.position)),
            _detail(tr('Shirt number','شرٹ نمبر'),p.shirtNumber?.toString()??'—'),
            _detail(tr('Registration number','رجسٹریشن نمبر'),p.registrationNumber??'—'),
            _detail(tr('Status','حیثیت'),_status(p.status)),
          ]),
        )),
      ),
    );
  }
  Widget _detail(String label,String value)=>Padding(padding:const EdgeInsets.only(bottom:9),child:Row(children:[SizedBox(width:130,child:Text(label,style:const TextStyle(color:Colors.white60))),Expanded(child:Text(value,style:const TextStyle(fontWeight:FontWeight.w700)))]));
}
