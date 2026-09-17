<#
.SYNOPSIS
    AI CLI Toolkit - 批量升级所有 AI CLI 工具 (Windows)
#>
[CmdletBinding()]
param(
    [string]$SpecificCli = ''
)

$shortcutsPath = Join-Path $env:USERPROFILE '.ai-cli\shell\shortcuts.ps1'
if (Test-Path $shortcutsPath) {
    . $shortcutsPath
} else {
    $fallback = Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'shell\shortcuts.ps1'
    if (Test-Path $fallback) { . $fallback }
}

if ($SpecificCli) {
    $fnName = "update-$SpecificCli"
    if (Get-Command $fnName -ErrorAction SilentlyContinue) {
        Write-Host "==> 正在执行 $fnName..." -ForegroundColor Cyan
        & $fnName
    } else {
        Write-Warning "未找到更新命令: $fnName"
    }
} else {
    update-ai-clis
}
