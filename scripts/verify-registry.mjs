// Install the exact release from the registry in an independent consumer.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import os from 'node:os';
import path from 'node:path';

const project = path.resolve(process.argv[2] || path.join(os.tmpdir(), `moonfeed-install-${Date.now()}`));
assert.ok(!existsSync(project), 'Verification directory must not already exist');
mkdirSync(path.dirname(project), { recursive: true });
const sdk = process.env.MOON_TOOLCHAIN_ROOT || process.env.MOON_HOME;
const moon = sdk
  ? path.join(sdk, 'bin', process.platform === 'win32' ? 'moon.exe' : 'moon') : 'moon';
function run(args, cwd) {
  const result = spawnSync(moon, args, { cwd, encoding: 'utf8' });
  if (result.error) throw result.error;
  process.stdout.write(result.stdout + result.stderr);
  assert.equal(result.status, 0, `moon ${args.join(' ')} failed`);
  return result.stdout;
}
run(['new', project, '--user', 'acceptance', '--name', 'moonfeed-install-review'], path.dirname(project));
const version = readFileSync(new URL('../moon.mod', import.meta.url), 'utf8').match(/^version\s*=\s*"([^"]+)"/m)[1];
run(['add', `joanna/moonfeed@${version}`], project);
const manifest = readFileSync(path.join(project, 'moon.mod'), 'utf8');
assert.ok(manifest.includes(`joanna/moonfeed@${version}`));
assert.doesNotMatch(manifest, /(?:path\s*=|git\s*=|moonfeed@0\.2\.)/);
assert.ok(!existsSync(path.join(project, 'moon.work')), 'Consumer must not use a workspace');
writeFileSync(path.join(project, 'moon.pkg'), 'import { "joanna/moonfeed", "joanna/moonfeed/src/atom", "joanna/moonfeed/src/jsonfeed", "joanna/moonfeed/src/rss", "moonbitlang/core/test" } for "test"\n');
const smoke = readFileSync(new URL("./registry-smoke.mbt.txt", import.meta.url), "utf8");
writeFileSync(path.join(project, 'smoke_test.mbt'), smoke);
const readme = readFileSync(new URL('../README.md', import.meta.url), 'utf8');
const examples = [...readme.matchAll(/```mbt check\r?\n([\s\S]*?)```/g)].map(match => match[1]);
assert.equal(examples.length, 5, 'All five current README examples must compile against the actual registry package');
writeFileSync(path.join(project, 'readme_test.mbt'), examples.join('\n'));
for (const target of ['wasm', 'wasm-gc', 'js']) {
  for (const command of ['check', 'test', 'build']) run([command, '--target', target], project);
}
const tree = run(['tree'], project);
assert.ok(tree.split(/\r?\n/).some(line => line.trimEnd().endsWith(` -> joanna/moonfeed@${version}`)),
  'The resolved graph must contain the exact registry version');
console.log(`Registry acceptance PASS: joanna/moonfeed@${version} (exact registry version), project=${project}`);
