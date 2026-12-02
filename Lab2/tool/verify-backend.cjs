const {spawn} = require('node:child_process');
const {mkdirSync, writeFileSync} = require('node:fs');
const path = require('node:path');
const root = path.resolve(__dirname, '..');
mkdirSync(path.join(root, 'build'), {recursive: true});
const db = path.join(root, 'build', 'backend-test.json');
writeFileSync(db, JSON.stringify({trips: []}));
const server = spawn(process.execPath, [path.join(root, 'backend/node_modules/json-server/lib/cli/bin.js'), db, '--host', '127.0.0.1', '--port', '3001'], {windowsHide: true});
const ready = new Promise((resolve, reject) => {
  const timer = setTimeout(() => reject(new Error('server startup timeout')), 15000);
  server.on('error', reject);
  server.stdout.on('data', data => { if (data.toString().includes('http://127.0.0.1:3001')) { clearTimeout(timer); resolve(); } });
});
(async () => {
  const lines = [];
  try {
    await ready;
    const body = {countryCode:'JP',countryName:'Japan',startDate:'2027-01-01T00:00:00.000',endDate:'2027-01-07T00:00:00.000',budget:100,notes:'smoke test',status:'planned',rating:0};
    async function request(method, route, data, expected) {
      const response = await fetch('http://127.0.0.1:3001'+route, {method,headers:{'Content-Type':'application/json'},body:data?JSON.stringify(data):undefined});
      const json = await response.json();
      if (response.status !== expected) throw new Error(method+' returned '+response.status);
      lines.push(method+' '+route+' -> '+response.status);
      return json;
    }
    const created = await request('POST','/trips',body,201);
    await request('GET','/trips/'+created.id,null,200);
    await request('PUT','/trips/'+created.id,{...body,budget:200},200);
    await request('DELETE','/trips/'+created.id,null,200);
    const list = await request('GET','/trips',null,200);
    if (list.length !== 0) throw new Error('Delete did not persist');
    lines.push('Verified: deleted record is absent.');
    writeFileSync(path.join(root,'docs/local-api-verification.txt'), lines.join('\n'));
    console.log(lines.join('\n'));
  } finally { server.kill(); }
})().catch(error => {console.error(error);process.exitCode=1;});
