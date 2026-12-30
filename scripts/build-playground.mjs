// Build the real MoonBit ESM bridge, then assemble a self-contained Pages site.
import { spawnSync } from 'node:child_process';
import { mkdirSync, copyFileSync, readFileSync, writeFileSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
const root = fileURLToPath(new URL('../', import.meta.url));
const sdk = process.env.MOON_TOOLCHAIN_ROOT || process.env.MOON_HOME;
const moon = sdk ? path.join(sdk,'bin',process.platform === 'win32' ? 'moon.exe' : 'moon') : 'moon';
const built = spawnSync(moon,['build','--target','js','--release','playground/bridge'],{cwd:root,encoding:'utf8'});
process.stdout.write(built.stdout || ''); process.stderr.write(built.stderr || '');
if (built.error) throw built.error;
if (built.status !== 0) process.exit(built.status || 1);
const out = path.join(root,'_build','playground-site'); mkdirSync(out,{recursive:true});
for (const file of ['index.html','style.css','samples.js','app.js','worker.js']) copyFileSync(path.join(root,'playground','web',file),path.join(out,file));
copyFileSync(path.join(root,'_build','js','release','build','playground','bridge','bridge.js'),path.join(out,'moonfeed.mjs'));
const version = readFileSync(path.join(root,'moon.mod'),'utf8').match(/^version\s*=\s*"([^"]+)"/m)[1];
writeFileSync(path.join(out,'build.json'),JSON.stringify({version}));
writeFileSync(path.join(out,'.nojekyll'),'');
console.log(`Playground built: ${out}`);
