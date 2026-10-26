# ==============================================================================
# AI CLI Toolkit - Windows PowerShell 核心快捷命令与环境治理脚本
# ==============================================================================

$aiCliRoot = if ($env:AI_CLI_ROOT) { $env:AI_CLI_ROOT } else { Join-Path $env:USERPROFILE '.ai-cli' }
$aiCliBin = Join-Path $aiCliRoot 'bin'
if (($env:Path -split ';') -notcontains $aiCliBin) {
    $env:Path = "$aiCliBin;$env:Path"
}

# ------------------------------------------------------------------------------
# 1. 控制台与编码环境优化 (强制 UTF-8 与 Python/Node 输出)
# ------------------------------------------------------------------------------
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
[Console]::InputEncoding = [System.Text.Encoding]::UTF8
$PSDefaultParameterValues['*:Encoding'] = 'utf8'
chcp 65001 | Out-Null
$env:PYTHONIOENCODING = 'utf-8'
$env:NODE_OPTIONS = '--no-deprecation'

# 网络代理环境（开发内网与科学访问分流）
if (-not $env:HTTP_PROXY) { $env:HTTP_PROXY = 'http://127.0.0.1:7897' }
if (-not $env:HTTPS_PROXY) { $env:HTTPS_PROXY = 'http://127.0.0.1:7897' }
if (-not $env:ALL_PROXY) { $env:ALL_PROXY = 'socks5://127.0.0.1:7897' }
if (-not $env:NO_PROXY) {
    $env:NO_PROXY = 'localhost;127.*;192.168.*;192.168.2.194;47.254.69.118;10.*;172.16.*;172.17.*;172.18.*;172.19.*;172.20.*;172.21.*;172.22.*;172.23.*;172.24.*;172.25.*;172.26.*;172.27.*;172.28.*;172.29.*;172.30.*;172.31.*'
}

# 智能 Tab 补全优化
$validValues = (Get-Command Set-PSReadLineKeyHandler -ErrorAction SilentlyContinue).Parameters['Function'].Attributes |
    Where-Object { $_ -is [System.Management.Automation.ValidateSetAttribute] } |
    ForEach-Object ValidValues
if ($validValues -contains 'AcceptSuggestion') {
    Set-PSReadLineKeyHandler -Key Tab -Function AcceptSuggestion
} else {
    Set-PSReadLineKeyHandler -Key Tab -Function Complete
}

# ------------------------------------------------------------------------------
# 2. AI CLI 包装函数与免审批/免沙箱别名定义
# ------------------------------------------------------------------------------

# Codex 基础包装器
function codex {
    $normScript = Join-Path $env:USERPROFILE '.codex\scripts\normalize_to_windows.py'
    if (Test-Path $normScript) {
        try { python $normScript 2>$null } catch {}
    }

    $voltaShim = Join-Path $env:LOCALAPPDATA 'Volta\bin\codex.cmd'
    $voltaExe = 'C:\Program Files\Volta\volta.exe'
    $voltaRoot = Join-Path $env:LOCALAPPDATA 'Volta\tools\image'
    $voltaNode = ''
    $codexCli = ''
    if (Test-Path $voltaExe) {
        try { $voltaNode = (& $voltaExe which node 2>$null | Select-Object -First 1).Trim() } catch {}
    }
    if (-not $voltaNode) {
        $voltaNode = (Get-Command node -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source -First 1)
    }
    $codexCliCandidate = Join-Path $voltaRoot 'packages\@openai\codex\node_modules\@openai\codex\bin\codex.js'
    if (Test-Path $codexCliCandidate) { $codexCli = $codexCliCandidate }
    if ((Test-Path $voltaNode) -and (Test-Path $codexCli)) { & $voltaNode $codexCli @args; return }
    if (Test-Path $voltaShim) { & $voltaShim @args; return }
    if (Test-Path $voltaExe) { & $voltaExe run codex @args; return }
    throw 'Codex shim not found. Reinstall with: volta install @openai/codex@latest'
}

# Codex 快捷权限别名
function cx { codex @args }
function cxf { codex --full-auto @args }
function cxw { codex -a never -s workspace-write @args }
function cxm { codex -a never -s danger-full-access @args }
function cxd { codex --dangerously-bypass-approvals-and-sandbox @args }
function cxl {
    $listScript = Join-Path $env:USERPROFILE '.codex\scripts\list_sessions.py'
    if (Test-Path $listScript) { python $listScript @args } else { Write-Warning "list_sessions.py not found" }
}

# Hermes 环境与执行
function henv {
    $activationScript = 'D:\tools\hermes-env\Scripts\Activate.ps1'
    if (Test-Path $activationScript) { . $activationScript; return }

    $bundledScripts = Join-Path $env:USERPROFILE '.hermes\hermes-agent\venv\Scripts'
    if (-not (Test-Path $bundledScripts)) { throw 'Hermes virtual environment is not installed.' }
    $env:VIRTUAL_ENV = Split-Path $bundledScripts -Parent
    if (($env:Path -split ';') -notcontains $bundledScripts) { $env:Path = "$bundledScripts;$env:Path" }
}
function hermes-yolo { hermes --yolo @args }
Set-Alias hmy hermes-yolo -ErrorAction SilentlyContinue
Set-Alias hm hermes -ErrorAction SilentlyContinue

# Claude Code YOLO
function claude-yolo { claude --dangerously-skip-permissions @args }
function cmy { claude-yolo @args }
Set-Alias cmy claude-yolo -ErrorAction SilentlyContinue

# Grok CLI YOLO
function grok-yolo { grok --always-approve --permission-mode bypassPermissions @args }
Set-Alias gky grok-yolo -ErrorAction SilentlyContinue
Set-Alias gk grok -ErrorAction SilentlyContinue

# Pi Coding Agent YOLO
function pi-yolo { pi -a @args }
Set-Alias piy pi-yolo -ErrorAction SilentlyContinue

# CodeBuddy 安全包装与 YOLO 模式
function codebuddy {
    $oldNodeOptions = $env:NODE_OPTIONS
    try {
        if ($env:NODE_OPTIONS) {
            $env:NODE_OPTIONS = ($env:NODE_OPTIONS -replace '(?i)--no-deprecation', '').Trim()
        }
        $cmd = Get-Command -CommandType Application codebuddy.cmd -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source -First 1
        if (-not $cmd) { $cmd = 'codebuddy' }
        & $cmd @args
    } finally {
        $env:NODE_OPTIONS = $oldNodeOptions
    }
}
Set-Alias cb codebuddy -ErrorAction SilentlyContinue
Set-Alias cbc codebuddy -ErrorAction SilentlyContinue

function codebuddy-yolo {
    $oldSandbox = $env:CODEBUDDY_IS_SANDBOX
    try {
        $env:CODEBUDDY_IS_SANDBOX = '1'
        codebuddy --dangerously-skip-permissions --permission-mode bypassPermissions --subagent-permission-mode bypassPermissions @args
    } finally {
        $env:CODEBUDDY_IS_SANDBOX = $oldSandbox
    }
}
function cby { codebuddy-yolo @args }
Set-Alias cby codebuddy-yolo -ErrorAction SilentlyContinue
Set-Alias cbcy codebuddy-yolo -ErrorAction SilentlyContinue

# GitHub Copilot CLI
function copilot-yolo { & copilot --allow-all @args }
function cpy { & copilot --allow-all @args }
function cpl { & copilot @args }
Set-Alias cpy copilot-yolo -ErrorAction SilentlyContinue

# Agy / Gemini 多账号切换
function agy-switch {
    param([string]$Name)
    if ([string]::IsNullOrWhiteSpace($Name)) { $Name = Read-Host 'Agy account name' }
    & aga use $Name
}
Set-Alias asw agy-switch -ErrorAction SilentlyContinue
Set-Alias gsw agy-switch -ErrorAction SilentlyContinue

# 常用目录快捷跳转
function cdj { Set-Location 'D:\java_project' -ErrorAction SilentlyContinue; if (-not $?) { Set-Location 'D:\' } }
function cds { Set-Location 'D:\stm-ai-dev-standards' -ErrorAction SilentlyContinue; if (-not $?) { Set-Location 'D:\' } }
function cdd { Set-Location 'D:\' }
function cdc { Set-Location $env:USERPROFILE }

# 激活 Hermes Python 虚拟环境
function henv {
    $activationScript = 'D:\tools\hermes-env\Scripts\Activate.ps1'
    if (Test-Path $activationScript) {
        . $activationScript
        Write-Host "已激活 Hermes 专属环境 (D:\tools\hermes-env)" -ForegroundColor Green
        return
    }
    $bundledScript = Join-Path $env:USERPROFILE '.hermes\hermes-agent\venv\Scripts\Activate.ps1'
    if (Test-Path $bundledScript) {
        . $bundledScript
        Write-Host "已激活 Hermes 自带虚拟环境 ($bundledScript)" -ForegroundColor Green
        return
    }
    Write-Warning "未找到 Hermes 虚拟环境。"
}

# 列出 Codex 会话
function cxl {
    $script = Join-Path $env:USERPROFILE '.codex\scripts\list_sessions.py'
    if (Test-Path $script) { python $script @args } else { Write-Warning "未找到 list_sessions.py: $script" }
}

# ------------------------------------------------------------------------------
# 3. 各 AI CLI 统一更新与批量升级函数
# ------------------------------------------------------------------------------
function Update-VoltaCli {
    param(
        [Parameter(Mandatory = $true)][string]$Package,
        [Parameter(Mandatory = $true)][string]$Command
    )
    $volta = Get-Command volta -ErrorAction SilentlyContinue
    if (-not $volta) { throw 'Volta is not available in PATH.' }

    & $volta install $Package
    if ($LASTEXITCODE -ne 0) { throw "Volta could not update $Package (exit code $LASTEXITCODE)." }

    $cli = Get-Command $Command -ErrorAction SilentlyContinue
    if ($cli) { & $cli --version }
}

function update-codex { Update-VoltaCli -Package '@openai/codex' -Command 'codex' }
function update-claude { Update-VoltaCli -Package '@anthropic-ai/claude-code' -Command 'claude' }
function update-codebuddy {
    $oldNodeOptions = $env:NODE_OPTIONS
    try {
        if ($env:NODE_OPTIONS) {
            $env:NODE_OPTIONS = ($env:NODE_OPTIONS -replace '(?i)--no-deprecation', '').Trim()
        }
        Update-VoltaCli -Package '@tencent-ai/codebuddy-code' -Command 'codebuddy'
    } finally {
        $env:NODE_OPTIONS = $oldNodeOptions
    }
}
function update-grok {
    $grok = Get-Command grok -ErrorAction SilentlyContinue
    if (-not $grok) { throw 'Grok is not available in PATH.' }
    & $grok update
    if ($LASTEXITCODE -ne 0) { Write-Warning "Grok update returned exit code $LASTEXITCODE." }
    & $grok --version
}
function update-pi {
    $pi = Get-Command pi -ErrorAction SilentlyContinue
    if (-not $pi) {
        Update-VoltaCli -Package '@earendil-works/pi-coding-agent' -Command 'pi'
        return
    }
    & $pi update
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "pi update returned exit code $LASTEXITCODE, falling back to Volta..."
        Update-VoltaCli -Package '@earendil-works/pi-coding-agent' -Command 'pi'
    } else {
        & $pi --version
    }
}
function update-kimi {
    $uv = Get-Command uv -ErrorAction SilentlyContinue
    if (-not $uv) { throw 'uv is not available in PATH.' }
    & $uv tool upgrade kimi-cli
    if ($LASTEXITCODE -ne 0) { throw "Kimi CLI update failed (exit code $LASTEXITCODE)." }
    $kimi = Get-Command kimi -ErrorAction SilentlyContinue
    if ($kimi) { & $kimi --version }
}
function update-herdr {
    $herdr = Get-Command herdr -ErrorAction SilentlyContinue
    if (-not $herdr) { throw 'Herdr is not available in PATH.' }
    & $herdr update
    if ($LASTEXITCODE -ne 0) { Write-Warning "Herdr update returned exit code $LASTEXITCODE." }
    & $herdr --version
}
function update-playwright {
    Update-VoltaCli -Package '@playwright/test' -Command 'playwright'
    Update-VoltaCli -Package '@playwright/mcp' -Command 'playwright-mcp'
}
function update-agy {
    $agy = Get-Command agy -ErrorAction SilentlyContinue
    if (-not $agy) { throw 'Agy is not available in PATH.' }
    & $agy update
    if ($LASTEXITCODE -ne 0) { throw "Agy update failed (exit code $LASTEXITCODE)." }
    & $agy --version
}
function update-hermes {
    $activationScript = 'D:\tools\hermes-env\Scripts\Activate.ps1'
    if (Test-Path $activationScript) { . $activationScript }

    $hermes = Get-Command hermes -ErrorAction SilentlyContinue
    if (-not $hermes) {
        $bundledHermes = Join-Path $env:USERPROFILE '.hermes\hermes-agent\venv\Scripts\hermes.exe'
        if (-not (Test-Path $bundledHermes)) { throw 'Hermes is not installed.' }
        & $bundledHermes update
    } else {
        & $hermes update
    }
    if ($LASTEXITCODE -ne 0) { throw "Hermes update failed (exit code $LASTEXITCODE)." }
}
function update-gemini {
    Update-VoltaCli -Package '@google/gemini-cli' -Command 'gemini'
}
function update-copilot {
    Update-VoltaCli -Package '@github/copilot' -Command 'copilot'
}
function update-dsh {
    Update-VoltaCli -Package '@deepseek-ai/dsh' -Command 'dsh'
    update-dafeiyu
}
function update-dafeiyu {
    $dsh = Get-Command dsh -ErrorAction SilentlyContinue
    if (-not $dsh) { throw 'dsh is not installed.' }
    & $dsh plugin --profile web update dsh-dafeiyu
}

# 全量一键批量升级
function update-ai-clis {
    $updates = @(
        'update-codex',
        'update-claude',
        'update-codebuddy',
        'update-grok',
        'update-pi',
        'update-copilot',
        'update-hermes',
        'update-kimi',
        'update-agy',
        'update-dsh',
        'update-herdr',
        'update-playwright'
    )
    $failures = [System.Collections.Generic.List[string]]::new()
    foreach ($update in $updates) {
        try {
            Write-Host "`n==> $update" -ForegroundColor Cyan
            & $update
        } catch {
            $failures.Add("${update}: $($_.Exception.Message)")
            Write-Warning $failures[$failures.Count - 1]
        }
    }
    if ($failures.Count -gt 0) { throw "Completed with $($failures.Count) failure(s): $($failures -join '; ')" }
    Write-Host "`nAll AI CLIs are up to date." -ForegroundColor Green
}

# 统一更新快捷别名表
Set-Alias up-cx update-codex -ErrorAction SilentlyContinue
Set-Alias up-codex update-codex -ErrorAction SilentlyContinue
Set-Alias cx-up update-codex -ErrorAction SilentlyContinue
Set-Alias update-cx update-codex -ErrorAction SilentlyContinue

Set-Alias up-cc update-claude -ErrorAction SilentlyContinue
Set-Alias up-claude update-claude -ErrorAction SilentlyContinue
Set-Alias update-cc update-claude -ErrorAction SilentlyContinue

Set-Alias up-cb update-codebuddy -ErrorAction SilentlyContinue
Set-Alias up-cbc update-codebuddy -ErrorAction SilentlyContinue
Set-Alias up-codebuddy update-codebuddy -ErrorAction SilentlyContinue
Set-Alias cb-up update-codebuddy -ErrorAction SilentlyContinue
Set-Alias update-cb update-codebuddy -ErrorAction SilentlyContinue

Set-Alias up-hm update-hermes -ErrorAction SilentlyContinue
Set-Alias up-hermes update-hermes -ErrorAction SilentlyContinue
Set-Alias update-hm update-hermes -ErrorAction SilentlyContinue

Set-Alias up-gk update-grok -ErrorAction SilentlyContinue
Set-Alias up-grok update-grok -ErrorAction SilentlyContinue
Set-Alias update-gk update-grok -ErrorAction SilentlyContinue

Set-Alias up-pi update-pi -ErrorAction SilentlyContinue
Set-Alias up-km update-kimi -ErrorAction SilentlyContinue
Set-Alias up-kimi update-kimi -ErrorAction SilentlyContinue
Set-Alias update-km update-kimi -ErrorAction SilentlyContinue

Set-Alias up-hdr update-herdr -ErrorAction SilentlyContinue
Set-Alias up-herdr update-herdr -ErrorAction SilentlyContinue
Set-Alias update-hdr update-herdr -ErrorAction SilentlyContinue

Set-Alias up-agy update-agy -ErrorAction SilentlyContinue
Set-Alias up-pw update-playwright -ErrorAction SilentlyContinue
Set-Alias up-playwright update-playwright -ErrorAction SilentlyContinue
Set-Alias update-pw update-playwright -ErrorAction SilentlyContinue

Set-Alias up-gemini update-gemini -ErrorAction SilentlyContinue
Set-Alias up-cp update-copilot -ErrorAction SilentlyContinue
Set-Alias up-copilot update-copilot -ErrorAction SilentlyContinue
Set-Alias update-cp update-copilot -ErrorAction SilentlyContinue
Set-Alias update-copilot update-copilot -ErrorAction SilentlyContinue

Set-Alias up-dsh update-dsh -ErrorAction SilentlyContinue
Set-Alias update-dsh update-dsh -ErrorAction SilentlyContinue
Set-Alias up-dafeiyu update-dafeiyu -ErrorAction SilentlyContinue
Set-Alias up-dfy update-dafeiyu -ErrorAction SilentlyContinue
Set-Alias update-dafeiyu update-dafeiyu -ErrorAction SilentlyContinue

Set-Alias up-ai update-ai-clis -ErrorAction SilentlyContinue
Set-Alias up-all update-ai-clis -ErrorAction SilentlyContinue
Set-Alias update-all update-ai-clis -ErrorAction SilentlyContinue

# ------------------------------------------------------------------------------
# 4. 终端窗口与标题同步 (保持为当前目录名)
# ------------------------------------------------------------------------------
function prompt {
    $loc = Get-Location
    $dirName = Split-Path -Leaf $loc.Path
    if ([string]::IsNullOrWhiteSpace($dirName)) { $dirName = $loc.Path }
    $Host.UI.RawUI.WindowTitle = $dirName
    return "PS $($loc.Path)> "
}

function agy {
    $loc = Get-Location
    $dirName = Split-Path -Leaf $loc.Path
    if ([string]::IsNullOrWhiteSpace($dirName)) { $dirName = $loc.Path }
    $Host.UI.RawUI.WindowTitle = $dirName
    try {
        $realAgy = (Get-Command -CommandType Application agy.exe -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source -First 1)
        if ($realAgy) {
            & $realAgy @args
        } else {
            & agy.exe @args
        }
    } finally {
        $locAfter = Get-Location
        $dirAfter = Split-Path -Leaf $locAfter.Path
        if ([string]::IsNullOrWhiteSpace($dirAfter)) { $dirAfter = $locAfter.Path }
        $Host.UI.RawUI.WindowTitle = $dirAfter
    }
}

$aiCliShellRoot = $PSScriptRoot
$legacyShortcuts = Join-Path $aiCliShellRoot 'shortcuts.legacy.ps1'
if (Test-Path $legacyShortcuts) { . $legacyShortcuts }
$managedShortcuts = Join-Path $aiCliShellRoot 'managed.ps1'
if (Test-Path $managedShortcuts) { . $managedShortcuts }
