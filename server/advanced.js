'use strict';
// Módulos adicionais. Dados sempre vinculados ao usuário autenticado e à própria moto.
const guides = [
  {key:'oleo', category:'Motor', title:'Óleo do motor', action:'Trocar/inspecionar conforme o manual', note:'Confirme especificação, nível, prazo por km e tempo. Rodagem intensa pode mudar a frequência.'},
  {key:'filtro_ar',category:'Admissão', title:'Filtro de ar', action:'Inspecionar ou substituir',note:'Consulte as instruções do modelo, especialmente em ambiente com poeira.'},
  {key:'freios',category:'Freios',title:'Pastilhas, lonas, discos e fluido',action:'Inspecionar',note:'O desgaste depende do uso. Não atribuir troca automática a uma quilometragem.'},
  {key:'pneus',category:'Pneus',title:'Pneus e calibragem',action:'Inspecionar',note:'Verifique pressão a frio, profundidade do sulco, danos e idade.'},
  {key:'corrente',category:'Transmissão',title:'Corrente, coroa e pinhão',action:'Inspecionar, limpar, lubrificar e ajustar quando aplicável',note:'Folga e procedimento variam conforme a moto.'},
  {key:'velas',category:'Ignição',title:'Velas de ignição',action:'Inspecionar/substituir conforme manual',note:'Tipos e intervalos variam por modelo/ano.'},
  {key:'bateria',category:'Elétrica',title:'Bateria e sistema de carga',action:'Inspecionar',note:'Verifique partida, conexões e sinais de falha.'},
  {key:'suspensao',category:'Suspensão',title:'Suspensão e retentores',action:'Inspecionar',note:'Verifique vazamentos, folgas e comportamento anormal.'},
  {key:'liquido_arrefecimento',category:'Arrefecimento',title:'Líquido de arrefecimento (se aplicável)',action:'Inspecionar',note:'Aplicável apenas às versões que possuem arrefecimento líquido.'},
  {key:'valvulas',category:'Motor',title:'Folga de válvulas',action:'Inspecionar conforme manual',note:'Requer serviço técnico; não use um intervalo genérico.'},
  {key:'luzes',category:'Elétrica',title:'Iluminação e comandos',action:'Inspecionar',note:'Confira farol, lanterna, luz de freio, setas e buzina.'},
  {key:'combustivel',category:'Alimentação',title:'Linha e sistema de combustível',action:'Inspecionar',note:'Em caso de vazamento, não pilote até resolver.'},
];
const checkItems = [
  {key:'pneus',label:'Pneus: pressão, desgaste e danos'},
  {key:'freios',label:'Freios: acionamento e condição'},
  {key:'luzes',label:'Farol, lanterna, setas e buzina'},
  {key:'fluidos',label:'Níveis de fluidos e sinais de vazamento'},
  {key:'corrente',label:'Corrente/transmissão, quando aplicável'},
  {key:'comandos',label:'Acelerador, embreagem e comandos'},
  {key:'descanso',label:'Descanso lateral e fixações aparentes'},
];
const officialLinks = {
  Honda: 'https://www.honda.com.br/pos-venda/motos/manuais',
  Yamaha: 'https://www.yamaha-motor.com.br/',
  Mottu: 'https://www.mottu.com.br/',
  Shineray: 'https://www.shineray.com.br/',
  Bajaj: 'https://bajaj.com.br/',
  'Royal Enfield': 'https://www.royalenfield.com/br/pt/support/owners-manual/',
  Suzuki: 'https://suzukimotos.com.br/',
  Haojue: 'https://haojuemotos.com.br/manual',
  'BMW Motorrad': 'https://www.bmw-motorrad.com.br/pt/service/manuals.html',
  BMW: 'https://www.bmw-motorrad.com.br/pt/service/manuals.html',
  Triumph: 'https://www.triumphmotorcycles.com.br/for-the-ride/owners',
  Kawasaki: 'https://www.kawasakibrasil.com/pt_br/service/ownercenter.html',
  Dafra: 'https://www.daframotos.com.br/',
  Ducati: 'https://www.ducati.com/br/pt/servicos/manuais',
  'Harley-Davidson': 'https://www.harley-davidson.com/br/pt/content/owners/maintenance.html',
  KTM: 'https://www.ktm.com/pt-br/manuals.html',
  Zontes: 'https://zontesmotos.com.br/',
  CFMoto: 'https://www.cfmoto.com.br/',
  Avelloz: 'https://avelloz.com.br/',
};
const officialLinksByKey = Object.fromEntries(
  Object.entries(officialLinks).map(([k, v]) => [k.toLowerCase(), v]),
);
function getOfficialLink(brand) {
  return officialLinksByKey[String(brand ?? '').trim().toLowerCase()] || '';
}
const recallLink='https://www.gov.br/pt-br/servicos/realizar-consulta-sobre-recall-de-veiculos';
function initialize(db) { for (const key of ['plans','inspections','fuels','quotes','parts','files','mileageHistory','sessionTokens']) db[key] ||= []; }
function ownerBike(db,user,bikeId){return db.motorcycles.find(b=>b.id===bikeId && b.userId===user.id);}
function dateValid(s) {return typeof s==='string' && /^\d{4}-\d{2}-\d{2}$/.test(s) && !Number.isNaN(Date.parse(s+'T00:00:00Z'));}
function text(s,max=250){return String(s??'').trim().slice(0,max);}
function money(v){const n=Number(v);return Number.isFinite(n)&&n>=0?Math.round(n*100)/100:null;}
function maybeInt(v){if(v===null||v===undefined||v==='')return null;const n=Number(v);return Number.isSafeInteger(n)&&n>=0?n:NaN;}
function checkValid(data,type,db,user){
  const bikeId=text(data.motorcycleId,100);
  if(!ownerBike(db,user,bikeId)) return {error:'Motocicleta não encontrada.'};
  const b={motorcycleId:bikeId};
  if(type==='plans') {
    b.title=text(data.title,100);b.category=text(data.category,60);b.action=text(data.action,140);
    b.intervalKm=maybeInt(data.intervalKm);b.intervalDays=maybeInt(data.intervalDays);
    b.intervalMonths=maybeInt(data.intervalMonths);
    b.lastKm=maybeInt(data.lastKm);b.lastDate=data.lastDate?text(data.lastDate,10):null;
    b.sourceUrl=text(data.sourceUrl,500);b.sourceLabel=text(data.sourceLabel,120);
    b.sourceStatus='user'; b.notes=text(data.notes,1000);
    if(!b.title||!b.action||[b.intervalKm,b.intervalDays,b.intervalMonths,b.lastKm].some(Number.isNaN)||b.intervalKm===0||b.intervalDays===0||b.intervalMonths===0||(b.lastDate&&!dateValid(b.lastDate))) return {error:'Preencha título, ação e prazos válidos.'};
  } else if(type==='inspections') {
    b.date=text(data.date,10);b.mileage=maybeInt(data.mileage);b.notes=text(data.notes,1200);
    if(!Array.isArray(data.items)) return {error:'Itens inválidos.'};
    b.items=data.items.filter(x=>checkItems.some(v=>v.key===x.key)).map(x=>({key:x.key,status:['ok','attention','unknown'].includes(x.status)?x.status:'unknown'}));
    if(!dateValid(b.date)||b.mileage===null||Number.isNaN(b.mileage)||b.items.length!==checkItems.length) return {error:'Preencha a inspeção completa.'};
  } else if(type==='fuels') {
    b.date=text(data.date,10);b.mileage=maybeInt(data.mileage);b.liters=Number(data.liters);b.total=money(data.total);
    b.fullTank=data.fullTank===true;b.station=text(data.station,150);b.notes=text(data.notes,500);
    if(!dateValid(b.date)||b.mileage===null||Number.isNaN(b.mileage)||!(b.liters>0)||!(b.liters<=150)||b.total===null) return {error:'Abastecimento inválido.'};
  } else if(type==='quotes') {
    b.date=text(data.date,10);b.shop=text(data.shop,150);b.title=text(data.title,150);
    b.partsCost=money(data.partsCost);b.laborCost=money(data.laborCost);b.warrantyMonths=maybeInt(data.warrantyMonths);
    b.notes=text(data.notes,800);b.status=['proposed','accepted','rejected'].includes(data.status)?data.status:'proposed';
    if(!dateValid(b.date)||!b.shop||!b.title||b.partsCost===null||b.laborCost===null||Number.isNaN(b.warrantyMonths)) return {error:'Orçamento inválido.'};
  } else if(type==='parts') {
    b.name=text(data.name,120);b.code=text(data.code,100);b.brand=text(data.brand,100);b.sourceUrl=text(data.sourceUrl,500);b.notes=text(data.notes,800);
    b.confirmed=data.confirmed===true;
    if(!b.name)return {error:'Informe a peça.'};
  } else if(type==='files') {
    b.kind=['invoice','odometer','service','other'].includes(data.kind)?data.kind:'other';b.title=text(data.title,120);
    b.date=text(data.date,10);b.mime=text(data.mime,50);b.base64=text(data.base64,780000);
    if(!b.title||!dateValid(b.date)||!['image/jpeg','image/png','image/webp'].includes(b.mime)||!/^[-A-Za-z0-9+/=]+$/.test(b.base64)||b.base64.length<10||b.base64.length>750000) return {error:'Imagem inválida. Envie JPG, PNG ou WebP com até aproximadamente 550 KB.'};
  }
  return {value:b};
}
function initialPlans(bike,userId,makeId){
  const result=guides.map(g=>({id:makeId('plan'),userId,motorcycleId:bike.id,category:g.category,title:g.title,action:g.action,
    intervalKm:null,intervalDays:null,intervalMonths:null,lastKm:null,lastDate:null,sourceStatus:'general',sourceLabel:'Checklist informativo - verificar manual',sourceUrl:getOfficialLink(bike.brand),notes:g.note,templateKey:g.key}));
  // A referência oficial da CG 160 2025 cobre revisão; exige confirmação de versão, compra e última revisão.
  if(bike.brand.toLowerCase()==='honda'&&bike.model.toLowerCase()==='cg 160'&&bike.year===2025) result.unshift({id:makeId('plan'),userId,motorcycleId:bike.id,
    category:'Revisão',title:'Revisão programada CG 160 2025',action:'Consultar plano da versão exata',intervalKm:6000,intervalDays:null,intervalMonths:6,
    lastKm:null,lastDate:null,sourceStatus:'official',sourceLabel:'Honda - comunicado CG 160 2025 (após a 1ª revisão)',
    sourceUrl:'https://saladeimprensa.honda.com.br/releases/honda-cg-160-2025-nova-geracao-da-motocicleta-preferida-dos-brasileiros-traz-importantes',notes:'A primeira revisão é aos 1.000 km ou seis meses; revisões seguintes a cada 6.000 km ou seis meses, conforme comunicado Honda. Confirme manual e versão. Não é considerado em dia sem histórico.'});
  return result;
}
function addCalendarMonths(dateOnly,months){
  const [year,month,day]=dateOnly.split('-').map(Number);
  const total=year*12+(month-1)+months;
  const newYear=Math.floor(total/12),newMonth=total%12;
  const limit=new Date(Date.UTC(newYear,newMonth+1,0)).getUTCDate();
  return `${newYear.toString().padStart(4,'0')}-${(newMonth+1).toString().padStart(2,'0')}-${Math.min(day,limit).toString().padStart(2,'0')}`;
}
function planStatus(plan,bike,now=new Date()){
  const kmInterval=plan.intervalKm??null,dayInterval=plan.intervalDays??null,monthInterval=plan.intervalMonths??null;
  const hasDateInterval=dayInterval!==null||monthInterval!==null;
  if((kmInterval===null&&!hasDateInterval)||(kmInterval!==null&&plan.lastKm==null)||
      (hasDateInterval&&!plan.lastDate))return {state:'unknown',nextKm:null,nextDate:null};
  const nextKm=kmInterval!==null?kmInterval+plan.lastKm:null;
  const dates=[];
  if(dayInterval!==null)dates.push(new Date(Date.parse(plan.lastDate+'T12:00:00Z')+dayInterval*86400000).toISOString().slice(0,10));
  if(monthInterval!==null)dates.push(addCalendarMonths(plan.lastDate,monthInterval));
  dates.sort();
  const nextDay=dates.length?dates[0]:null;
  const curr=`${now.getFullYear()}-${String(now.getMonth()+1).padStart(2,'0')}-${String(now.getDate()).padStart(2,'0')}`;
  const remainingDays=nextDay?(Date.parse(nextDay+'T00:00:00Z')-Date.parse(curr+'T00:00:00Z'))/86400000:null;
  const overdue=(nextKm!==null&&bike.mileage>=nextKm)||(nextDay!==null&&nextDay<=curr);
  const upcoming=(nextKm!==null&&nextKm-bike.mileage<=(bike.alertKm??500))||
    (remainingDays!==null&&remainingDays<=(bike.alertDays??15));
  return {state:overdue?'overdue':upcoming?'upcoming':'ok',nextKm,nextDate:nextDay};
}
const mapResource={'plans':'plans','inspections':'inspections','fuels':'fuels','quotes':'quotes','parts':'parts','files':'files'};
async function handle(ctx){
  const {req,res,route,url,user,db,send,error,body,persist,id}=ctx;
  initialize(db);
  if(route==='/maintenance-guide'&&req.method==='GET'){
    const bike=ownerBike(db,user,url.searchParams.get('motorcycleId'));
    if(!bike)return error(res,404,'not_found','Moto não encontrada');
    const plans=db.plans.filter(x=>x.motorcycleId===bike.id&&x.userId===user.id);
    return send(res,200,{checklist:guides,inspectionItems:checkItems,officialManualUrl:getOfficialLink(bike.brand),recallUrl:recallLink,
      sourceNote:'Itens gerais não possuem prazo universal; só intervalos confirmados pelo modelo/ano podem ser sugeridos.',
      plans:plans.map(p=>({...p,due:planStatus(p,bike)}))});
  }
  if(route==='/mileage-history'&&req.method==='GET'){
    const bike=ownerBike(db,user,url.searchParams.get('motorcycleId'));
    if(!bike)return error(res,404,'not_found','Moto não encontrada');
    const items=db.mileageHistory
      .filter(x=>x.motorcycleId===bike.id&&x.userId===user.id)
      .sort((a,b)=>a.date.localeCompare(b.date)||(a.mileage-b.mileage));
    return send(res,200,{items});
  }
  if(route==='/assistant'&&req.method==='POST'){
    const p=await body(req);const bike=ownerBike(db,user,p.motorcycleId);
    if(!bike)return error(res,404,'not_found','Moto não encontrada');
    const question=text(p.question,350),q=question.toLowerCase();
    if(question.length<3)return error(res,422,'validation','Escreva sua dúvida.');
    const related=guides.filter(g=>[g.title,g.key,g.category,g.note].some(s=>q.includes(s.toLowerCase().split(' ')[0])));
    const plan=db.plans.filter(x=>x.motorcycleId===bike.id&&x.userId===user.id).map(x=>({...x,due:planStatus(x,bike)}));
    const overdue=plan.filter(x=>x.due.state==='overdue').length,unknown=plan.filter(x=>x.due.state==='unknown').length;
    const important=/freio|pneu|vazamento|direção|combustível|cair|trava|fumaça|barulho|estalo/.test(q);
    const response=/quanto|quando|pr[oó]xima|revis[aã]o|quil[oô]metro|km/.test(q)
      ?`Para sua ${bike.brand} ${bike.model} (${bike.year}), odômetro ${bike.mileage} km: ${overdue} prazos vencidos e ${unknown} itens sem histórico/intervalo confirmado. Abra Plano de manutenção para conferir cada serviço. Não assumimos que um serviço está em dia sem confirmação.`
      :related.length?`${related.slice(0,3).map(x=>x.title+': '+x.note).join(' ')} Os prazos e especificações dependem do manual da versão exata.`
      :'Posso ajudar a localizar inspeções, revisões, peças, combustível, orçamento e histórico no MotoCare. Os intervalos devem ser confirmados no manual da versão exata da sua moto.';
    return send(res,200,{answer:response,engine:'regras_locais',sourceUrl:getOfficialLink(bike.brand),
      safety:important?'Sintomas nos freios, direção, pneus ou vazamentos podem comprometer a segurança. Evite pilotar e procure avaliação técnica quando houver suspeita de falha.':'Esta orientação é informativa, não é diagnóstico mecânico nem substitui o manual.'});
  }
  const match=route.match(/^\/(plans|inspections|fuels|quotes|parts|files)(?:\/([^/]+))?$/);
  if(!match)return false;
  const collection=mapResource[match[1]],recordId=match[2];
  if(req.method==='GET'&&!recordId){
    const bikeId=url.searchParams.get('motorcycleId');
    if(bikeId&&!ownerBike(db,user,bikeId))return error(res,404,'not_found','Moto não encontrada');
    const items=db[collection].filter(x=>x.userId===user.id&&(!bikeId||x.motorcycleId===bikeId)).map(x=>{
      const clean={...x};if(collection==='files')delete clean.base64;
      if(collection==='plans'){const bike=ownerBike(db,user,x.motorcycleId);clean.due=planStatus(x,bike);}
      return clean;
    });
    return send(res,200,{items});
  }
  if(req.method==='GET'&&recordId){
    const item=db[collection].find(x=>x.id===recordId&&x.userId===user.id);
    return item?send(res,200,item):error(res,404,'not_found','Registro não encontrado');
  }
  if(req.method==='POST'&&!recordId){
    const value=checkValid(await body(req),collection,db,user);
    if(value.error)return error(res,422,'validation',value.error);
    const item={id:id(collection.slice(0,3)),userId:user.id,...value.value};db[collection].push(item);persist(db);
    const clean={...item};if(collection==='files')delete clean.base64;
    return send(res,201,clean);
  }
  if(recordId&&(req.method==='PUT'||req.method==='DELETE')){
    const index=db[collection].findIndex(x=>x.id===recordId&&x.userId===user.id);
    if(index===-1)return error(res,404,'not_found','Registro não encontrado');
    if(req.method==='DELETE'){db[collection].splice(index,1);persist(db);return send(res,204);}
    const value=checkValid(await body(req),collection,db,user);
    if(value.error)return error(res,422,'validation',value.error);
    // Preservar fonte oficial ou checklist padrão dos planos existentes.
    if(collection==='plans'&&(db.plans[index].sourceStatus==='official'||db.plans[index].sourceStatus==='general')){
      value.value.sourceStatus=db.plans[index].sourceStatus;value.value.sourceLabel=db.plans[index].sourceLabel;
      value.value.sourceUrl=db.plans[index].sourceUrl;
    }
    Object.assign(db[collection][index],value.value);persist(db);
    const updated={...db[collection][index]};if(collection==='files')delete updated.base64;
    return send(res,200,updated);
  }
  return false;
}
module.exports={handle,initialize,initialPlans,planStatus,officialLinks,checkItems};
