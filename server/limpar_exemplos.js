'use strict';
// Remove SOMENTE os IDs de registros demonstrativos antigos, com backup integral.
// Nunca remove os dados criados pelo usuário, nem restaura as credenciais.
const fs = require('node:fs');
const path = require('node:path');
const dir = process.env.MOTOCARE_DATA_DIR || path.join(__dirname, 'data');
const file = path.join(dir, 'db.json');
if (!fs.existsSync(file)) {
  console.log('Ainda não existe banco local. Nada a limpar.');
  process.exit(0);
}
const current = fs.readFileSync(file, 'utf8');
const db = JSON.parse(current);
const demoIds = new Set(['mnt_demo_1', 'mnt_demo_2', 'mnt_demo_3']);
const demoBike = db.motorcycles.find(x => x.id === 'moto_demo' && x.userId === 'usr_demo');
const extraServices = db.maintenance.filter(x => x.motorcycleId === 'moto_demo' && !demoIds.has(x.id));
if (extraServices.length) {
  console.log('A moto de exemplo tem manutenções adicionadas por você.');
  console.log('Por segurança, nada foi apagado. Exporte ou transfira esses serviços antes de excluir a moto pela interface.');
  process.exit(0);
}
const existingDemo = !!demoBike
  || db.maintenance.some(x => demoIds.has(x.id) && x.userId === 'usr_demo');
if (!existingDemo) {
  console.log('Nenhum dado demonstrativo antigo encontrado. Seus registros permanecem intactos.');
  process.exit(0);
}
const backup = path.join(dir, `db.backup-antes-limpeza-${new Date().toISOString().replace(/[:.]/g, '-')}.json`);
fs.copyFileSync(file, backup);
db.motorcycles = db.motorcycles.filter(x => !(x.id === 'moto_demo' && x.userId === 'usr_demo'));
db.maintenance = db.maintenance.filter(x => !(demoIds.has(x.id) && x.userId === 'usr_demo'));
fs.writeFileSync(file + '.tmp', JSON.stringify(db, null, 2));
fs.renameSync(file + '.tmp', file);
console.log('Exemplos antigos removidos. Backup completo: ' + backup);
console.log('Motos e serviços cadastrados por você foram mantidos.');
