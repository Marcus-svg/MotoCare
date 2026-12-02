import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/pro_repository.dart';
import '../../models/motorcycle.dart';

class FileCaptureView extends StatefulWidget {
 const FileCaptureView({required this.repo,required this.bike,super.key});
 final ProRepository repo;final Motorcycle bike;
 @override State<FileCaptureView> createState()=>_FileCaptureViewState();
}
class _FileCaptureViewState extends State<FileCaptureView> {
 final title=TextEditingController();Uint8List? bytes;
 String kind='invoice',mime='image/jpeg';bool busy=false;
 @override void dispose(){title.dispose();super.dispose();}
 void _message(String s){ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(s)));}
 Future<void> _choose(ImageSource source)async{
  try{
   final picker=ImagePicker();final image=await picker.pickImage(source:source,maxWidth:1100,maxHeight:1100,imageQuality:55);
   if(image==null)return;
   final data=await image.readAsBytes();
   if(data.length>540000){_message('Imagem muito grande. Selecione uma imagem menor que 540 KB.');return;}
   final extension=image.name.toLowerCase().split('.').last;
   if(!['jpg','jpeg','png','webp'].contains(extension)){_message('Escolha uma imagem JPG, PNG ou WebP.');return;}
   setState((){bytes=data;mime=extension=='png'?'image/png':extension=='webp'?'image/webp':'image/jpeg';});
  }catch(e){_message('Não foi possível acessar imagem/câmera: $e');}
 }
 Future<void> _save()async{
  if(bytes==null||title.text.trim().isEmpty){_message('Informe título e escolha uma imagem.');return;}
  setState(()=>busy=true);
  final now=DateTime.now();final date='${now.year}-${now.month.toString().padLeft(2,'0')}-${now.day.toString().padLeft(2,'0')}';
  try{
   await widget.repo.save('files',{'motorcycleId':widget.bike.id,'kind':kind,'title':title.text.trim(),
    'date':date,'mime':mime,'base64':base64Encode(bytes!)});
   if(mounted)Navigator.pop(context,true);
  }catch(e){if(mounted)_message('Falha ao enviar: $e');}
  finally{if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Novo comprovante')),
  body:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:600),child:
   ListView(padding:const EdgeInsets.all(20),children:[
    const Text('Fotos de notas, odômetro e peças são guardadas na API local de demonstração. Nenhum texto é extraído automaticamente.'),
    const SizedBox(height:16),
    TextField(controller:title,decoration:const InputDecoration(labelText:'Descrição da foto',border:OutlineInputBorder())),
    const SizedBox(height:12),
    DropdownButtonFormField<String>(initialValue:kind,decoration:const InputDecoration(labelText:'Tipo de registro',border:OutlineInputBorder()),
      items:const [DropdownMenuItem(value:'invoice',child:Text('Nota fiscal / orçamento')),
       DropdownMenuItem(value:'odometer',child:Text('Hodômetro')),
       DropdownMenuItem(value:'service',child:Text('Serviço / peça')),
       DropdownMenuItem(value:'other',child:Text('Outro'))],onChanged:(v){if(v!=null)setState(()=>kind=v);}),
    const SizedBox(height:12),
    OutlinedButton.icon(onPressed:()=>_choose(ImageSource.gallery),icon:const Icon(Icons.photo_library),label:const Text('Escolher imagem')),
    OutlinedButton.icon(onPressed:()=>_choose(ImageSource.camera),icon:const Icon(Icons.camera_alt),label:const Text('Usar câmera (se disponível)')),
    if(bytes!=null)...[
     const SizedBox(height:12),Image.memory(bytes!,height:260,fit:BoxFit.contain),
     Text('${(bytes!.length/1024).round()} KB selecionados'),
    ],
    const SizedBox(height:16),
    FilledButton.icon(onPressed:busy?null:_save,icon:const Icon(Icons.cloud_upload),label:const Text('Guardar comprovante')),
   ]))));
}

class StoredImageView extends StatelessWidget {
 const StoredImageView({required this.repo,required this.id,super.key});
 final ProRepository repo;final String id;
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Comprovante')),
  body:FutureBuilder<RecordMap>(future:repo.file(id),builder:(context,snapshot){
   if(snapshot.hasError)return Center(child:Text('Não foi possível abrir: ${snapshot.error}'));
   if(!snapshot.hasData)return const Center(child:CircularProgressIndicator());
   final file=snapshot.data!;
   return Center(child:ListView(padding:const EdgeInsets.all(20),children:[
    Text(file['title']?.toString()??'Comprovante',style:Theme.of(context).textTheme.titleLarge),
    const SizedBox(height:12),Image.memory(base64Decode(file['base64'].toString()),fit:BoxFit.contain),
   ]));
  }));
}
