import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { registry, compareVersions, resolveCommands, latestVersion, parseVersion } from '../tools/ai-cli.mjs';

const entry = path.resolve('tools/ai-cli.mjs');
function fixture() {
  const home = fs.mkdtempSync(path.join(os.tmpdir(), 'ai-cli-test-'));
  const bin = path.join(home, 'bin'); fs.mkdirSync(bin);
  const script = (name, content) => fs.writeFileSync(path.join(bin, name), '#!/bin/sh\n' + content + '\n', { mode: 0o755 });
  const managedScript = (name, content) => {
    const pkg = registry.find(item => item.command === name).package;
    const target = path.join(home, '.volta', 'tools', 'image', 'packages', pkg, 'bin', name);
    fs.mkdirSync(path.dirname(target), { recursive: true });
    fs.writeFileSync(target, '#!/bin/sh\n' + content + '\n', { mode: 0o755 });
    fs.symlinkSync(target, path.join(bin, name));
  };
  const invoke = (...args) => spawnSync(process.execPath, [entry, ...args], {
    env: { ...process.env, HOME: home, PATH: bin, AI_CLI_ENHANCER_INSTALL_ROOT: path.join(home, 'enhancer') }, encoding: 'utf8', timeout: 30000,
  });
  return { home, bin, script, managedScript, invoke, cleanup: () => fs.rmSync(home, { recursive: true, force: true }) };
}

test('registry is unique and preserves stable Grok major channel', () => {
  assert.equal(new Set(registry.map(item => item.id)).size, registry.length);
  assert.equal(registry.find(item => item.id === 'grok').major, 1);
  assert.equal(compareVersions('1.10.0', '1.9.0') > 0, true);
  assert.equal(compareVersions('1.0.0-beta', '1.0.0') < 0, true);
  assert.equal(parseVersion('Hermes Agent v0.19.0 (2026.7.20)'), '0.19.0');
});

test('offline update queries stay unknown and Grok respects its stable major channel', async () => {
  const original = globalThis.fetch;
  try {
    globalThis.fetch = async () => { throw new Error('offline'); };
    assert.equal((await latestVersion(registry[0])).check, 'unavailable');
    globalThis.fetch = async () => ({ ok: true, json: async () => ({ 'dist-tags': { latest: '0.1.4' }, versions: { '1.0.59': {}, '1.0.60-beta': {}, '1.0.9': {}, '0.1.4': {} } }) });
    assert.equal((await latestVersion(registry.find(item => item.id === 'grok'))).latest, '1.0.59');
  } finally { globalThis.fetch = original; }
});

test('actual version is compared with Volta package rather than its node runtime', { skip: process.platform === 'win32' }, () => {
  const f = fixture();
  try {
    f.script('volta', 'echo "package @tencent-ai/codebuddy-code@2.168.0 / codebuddy / node@24.19.0 npm@built-in (default)"');
    f.managedScript('codebuddy', 'echo 2.164.0');
    const result = f.invoke('status', 'codebuddy', '--json');
    assert.equal(result.status, 0, result.stderr);
    const row = JSON.parse(result.stdout).clis[0];
    assert.equal(row.managedVersion, '2.168.0');
    assert.equal(row.source, 'volta');
    assert.match(row.issues.join(), /遮蔽/);
    assert.equal(f.invoke('doctor', 'codebuddy', '--json').status, 1);
  } finally { f.cleanup(); }
});

test('dry-run never calls updater; failed batch continues and exits nonzero', { skip: process.platform === 'win32' }, () => {
  const f = fixture();
  try {
    const marker = path.join(f.home, 'called');
    f.script('volta', `if [ "$1" = list ]; then\necho 'package @openai/codex@1.0.0 / codex / node@24.0.0 (default)'\necho 'package @github/copilot@1.0.0 / copilot / node@24.0.0 (default)'\nelse\necho "$2" >> '${marker}'\ncase "$2" in *codex*) exit 2;; esac\nfi`);
    f.managedScript('codex', 'echo codex-cli 1.0.0');
    f.managedScript('copilot', 'echo Copilot 1.0.0');
    const dry = f.invoke('update', 'all', '--dry-run', '--json');
    assert.equal(dry.status, 0, dry.stderr);
    assert.equal(fs.existsSync(marker), false);
    assert.equal(JSON.parse(dry.stdout).clis.find(item => item.id === 'codex').enhancement, 'not checked');
    assert.equal(JSON.parse(dry.stdout).clis.find(item => item.id === 'gemini').result, 'skipped: not installed');
    const update = f.invoke('update', 'all', '--json');
    assert.equal(update.status, 1);
    const rows = JSON.parse(update.stdout).clis;
    assert.equal(rows.find(item => item.id === 'codex').result, 'failed');
    assert.equal(rows.find(item => item.id === 'copilot').result, 'success');
    assert.match(fs.readFileSync(marker, 'utf8'), /copilot/);
  } finally { f.cleanup(); }
});

test('native source with updater stays native; unknown flags fail', { skip: process.platform === 'win32' }, () => {
  const f = fixture();
  try {
    f.script('copilot', 'if [ "$1" = --help ]; then echo "  update    Update"; else echo 1.0.98; fi');
    const result = f.invoke('update', 'cpl', '--dry-run', '--json');
    assert.equal(result.status, 0, result.stderr);
    assert.deepEqual(JSON.parse(result.stdout).clis[0].updateCommand, [path.join(f.bin, 'copilot'), 'update']);
    assert.equal(f.invoke('status', '--garbage').status, 1);
    assert.deepEqual(resolveCommands('does-not-exist', { PATH: f.bin }), []);
  } finally { f.cleanup(); }
});

test('managed shell resolves the real Node runtime before a Volta-style shim', { skip: process.platform === 'win32' }, () => {
  const f = fixture();
  try {
    const volta = path.join(f.home, '.volta', 'bin'); fs.mkdirSync(volta, { recursive: true });
    fs.writeFileSync(path.join(volta, 'volta'), `#!/bin/sh\nprintf '%s\\n' '${process.execPath}'\n`, { mode: 0o755 });
    f.script('node', 'echo bad-shim >&2; exit 91');
    const result = spawnSync('/bin/bash', ['--noprofile', '--norc', '-c', '. "$1"; node --version', 'bash', path.resolve('shell/managed.bash')], {
      env: { ...process.env, HOME: f.home, VOLTA_HOME: path.join(f.home, '.volta'), PATH: f.bin + ':/bin' },
      encoding: 'utf8', timeout: 5000,
    });
    assert.equal(result.status, 0, result.stderr);
    assert.equal(result.stdout.trim(), process.version);
  } finally { f.cleanup(); }
});

test('installer dry-run is read-only; repeated installation preserves local changes', { skip: process.platform === 'win32' }, () => {
  const f = fixture();
  try {
    const target = path.join(f.home, '.ai-cli');
    const install = (...args) => spawnSync(process.execPath, [path.resolve('tools/install-shortcuts.mjs'), ...args], {
      env: { ...process.env, HOME: f.home, AI_CLI_TOOLKIT_HOME: target }, encoding: 'utf8', timeout: 10000,
    });
    assert.equal(install('--dry-run').status, 0);
    assert.equal(fs.existsSync(target), false);
    const shell = path.join(target, 'shell', 'shortcuts.bash'); fs.mkdirSync(path.dirname(shell), { recursive: true });
    fs.writeFileSync(shell, 'alias custom-local="echo keep"\n');
    const customManager = path.join(target, 'tools', 'ai-cli.mjs');
    fs.mkdirSync(path.dirname(customManager), { recursive: true });
    fs.writeFileSync(customManager, '// unowned local manager\n');
    assert.equal(install().status, 1);
    assert.equal(fs.readFileSync(customManager, 'utf8'), '// unowned local manager\n');
    fs.unlinkSync(customManager);
    assert.equal(install().status, 0);
    assert.match(fs.readFileSync(path.join(target, 'shell', 'shortcuts.legacy.bash'), 'utf8'), /custom-local/);
    assert.equal(install().status, 0);
    const aliases = fs.readFileSync(path.join(f.home, '.bash_aliases'), 'utf8');
    assert.equal(aliases.split('ai-cli-toolkit').length - 1, 1);
    fs.appendFileSync(shell, '# manual edit\n');
    assert.equal(install().status, 1);
    assert.match(fs.readFileSync(shell, 'utf8'), /manual edit/);
    fs.appendFileSync(path.join(f.home, '.bash_aliases'), '# user loader mentioning shortcuts.bash must survive\n');
    assert.equal(install('--uninstall').status, 1);
    assert.equal(fs.existsSync(path.join(target, 'bin', 'ai-cli')), false);
    assert.match(fs.readFileSync(shell, 'utf8'), /manual edit/);
    assert.match(fs.readFileSync(path.join(f.home, '.bash_aliases'), 'utf8'), /user loader/);
  } finally { f.cleanup(); }
});
