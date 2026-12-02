import 'package:flutter/material.dart';
import '../../core/pro_repository.dart';
import '../../models/motorcycle.dart';

const inspectionPoints=<String,String>{
 'pneus':'Pneus: pressão, desgaste e danos',
 'freios':'Freios: acionamento e condição',
 'luzes':'Farol, lanterna, setas e buzina',
 'fluidos':'Fluidos e sinais de vazamento',
 'corrente':'Corrente/transmissão (se aplicável)',
 'comandos':'Acelerador, embreagem e comandos',
 'descanso':'Descanso lateral e fixações',
};
class InspectionView extends StatefulWidget {
 const InspectionView({required this.repo,required this.bike,required this.email,super.key});
 final ProRepository repo;final Motorcycle bike;final String email;
 @override State<InspectionView> createState()=>_InspectionViewState();
}
class _InspectionViewState extends State<InspectionView> {
 final statuses={for(final k in inspectionPoints.keys)k:'unknown'};
 final notes=TextEditingController();
 final mileage=TextEditingController();
 final queue=const InspectionDraftQueue();
 bool saving=false;
 @override void initState(){super.initState();mileage.text=widget.bike.mileage.toString();}
 @override void dispose(){mileage.dispose();notes.dispose();super.dispose();}
 void _message(String s){ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(s)));}
 RecordMap? _buildRecord(){
  final km=int.tryParse(mileage.text.trim());if(km==null||km<0){_message('Quilometragem inválida.');return null;}
  final now=DateTime.now();final date='${now.year}-${now.month.toString().padLeft(2,'0')}-${now.day.toString().padLeft(2,'0')}';
  return {'motorcycleId':widget.bike.id,'date':date,'mileage':km,'notes':notes.text.trim(),
   'items':[for(final e in statuses.entries){'key':e.key,'status':e.value}]};
 }
 Future<void> _save({required bool offline})async{
  final rec=_buildRecord();if(rec==null)return;
  setState(()=>saving=true);
  try{
   if(offline){await queue.save(widget.email,widget.bike.id,rec);_message('Rascunho salvo no dispositivo. Envie quando tiver conexão.');}
   else{await widget.repo.save('inspections',rec);_message('Inspeção registrada no servidor.');}
   if(mounted)Navigator.of(context).pop(true);
  }catch(e){if(mounted)_message('$e. Você pode salvar um rascunho offline.');}
  finally{if(mounted)setState(()=>saving=false);}
 }
 @override Widget build(BuildContext context)=>Scaffold(
  appBar:AppBar(title:const Text('Checklist pré-pilotagem')),
  body:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:640),
   child:ListView(padding:const EdgeInsets.all(16),children:[
    Text(widget.bike.label,style:Theme.of(context).textTheme.titleLarge),
    const SizedBox(height:8),
    const Card(child:Padding(padding:EdgeInsets.all(12),child:Text('Uma verificação visual não substitui inspeção profissional. Se identificar problema em freios, pneus, comandos ou vazamentos, não pilote até avaliar.'))),
    TextField(controller:mileage,keyboardType:TextInputType.number,
     decoration:const InputDecoration(labelText:'Quilometragem',border:OutlineInputBorder())),
    const SizedBox(height:12),
    for(final item in inspectionPoints.entries) Card(child:Padding(padding:const EdgeInsets.all(12),
      child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
       Text(item.value,style:Theme.of(context).textTheme.titleSmall),
       DropdownButton<String>(value:statuses[item.key],isExpanded:true,
        items:const [DropdownMenuItem(value:'unknown',child:Text('Não verificado')),
         DropdownMenuItem(value:'ok',child:Text('Conferido, sem problema aparente')),
         DropdownMenuItem(value:'attention',child:Text('Precisa de atenção'))],
        onChanged:(s){if(s!=null)setState(()=>statuses[item.key]=s);}),
      ]))),
    const SizedBox(height:12),
    TextField(controller:notes,maxLines:3,decoration:const InputDecoration(labelText:'Observações',border:OutlineInputBorder())),
    const SizedBox(height:18),
    FilledButton.icon(onPressed:saving?null:()=>_save(offline:false),icon:const Icon(Icons.cloud_upload),label:const Text('Registrar inspeção')),
    const SizedBox(height:8),
    OutlinedButton.icon(onPressed:saving?null:()=>_save(offline:true),icon:const Icon(Icons.save),label:const Text('Salvar rascunho offline')),
    const SizedBox(height:30),
   ]))));
}
