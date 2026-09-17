<#
.SYNOPSIS
    AI CLI Toolkit - 主安装器 (Windows PowerShell)
.DESCRIPTION
    支持交互式自选菜单与静默参数模式，提供 PowerShell/WSL 快捷命令、CLI 工具集及 cc-switch 双端同步安装。
.PARAMETER All
    全量执行所有配置项（推荐）。
.PARAMETER PowerShellOnly
    仅配置 Windows PowerShell 环境。
.PARAMETER WslOnly
    仅配置 WSL Ubuntu 环境。
.PARAMETER ClisOnly
    仅检查并安装 AI CLI 工具集。
.PARAMETER CcSwitchOnly
    仅配置 cc-switch 技能双端同步与软链接。
.PARAMETER VerifyOnly
    仅运行双端环境一致性健康检查。
.PARAMETER Unattended
    无人值守模式，不进行交互询问。
#>
[CmdletBinding()]
param(
    [switch]$All,
    [switch]$PowerShellOnly,
    [switch]$WslOnly,
    [switch]$ClisOnly,
    [switch]$CcSwitchOnly,
    [switch]$VerifyOnly,
    [switch]$Unattended
)

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
$modulesDir = Join-Path $projectRoot 'modules'

function Show-Header {
    try { [Console]::Clear() } catch {}
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host "        AI CLI Toolkit - 环境治理与双端协同安装器           " -ForegroundColor Cyan
    Write-Host "        (作为 herdr-toolkit 与多 Agent 开发前置底座)        " -ForegroundColor DarkGray
    Write-Host "============================================================`n" -ForegroundColor Cyan
}

function Step-PowerShell {
    $script = Join-Path $modulesDir 'powershell\install-ps.ps1'
    if (Test-Path $script) { & $script }
}

function Step-Wsl {
    $script = Join-Path $modulesDir 'wsl\install-wsl.sh'
    if (Test-Path $script) {
        $wslPath = (& wsl.exe -e wslpath -u ($script -replace '\\', '/') 2>$null).Trim()
        if ($wslPath) {
            Write-Host "`n==> 正在派发到 WSL 执行安装..." -ForegroundColor Cyan
            & wsl.exe -e bash "$wslPath"
        }
    }
}

function Step-Clis {
    $script = Join-Path $modulesDir 'clis\install-clis.ps1'
    if (Test-Path $script) { & $script }
}

function Step-CcSwitch {
    $script = Join-Path $modulesDir 'integration\setup-cc-switch-sync.ps1'
    if (Test-Path $script) { & $script }
    $scriptAgy = Join-Path $modulesDir 'integration\setup-gemini-agy.ps1'
    if (Test-Path $scriptAgy) { & $scriptAgy }
}

function Step-Verify {
    $script = Join-Path $modulesDir 'integration\verify-dual-env.py'
    if (Test-Path $script) { & python $script }
}

# 1. 命令行参数驱动模式
$flagKeys = @('All', 'PowerShellOnly', 'WslOnly', 'ClisOnly', 'CcSwitchOnly', 'VerifyOnly')
$hasFlags = ($flagKeys | Where-Object { $PSBoundParameters.ContainsKey($_) }).Count -gt 0

if ($hasFlags) {
    Show-Header
    if ($All) {
        Step-PowerShell
        Step-Wsl
        Step-Clis
        Step-CcSwitch
        Step-Verify
    } else {
        if ($PowerShellOnly) { Step-PowerShell }
        if ($WslOnly) { Step-Wsl }
        if ($ClisOnly) { Step-Clis }
        if ($CcSwitchOnly) { Step-CcSwitch }
        if ($VerifyOnly) { Step-Verify }
    }
    Write-Host "`n[DONE] 命令行参数指定任务执行完成！" -ForegroundColor Green
    exit 0
}

# 2. 交互式选择菜单模式
Show-Header
Write-Host "请选择需要执行的安装或配置操作 (可按需自由自选):`n" -ForegroundColor Yellow
Write-Host "  [1] 全量安装 (Full Setup，包含下述所有配置，推荐)" -ForegroundColor White
Write-Host "  [2] 仅配置 Windows PowerShell 快捷命令与 Profile" -ForegroundColor White
Write-Host "  [3] 仅配置 WSL Ubuntu 快捷命令与 .bash_aliases" -ForegroundColor White
Write-Host "  [4] 检查并安装 AI CLI 工具集 (Volta/uv/Node)" -ForegroundColor White
Write-Host "  [5] 配置 cc-switch 双端技能同步与 Gemini/Agy 桥接" -ForegroundColor White
Write-Host "  [6] 仅执行双端环境健康检查 (Health Check)" -ForegroundColor White
Write-Host "  [0] 退出安装`n" -ForegroundColor DarkGray

$choice = Read-Host "请输入数字选项 [默认 1]"
if ([string]::IsNullOrWhiteSpace($choice)) { $choice = '1' }

switch ($choice) {
    '1' {
        Step-PowerShell
        Step-Wsl
        Step-Clis
        Step-CcSwitch
        Step-Verify
    }
    '2' { Step-PowerShell }
    '3' { Step-Wsl }
    '4' { Step-Clis }
    '5' { Step-CcSwitch }
    '6' { Step-Verify }
    '0' {
        Write-Host "已退出安装。" -ForegroundColor Gray
        exit 0
    }
    default {
        Write-Warning "无效输入，退出。"
        exit 1
    }
}

Write-Host "`n============================================================" -ForegroundColor Green
Write-Host "            AI CLI Toolkit 安装/配置流程完成！              " -ForegroundColor Green
Write-Host "============================================================" -ForegroundColor Green
