'use strict';
const fs=require('node:fs'),os=require('node:os'),path=require('node:path');
const {spawn}=require('node:child_process');const assert=require('node:assert/strict');
(async()=>{
 const tmp=fs.mkdtempSync(path.join(os.tmpdir(),'motocare-pro-'));
 const port=19020+Math.floor(Math.random()*500),base=`http://127.0.0.1:${port}`;
 let child;
 const start=async()=>{
  child=spawn(process.execPath,[path.join(__dirname,'server.js')],{env:{...process.env,PORT:String(port),MOTOCARE_DATA_DIR:tmp},stdio:'ignore'});
  for(let i=0;i<70;i++){try{if((await fetch(base+'/health')).ok)return;}catch{}await new Promise(r=>setTimeout(r,70));}
  throw new Error('API não iniciou');
 };
 const stop=async()=>{child.kill();await new Promise(resolve=>child.once('exit',resolve));};
 const api=async(route,method='GET',data,token)=>{
  const res=await fetch(base+route,{method,headers:{...(token?{Authorization:'Bearer '+token}:{}),...(data?{'Content-Type':'application/json'}:{})},
   body:data?JSON.stringify(data):undefined});
  return {status:res.status,data:res.status===204?null:await res.json()};
 };
 try{
  await start();
  let r=await api('/auth/login','POST',{email:'demo@motocare.app',password:'123456'});
  assert.equal(r.status,200);const token=r.data.token;
  r=await api('/auth/register','POST',{email:'segundo@example.com',name:'Segundo',password:'123456'});
  assert.equal(r.status,201);const other=r.data.token;
  r=await api('/motorcycles','POST',{brand:'Honda',model:'CG 160',variant:'Titan',year:2025,plate:'',mileage:23000,notes:'',
   usage:'mixed',historyStatus:'unknown',avgKmMonth:1500},token);
  assert.equal(r.status,201);const bike=r.data;
  assert.equal(bike.variant,'Titan');
  r=await api('/maintenance-guide?motorcycleId='+bike.id,'GET',null,token);
  assert.equal(r.status,200);assert.ok(r.data.plans.length>=12);
  const official=r.data.plans.find(p=>p.sourceStatus==='official');assert.ok(official,'Fonte Honda oficial');
  assert.equal(official.due.state,'unknown','Histórico não confirmado não pode ser em dia');
  r=await api('/plans?motorcycleId='+bike.id,'GET',null,other);assert.equal(r.status,404); // acesso negado ao recurso de outro usuário
  // Concluir um serviço deve atualizar seu plano e calcular prazo seguinte.
  const performed={motorcycleId:bike.id,category:'Revisão',title:'Revisão registrada',description:'',
    cost:180,mileage:22000,date:'2026-11-01',nextDueKm:null,nextDueDate:null,planId:official.id};
  r=await api('/maintenances','POST',performed,token);assert.equal(r.status,201);const performedId=r.data.id;
  // Serviço retroativo não deve sobrescrever o último registro mais recente do plano.
  const older={motorcycleId:bike.id,category:'Revisão',title:'Revisão anterior',description:'',
    cost:150,mileage:16000,date:'2026-05-01',nextDueKm:null,nextDueDate:null,planId:official.id};
  r=await api('/maintenances','POST',older,token);assert.equal(r.status,201);
  r=await api('/plans?motorcycleId='+bike.id,'GET',null,token);
  const linked=r.data.items.find(x=>x.id===official.id);
  assert.equal(linked.lastKm,22000);
  assert.equal(linked.due.nextKm,28000);
  assert.equal(linked.due.nextDate,'2027-05-01');
  assert.equal(linked.due.state,'ok');
  // Excluir o serviço mais recente deve recompor o plano para o serviço anterior vinculado.
  r=await api('/maintenances/'+performedId,'DELETE',null,token);assert.equal(r.status,204);
  r=await api('/plans?motorcycleId='+bike.id,'GET',null,token);
  const reverted=r.data.items.find(x=>x.id===official.id);
  assert.equal(reverted.lastKm,16000);
  assert.equal(reverted.lastDate,'2026-05-01');
  // Editar um item de checklist padrão ('general') deve preservar sourceStatus e sourceUrl.
  const general=r.data.items.find(x=>x.sourceStatus==='general');assert.ok(general,'Item general');
  r=await api('/plans/'+general.id,'PUT',{motorcycleId:bike.id,title:general.title,category:general.category,
    action:general.action,intervalKm:3000,intervalDays:null,intervalMonths:null,lastKm:22000,lastDate:'2026-11-01',notes:'ok'},token);
  assert.equal(r.status,200);
  assert.equal(r.data.sourceStatus,'general');
  assert.ok(r.data.sourceUrl.startsWith('https://'));
    const record={motorcycleId:bike.id,date:'2026-11-06',mileage:23000,notes:'observação',
   items:[{key:'pneus',status:'ok'},{key:'freios',status:'attention'},{key:'luzes',status:'ok'},
    {key:'fluidos',status:'ok'},{key:'corrente',status:'unknown'},{key:'comandos',status:'ok'},{key:'descanso',status:'ok'}]};
  r=await api('/inspections','POST',record,token);assert.equal(r.status,201);const inspectId=r.data.id;
  r=await api('/inspections/'+inspectId,'GET',null,other);assert.equal(r.status,404);
  const fuel=(mileage,fullTank,liters)=>({motorcycleId:bike.id,date:'2026-11-06',mileage,fullTank,liters,total:100,station:'',notes:''});
  for(const f of [fuel(23000,true,10),fuel(23100,false,5),fuel(23280,true,8)]){
   r=await api('/fuels','POST',f,token);assert.equal(r.status,201);
  }
  r=await api('/quotes','POST',{motorcycleId:bike.id,date:'2026-11-06',shop:'Oficina',title:'revisão',partsCost:90,laborCost:70,warrantyMonths:3,notes:''},token);
  assert.equal(r.status,201);const quoteId=r.data.id;
  r=await api('/quotes/'+quoteId,'PUT',{motorcycleId:bike.id,date:'2026-11-06',shop:'Oficina',title:'revisão',partsCost:90,laborCost:80,warrantyMonths:3,notes:''},token);assert.equal(r.data.laborCost,80);
  r=await api('/parts','POST',{motorcycleId:bike.id,name:'Filtro',code:'TESTE',brand:'',sourceUrl:'',notes:'',confirmed:false},token);assert.equal(r.status,201);
  r=await api('/files','POST',{motorcycleId:bike.id,title:'Teste',date:'2026-11-06',mime:'image/png',base64:Buffer.from('fake image content').toString('base64')},token);
  assert.equal(r.status,201);const fid=r.data.id;
  r=await api('/files/'+fid,'GET',null,token);assert.ok(r.data.base64);
  r=await api('/files/'+fid,'GET',null,other);assert.equal(r.status,404);
  r=await api('/assistant','POST',{motorcycleId:bike.id,question:'Quais revisões preciso fazer em 23 mil km?'},token);
  assert.equal(r.status,200);assert.equal(r.data.engine,'regras_locais');
  // O token deve sobreviver a reinicialização da API para permitir entrada automática.
  await stop();await start();r=await api('/me','GET',null,token);assert.equal(r.status,200);
  r=await api('/motorcycles/'+bike.id,'GET',null,other);assert.equal(r.status,404);
  r=await api('/plans?motorcycleId='+bike.id,'GET',null,token);assert.equal(r.status,200);assert.ok(r.data.items.length>=12);
  // Verificar links oficiais para outras marcas brasileiras (case-insensitive) e modelo manual.
  r=await api('/motorcycles','POST',{brand:'royal enfield',model:'Meteor 350',year:2025,plate:'',mileage:1200,notes:''},token);
  assert.equal(r.status,201);const reBike=r.data;
  r=await api('/maintenance-guide?motorcycleId='+reBike.id,'GET',null,token);
  assert.equal(r.status,200);
  assert.ok(r.data.officialManualUrl.includes('royalenfield.com'));
  r=await api('/motorcycles/'+reBike.id,'PUT',{...reBike,mileage:1950},token);assert.equal(r.status,200);
  r=await api('/mileage-history?motorcycleId='+reBike.id,'GET',null,token);
  assert.equal(r.status,200);assert.equal(r.data.items.length,2);assert.equal(r.data.items[1].mileage,1950);
  r=await api('/mileage-history?motorcycleId='+reBike.id,'GET',null,other);assert.equal(r.status,404);
  r=await api('/motorcycles','POST',{brand:'Marca Custom',model:'Modelo Especial',year:2021,plate:'',mileage:5000,notes:''},token);
  assert.equal(r.status,201);const customMoto=r.data;
  r=await api('/maintenance-guide?motorcycleId='+customMoto.id,'GET',null,token);
  assert.equal(r.status,200);assert.equal(r.data.officialManualUrl,'');
  r=await api('/auth/logout','POST',null,token);assert.equal(r.status,204);
  r=await api('/me','GET',null,token);assert.equal(r.status,401);
  console.log('PASSOU PRO: modelo/versão, histórico desconhecido, planos, 7 verificações, combustíveis, orçamentos, peças, imagens, assistente por regras, persistência de token e isolamento.');
 }finally{if(child&&!child.killed)await stop();fs.rmSync(tmp,{recursive:true,force:true});}
})().catch(e=>{console.error(e);process.exitCode=1;});
