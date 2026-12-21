// Pictures of our .riv files made by Rive's own web runtime, which the self-test compares with GMRive's.
//   node tools/web/reference.mjs <folder of @rive-app/webgl2-advanced> <output folder> [msedge.exe]
import { spawn } from 'node:child_process';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url)), root = path.join(here, '../..');
const [runtime, out, edge = 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe'] = process.argv.slice(2);
fs.mkdirSync(out, { recursive: true });
const roots = { runtime, files: path.join(root, 'source/GMRive_gml/datafiles') };
const kinds = { '.html': 'text/html', '.mjs': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json' };
const server = http.createServer((q, a) => {
    const p = decodeURIComponent(q.url.split('?')[0]).slice(1), [first, ...rest] = p.split('/');
    const f = p === 'jobs.json' ? path.join(here, 'reference.json') : roots[first] ? path.join(roots[first], path.basename(rest.join('/'))) : path.join(here, 'reference.html');
    if (!fs.existsSync(f)) { a.writeHead(404); a.end(); return; }
    a.writeHead(200, { 'Content-Type': kinds[path.extname(f)] || 'application/octet-stream' }); a.end(fs.readFileSync(f));
}).listen(0, '127.0.0.1');
await new Promise((r) => server.once('listening', r));
const port = 9500 + Math.floor(Math.random() * 400), profile = path.join(out, 'profile_' + Date.now());
const browser = spawn(edge, ['--headless=new', `--remote-debugging-port=${port}`, `--user-data-dir=${profile}`, '--no-first-run', '--guest', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--mute-audio', `http://127.0.0.1:${server.address().port}/`], { stdio: 'ignore' });
let ws;
const end = (code) => { try { ws.send(JSON.stringify({ id: 0, method: 'Browser.close' })); } catch {} setTimeout(() => browser.kill(), 1500); setTimeout(() => { try { fs.rmSync(profile, { recursive: true, force: true }); } catch {} process.exit(code); }, 2500); };
setTimeout(() => { console.log('timed out'); end(1); }, 90000);
let target;
while (!target) { await new Promise((r) => setTimeout(r, 200)); try { target = (await (await fetch(`http://127.0.0.1:${port}/json`)).json()).find((t) => t.type === 'page' && t.url.startsWith('http')); } catch {} }
ws = new WebSocket(target.webSocketDebuggerUrl);
await new Promise((r) => ws.addEventListener('open', r));
let n = 0; const waiting = new Map();
ws.addEventListener('message', (m) => { const d = JSON.parse(m.data); if (waiting.has(d.id)) { waiting.get(d.id)(d.result); waiting.delete(d.id); } });
const js = (expression) => new Promise((r) => { waiting.set(++n, r); ws.send(JSON.stringify({ id: n, method: 'Runtime.evaluate', params: { expression, awaitPromise: true, returnByValue: true } })); });
while (!(await js('typeof window.run === "function"')).result.value) await new Promise((r) => setTimeout(r, 200));
const r = await js('run().catch(e => ({ error: String(e && e.stack || e) }))');
if (!r.result.value || r.result.value.error) { console.log(JSON.stringify(r)); end(1); }
else {
    for (const [name, v] of Object.entries(r.result.value)) {
        fs.writeFileSync(path.join(out, `gmrive_ref_${name}.png`), Buffer.from(v.png.split(',')[1], 'base64'));
        console.log(name, JSON.stringify(v.events));
    }
    end(0);
}
