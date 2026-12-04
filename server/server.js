'use strict';
// API local para demonstração acadêmica. Sem bibliotecas externas de Node.
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');
const POPULAR_MODELS = require('./popular_models.json');
const advanced = require('./advanced');

const PORT = Number(process.env.PORT || 8080);
const DATA_DIR = process.env.MOTOCARE_DATA_DIR || path.join(__dirname, 'data');
const DATA_FILE = path.join(DATA_DIR, 'db.json');
const id = (prefix) => `${prefix}_${crypto.randomUUID()}`;
const hashPassword = (password, salt = crypto.randomBytes(16).toString('hex')) =>
  `${salt}:${crypto.pbkdf2Sync(password, salt, 120000, 32, 'sha256').toString('hex')}`;
const verifyPassword = (password, value) => {
  const [salt, saved] = String(value || '').split(':');
  if (!salt || !saved) return false;
  const calc = hashPassword(password, salt).split(':')[1];
  return crypto.timingSafeEqual(Buffer.from(calc, 'hex'), Buffer.from(saved, 'hex'));
};
const today = (d = new Date()) =>
  `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;

function seedDb() {
  return {
    // Conta de testes sem nenhuma moto ou manutenção inventada.
    users: [{id: 'usr_demo', name: 'Piloto Demo', email: 'demo@motocare.app', passwordHash: hashPassword('123456')}],
    motorcycles: [],
    maintenance: []
  };
}

function load() {
  if (!fs.existsSync(DATA_FILE)) { const db=seedDb(); persist(db); return db; }
  return JSON.parse(fs.readFileSync(DATA_FILE,'utf8'));
}
function persist(value) {
  fs.mkdirSync(DATA_DIR, {recursive:true});
  const tmp = DATA_FILE + '.tmp';
  fs.writeFileSync(tmp, JSON.stringify(value, null, 2));
  fs.renameSync(tmp, DATA_FILE);
}
let db = load();
advanced.initialize(db);
function send(res, status, data = undefined) {
  const headers = {'Access-Control-Allow-Origin':'*','Access-Control-Allow-Headers':'Content-Type, Authorization',
    'Access-Control-Allow-Methods':'GET, POST, PUT, DELETE, OPTIONS', 'Cache-Control':'no-store'};
  if (data === undefined) { res.writeHead(status, headers); res.end(); return; }
  res.writeHead(status, {...headers,'Content-Type':'application/json; charset=utf-8'});
  res.end(JSON.stringify(data));
}
function error(res, status, code, message, fields) {
  send(res,status,{error:{code,message,...(fields?{fields}:{})}});
}
async function body(req) {
  const chunks=[]; let n=0;
  for await (const chunk of req) { n+=chunk.length; if(n>1024*1024) {const e=new Error('Requisição muito grande');e.status=413;throw e;} chunks.push(chunk); }
  if(!chunks.length) return {};
  try {
    const obj=JSON.parse(Buffer.concat(chunks).toString('utf8'));
    if(!obj || Array.isArray(obj) || typeof obj!=='object') throw new Error();
    return obj;
  } catch {const e=new Error('JSON inválido');e.status=400;throw e;}
}
function safeUser(u){return {id:u.id,name:u.name,email:u.email};}
function tokenFor(u) {
  const now=Date.now();
  const token=crypto.randomBytes(32).toString('hex');
  const digest=crypto.createHash('sha256').update(token).digest('hex');
  db.sessionTokens=db.sessionTokens.filter(s=>s.expiresAt>now);
  db.sessionTokens.push({digest,userId:u.id,expiresAt:now+30*86400000});
  persist(db);return token;
}
function auth(req,res) {
  const token = String(req.headers.authorization||'').match(/^Bearer (.+)$/i)?.[1];
  const digest=token?crypto.createHash('sha256').update(token).digest('hex'):'';
  const saved=db.sessionTokens.find(s=>s.digest===digest&&s.expiresAt>Date.now());
  const user = db.users.find(u=>u.id===saved?.userId);
  if (!user) {error(res,401,'unauthorized','Sessão inválida ou expirada. Faça login novamente.');return null;}
  return user;
}
function validBike(data, existing) {
  const fields={};
  const v={
    brand: String(data.brand??'').trim(), model:String(data.model??'').trim(),
    year:Number(data.year), plate:String(data.plate??'').trim().toUpperCase(),
    mileage:Number(data.mileage), notes:String(data.notes??'').trim(),
    variant:String(data.variant??existing?.variant??'').trim().slice(0,80),
    usage:['urban','intense','mixed','occasional'].includes(data.usage)?data.usage:(existing?.usage||'urban'),
    historyStatus:['complete','partial','unknown'].includes(data.historyStatus)?data.historyStatus:(existing?.historyStatus||'unknown'),
    avgKmMonth:data.avgKmMonth===undefined?Number(existing?.avgKmMonth||0):Number(data.avgKmMonth),
    alertKm:data.alertKm===undefined?Number(existing?.alertKm??500):Number(data.alertKm),
    alertDays:data.alertDays===undefined?Number(existing?.alertDays??15):Number(data.alertDays),
    acquiredAt:data.acquiredAt===undefined?(existing?.acquiredAt||null):(data.acquiredAt||null)
  };
  if(!v.brand) fields.brand='Informe a marca';
  if(!v.model) fields.model='Informe o modelo';
  // Cadastros novos devem usar somente o catálogo das 10 mais vendidas.
  // Modelos antigos já salvos continuam editáveis sem troca obrigatória.
  const listed = POPULAR_MODELS.some(b => b.brand.toLowerCase() === v.brand.toLowerCase()
    && b.model.toLowerCase() === v.model.toLowerCase());
  const unchangedLegacy = !!existing && existing.brand.toLowerCase() === v.brand.toLowerCase()
    && existing.model.toLowerCase() === v.model.toLowerCase();
  if (v.brand && v.model && !listed && !unchangedLegacy) {
    fields.model = 'Escolha um dos 10 modelos mais vendidos';
  }
  if(!Number.isInteger(v.year)||v.year<1900||v.year>new Date().getFullYear()+1) fields.year='Ano inválido';
  if(!Number.isInteger(v.mileage)||v.mileage<0) fields.mileage='Quilometragem inválida';
  if(!Number.isInteger(v.avgKmMonth)||v.avgKmMonth<0||v.avgKmMonth>20000) fields.avgKmMonth='Rodagem mensal inválida';
  if(!Number.isInteger(v.alertKm)||v.alertKm<0||v.alertKm>10000)fields.alertKm='Antecedência por km inválida';
  if(!Number.isInteger(v.alertDays)||v.alertDays<0||v.alertDays>365)fields.alertDays='Antecedência por dias inválida';
  if(v.acquiredAt && !/^\d{4}-\d{2}-\d{2}$/.test(v.acquiredAt))fields.acquiredAt='Data inválida';
  if(Object.keys(fields).length) return {fields};
  return {value:{...existing,...v}};
}
const categories=['Óleo e filtros','Transmissão','Pneus','Freios','Elétrica','Revisão','Outros'];
function validMaintenance(data,existing,user) {
  const fields={};
  const v={
    motorcycleId:String(data.motorcycleId??''), category:String(data.category??'').trim(),
    title:String(data.title??'').trim(),description:String(data.description??'').trim(),
    cost:Number(data.cost),mileage:Number(data.mileage),date:String(data.date??''),
    nextDueKm:data.nextDueKm===null || data.nextDueKm===undefined || data.nextDueKm===''?null:Number(data.nextDueKm),
    nextDueDate:data.nextDueDate===null || data.nextDueDate===undefined || data.nextDueDate===''?null:String(data.nextDueDate),
    planId:data.planId===null || data.planId===undefined || data.planId===''?null:String(data.planId)
  };
  const bike = db.motorcycles.find(b=>b.id===v.motorcycleId && b.userId===user.id);
  if (!bike) fields.motorcycleId='Moto não encontrada';
  if(v.planId && !db.plans.some(p=>p.id===v.planId&&p.motorcycleId===v.motorcycleId&&p.userId===user.id))fields.planId='Item do plano inválido';
  if (!categories.includes(v.category)) fields.category='Categoria inválida';
  if (!v.title) fields.title='Informe o serviço';
  if (!Number.isFinite(v.cost)||v.cost<0) fields.cost='Valor inválido';
  if (!Number.isInteger(v.mileage)||v.mileage<0) fields.mileage='Quilometragem inválida';
  if (!/^\d{4}-\d{2}-\d{2}$/.test(v.date)||Number.isNaN(Date.parse(v.date+'T00:00:00Z'))) fields.date='Data inválida';
  if (v.nextDueKm!==null && (!Number.isInteger(v.nextDueKm)||v.nextDueKm<0)) fields.nextDueKm='Próxima quilometragem inválida';
  if (v.nextDueDate!==null && (!/^\d{4}-\d{2}-\d{2}$/.test(v.nextDueDate)||Number.isNaN(Date.parse(v.nextDueDate+'T00:00:00Z')))) fields.nextDueDate='Próxima data inválida';
  if(Object.keys(fields).length) return {fields};
  return {value:{...existing,...v,cost:Math.round(v.cost*100)/100}};
}
function latestLinkedMaintenance(planId,motorcycleId,userId){
  const list=db.maintenance.filter(m=>m.planId===planId&&m.motorcycleId===motorcycleId&&m.userId===userId);
  if(!list.length)return null;
  list.sort((a,b)=>b.date.localeCompare(a.date)||(b.mileage-a.mileage)||b.id.localeCompare(a.id));
  return list[0];
}
function isNewerOrEqual(date,mileage,plan){
  if(!plan.lastDate)return true;
  if(date>plan.lastDate)return true;
  if(date===plan.lastDate&&(plan.lastKm==null||mileage>=plan.lastKm))return true;
  return false;
}
function syncPlanAfterService(rec,userId,prev){
  if(prev?.planId && prev.planId!==rec.planId){
    const oldPlan=db.plans.find(p=>p.id===prev.planId&&p.userId===userId&&p.motorcycleId===prev.motorcycleId);
    if(oldPlan && oldPlan.lastDate===prev.date && oldPlan.lastKm===prev.mileage){
      const fallback=latestLinkedMaintenance(prev.planId,prev.motorcycleId,userId);
      oldPlan.lastDate=fallback?fallback.date:null;
      oldPlan.lastKm=fallback?fallback.mileage:null;
    }
  }
  if(!rec.planId)return;
  const plan=db.plans.find(p=>p.id===rec.planId&&p.userId===userId&&p.motorcycleId===rec.motorcycleId);
  if(!plan)return;
  const latest=latestLinkedMaintenance(rec.planId,rec.motorcycleId,userId)||rec;
  const editedCurrent=!!prev&&prev.planId===rec.planId&&plan.lastDate===prev.date&&plan.lastKm===prev.mileage;
  if(editedCurrent||isNewerOrEqual(latest.date,latest.mileage,plan)){
    plan.lastKm=latest.mileage;plan.lastDate=latest.date;
  }
}
function resyncPlanAfterDelete(removed,userId){
  if(!removed.planId)return;
  const plan=db.plans.find(p=>p.id===removed.planId&&p.userId===userId&&p.motorcycleId===removed.motorcycleId);
  if(!plan)return;
  if(plan.lastDate===removed.date && plan.lastKm===removed.mileage){
    const fallback=latestLinkedMaintenance(removed.planId,removed.motorcycleId,userId);
    plan.lastDate=fallback?fallback.date:null;
    plan.lastKm=fallback?fallback.mileage:null;
  }
}
function dueInfo(rec,bike) {
  const alertKm=bike.alertKm??500;
  const alertDays=bike.alertDays??15;
  const overdueKm=rec.nextDueKm!==null && bike.mileage>=rec.nextDueKm;
  const overdueDate=rec.nextDueDate!==null && rec.nextDueDate <= today();
  const nearKm=rec.nextDueKm!==null && rec.nextDueKm-bike.mileage<=alertKm;
  const nearDate=rec.nextDueDate!==null && (Date.parse(rec.nextDueDate+'T00:00:00Z')-Date.parse(today()+'T00:00:00Z'))/(86400000)<=alertDays;
  return {overdue:overdueKm||overdueDate, near:overdueKm||overdueDate||nearKm||nearDate};
}

const server = http.createServer(async (req,res)=>{
  if (req.method==='OPTIONS') return send(res,204);
  const url=new URL(req.url,'http://localhost');
  const route=url.pathname;
  try {
    if(route==='/health' && req.method==='GET') return send(res,200,{status:'ok',app:'MotoCare',version:'3.0.0'});
    if(route==='/motorcycle-models' && req.method==='GET') return send(res,200,{items:POPULAR_MODELS,period:'2026-10'});
    if(route==='/auth/register' && req.method==='POST') {
      const p=await body(req);const name=String(p.name||'').trim(),email=String(p.email||'').trim().toLowerCase(),password=String(p.password||'');
      const fields={};if(name.length<2)fields.name='Informe pelo menos 2 caracteres';if(!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email))fields.email='E-mail inválido';if(password.length<6)fields.password='Use pelo menos 6 caracteres';
      if(Object.keys(fields).length)return error(res,422,'validation','Cadastro inválido',fields);
      if(db.users.some(u=>u.email===email))return error(res,409,'email_exists','Este e-mail já está cadastrado');
      const u={id:id('usr'),name,email,passwordHash:hashPassword(password)};db.users.push(u);persist(db);
      return send(res,201,{token:tokenFor(u),user:safeUser(u)});
    }
    if(route==='/auth/login' && req.method==='POST') {
      const p=await body(req);const u=db.users.find(u=>u.email===String(p.email||'').trim().toLowerCase());
      if(!u||!verifyPassword(String(p.password||''),u.passwordHash))return error(res,401,'invalid_credentials','E-mail ou senha incorretos');
      return send(res,200,{token:tokenFor(u),user:safeUser(u)});
    }
    const user=auth(req,res);if(!user)return;
    if(route==='/auth/logout' && req.method==='POST') {const t=String(req.headers.authorization||'').replace(/^Bearer /i,'');
      const digest=crypto.createHash('sha256').update(t).digest('hex');
      db.sessionTokens=db.sessionTokens.filter(s=>s.digest!==digest);persist(db);return send(res,204);}
    if(route==='/me' && req.method==='GET')return send(res,200,safeUser(user));
    if(route==='/motorcycles' && req.method==='GET'){for(const bike of db.motorcycles.filter(b=>b.userId===user.id)){if(!db.plans.some(p=>p.motorcycleId===bike.id)){db.plans.push(...advanced.initialPlans(bike,user.id,id));persist(db);}}return send(res,200,{items:db.motorcycles.filter(b=>b.userId===user.id)});}
    if(route==='/motorcycles' && req.method==='POST') {
      const v=validBike(await body(req));if(v.fields)return error(res,422,'validation','Dados da moto inválidos',v.fields);
      const bike={id:id('moto'),userId:user.id,...v.value};db.motorcycles.push(bike);db.plans.push(...advanced.initialPlans(bike,user.id,id));db.mileageHistory.push({id:id('km'),userId:user.id,motorcycleId:bike.id,mileage:bike.mileage,date:today()});persist(db);return send(res,201,bike);
    }
    const bikeId=route.match(/^\/motorcycles\/([^/]+)$/)?.[1];
    if(bikeId) {
      const bike=db.motorcycles.find(b=>b.id===bikeId && b.userId===user.id);
      if(!bike)return error(res,404,'not_found','Moto não encontrada');
      if(req.method==='GET')return send(res,200,bike);
      if(req.method==='PUT') {const v=validBike(await body(req),bike);if(v.fields)return error(res,422,'validation','Dados da moto inválidos',v.fields);const previousKm=bike.mileage;Object.assign(bike,v.value);if(bike.mileage>previousKm)db.mileageHistory.push({id:id('km'),userId:user.id,motorcycleId:bike.id,mileage:bike.mileage,date:today()});persist(db);return send(res,200,bike);}
      if(req.method==='DELETE') {db.motorcycles=db.motorcycles.filter(b=>!(b.id===bikeId&&b.userId===user.id));db.maintenance=db.maintenance.filter(m=>!(m.motorcycleId===bikeId&&m.userId===user.id));for(const table of ['plans','inspections','fuels','quotes','parts','files','mileageHistory'])db[table]=db[table].filter(x=>!(x.motorcycleId===bikeId&&x.userId===user.id));persist(db);return send(res,204);}
    }
    if(route==='/maintenances' && req.method==='GET') {
      const bikeFilter=url.searchParams.get('motorcycleId');
      const items=db.maintenance.filter(m=>m.userId===user.id&&(!bikeFilter||m.motorcycleId===bikeFilter));
      items.sort((a,b)=>b.date.localeCompare(a.date) || b.id.localeCompare(a.id));
      return send(res,200,{items});
    }
    if(route==='/maintenances' && req.method==='POST') {
      const v=validMaintenance(await body(req),{},user);if(v.fields)return error(res,422,'validation','Manutenção inválida',v.fields);
      const record={id:id('mnt'),userId:user.id,...v.value};db.maintenance.push(record);syncPlanAfterService(record,user.id);persist(db);return send(res,201,record);
    }
    const recId=route.match(/^\/maintenances\/([^/]+)$/)?.[1];
    if(recId) {
      const rec=db.maintenance.find(m=>m.id===recId&&m.userId===user.id);
      if(!rec)return error(res,404,'not_found','Manutenção não encontrada');
      if(req.method==='GET')return send(res,200,rec);
      if(req.method==='PUT') {const prev={planId:rec.planId,motorcycleId:rec.motorcycleId,date:rec.date,mileage:rec.mileage};const v=validMaintenance(await body(req),rec,user);if(v.fields)return error(res,422,'validation','Manutenção inválida',v.fields);Object.assign(rec,v.value);syncPlanAfterService(rec,user.id,prev);persist(db);return send(res,200,rec);}
      if(req.method==='DELETE') {const removed={...rec};db.maintenance=db.maintenance.filter(m=>!(m.id===recId&&m.userId===user.id));resyncPlanAfterDelete(removed,user.id);persist(db);return send(res,204);}
    }
    if(route==='/dashboard'&&req.method==='GET') {
      const bid=url.searchParams.get('motorcycleId');
      const bikes=db.motorcycles.filter(b=>b.userId===user.id&&(!bid||b.id===bid));
      const items=db.maintenance.filter(r=>r.userId===user.id&&bikes.some(b=>b.id===r.motorcycleId));
      const totalCost=Math.round(items.reduce((t,r)=>t+r.cost,0)*100)/100;
      const alerts=items.map(r=>({...r,...dueInfo(r,bikes.find(b=>b.id===r.motorcycleId))})).filter(r=>r.near);
      return send(res,200,{motorcycles:bikes.length,maintenances:items.length,totalCost,alerts});
    }
    const handled=await advanced.handle({req,res,route,url,user,db,send,error,body,persist,id});
    if(handled!==false)return;
    return error(res,404,'not_found','Rota não encontrada');
  } catch(e) {
    if(e.status)return error(res,e.status,e.status===400?'bad_request':'too_large',e.message);
    console.error(e);return error(res,500,'internal','Erro interno');
  }
});
server.listen(PORT,'0.0.0.0',()=>console.log(`MotoCare API: http://localhost:${PORT} (GET /health)`));
module.exports = {server};
