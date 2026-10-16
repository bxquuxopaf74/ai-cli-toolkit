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

# 2. Deploy managed shortcuts first, preserving local legacy content.
$previousToolkitHome = $env:AI_CLI_TOOLKIT_HOME
try {
    $env:AI_CLI_TOOLKIT_HOME = $TargetDir
    & node (Join-Path $toolkitRoot "tools\install-shortcuts.mjs")
} finally { $env:AI_CLI_TOOLKIT_HOME = $previousToolkitHome }
if ($LASTEXITCODE -ne 0) { throw "Managed shortcuts installation failed." }

# Auxiliary bin/tools files are also deployed by the ownership-aware installer.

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

$psLoader = ". '$targetShell\shortcuts.ps1' # ai-cli-toolkit`r`n"
$loaderLiteral = ". '$targetShell\shortcuts.ps1'"
$loaderPattern = '(?m)^' + [regex]::Escape($loaderLiteral) + '(?: # ai-cli-toolkit)?\r?\n?'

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
