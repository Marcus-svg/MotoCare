import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/pro_repository.dart';
import '../../models/motorcycle.dart';

class ProDueSummary extends StatefulWidget {
 const ProDueSummary({required this.bike,required this.api,required this.open,this.refreshToken=0,super.key});
 final Motorcycle bike;final ApiClient api;final VoidCallback open;final int refreshToken;
 @override State<ProDueSummary> createState()=>_ProDueSummaryState();
}
class _ProDueSummaryState extends State<ProDueSummary> {
 late Future<List<RecordMap>> plans;
 @override void initState(){super.initState();plans=ProRepository(widget.api).list('plans',widget.bike.id);}
 @override void didUpdateWidget(covariant ProDueSummary oldWidget){
  super.didUpdateWidget(oldWidget);
  if(oldWidget.bike.id!=widget.bike.id||oldWidget.bike.mileage!=widget.bike.mileage||
     oldWidget.bike.alertKm!=widget.bike.alertKm||oldWidget.bike.alertDays!=widget.bike.alertDays||
     oldWidget.refreshToken!=widget.refreshToken){
   plans=ProRepository(widget.api).list('plans',widget.bike.id);
  }
 }
 @override Widget build(BuildContext context)=>FutureBuilder<List<RecordMap>>(future:plans,builder:(context,s){
  if(!s.hasData) {
   return Card(child:ListTile(leading:const Icon(Icons.event_note),
     title:const Text('Meu plano de manutenção'),subtitle:Text(s.hasError?'Não foi possível carregar prazos':'Consultando agenda...'),
     onTap:widget.open));
  }
  final rows=s.data!;
  int count(String status)=>rows.where((r)=>(r['due'] as Map?)?['state']==status).length;
  final overdue=count('overdue'),soon=count('upcoming'),unknown=count('unknown');
  final title=overdue>0?'$overdue serviço(s) com prazo vencido':soon>0?'$soon serviço(s) se aproximando':
   unknown>0?'$unknown itens sem histórico confirmado':'Prazos programados em dia';
  return Card(child:ListTile(
   leading:Icon(overdue>0?Icons.warning_amber_rounded:soon>0?Icons.notifications_active_outlined:Icons.fact_check_outlined),
   title:Text(title),subtitle:Text('Alertas com ${widget.bike.alertKm} km / ${widget.bike.alertDays} dias de antecedência.'),
   trailing:const Icon(Icons.chevron_right),onTap:widget.open));
 });
}
