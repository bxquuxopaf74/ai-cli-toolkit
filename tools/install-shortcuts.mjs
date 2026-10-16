#!/usr/bin/env node
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import crypto from 'node:crypto';
import { fileURLToPath } from 'node:url';

const root = path.dirname(path.dirname(fileURLToPath(import.meta.url)));
const windows = process.platform === 'win32';
const wsl = !!process.env.WSL_DISTRO_NAME || /microsoft/i.test(os.release());
const args = process.argv.slice(2);
const dry = args.includes('--dry-run');
const target = path.resolve(process.env.AI_CLI_TOOLKIT_HOME || path.join(os.homedir(), '.ai-cli'));
const hash = content => crypto.createHash('sha256').update(content).digest('hex');
const manifestFile = path.join(target, 'install-state.json');
const previous = fs.existsSync(manifestFile) ? JSON.parse(fs.readFileSync(manifestFile, 'utf8')) : { files: {} };
if (args.some(arg => !['--dry-run', '--uninstall'].includes(arg))) throw new Error('Unknown installer argument');
if (args.includes('--uninstall')) {
  for (const [file, expected] of Object.entries(previous.files)) {
    if (!fs.existsSync(file)) { delete previous.files[file]; continue; }
    if (hash(fs.readFileSync(file)) !== expected) {
      console.error(`CONFLICT: ${file}; retained.`); process.exitCode = 1; continue;
    }
    console.log(`${dry ? 'DRY-RUN remove' : 'Remove'} ${file}`);
    if (!dry) { fs.unlinkSync(file); delete previous.files[file]; }
  }
  if (!dry) {
    for (const name of ['.bash_aliases', '.bashrc']) {
      const file = path.join(os.homedir(), name);
      if (!fs.existsSync(file)) continue;
      const content = fs.readFileSync(file, 'utf8');
      const updated = content.split('\n').filter(line => !line.endsWith('# ai-cli-toolkit')).join('\n');
      if (content !== updated) fs.writeFileSync(file, updated);
    }
    if (Object.keys(previous.files).length) fs.writeFileSync(manifestFile, JSON.stringify(previous, null, 2) + '\n', { mode: 0o600 });
    else if (fs.existsSync(manifestFile)) fs.unlinkSync(manifestFile);
  }
} else {
const backup = path.join(target, 'backups', new Date().toISOString().replaceAll(':', '-') + '-' + process.pid);
let conflicts = 0;
const files = [];
function add(from, to, executable = false) { files.push({ from, to, executable }); }
const shell = windows ? 'shortcuts.ps1' : wsl ? 'shortcuts.bash' : 'shortcuts.server.bash';
const destination = path.join(target, 'shell', windows ? 'shortcuts.ps1' : 'shortcuts.bash');
add(path.join(root, 'shell', shell), destination);
add(path.join(root, 'shell', windows ? 'managed.ps1' : 'managed.bash'), path.join(target, 'shell', windows ? 'managed.ps1' : 'managed.bash'));
for (const name of ['ai-cli.mjs', 'cli-registry.json']) add(path.join(root, 'tools', name), path.join(target, 'tools', name));
add(path.join(root, 'bin', windows ? 'ai-cli.cmd' : 'ai-cli'), path.join(target, 'bin', windows ? 'ai-cli.cmd' : 'ai-cli'), true);
if (!windows && fs.existsSync(path.join(process.env.VOLTA_HOME || path.join(os.homedir(), '.volta'), 'bin', 'codebuddy'))) {
  add(path.join(root, 'bin', 'codebuddy'), path.join(target, 'bin', 'codebuddy'), true);
}
if (wsl) {
  add(path.join(root, 'bin', 'aga'), path.join(target, 'bin', 'aga'), true);
  add(path.join(root, 'tools', 'agy_accounts.py'), path.join(target, 'tools', 'agy_accounts.py'));
}
if (windows) {
  // Keep auxiliary launchers under the same ownership checks as the manager.
  function addTree(source, destination) {
    for (const item of fs.readdirSync(source, { withFileTypes: true })) {
      const from = path.join(source, item.name);
      const to = path.join(destination, item.name);
      if (item.isDirectory()) addTree(from, to);
      else if (item.isFile() && !files.some(file => file.to === to)) add(from, to);
    }
  }
  for (const name of ['bin', 'tools']) addTree(path.join(root, name), path.join(target, name));
}

// Legacy content is retained locally, outside Git. The new management layer loads
// last so stale aliases/updaters cannot shadow the manager.
if (fs.existsSync(destination) && !previous.files[destination]) {
  const legacy = path.join(target, 'shell', windows ? 'shortcuts.legacy.ps1' : 'shortcuts.legacy.bash');
  if (!fs.existsSync(legacy) && !fs.readFileSync(destination, 'utf8').includes('managed.bash') && !fs.readFileSync(destination, 'utf8').includes('managed.ps1')) {
    console.log(`Preserve local legacy shortcuts: ${legacy}`);
    if (!dry) {
      fs.mkdirSync(path.dirname(legacy), { recursive: true, mode: 0o700 });
      fs.copyFileSync(destination, legacy);
      fs.chmodSync(legacy, 0o600);
      // Preserve this machine's existing Playwright browser-sync preference.
      if (fs.readFileSync(destination, 'utf8').includes('playwright install chromium')) {
        const local = path.join(target, 'shell', 'shortcuts.local.bash');
        if (!fs.existsSync(local)) fs.writeFileSync(local, 'export AI_CLI_PLAYWRIGHT_BROWSERS=chromium\n', { mode: 0o600 });
      }
    }
  }
}

for (const item of files) {
  const content = fs.readFileSync(item.from);
  if (fs.existsSync(item.to)) {
    const current = fs.readFileSync(item.to);
    if ((!previous.files[item.to] && item.to !== destination && !current.equals(content))
      || (previous.files[item.to] && hash(current) !== previous.files[item.to] && hash(current) !== hash(content))) {
      console.error(`CONFLICT: ${item.to}; move custom changes to shortcuts.local.* before reinstalling.`);
      conflicts++;
      continue;
    }
    if (!dry && !current.equals(content)) {
      fs.mkdirSync(backup, { recursive: true, mode: 0o700 });
      fs.writeFileSync(path.join(backup, path.basename(item.to)), current, { mode: 0o600 });
    }
  }
  console.log(`${dry ? 'DRY-RUN' : 'Install'} ${item.to}`);
  if (!dry) {
    fs.mkdirSync(path.dirname(item.to), { recursive: true });
    fs.writeFileSync(item.to, content, { mode: item.executable ? 0o755 : 0o600 });
    previous.files[item.to] = hash(content);
  }
}

if (!windows) {
  const aliases = path.join(os.homedir(), '.bash_aliases');
  const quote = value => `'${value.replaceAll("'", "'\\''")}'`;
  const loader = `[ ! -f ${quote(destination)} ] || . ${quote(destination)} # ai-cli-toolkit`;
  let content = fs.existsSync(aliases) ? fs.readFileSync(aliases, 'utf8') : '';
  const legacyLoader = `[ -f "${destination}" ] && . "${destination}"`;
  const hasLegacy = content.split('\n').includes(legacyLoader);
  if (!content.includes(destination) || hasLegacy) {
    if (!dry) {
      fs.mkdirSync(backup, { recursive: true, mode: 0o700 });
      fs.writeFileSync(path.join(backup, '.bash_aliases'), content, { mode: 0o600 });
      fs.writeFileSync(aliases, hasLegacy ? content.split('\n').map(line => line === legacyLoader ? loader : line).join('\n')
        : content.replace(/\n?$/, '\n') + loader + '\n');
    }
  }
  const bashrc = path.join(os.homedir(), '.bashrc');
  content = fs.existsSync(bashrc) ? fs.readFileSync(bashrc, 'utf8') : '';
  if (!content.includes('.bash_aliases') && !content.includes(destination) && !dry) {
    fs.mkdirSync(backup, { recursive: true, mode: 0o700 });
    fs.writeFileSync(path.join(backup, '.bashrc'), content, { mode: 0o600 });
    fs.writeFileSync(bashrc, content + '\n[ ! -f ~/.bash_aliases ] || . ~/.bash_aliases # ai-cli-toolkit\n');
  }
}
if (!dry) fs.writeFileSync(manifestFile, JSON.stringify(previous, null, 2) + '\n', { mode: 0o600 });
if (conflicts) process.exitCode = 1;
}
