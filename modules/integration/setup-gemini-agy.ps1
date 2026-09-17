<#
.SYNOPSIS
    AI CLI Toolkit - 配置 Gemini 与 Agy (Antigravity) 技能纳管与多账号环境
.DESCRIPTION
    配置 Google Gemini CLI 与 Agy 的统一 Skills 发现机制，支持 cc-switch 集中分发，并注入多账号切换工具 aga。
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
Write-Host "==> [Integration] 配置 Gemini 与 Agy 技能统一发现机制..." -ForegroundColor Cyan

# 1. 确保 Gemini Skills 目录存在
$geminiSkillsDir = Join-Path $env:USERPROFILE '.gemini\skills'
New-Item -ItemType Directory -Force -Path $geminiSkillsDir | Out-Null
Write-Host "    [OK] 已就绪 Gemini/Agy 共享技能根目录: $geminiSkillsDir" -ForegroundColor Green

# 2. 校验 Agy 运行环境与发现路径
$agyCmd = Get-Command agy.exe -ErrorAction SilentlyContinue
if ($agyCmd) {
    Write-Host "    [OK] 检测到 Agy 可执行文件: $($agyCmd.Source)" -ForegroundColor Green
} else {
    Write-Warning "未在 PATH 中检测到 agy.exe，请确保 Google Antigravity CLI 安装在标准路径。"
}

# 3. 校验多账号切换工具 (aga)
$agaCmd = Get-Command aga -ErrorAction SilentlyContinue
if ($agaCmd) {
    Write-Host "    [OK] 检测到 Agy 多账号切换工具 (aga): $($agaCmd.Source)" -ForegroundColor Green
} else {
    Write-Host "    [INFO] 可通过 'asw <name>' 或 'gsw <name>' 快速切换 Agy/Gemini 账号。" -ForegroundColor Gray
}

Write-Host "==> [Integration] Gemini & Agy 技能桥接配置就绪！" -ForegroundColor Green
