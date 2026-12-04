'use strict';
// Teste de ponta a ponta da API, sem dependências NPM adicionais.
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const {spawn} = require('node:child_process');
const {strict:assert} = require('node:assert');

(async()=>{
  const tmp=fs.mkdtempSync(path.join(os.tmpdir(),'motocare-test-'));
  const port=18181+Math.floor(Math.random()*600);
  const url=`http://127.0.0.1:${port}`;
  const server=spawn(process.execPath,[path.join(__dirname,'server.js')],{
    env:{...process.env,PORT:String(port),MOTOCARE_DATA_DIR:tmp},stdio:'ignore'});
  const api=async (p,method='GET',data,token)=>{
    const res=await fetch(url+p,{method,headers:{...(data?{'Content-Type':'application/json'}:{}),...(token?{'Authorization':'Bearer '+token}:{})},body:data?JSON.stringify(data):undefined});
    return {status:res.status,data:res.status===204?null:await res.json()};
  };
  try {
    let alive=false;
    for (let i=0;i<50;i++) {try {const h=await api('/health');if(h.status===200){alive=true;break;}}catch{}await new Promise(r=>setTimeout(r,100));}
    assert.ok(alive,'API não iniciou');
    let r=await api('/auth/login','POST',{email:'demo@motocare.app',password:'errada'});assert.equal(r.status,401);
    r=await api('/auth/login','POST',{email:'demo@motocare.app',password:'123456'});assert.equal(r.status,200);
    const token=r.data.token;
    r=await api('/me','GET',undefined,token);assert.equal(r.data.name,'Piloto Demo');
    r=await api('/motorcycles','GET',undefined,token);assert.equal(r.data.items.length,0);
    r=await api('/maintenances','GET',undefined,token);assert.equal(r.data.items.length,0);
    r=await api('/motorcycle-models');assert.ok(r.data.items.length>=180);
    const invalid={brand:'',model:'',year:2020,plate:'',mileage:1000,notes:''};
    r=await api('/motorcycles','POST',invalid,token);assert.equal(r.status,422);
    const customBike={brand:'Bajaj',model:'Dominar 400',year:2025,plate:'BAJ4D00',mileage:3200,notes:'catálogo expandido'};
    r=await api('/motorcycles','POST',customBike,token);assert.equal(r.status,201);const customId=r.data.id;
    r=await api('/motorcycles/'+customId,'DELETE',undefined,token);assert.equal(r.status,204);
    const bike={brand:'Honda',model:'CG 160',year:2022,plate:'TEST123',mileage:8400,notes:'teste'};
    r=await api('/motorcycles','POST',bike,token);assert.equal(r.status,201);const bid=r.data.id;
    r=await api('/motorcycles/'+bid,'PUT',{...bike,mileage:9000},token);assert.equal(r.data.mileage,9000);
    r=await api('/motorcycles/'+bid,'PUT',{...bike,brand:'Yamaha',model:'MT-03'},token);assert.equal(r.status,200);assert.equal(r.data.model,'MT-03');
    r=await api('/motorcycles/'+bid,'PUT',{...bike,model:''},token);assert.equal(r.status,422);
    const record={motorcycleId:bid,category:'Freios',title:'Pastilhas de freio',description:'teste',cost:230.75,mileage:8000,date:'2026-10-10',nextDueKm:9800,nextDueDate:null};
    r=await api('/maintenances','POST',record,token);assert.equal(r.status,201);const rid=r.data.id;
    r=await api('/maintenances/'+rid,'PUT',{...record,cost:260},token);assert.equal(r.data.cost,260);
    r=await api('/dashboard?motorcycleId='+bid,'GET',undefined,token);assert.equal(r.data.totalCost,260);
    r=await api('/maintenances','GET',undefined,token);assert.ok(r.data.items.some(x=>x.id===rid));
    const disk=JSON.parse(fs.readFileSync(path.join(tmp,'db.json'),'utf8'));
    assert.ok(disk.maintenance.some(m=>m.id===rid),'Manutenção não persistida');
    r=await api('/maintenances/'+rid,'DELETE',undefined,token);assert.equal(r.status,204);
    r=await api('/motorcycles/'+bid,'DELETE',undefined,token);assert.equal(r.status,204);
    r=await api('/auth/register','POST',{name:'Novo Piloto',email:'novo@teste.com',password:'secret123'});assert.equal(r.status,201);
    const user2=r.data.token;
    r=await api('/motorcycles','GET',undefined,user2);assert.equal(r.data.items.length,0);
    r=await api('/auth/logout','POST',undefined,token);assert.equal(r.status,204);
    r=await api('/me','GET',undefined,token);assert.equal(r.status,401);
    console.log('PASSOU: banco sem motos fictícias, catálogo Brasil expandido, validação, login, CRUD, dashboard, isolamento e persistência.');
  }finally {
    server.kill();
    fs.rmSync(tmp,{recursive:true,force:true});
  }
})().catch(err=>{console.error(err);process.exitCode=1;});
