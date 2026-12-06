import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

class TfcMediaGalleryScreen extends StatefulWidget {
  const TfcMediaGalleryScreen({super.key,required this.urdu});
  final bool urdu;
  @override
  State<TfcMediaGalleryScreen> createState()=>_TfcMediaGalleryScreenState();
}

class _TfcMediaGalleryScreenState extends State<TfcMediaGalleryScreen>{
  static const _key='tfc.media.gallery.v1';
  final _picker=ImagePicker();
  List<Map<String,dynamic>> _items=[];
  bool _loading=true;
  String _filter='all';
  String tr(String en,String ur)=>widget.urdu?ur:en;

  @override
  void initState(){super.initState();_load();}
  Future<void> _load() async{
    final prefs=await SharedPreferences.getInstance();
    final raw=prefs.getString(_key);
    if(raw!=null){
      try{_items=(jsonDecode(raw) as List).map((e)=>Map<String,dynamic>.from(e as Map)).where((e)=>File(e['path'] as String).existsSync()).toList();}
      catch(_){_items=[];}
    }
    if(mounted)setState(()=>_loading=false);
  }
  Future<void> _persist() async{
    final prefs=await SharedPreferences.getInstance();
    await prefs.setString(_key,jsonEncode(_items));
  }
  Future<String> _saveFile(XFile file,String type) async{
    final root=await getApplicationDocumentsDirectory();
    final folder=Directory('${root.path}/tfc_media');
    if(!await folder.exists())await folder.create(recursive:true);
    final ext=file.path.contains('.')?file.path.substring(file.path.lastIndexOf('.')):(type=='video'?'.mp4':'.jpg');
    final target='${folder.path}/${DateTime.now().microsecondsSinceEpoch}$ext';
    await File(file.path).copy(target);
    return target;
  }
  Future<void> _addPhotos() async{
    try{
      final files=await _picker.pickMultiImage(imageQuality:88,maxWidth:1920);
      if(files.isEmpty)return;
      for(final file in files){
        final path=await _saveFile(file,'photo');
        _items.insert(0,{'path':path,'type':'photo','addedAt':DateTime.now().toUtc().toIso8601String()});
      }
      await _persist();
      if(mounted)setState((){});
    }catch(e){_message('${tr('Could not add photos','تصاویر شامل نہیں ہو سکیں')}: $e');}
  }
  Future<void> _addVideo() async{
    try{
      final file=await _picker.pickVideo(source:ImageSource.gallery,maxDuration:const Duration(minutes:10));
      if(file==null)return;
      final path=await _saveFile(file,'video');
      _items.insert(0,{'path':path,'type':'video','addedAt':DateTime.now().toUtc().toIso8601String()});
      await _persist();
      if(mounted)setState((){});
    }catch(e){_message('${tr('Could not add video','ویڈیو شامل نہیں ہو سکی')}: $e');}
  }
  Future<void> _delete(Map<String,dynamic> item) async{
    final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
      title:Text(tr('Remove media?','میڈیا حذف کریں؟')),
      content:Text(tr('This removes the copied file from this app.','اس سے ایپ میں محفوظ فائل حذف ہو جائے گی۔')),
      actions:[
        TextButton(onPressed:()=>Navigator.pop(ctx,false),child:Text(tr('Cancel','منسوخ'))),
        FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:Text(tr('Delete','حذف کریں'))),
      ],
    ));
    if(yes!=true)return;
    final path=item['path'] as String;
    try{final file=File(path);if(await file.exists())await file.delete();}catch(_){}
    _items.remove(item);
    await _persist();
    if(mounted)setState((){});
  }
  void _message(String value){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(value)));}
  List<Map<String,dynamic>> get _visible=>_items.where((e)=>_filter=='all'||e['type']==_filter).toList();

  @override
  Widget build(BuildContext context)=>Directionality(
    textDirection:widget.urdu?TextDirection.rtl:TextDirection.ltr,
    child:Scaffold(
      backgroundColor:const Color(0xFF06130F),
      appBar:AppBar(title:Text(tr('TFC Media Gallery','TFC میڈیا گیلری')),backgroundColor:const Color(0xFF08291D)),
      floatingActionButton:PopupMenuButton<String>(
        tooltip:tr('Add media','میڈیا شامل کریں'),
        onSelected:(v)=>v=='photo'?_addPhotos():_addVideo(),
        color:const Color(0xFF10271D),
        itemBuilder:(_)=>[
          PopupMenuItem(value:'photo',child:Row(children:[const Icon(Icons.photo_library_outlined,color:Color(0xFFD7B45A)),const SizedBox(width:10),Text(tr('Add photos','تصاویر شامل کریں'))])),
          PopupMenuItem(value:'video',child:Row(children:[const Icon(Icons.video_library_outlined,color:Color(0xFFD7B45A)),const SizedBox(width:10),Text(tr('Add video','ویڈیو شامل کریں'))])),
        ],
        child:FloatingActionButton(backgroundColor:const Color(0xFFD7B45A),foregroundColor:const Color(0xFF06130F),onPressed:null,child:const Icon(Icons.add_rounded)),
      ),
      body:_loading?const Center(child:CircularProgressIndicator()):Column(children:[
        Padding(padding:const EdgeInsets.fromLTRB(14,14,14,8),child:Row(children:[
          _filterChip('all',tr('All','تمام')),
          const SizedBox(width:8),
          _filterChip('photo',tr('Photos','تصاویر')),
          const SizedBox(width:8),
          _filterChip('video',tr('Videos','ویڈیوز')),
        ])),
        Expanded(child:_visible.isEmpty
          ?Center(child:Padding(padding:const EdgeInsets.all(28),child:Column(mainAxisSize:MainAxisSize.min,children:[
            const Icon(Icons.photo_library_outlined,size:58,color:Color(0xFFD7B45A)),
            const SizedBox(height:14),
            Text(tr('Your TFC gallery is empty','TFC گیلری ابھی خالی ہے'),style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
            const SizedBox(height:7),
            Text(tr('Add match, tournament and event photos or videos using the + button.','+ بٹن سے میچز، ٹورنامنٹس اور تقریبات کی تصاویر یا ویڈیوز شامل کریں۔'),style:const TextStyle(color:Colors.white70),textAlign:TextAlign.center),
          ])))
          :GridView.builder(padding:const EdgeInsets.all(12),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,crossAxisSpacing:10,mainAxisSpacing:10,childAspectRatio:.92),itemCount:_visible.length,itemBuilder:(ctx,i){
            final item=_visible[i];final video=item['type']=='video';final path=item['path'] as String;
            return GestureDetector(
              onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>_TfcMediaViewer(path:path,video:video,onDelete:()=>_delete(item),urdu:widget.urdu))),
              onLongPress:()=>_delete(item),
              child:ClipRRect(borderRadius:BorderRadius.circular(15),child:Stack(fit:StackFit.expand,children:[
                Container(color:const Color(0xFF10271D),child:video?const Icon(Icons.play_circle_fill_rounded,size:54,color:Color(0xFFD7B45A)):Image.file(File(path),fit:BoxFit.cover,errorBuilder:(_,__,___)=>const Icon(Icons.broken_image_outlined))),
                if(video)const Align(alignment:Alignment.bottomCenter,child:Padding(padding:EdgeInsets.all(9),child:Text('VIDEO',style:TextStyle(fontSize:10,fontWeight:FontWeight.bold,letterSpacing:1.4)))),
                const Positioned(right:7,top:7,child:Icon(Icons.open_in_full_rounded,size:17,color:Colors.white)),
              ])),
            );
          })),
        Padding(padding:const EdgeInsets.fromLTRB(14,4,14,12),child:Text(tr('Files are copied into this app on this phone only. They are not uploaded or shared with other devices.','فائلیں صرف اسی موبائل کی ایپ میں محفوظ ہوتی ہیں؛ آن لائن اپ لوڈ یا دوسرے موبائلز کے ساتھ شیئر نہیں ہوتیں۔'),style:const TextStyle(color:Color(0xFFF2D995),fontSize:10),textAlign:TextAlign.center)),
      ]),
    ),
  );
  Widget _filterChip(String value,String label)=>ChoiceChip(label:Text(label),selected:_filter==value,onSelected:(_)=>setState(()=>_filter=value),selectedColor:const Color(0xFFD7B45A),backgroundColor:const Color(0xFF10271D),labelStyle:TextStyle(color:_filter==value?const Color(0xFF06130F):Colors.white));
}

class _TfcMediaViewer extends StatefulWidget{
  const _TfcMediaViewer({required this.path,required this.video,required this.onDelete,required this.urdu});
  final String path;final bool video;final VoidCallback onDelete;final bool urdu;
  @override
  State<_TfcMediaViewer> createState()=>_TfcMediaViewerState();
}
class _TfcMediaViewerState extends State<_TfcMediaViewer>{
  VideoPlayerController? _controller;
  @override
  void initState(){super.initState();if(widget.video){_controller=VideoPlayerController.file(File(widget.path))..initialize().then((_){if(mounted)setState((){});});}}
  @override
  void dispose(){_controller?.dispose();super.dispose();}
  @override
  Widget build(BuildContext context){
    final player=_controller;
    return Scaffold(
      backgroundColor:Colors.black,
      appBar:AppBar(backgroundColor:Colors.black,title:Text(widget.urdu?'میڈیا دیکھیں':'View media'),actions:[IconButton(onPressed:widget.onDelete,icon:const Icon(Icons.delete_outline_rounded))]),
      body:Center(child:widget.video
        ?player==null||!player.value.isInitialized?const CircularProgressIndicator():AspectRatio(aspectRatio:player.value.aspectRatio,child:Stack(alignment:Alignment.bottomCenter,children:[
          VideoPlayer(player),
          VideoProgressIndicator(player,allowScrubbing:true,padding:const EdgeInsets.all(12)),
          Align(alignment:Alignment.center,child:IconButton(iconSize:58,color:Colors.white,icon:Icon(player.value.isPlaying?Icons.pause_circle_filled:Icons.play_circle_fill),onPressed:()=>setState(()=>player.value.isPlaying?player.pause():player.play()))),
        ]))
        :InteractiveViewer(child:Image.file(File(widget.path),fit:BoxFit.contain))),
    );
  }
}
