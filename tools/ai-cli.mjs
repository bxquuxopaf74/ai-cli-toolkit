#!/usr/bin/env node
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { spawnSync, spawn } from 'node:child_process';

const directory = path.dirname(fileURLToPath(import.meta.url));
export const registry = JSON.parse(fs.readFileSync(path.join(directory, 'cli-registry.json'), 'utf8'));
export const platform = process.platform === 'win32' ? 'windows'
  : process.env.WSL_DISTRO_NAME || /microsoft/i.test(os.release()) ? 'wsl' : 'linux';

export function resolveCommands(name, env = process.env) {
  const found = [];
  const extensions = process.platform === 'win32' ? ['', ...(env.PATHEXT || '.EXE;.CMD;.BAT').split(';')] : [''];
  for (const dir of (env.PATH || '').split(path.delimiter).filter(Boolean)) {
    for (const ext of extensions) {
      const file = path.resolve(dir, name + ext.toLowerCase());
      try {
        fs.accessSync(file, process.platform === 'win32' ? fs.constants.F_OK : fs.constants.X_OK);
        if (fs.statSync(file).isFile() && !found.includes(file)) found.push(file);
      } catch { /* absent */ }
    }
  }
  return found;
}

// Registry arguments are passed as argv. On Windows, use PowerShell's environment
// bridge for .cmd launchers so quotes and paths never become executable text.
export function invocation(command, args) {
  if (process.platform === 'win32' && /\.(cmd|bat)$/i.test(command)) {
    return { command: 'powershell.exe', args: ['-NoProfile', '-NonInteractive', '-Command',
      '$a = @(ConvertFrom-Json $env:AI_CLI_ARGV); & $env:AI_CLI_EXEC @a; exit $LASTEXITCODE'],
    env: { ...process.env, AI_CLI_EXEC: command, AI_CLI_ARGV: JSON.stringify(args) } };
  }
  return { command, args, env: process.env };
}

export function capture(command, args, timeout = 5000) {
  if (!command) return { ok: false, reason: 'missing', text: '' };
  const call = invocation(command, args);
  const result = spawnSync(call.command, call.args, { env: call.env, encoding: 'utf8', timeout,
    windowsHide: true, maxBuffer: 2 * 1024 * 1024, stdio: ['ignore', 'pipe', 'pipe'] });
  return { ok: result.status === 0 && !result.error,
    reason: result.error?.code || (result.status ? `exit ${result.status}` : ''),
    text: `${result.stdout || ''}\n${result.stderr || ''}`.trim() };
}

export function parseVersion(text) {
  return String(text).match(/(?:^|\bv|[^\w])(\d+\.\d+\.\d+(?:-[\w.-]+)?)/)?.[1] || null;
}

function installationSource(cli, file, managedVersion) {
  if (!file) return null;
  let real = file;
  try { real = fs.realpathSync(file); } catch { /* inaccessible */ }
  const normalized = real.replaceAll('\\', '/');
  if (cli.pythonPackage) return normalized.includes('/uv/tools/') ? 'uv' : 'python';
  if (cli.package) {
    if (/\/tools\/image\/node\/|\/npm\//i.test(normalized) && normalized.includes('/node_modules/')) return 'npm';
    if (managedVersion && (/\/tools\/image\/packages\//.test(normalized)
      || /[/.]volta[\\/]bin[\\/]/i.test(file) || /volta-shim/i.test(normalized))) return 'volta';
    try {
      if (managedVersion && fs.statSync(file).size < 16384 && /(?:\.volta|VOLTA_HOME)/.test(fs.readFileSync(file, 'utf8'))) return 'volta';
    } catch { /* native or unreadable */ }
    if (normalized.includes('/node_modules/')) return 'npm';
  }
  return 'path';
}

function managedPackages() {
  const command = resolveCommands('volta')[0];
  const result = capture(command, ['list', '--format', 'plain']);
  const packages = {};
  if (result.ok) {
    for (const line of result.text.split('\n')) {
      const match = line.match(/^package (\S+)@(\d+\.\d+\.\S+)\s/);
      if (match) packages[match[1]] = match[2];
    }
  }
  return packages;
}

function enhancerEntry() {
  const root = process.env.AI_CLI_ENHANCER_INSTALL_ROOT || (platform === 'windows'
    ? path.join(process.env.LOCALAPPDATA || path.join(os.homedir(), 'AppData', 'Local'), 'AI-CLI-Enhancer')
    : path.join(os.homedir(), '.local', 'share', 'ai-cli-enhancer'));
  const file = path.join(root, 'manager', 'src', 'installer.mjs');
  return fs.existsSync(file) ? file : null;
}

function enhancementStatus() {
  const entry = enhancerEntry();
  if (!entry) return {};
  const result = capture(process.execPath, [entry, 'status', '--json'], 20000);
  try {
    const report = JSON.parse(result.text);
    return { ...Object.fromEntries(report.adapters.map(item => [item.id, item])),
      _health: { version: report.version, notificationBackend: report.notificationBackend, managedFileIssues: report.managedFileIssues } };
  }
  catch { return { _error: '增强器状态查询失败' }; }
}

export function inspectCli(cli, packages = {}, enhancements = {}) {
  const paths = resolveCommands(cli.command);
  const result = capture(paths[0], ['--version']);
  const version = result.ok ? parseVersion(result.text) : null;
  const managedVersion = cli.package ? packages[cli.package] || null : null;
  const issues = [];
  if (paths.length && !result.ok) issues.push(`版本探测失败 (${result.reason})`);
  if (paths.length && !version && result.ok) issues.push('无法识别版本');
  if (managedVersion && version && managedVersion !== version) issues.push(`PATH 版本 ${version} 遮蔽 Volta ${managedVersion}`);
  const enhancement = enhancements[cli.id] || null;
  if (enhancement?.issues?.length) issues.push(...enhancement.issues);
  return { id: cli.id, installed: paths.length > 0, version, path: paths[0] || null, paths,
    source: installationSource(cli, paths[0], managedVersion),
    managedVersion, enhancement: enhancement?.status || (cli.enhancer ? 'not installed' : 'native/unmanaged'),
    baselineVersion: enhancement?.baselineVersion || null,
    versionMatch: enhancement?.versionMatch ?? null, overrides: enhancement?.overrides || [], issues, note: cli.note || null };
}

function resolveCli(name) {
  return registry.find(cli => cli.id === name || cli.aliases.includes(name));
}

export function updateCommand(cli, row) {
  if (cli.package) {
    const pkg = cli.package + (cli.major ? `@${cli.major}` : '@latest');
    if (row.source === 'volta') return [resolveCommands('volta')[0], 'install', pkg];
    if (row.source === 'npm') {
      const npm = resolveCommands('npm')[0];
      return npm ? [npm, 'install', '-g', pkg] : null;
    }
    // Native installations must use their native updater, not install a second copy.
    const help = capture(row.path, ['--help']);
    if (help.ok && /^\s*update\s/m.test(help.text)) return [row.path, 'update'];
    return null;
  }
  if (cli.pythonPackage) {
    const uv = resolveCommands('uv')[0];
    if (uv && capture(uv, ['tool', 'list']).text.split('\n').some(line => line.startsWith(`${cli.pythonPackage} `))) {
      return [uv, 'tool', 'upgrade', cli.pythonPackage];
    }
    if (cli.id === 'hermes') return [row.path, 'update'];
    return null;
  }
  return cli.selfUpdate ? [row.path, 'update'] : null;
}

async function execute(command, args) {
  const call = invocation(command, args);
  return new Promise(resolve => {
    const child = spawn(call.command, call.args, { env: call.env, stdio: 'inherit', windowsHide: true });
    child.on('error', () => resolve(127));
    child.on('exit', code => resolve(code ?? 1));
  });
}

export async function latestVersion(cli) {
  const url = cli.package ? `https://registry.npmjs.org/${encodeURIComponent(cli.package)}`
    : cli.pythonPackage ? `https://pypi.org/pypi/${cli.pythonPackage}/json` : null;
  if (!url) return { latest: null, check: 'unknown', detail: '此安装源暂不支持只读更新查询' };
  try {
    const response = await fetch(url, { signal: AbortSignal.timeout(7000) });
    if (!response.ok) throw new Error(`HTTP ${response.status}`);
    const data = await response.json();
    let latest = cli.package ? data['dist-tags']?.latest : data.info?.version;
    if (cli.major) latest = Object.keys(data.versions || {}).filter(v => new RegExp(`^${cli.major}\\.\\d+\\.\\d+$`).test(v))
      .sort((a,b) => a.localeCompare(b, undefined, { numeric: true })).at(-1);
    return { latest: latest || null, check: latest ? 'checked' : 'unknown', checkedAt: new Date().toISOString() };
  } catch { return { latest: null, check: 'unavailable', detail: '无法访问安装源（离线或网络受限）' }; }
}

export async function main(args = process.argv.slice(2)) {
  const action = args[0] || 'status';
  const json = args.includes('--json');
  const dry = args.includes('--dry-run');
  if (action === 'enhance') {
    const entry = enhancerEntry();
    if (!entry) throw new Error('未安装增强器管理入口，请从 ai-cli-enhancer 执行安装或升级。');
    return execute(process.execPath, [entry, ...args.slice(1)]);
  }
  if (['help', '--help', '-h'].includes(action)) {
    console.log('ai-cli status [--json]\nai-cli check [name] [--json]\nai-cli doctor [--json]\nai-cli update <name|all> [--dry-run] [--json]\nai-cli enhance <status|install|upgrade|enable|disable|uninstall|accept-config> [增强器参数]');
    return 0;
  }
  if (!['status', 'doctor', 'check', 'update'].includes(action)) throw new Error(`未知操作: ${action}`);
  const unknownFlag = args.slice(1).find(a => a.startsWith('-') && !['--json','--dry-run'].includes(a));
  if (unknownFlag) throw new Error(`未知参数: ${unknownFlag}`);
  if (args.slice(1).filter(a => !a.startsWith('-')).length > 1) throw new Error('每次只接受一个 CLI 名称或 all。');
  const name = args.slice(1).find(a => !a.startsWith('-'));
  if (action === 'update' && !name) throw new Error('请指定 CLI 名称或 all。');
  const selected = name && name !== 'all' ? [resolveCli(name)] : registry;
  if (selected.some(cli => !cli)) throw new Error(`未知 CLI: ${name}`);
  const packages = managedPackages();
  const enhancements = action === 'update' ? {} : enhancementStatus();
  const rows = selected.map(cli => inspectCli(cli, packages, enhancements));
  if (action === 'update') rows.forEach((row, i) => { if (selected[i].enhancer) row.enhancement = 'not checked'; });
  const report = { platform, generatedAt: new Date().toISOString(), clis: rows };
  if (enhancements._health) report.enhancer = enhancements._health;
  if (enhancements._error) report.warning = enhancements._error;
  if (action === 'doctor') {
    report.runtimes = Object.fromEntries(['node', 'volta', 'uv'].map(id => [id, resolveCommands(id)[0] || null]));
    report.notificationBackend = report.enhancer?.notificationBackend || (platform === 'linux' ? 'disabled: headless Linux' : 'native/terminal');
  }
  if (action === 'check') {
    await Promise.allSettled(rows.map(async (row, i) => {
      if (!row.installed) return;
      Object.assign(row, await latestVersion(selected[i]));
      row.updateAvailable = row.latest && row.version ? compareVersions(row.latest, row.version) > 0 : null;
    }));
  }
  if (action === 'update') {
    for (let i = 0; i < rows.length; i++) {
      const row = rows[i];
      if (!row.installed) { row.result = 'skipped: not installed'; continue; }
      const command = updateCommand(selected[i], row);
      if (!command?.[0]) { row.result = 'unsupported source'; continue; }
      row.updateCommand = command;
      if (dry) { row.result = 'dry-run'; continue; }
      // Native process output goes to stderr in JSON mode to keep stdout parseable.
      const code = json ? await executeQuiet(command) : await execute(command[0], command.slice(1));
      const after = capture(row.path, ['--version']);
      row.afterVersion = after.ok ? parseVersion(after.text) : null;
      row.result = code === 0 && row.afterVersion ? 'success' : 'failed';
      if (row.result === 'success' && selected[i].id === 'playwright' && process.env.AI_CLI_PLAYWRIGHT_BROWSERS) {
        const browsers = process.env.AI_CLI_PLAYWRIGHT_BROWSERS.split(',').filter(Boolean);
        if (browsers.some(value => !['chromium', 'firefox', 'webkit'].includes(value))) row.result = 'failed';
        else if ((json ? await executeQuiet([row.path, 'install', ...browsers]) : await execute(row.path, ['install', ...browsers])) !== 0) row.result = 'failed';
      }
      if (row.source === 'volta' && row.result === 'success') {
        const expected = managedPackages()[selected[i].package];
        if (expected && expected !== row.afterVersion) { row.result = 'failed'; row.issues.push('升级后实际入口仍未使用托管版本'); }
      }
    }
    report.summary = { success: rows.filter(row => row.result === 'success').length,
      failed: rows.filter(row => row.result === 'failed').length,
      skipped: rows.filter(row => row.result?.startsWith('skipped') || row.result === 'unsupported source').length,
      planned: rows.filter(row => row.result === 'dry-run').length };
  }
  if (json) console.log(JSON.stringify(report, null, 2));
  else {
    console.log(`AI CLI · ${platform} · ${report.generatedAt}`);
    console.log('CLI             实际版本       来源       托管版本       增强/结果');
    for (const row of rows) {
      console.log(`${row.id.padEnd(16)}${(row.version || (row.installed ? 'unknown' : 'missing')).padEnd(15)}${(row.source || '-').padEnd(11)}${(row.managedVersion || '-').padEnd(15)}${row.result || row.enhancement}`);
      if (row.path) console.log(`  ${row.path}`);
      for (const issue of row.issues) console.log(`  ! ${issue}`);
      if (row.overrides.length) console.log(`  个人设置（已确认）: ${row.overrides.join(', ')}`);
      if (row.baselineVersion && row.versionMatch === false) console.log(`  版本已偏离增强器适配基线 ${row.baselineVersion}，建议复核状态栏与 hook。`);
      if (row.note && row.installed) console.log(`  ${row.note}`);
      if (row.check) console.log(`  ${row.latest ? `稳定渠道: ${row.latest} · ${row.updateAvailable === true ? '可更新' : row.updateAvailable === false ? '无较新版本' : '未知'}` : row.detail}`);
      if (row.updateCommand) console.log(`  ${row.updateCommand.join(' ')}`);
    }
    if (report.warning) console.log(`! ${report.warning}`);
    if (report.summary) console.log(`成功 ${report.summary.success} · 失败 ${report.summary.failed} · 跳过 ${report.summary.skipped} · 预览 ${report.summary.planned}`);
    if (action === 'doctor') {
      console.log('通知后端: ' + report.notificationBackend);
      for (const tool of ['node', 'volta', 'uv']) console.log(`${tool}: ${resolveCommands(tool)[0] || 'missing'}`);
    }
  }
  if (action === 'update') return rows.some(row => ['failed', 'unsupported source'].includes(row.result) && (name !== 'all' || row.result === 'failed')) ? 1 : 0;
  if (action === 'doctor') return report.warning || report.enhancer?.managedFileIssues?.length || rows.some(row => row.issues.length) ? 1 : 0;
  if (action === 'check') return rows.some(row => row.check === 'unavailable') ? 1 : 0;
  return 0;
}

export function compareVersions(a, b) {
  const parts = value => value.split('-')[0].split('.').map(Number);
  const aa = parts(a), bb = parts(b);
  for (let i = 0; i < 3; i++) if (aa[i] !== bb[i]) return aa[i] - bb[i];
  return a.includes('-') === b.includes('-') ? 0 : a.includes('-') ? -1 : 1;
}

async function executeQuiet(command) {
  const call = invocation(command[0], command.slice(1));
  return new Promise(resolve => {
    const child = spawn(call.command, call.args, { env: call.env, stdio: ['ignore', 2, 2], windowsHide: true });
    child.on('error', () => resolve(127));
    child.on('exit', code => resolve(code ?? 1));
  });
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  main().then(code => { process.exitCode = code; }).catch(error => { console.error(`ERROR: ${error.message}`); process.exitCode = 1; });
}
