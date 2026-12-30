// Actual debug/release checks. No skip, continue-on-error, or warning suppression.
import assert from 'node:assert/strict';
import {spawnSync} from 'node:child_process';
import path from 'node:path';
const sdk = process.env.MOON_TOOLCHAIN_ROOT || process.env.MOON_HOME;
const moon = sdk ? path.join(sdk,'bin',process.platform === 'win32' ? 'moon.exe' : 'moon') : 'moon';
const targets = process.argv.slice(2);
if (!targets.length) targets.push('wasm-gc','wasm','js');
function run(args) {
  console.log(`> moon ${args.join(' ')}`);
  const result=spawnSync(moon,args,{encoding:'utf8',maxBuffer:32*1024*1024});
  if(result.error) throw result.error;
  process.stdout.write(result.stdout); process.stderr.write(result.stderr);
  assert.equal(result.status,0,`moon ${args.join(' ')} failed`);
  assert.doesNotMatch(result.stdout+result.stderr,/Warning:|\bwarning\[/i,'Compiler warnings are not accepted');
}
for(const target of targets) {
  for(const mode of [[],['--release']]) for(const command of ['check','test','build']) run([command,'--target',target,...mode,'--deny-warn']);
  for(const example of ['basic','jsonfeed','rss','atom_feed','atom','errors']) run(['run',`examples/${example}`,'--target',target,'--release','--deny-warn']);
}
run(['tree']);
