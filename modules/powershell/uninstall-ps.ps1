<#
.SYNOPSIS
    AI CLI Toolkit - PowerShell 环境卸载器
.DESCRIPTION
    恢复 Windows PowerShell Profile、清理注入的 PATH 环境变量与快捷命令挂载。
#>
[CmdletBinding()]
param(
    [string]$TargetDir = (Join-Path $env:USERPROFILE '.ai-cli')
)

$ErrorActionPreference = 'Stop'
Write-Host "==> [PowerShell] 正在清理 PowerShell 环境配置..." -ForegroundColor Cyan

$targetBin = Join-Path $TargetDir 'bin'

# 1. 从用户级 PATH 中移除
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if ($userPath) {
    $pathParts = $userPath -split ';' | Where-Object { $_ -and ($_ -ne $targetBin) -and ($_ -ne "$targetBin\") }
    [Environment]::SetEnvironmentVariable('Path', ($pathParts -join ';'), 'User')
    Write-Host "    [OK] 已从用户 PATH 中移除: $targetBin" -ForegroundColor Green
}

# 2. 清理 PowerShell Profile 加载代码
$psProfiles = @(
    (Join-Path $env:USERPROFILE 'Documents\PowerShell\Microsoft.PowerShell_profile.ps1'),
    (Join-Path $env:USERPROFILE 'Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1')
)

$loaderPattern = '(?m)^.*\.ai-cli[\\/]+shell[\\/]+shortcuts\.ps1.*\r?\n?'

foreach ($profilePath in $psProfiles) {
    if (Test-Path $profilePath) {
        $content = Get-Content -LiteralPath $profilePath -Raw
        if ($content -match $loaderPattern) {
            $content = $content -replace $loaderPattern, ''
            [System.IO.File]::WriteAllText($profilePath, $content, [System.Text.UTF8Encoding]::new($false))
            Write-Host "    [OK] 已从 Profile 移除挂载指令: $profilePath" -ForegroundColor Green
        }
    }
}

Write-Host "==> [PowerShell] 卸载完成！环境已恢复初始状态。" -ForegroundColor Green
