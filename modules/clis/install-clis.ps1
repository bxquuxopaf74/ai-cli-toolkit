<#
.SYNOPSIS
    AI CLI Toolkit - 各 AI CLI 工具安装器 (Windows)
.DESCRIPTION
    检测并安装/修复本机 AI CLI 工具集（支持 Codex, Claude, CodeBuddy, Grok, Pi, Hermes, Kimi, Agy, Playwright, Herdr）。
#>
[CmdletBinding()]
param(
    [string[]]$Clis = @('all'),
    [switch]$CheckOnly
)

$ErrorActionPreference = 'Continue'
Write-Host "==> [CLI Install] 开始检查并安装 AI CLI 工具集 (Windows)..." -ForegroundColor Cyan

# 1. 检测核心底座包管理器
$volta = Get-Command volta -ErrorAction SilentlyContinue
$uv = Get-Command uv -ErrorAction SilentlyContinue
$npm = Get-Command npm -ErrorAction SilentlyContinue

if (-not $volta) {
    Write-Warning "[WARN] 未检测到 Volta。推荐使用 Volta 统一管理 Node 与全局 AI CLI 工具。"
    Write-Host "       Volta 安装方式: winget install Volta.Volta 或访问 https://volta.sh" -ForegroundColor Yellow
}

# 2. 定义各 CLI 的安装描述清单
$cliRegistry = @{
    'codex' = @{
        'Name' = 'OpenAI Codex';
        'Package' = '@openai/codex';
        'Type' = 'volta';
        'Command' = 'codex'
    };
    'claude' = @{
        'Name' = 'Anthropic Claude Code';
        'Package' = '@anthropic-ai/claude-code';
        'Type' = 'volta';
        'Command' = 'claude'
    };
    'codebuddy' = @{
        'Name' = 'Tencent CodeBuddy';
        'Package' = '@tencent-ai/codebuddy-code';
        'Type' = 'volta';
        'Command' = 'codebuddy'
    };
    'pi' = @{
        'Name' = 'Pi Coding Agent';
        'Package' = '@earendil-works/pi-coding-agent';
        'Type' = 'volta';
        'Command' = 'pi'
    };
    'gemini' = @{
        'Name' = 'Google Gemini CLI';
        'Package' = '@google/gemini-cli';
        'Type' = 'volta';
        'Command' = 'gemini'
    };
    'playwright' = @{
        'Name' = 'Playwright Test & MCP';
        'Packages' = @('@playwright/test', '@playwright/mcp');
        'Type' = 'volta_multi';
        'Command' = 'playwright'
    };
    'kimi' = @{
        'Name' = 'Kimi CLI';
        'Tool' = 'kimi-cli';
        'Type' = 'uv';
        'Command' = 'kimi'
    };
    'herdr' = @{
        'Name' = 'Herdr 多 Agent 编排终端';
        'Type' = 'self_update';
        'Command' = 'herdr'
    };
    'agy' = @{
        'Name' = 'Google Antigravity CLI (Agy)';
        'Type' = 'self_update';
        'Command' = 'agy'
    };
    'hermes' = @{
        'Name' = 'Hermes Agent';
        'Type' = 'self_update';
        'Command' = 'hermes'
    }
}

$targetClis = if ($Clis -contains 'all') { $cliRegistry.Keys } else { $Clis }

foreach ($key in $targetClis) {
    if (-not $cliRegistry.ContainsKey($key)) {
        Write-Warning "未知的 CLI 名称: $key"
        continue
    }
    $info = $cliRegistry[$key]
    $cmd = Get-Command $info['Command'] -ErrorAction SilentlyContinue

    if ($cmd) {
        $ver = ''
        try { $ver = (& $cmd.Source --version 2>&1 | Select-Object -First 1) } catch {}
        Write-Host "    [EXIST] $($info['Name']) 已安装: $($cmd.Source) ($ver)" -ForegroundColor Green
        if ($CheckOnly) { continue }
    } else {
        Write-Host "    [MISSING] $($info['Name']) 未安装" -ForegroundColor Yellow
        if ($CheckOnly) { continue }
    }

    # 执行安装
    switch ($info['Type']) {
        'volta' {
            if ($volta) {
                Write-Host "    -> 正在通过 Volta 安装 $($info['Package'])..." -ForegroundColor Gray
                & $volta install $info['Package']
            } elseif ($npm) {
                Write-Host "    -> Volta 未找到，尝试通过 npm 全局安装 $($info['Package'])..." -ForegroundColor Gray
                & $npm install -g $info['Package']
            }
        }
        'volta_multi' {
            if ($volta) {
                foreach ($pkg in $info['Packages']) {
                    Write-Host "    -> 正在通过 Volta 安装 $pkg..." -ForegroundColor Gray
                    & $volta install $pkg
                }
            }
        }
        'uv' {
            if ($uv) {
                Write-Host "    -> 正在通过 uv tool 安装 $($info['Tool'])..." -ForegroundColor Gray
                & $uv tool install $info['Tool'] --upgrade
            }
        }
        'self_update' {
            if ($cmd) {
                Write-Host "    -> 检测更新 $($info['Name'])..." -ForegroundColor Gray
                try { & $cmd.Source update } catch {}
            } else {
                Write-Host "    [INFO] $($info['Name']) 需从官方安装包获取，安装后支持通过 'up-$key' 自动升级。" -ForegroundColor Cyan
            }
        }
    }
}

Write-Host "==> [CLI Install] CLI 状态与安装流程完成！" -ForegroundColor Green
