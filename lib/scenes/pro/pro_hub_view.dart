import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/formatters.dart';
import '../../core/garage_controller.dart';
import '../../core/pro_insights.dart';
import '../../core/pro_repository.dart';
import '../../core/session_controller.dart';
import '../../models/motorcycle.dart';
import 'file_view.dart';
import 'inspection_view.dart';
import 'pro_form_view.dart';

class ProHubView extends StatefulWidget {
 const ProHubView({required this.session,required this.garage,this.initialSection='home',super.key});
 final SessionController session;
 final GarageController garage;
 final String initialSection;
 @override State<ProHubView> createState()=>_ProHubViewState();
}
class _ProHubViewState extends State<ProHubView> {
 late final ProRepository repo;
 final drafts=const InspectionDraftQueue();
 late String section;
 bool busy=false;
 String? error;
 Map<String,List<RecordMap>> data={};
 RecordMap guide={};
 String? currentBikeId;
 final question=TextEditingController();
 RecordMap? lastAnswer;
 @override void initState(){super.initState();repo=ProRepository(widget.session.api);section=widget.initialSection;_load();}
 @override void dispose(){question.dispose();super.dispose();}
 Motorcycle? get bike=>widget.garage.selectedBike;
 List<RecordMap> _items(String table)=>data[table]??[];
 void _message(String msg){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(msg)));}
 Future<void> _load()async{
  final b=bike;
  if(b==null){if(mounted)setState((){data={};busy=false;});return;}
  setState((){busy=true;error=null;currentBikeId=b.id;});
  try{
   final names=['plans','inspections','fuels','quotes','parts','files'];
   final values=await Future.wait<dynamic>([for(final n in names)repo.list(n,b.id),repo.guide(b.id)]);
   if(!mounted||currentBikeId!=b.id)return;
   setState((){data={for(var i=0;i<names.length;i++)names[i]:values[i] as List<RecordMap>};guide=values.last as RecordMap;});
  }catch(e){if(mounted)setState(()=>error=e.toString());}
  finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> _openForm(String resource,[RecordMap? existing])async{
  final b=bike;if(b==null)return;
  final saved=await Navigator.of(context).push<bool>(MaterialPageRoute(builder:(_)=>ProFormView(
   repo:repo,bike:b,resource:resource,existing:existing)));
  if(saved==true){_message('Registro salvo.');await _load();}
 }
 Future<void> _inspect()async{
  final b=bike;if(b==null)return;
  final saved=await Navigator.of(context).push<bool>(MaterialPageRoute(builder:(_)=>InspectionView(
   repo:repo,bike:b,email:widget.session.email??'')));
  if(saved==true)await _load();
 }
 Future<void> _attach()async{
  final b=bike;if(b==null)return;
  final ok=await Navigator.of(context).push<bool>(MaterialPageRoute(builder:(_)=>FileCaptureView(repo:repo,bike:b)));
  if(ok==true)await _load();
 }
 Future<void> _remove(String table,RecordMap row)async{
  final agreed=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(
   title:const Text('Excluir registro?'),content:const Text('Esta ação não poderá ser desfeita.'),
   actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancelar')),
     FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Excluir'))]));
  if(agreed!=true)return;
  try{await repo.remove(table,row['id'].toString());await _load();}
  catch(e){_message('Erro: $e');}
 }
 Future<void> _external(String value)async{
  final link=Uri.tryParse(value);
  if(link==null||link.scheme!='https'){_message('Link indisponível.');return;}
  if(!await launchUrl(link,mode:LaunchMode.externalApplication)){_message('Não foi possível abrir o link.');}
 }
 Widget _card(String title,String subtitle,IconData icon,VoidCallback action)=>Card(
  child:ListTile(leading:CircleAvatar(child:Icon(icon)),title:Text(title),subtitle:Text(subtitle),
   trailing:const Icon(Icons.chevron_right),onTap:action));
 void _go(String key)=>setState(()=>section=key);
 @override Widget build(BuildContext context){
  final options=<String,String>{'home':'Central MotoCare','plans':'Plano de manutenção',
   'inspections':'Inspeções','fuels':'Abastecimentos','quotes':'Orçamentos',
   'parts':'Peças cadastradas','files':'Comprovantes','safety':'Segurança e manuais',
   'assistant':'Assistente','reports':'Relatório PDF'};
  return Scaffold(appBar:AppBar(title:Text(options[section]??'MotoCare Pro'),actions:[
   IconButton(icon:const Icon(Icons.refresh),tooltip:'Atualizar',onPressed:busy?null:_load),
  ]),body:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:940),child:
   bike==null?const Center(child:Text('Cadastre uma moto na garagem para utilizar os recursos.')):
   busy?const Center(child:CircularProgressIndicator()):
   error!=null?Center(child:Column(mainAxisSize:MainAxisSize.min,children:[
    Text(error!),TextButton(onPressed:_load,child:const Text('Tentar novamente'))])):
   _sectionBody())),
   bottomNavigationBar:section=='home'?null:SafeArea(child:TextButton.icon(
    onPressed:()=>_go('home'),icon:const Icon(Icons.apps),label:const Text('Ver todos os recursos'))),
  );
 }
 Widget _sectionBody()=>switch(section){
  'plans'=>_plans(),'inspections'=>_inspections(),'fuels'=>_fuels(),
  'quotes'=>_quotes(),'parts'=>_parts(),'files'=>_files(),
  'safety'=>_safety(),'assistant'=>_assistant(),'reports'=>_reports(),
  _=>_home(),
 };
 Widget _home()=>ListView(padding:const EdgeInsets.all(12),children:[
  const SizedBox(height:8),
  Text('Mais controle, menos dúvidas.',style:Theme.of(context).textTheme.headlineSmall),
  const SizedBox(height:8),
  Text('${bike!.label} • ${bike!.year} • ${kmBr(bike!.mileage)} km'),
  const SizedBox(height:12),
  _card('Plano de manutenção','Conferir prazos, histórico e fonte de cada intervalo',Icons.event_available,()=>_go('plans')),
  _card('Inspeção pré-pilotagem','Checklist prático e rascunhos offline',Icons.fact_check_outlined,()=>_go('inspections')),
  _card('Abastecimento','Consumo e custo do combustível',Icons.local_gas_station_outlined,()=>_go('fuels')),
  _card('Orçamentos','Compare oficinas, peças e garantias',Icons.request_quote_outlined,()=>_go('quotes')),
  _card('Peças compatíveis','Suas referências e fontes de conferência',Icons.settings_outlined,()=>_go('parts')),
  _card('Fotos e comprovantes','Notas fiscais, fotos de serviço e odômetro',Icons.photo_library_outlined,()=>_go('files')),
  _card('Segurança e manuais','Consulta oficial de manuais e recall',Icons.shield_outlined,()=>_go('safety')),
  _card('Assistente de manutenção','Perguntas sobre seu histórico com respostas por regras',Icons.support_agent,()=>_go('assistant')),
  _card('Relatório para revenda','Histórico em PDF com dados registrados',Icons.picture_as_pdf_outlined,()=>_go('reports')),
  const SizedBox(height:30),
 ]);
 Widget _header(String title,String subtitle,VoidCallback onAdd)=>Padding(
  padding:const EdgeInsets.fromLTRB(4,12,4,10),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Text(title,style:Theme.of(context).textTheme.headlineSmall),
   const SizedBox(height:6),Text(subtitle),const SizedBox(height:12),
   FilledButton.icon(onPressed:onAdd,icon:const Icon(Icons.add),label:const Text('Adicionar registro')),
  ]));
 Widget _row(String resource,RecordMap item,{String? title,String? subtitle,String? detail,VoidCallback? open})=>Card(
  child:ListTile(title:Text(title??item['title']?.toString()??item['name']?.toString()??item['shop']?.toString()??'Registro'),
   subtitle:Text([?subtitle, ?detail].join('\n')),
   isThreeLine:subtitle!=null&&detail!=null,
   onTap:open??()=>_openForm(resource,item),
   trailing:PopupMenuButton<String>(onSelected:(action){
     if(action=='delete'){
       _remove(resource,item);
     } else if(action=='edit'){
       _openForm(resource,item);
     }
    },
    itemBuilder:(_)=>[if(resource!='files'&&resource!='inspections')const PopupMenuItem(value:'edit',child:Text('Editar')),
      const PopupMenuItem(value:'delete',child:Text('Excluir'))])));
 Widget _plans(){
  final rows=_items('plans');
  int count(String state)=>rows.where((x)=>(x['due'] as Map?)?['state']==state).length;
  return ListView(padding:const EdgeInsets.all(12),children:[
   _header('Plano de manutenção','Prazos dependem do manual e do histórico. Inspeções não significam troca automática.',()=>_openForm('plans')),
   Wrap(spacing:8,runSpacing:6,children:[
    Chip(label:Text('${count('overdue')} vencidos'),avatar:const Icon(Icons.warning_amber,size:18)),
    Chip(label:Text('${count('upcoming')} próximos'),avatar:const Icon(Icons.schedule,size:18)),
    Chip(label:Text('${count('unknown')} sem histórico'),avatar:const Icon(Icons.help_outline,size:18)),
   ]),
   if(bike!.historyStatus=='unknown'||bike!.historyStatus=='partial')
    const Card(child:ListTile(leading:Icon(Icons.info_outline),title:Text('Histórico não confirmado'),
      subtitle:Text('O app não considera itens em dia quando faltam datas, quilometragem ou intervalos confiáveis.'))),
   for(final item in rows)...[
    Card(child:ExpansionTile(
      leading:Icon(switch((item['due'] as Map?)?['state']){
       'overdue'=>Icons.error_outline,'upcoming'=>Icons.schedule,'ok'=>Icons.check_circle_outline,_=>Icons.help_outline}),
      title:Text(item['title']?.toString()??''),
      subtitle:Text(ProInsights.planState((item['due'] as Map?)?['state']?.toString()??'unknown')),
      children:[Padding(padding:const EdgeInsets.fromLTRB(18,4,18,12),
       child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('Ação: ${item['action']}'),const SizedBox(height:6),
        Text(ProInsights.planDescription(item,bike!)),
        const SizedBox(height:6),
        Text('Fonte: ${item['sourceLabel']??'Informação do usuário'}',style:Theme.of(context).textTheme.bodySmall),
        if((item['sourceUrl']?.toString()??'').startsWith('https://'))
         TextButton.icon(icon:const Icon(Icons.menu_book),onPressed:()=>_external(item['sourceUrl'].toString()),label:const Text('Consultar fonte')),
        Row(children:[TextButton.icon(onPressed:()=>_openForm('plans',item),
         icon:const Icon(Icons.edit),label:const Text('Informar histórico / prazo')),
         if(item['sourceStatus']!='official'&&item['sourceStatus']!='general')
          IconButton(icon:const Icon(Icons.delete_outline),onPressed:()=>_remove('plans',item))]),
       ]))],
    )),
   ],
   const SizedBox(height:24),
  ]);
 }
 Widget _inspections(){
  final items=_items('inspections')..sort((a,b)=>b['date'].toString().compareTo(a['date'].toString()));
  return ListView(padding:const EdgeInsets.all(12),children:[
   _header('Inspeção antes de pilotar','Registre condições aparentes. Atenção: não substitui avaliação técnica.',_inspect),
   OutlinedButton.icon(onPressed:()async{
    try{final sent=await drafts.synchronize(widget.session.email??'',bike!.id,repo);
     _message('$sent rascunho(s) enviados.');await _load();}catch(e){_message('Não foi possível sincronizar: $e');}
   },icon:const Icon(Icons.sync),label:const Text('Enviar rascunhos offline')),
   for(final item in items)Card(child:ListTile(
    leading:Icon((item['items'] as List).any((x)=>x['status']=='attention')?Icons.warning_amber:Icons.checklist),
    title:Text('Inspeção em ${item['date']}'),
    subtitle:Text('${item['mileage']} km • '
     '${(item['items'] as List).where((x)=>x['status']=='attention').length} itens com atenção\n${item['notes']??''}'),
    isThreeLine:true,
    trailing:IconButton(icon:const Icon(Icons.delete_outline),onPressed:()=>_remove('inspections',item)))),
   if(items.isEmpty)const ListTile(title:Text('Nenhuma inspeção registrada.')),
  ]);
 }
 Widget _fuels(){
  final items=_items('fuels')..sort((a,b)=>(b['mileage'] as num).compareTo(a['mileage'] as num));
  final avg=ProInsights.fuelAverage(items);
  return ListView(padding:const EdgeInsets.all(12),children:[
   _header('Abastecimentos','Consumo calculado apenas entre registros de tanque cheio.',()=>_openForm('fuels')),
   Card(child:ListTile(leading:const Icon(Icons.local_gas_station),title:Text(avg==null?'Consumo ainda indisponível':'${avg.toStringAsFixed(1)} km/L'),
    subtitle:Text('Total registrado: ${moneyBr(ProInsights.sumCosts(items,'total'))}. Para calcular consumo, registre dois abastecimentos com tanque cheio.'))),
   for(final item in items)_row('fuels',item,
    title:'${item['liters']} L • ${moneyBr((item['total'] as num).toDouble())}',
    subtitle:'${item['date']} • ${item['mileage']} km',detail:item['fullTank']==true?'Tanque cheio':'Abastecimento parcial'),
   if(items.isEmpty)const ListTile(title:Text('Nenhum abastecimento registrado.')),
  ]);
 }
 Widget _quotes(){
  final items=_items('quotes')..sort((a,b)=>((a['partsCost'] as num)+(a['laborCost'] as num)).compareTo(
   (b['partsCost'] as num)+(b['laborCost'] as num)));
  return ListView(padding:const EdgeInsets.all(12),children:[
   _header('Comparar orçamentos','Compare valor, peças, mão de obra e garantia antes de escolher.',()=>_openForm('quotes')),
   for(final item in items)_row('quotes',item,
    title:item['shop']?.toString()??'Oficina',
    subtitle:'${item['title']} • ${moneyBr((item['partsCost'] as num)+(item['laborCost'] as num))}',
    detail:'Peças: ${moneyBr(item['partsCost'] as num)} | Mão de obra: ${moneyBr(item['laborCost'] as num)} | Garantia: ${item['warrantyMonths']??'?'} meses'),
   if(items.isEmpty)const ListTile(title:Text('Registre orçamentos para comparar oficinas.')),
  ]);
 }
 Widget _parts(){
  return ListView(padding:const EdgeInsets.all(12),children:[
   _header('Peças de referência','Cadastre códigos e fornecedores. A compatibilidade precisa ser confirmada documentalmente.',()=>_openForm('parts')),
   for(final item in _items('parts'))_row('parts',item,
     title:item['name']?.toString(),
     subtitle:'Código: ${item['code']==''?'Não informado':item['code']}',
     detail:item['confirmed']==true?'Compatibilidade confirmada pelo usuário':'Compatibilidade não verificada'),
   if(_items('parts').isEmpty)const ListTile(title:Text('Nenhuma peça cadastrada.')),
  ]);
 }
 Widget _files(){
  return ListView(padding:const EdgeInsets.all(12),children:[
   _header('Comprovantes e fotos','Fotos em JPG/PNG/WebP, guardadas apenas na API local. Não há OCR automático.',_attach),
   for(final item in _items('files'))_row('files',item,
    title:item['title']?.toString(),subtitle:'${item['date']} • ${item['kind']}',
    open:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>StoredImageView(repo:repo,id:item['id'].toString())))),
   if(_items('files').isEmpty)const ListTile(title:Text('Nenhuma imagem enviada.')),
  ]);
 }
 Widget _safety(){
  final link=guide['officialManualUrl']?.toString()??'';
  return ListView(padding:const EdgeInsets.all(12),children:[
   const SizedBox(height:14),
   Text('Informação e segurança',style:Theme.of(context).textTheme.headlineSmall),
   const Card(child:ListTile(leading:Icon(Icons.warning_amber),title:Text('Sintomas de risco'),
     subtitle:Text('Falha nos freios, instabilidade, pneus danificados ou vazamento de combustível: não pilote até avaliação profissional.'))),
   _card('Manual oficial do fabricante',link.isEmpty?'Consulte o fabricante do seu modelo':'Localize a versão e o ano exatos',Icons.menu_book,
    ()=>_external(link)),
   _card('Consultar recall na Senatran','Consulta oficial com autenticação gov.br, não integrada automaticamente.',Icons.shield_outlined,
    ()=>_external(guide['recallUrl']?.toString()??'')),
   _card('Fazer inspeção rápida','Verifique pneus, freios, luzes e vazamentos',Icons.fact_check,_inspect),
   const SizedBox(height:12),
   Text('Itens que convém conhecer',style:Theme.of(context).textTheme.titleMedium),
   for(final item in (guide['checklist'] as List? ?? []))
    Card(child:ExpansionTile(title:Text(item['title'].toString()),subtitle:Text(item['action'].toString()),
     children:[Padding(padding:const EdgeInsets.all(12),child:Text(item['note'].toString()))])),
   const SizedBox(height:25),
  ]);
 }
 Future<void> _ask()async{
  if(question.text.trim().length<3){_message('Escreva uma pergunta.');return;}
  setState(()=>busy=true);
  try{final response=await repo.answer(bike!.id,question.text.trim());if(mounted)setState(()=>lastAnswer=response);}
  catch(e){_message('Falha na consulta: $e');}
  finally{if(mounted)setState(()=>busy=false);}
 }
 Widget _assistant()=>ListView(padding:const EdgeInsets.all(16),children:[
  const SizedBox(height:10),
  Text('Assistente de manutenção',style:Theme.of(context).textTheme.headlineSmall),
  const SizedBox(height:8),
  const Card(child:Padding(padding:EdgeInsets.all(14),
   child:Text('Respostas por regras locais e histórico registrado. Não é uma IA generativa nem um diagnóstico mecânico.'))),
  const SizedBox(height:14),
  TextField(controller:question,maxLines:3,decoration:const InputDecoration(
   labelText:'Sua dúvida',hintText:'Ex.: O que devo verificar com 25 mil km?',border:OutlineInputBorder())),
  const SizedBox(height:10),
  FilledButton.icon(onPressed:_ask,icon:const Icon(Icons.send),label:const Text('Consultar')),
  if(lastAnswer!=null)Card(child:Padding(padding:const EdgeInsets.all(16),child:
   Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    SelectableText(lastAnswer!['answer']?.toString()??''),const SizedBox(height:12),
    Text(lastAnswer!['safety']?.toString()??'',style:TextStyle(color:Theme.of(context).colorScheme.error)),
    TextButton.icon(onPressed:()=>Clipboard.setData(ClipboardData(text:lastAnswer!['answer']?.toString()??'')),
      icon:const Icon(Icons.copy),label:const Text('Copiar explicação')),
   ]))),
  const SizedBox(height:20),
 ]);
 Future<void> _exportPdf()async{
  final b=bike!;
  final pdf=pw.Document();
  final maint=widget.garage.maintenance.where((r)=>r.motorcycleId==b.id).toList();
  final fuels=_items('fuels');final quotes=_items('quotes');final inspections=_items('inspections');
  final plans=_items('plans');
  pdf.addPage(pw.MultiPage(pageFormat:PdfPageFormat.a4,build:(ctx)=>[
   pw.Header(level:0,text:'MotoCare - Historico de manutencao'),
   pw.Text('${b.brand} ${b.model} ${b.variant} - ${b.year}'),
   pw.Text('Quilometragem informada: ${b.mileage} km'),
   pw.Text('Gerado em: ${DateTime.now().toIso8601String().split('T').first}'),
   pw.SizedBox(height:14),pw.Text('Manutencoes registradas: ${maint.length}'),
   pw.TableHelper.fromTextArray(headers:['Data','Servico','Km','Custo'],data:[
     for(final r in maint)[r.date.toIso8601String().split('T').first,r.title,
       r.mileage.toString(),moneyBr(r.cost)]]),
   pw.SizedBox(height:12),pw.Text('Abastecimentos: ${fuels.length}'),
   pw.Text('Total em combustivel: ${moneyBr(ProInsights.sumCosts(fuels,'total'))}'),
   pw.Text('Orcamentos cadastrados: ${quotes.length}'),
   pw.Text('Inspecoes cadastradas: ${inspections.length}'),
   pw.Text('Itens do plano: ${plans.length}; com historico desconhecido: '
     '${plans.where((p)=>(p['due'] as Map?)?['state']=='unknown').length}'),
   pw.SizedBox(height:16),
   pw.Text('Informacoes fornecidas pelo proprietario; nao certificam o estado mecanico do veiculo.',
     style:const pw.TextStyle(fontSize:9)),
  ]));
  try{await Printing.layoutPdf(onLayout:(format)async=>pdf.save(),name:'motocare_${b.year}_historico.pdf');}
  catch(e){_message('Não foi possível gerar PDF: $e');}
 }
 Widget _reports()=>ListView(padding:const EdgeInsets.all(16),children:[
  const SizedBox(height:12),
  Text('Relatório digital da moto',style:Theme.of(context).textTheme.headlineSmall),
  const SizedBox(height:8),
  const Text('Somente dados registrados por você. Fotos e placas não são incluídas na versão compartilhável.'),
  const SizedBox(height:16),
  Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(children:[
   ListTile(title:const Text('Manutenções'),trailing:Text('${widget.garage.filteredRecords.length}')),
   ListTile(title:const Text('Abastecimentos'),trailing:Text('${_items('fuels').length}')),
   ListTile(title:const Text('Inspeções'),trailing:Text('${_items('inspections').length}')),
   ListTile(title:const Text('Orçamentos'),trailing:Text('${_items('quotes').length}')),
  ]))),
  const SizedBox(height:12),
  FilledButton.icon(onPressed:_exportPdf,icon:const Icon(Icons.picture_as_pdf),label:const Text('Gerar / imprimir PDF')),
 ]);
}
