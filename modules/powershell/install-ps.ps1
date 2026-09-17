<#
.SYNOPSIS
    AI CLI Toolkit - PowerShell 环境独立安装器
.DESCRIPTION
    配置 Windows PowerShell 环境：部署 shortcuts.ps1、PATH 注入、Profile 挂载与编码初始化。
#>
[CmdletBinding()]
param(
    [string]$TargetDir = (Join-Path $env:USERPROFILE '.ai-cli'),
    [switch]$Force
)

$ErrorActionPreference = 'Stop'
$toolkitRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent

Write-Host "==> [PowerShell] 正在初始化 Windows PowerShell 环境..." -ForegroundColor Cyan

# 1. 确保目标目录结构
$targetShell = Join-Path $TargetDir 'shell'
$targetBin = Join-Path $TargetDir 'bin'
$targetTools = Join-Path $TargetDir 'tools'
New-Item -ItemType Directory -Force -Path $targetShell, $targetBin, $targetTools | Out-Null

# 2. 同步 shortcuts.ps1 与 bin、tools
$sourceShortcuts = Join-Path $toolkitRoot 'shell\shortcuts.ps1'
$sourceBin = Join-Path $toolkitRoot 'bin'
$sourceTools = Join-Path $toolkitRoot 'tools'

if (Test-Path $sourceShortcuts) {
    Copy-Item -LiteralPath $sourceShortcuts -Destination (Join-Path $targetShell 'shortcuts.ps1') -Force
    Write-Host "    [OK] 已部署 shortcuts.ps1 -> $targetShell" -ForegroundColor Green
} else {
    throw "Source shortcuts.ps1 not found at $sourceShortcuts"
}

if (Test-Path $sourceBin) {
    Copy-Item -Path (Join-Path $sourceBin '*') -Destination $targetBin -Recurse -Force
    Write-Host "    [OK] 已部署 bin 跨端启动工具 -> $targetBin" -ForegroundColor Green
}

if (Test-Path $sourceTools) {
    Copy-Item -Path (Join-Path $sourceTools '*') -Destination $targetTools -Recurse -Force
    Write-Host "    [OK] 已部署 tools 核心辅助组件 (如 agy_accounts.py) -> $targetTools" -ForegroundColor Green
}

# 3. 注入用户级 PATH
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if (($userPath -split ';') -notcontains $targetBin) {
    $newUserPath = (@($userPath, $targetBin) | Where-Object { [string]::IsNullOrWhiteSpace($_) -eq $false }) -join ';'
    [Environment]::SetEnvironmentVariable('Path', $newUserPath, 'User')
    Write-Host "    [OK] 已将 $targetBin 注入用户级 PATH 环境变量" -ForegroundColor Green
}
if (($env:Path -split ';') -notcontains $targetBin) {
    $env:Path = "$targetBin;$env:Path"
}

# 4. 挂载到 PowerShell Profile
$psProfiles = @(
    (Join-Path $env:USERPROFILE 'Documents\PowerShell\Microsoft.PowerShell_profile.ps1'),
    (Join-Path $env:USERPROFILE 'Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1')
)

$psLoader = ". '$targetShell\shortcuts.ps1'`r`n"
$loaderPattern = '(?m)^.*\.ai-cli[\\/]+shell[\\/]+shortcuts\.ps1.*\r?\n?'

foreach ($profilePath in $psProfiles) {
    $profileDir = Split-Path $profilePath -Parent
    if (-not (Test-Path $profileDir)) {
        New-Item -ItemType Directory -Force -Path $profileDir | Out-Null
    }

    $content = ''
    if (Test-Path $profilePath) {
        $content = Get-Content -LiteralPath $profilePath -Raw
        $backupPath = "$profilePath.bak-ai-cli"
        if (-not (Test-Path $backupPath)) {
            Copy-Item -LiteralPath $profilePath -Destination $backupPath -Force
        }
    }

    if ($content -match $loaderPattern) {
        $content = $content -replace $loaderPattern, $psLoader
    } else {
        if ($content -and -not $content.EndsWith("`n")) { $content += "`r`n" }
        $content += $psLoader
    }

    [System.IO.File]::WriteAllText($profilePath, $content, [System.Text.UTF8Encoding]::new($false))
    Write-Host "    [OK] 已挂载快捷命令加载器 -> $profilePath" -ForegroundColor Green
}

Write-Host "==> [PowerShell] 安装配置完成！新开 PowerShell 或执行 . `$PROFILE 即可生效。" -ForegroundColor Green
