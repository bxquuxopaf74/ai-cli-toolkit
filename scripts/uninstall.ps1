<#
.SYNOPSIS
    AI CLI Toolkit - 主卸载器 (Windows PowerShell)
.DESCRIPTION
    支持全量清理或指定模块卸载，恢复 Profile 与环境变量。
#>
[CmdletBinding()]
param(
    [switch]$All,
    [switch]$PowerShellOnly,
    [switch]$WslOnly
)

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
$modulesDir = Join-Path $projectRoot 'modules'

Write-Host "============================================================" -ForegroundColor Yellow
Write-Host "        AI CLI Toolkit - 环境卸载与清理程序                 " -ForegroundColor Yellow
Write-Host "============================================================`n" -ForegroundColor Yellow

function Clean-PowerShell {
    $script = Join-Path $modulesDir 'powershell\uninstall-ps.ps1'
    if (Test-Path $script) { & $script }
}

function Clean-Wsl {
    $script = Join-Path $modulesDir 'wsl\uninstall-wsl.sh'
    if (Test-Path $script) {
        $wslPath = (& wsl.exe -e wslpath -u ($script -replace '\\', '/') 2>$null).Trim()
        if ($wslPath) {
            Write-Host "`n==> 正在派发到 WSL 执行卸载..." -ForegroundColor Cyan
            & wsl.exe -e bash "$wslPath"
        }
    }
}

if ($PowerShellOnly) {
    Clean-PowerShell
} elseif ($WslOnly) {
    Clean-Wsl
} else {
    Clean-PowerShell
    Clean-Wsl
}

Write-Host "`n[DONE] 卸载流程完成。" -ForegroundColor Green
