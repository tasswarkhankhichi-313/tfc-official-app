import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TfcContactScreen extends StatefulWidget {
  const TfcContactScreen({super.key,required this.urdu});
  final bool urdu;
  @override
  State<TfcContactScreen> createState()=>_TfcContactScreenState();
}
class _TfcContactScreenState extends State<TfcContactScreen>{
  final _form=GlobalKey<FormState>();
  final _name=TextEditingController();
  final _phone=TextEditingController();
  final _message=TextEditingController();
  bool _saving=false;
  String tr(String en,String ur)=>widget.urdu?ur:en;
  @override
  void dispose(){_name.dispose();_phone.dispose();_message.dispose();super.dispose();}
  Future<void> _save() async{
    if(!_form.currentState!.validate())return;
    setState(()=>_saving=true);
    try{
      final prefs=await SharedPreferences.getInstance();
      final raw=prefs.getString('tfc.contact.drafts.v1')??'[]';
      final List<dynamic> entries=jsonDecode(raw) as List<dynamic>;
      entries.add({'name':_name.text.trim(),'phone':_phone.text.trim(),'message':_message.text.trim(),'createdAt':DateTime.now().toUtc().toIso8601String(),'status':'local_draft'});
      await prefs.setString('tfc.contact.drafts.v1',jsonEncode(entries));
      if(!mounted)return;
      _name.clear();_phone.clear();_message.clear();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(tr('Message draft saved on this device. It has not been sent to TFC.','پیغام کا مسودہ اسی موبائل میں محفوظ ہوگیا ہے۔ یہ ابھی TFC کو نہیں بھیجا گیا۔'))));
    }catch(e){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('${tr('Could not save draft','مسودہ محفوظ نہیں ہو سکا')}: $e')));
    }finally{if(mounted)setState(()=>_saving=false);}
  }
  Widget _field(TextEditingController c,String label,{bool required=false,int lines=1,TextInputType? keyboard})=>TextFormField(
    controller:c,maxLines:lines,keyboardType:keyboard,decoration:InputDecoration(labelText:label,border:OutlineInputBorder(borderRadius:BorderRadius.circular(13))),
    validator:(v)=>required&&(v==null||v.trim().isEmpty)?tr('Required field','یہ خانہ ضروری ہے'):null,
  );
  @override
  Widget build(BuildContext context)=>Directionality(
    textDirection:widget.urdu?TextDirection.rtl:TextDirection.ltr,
    child:Scaffold(
      backgroundColor:const Color(0xFF06130F),
      appBar:AppBar(title:Text(tr('Contact TFC','TFC سے رابطہ')),backgroundColor:const Color(0xFF08291D)),
      body:ListView(padding:const EdgeInsets.all(18),children:[
        Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:const Color(0xFF10271D),borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0x66D7B45A))),
          child:Column(children:[
            const Icon(Icons.support_agent_rounded,color:Color(0xFFD7B45A),size:42),
            const SizedBox(height:8),
            Text(tr('Tandlianwala Football Committee','تاندلیانوالہ فٹبال کمیٹی'),style:const TextStyle(fontWeight:FontWeight.w900,fontSize:17),textAlign:TextAlign.center),
            const SizedBox(height:6),
            Text(tr('Write your message below. Official phone numbers and email will be added after the committee confirms them.','اپنا پیغام نیچے لکھیں۔ کمیٹی کی تصدیق کے بعد آفیشل فون نمبر اور ای میل شامل کیے جائیں گے۔'),style:const TextStyle(color:Colors.white70,fontSize:12,height:1.45),textAlign:TextAlign.center),
          ])),
        const SizedBox(height:20),
        Form(key:_form,child:Column(children:[
          _field(_name,tr('Your name *','آپ کا نام *'),required:true),
          const SizedBox(height:13),
          _field(_phone,tr('Contact number','رابطہ نمبر'),keyboard:TextInputType.phone),
          const SizedBox(height:13),
          _field(_message,tr('Your message *','آپ کا پیغام *'),required:true,lines:5),
          const SizedBox(height:18),
          SizedBox(width:double.infinity,child:FilledButton.icon(
            onPressed:_saving?null:_save,style:FilledButton.styleFrom(backgroundColor:const Color(0xFFD7B45A),foregroundColor:const Color(0xFF06130F),padding:const EdgeInsets.symmetric(vertical:14)),
            icon:const Icon(Icons.save_outlined),label:Text(_saving?tr('Saving...','محفوظ ہو رہا ہے'):tr('Save message draft','پیغام کا مسودہ محفوظ کریں')),
          )),
        ])),
        const SizedBox(height:12),
        Text(tr('Offline draft only. Sending and committee replies require the secure online service.','صرف آف لائن مسودہ۔ پیغام بھیجنے اور کمیٹی کے جواب کے لیے محفوظ آن لائن سروس درکار ہوگی۔'),style:const TextStyle(color:Color(0xFFF2D995),fontSize:11),textAlign:TextAlign.center),
      ]),
    ),
  );
}
