<#
.SYNOPSIS
    AI CLI Toolkit - 各 AI CLI 工具安装器 (Windows)
.DESCRIPTION
    自动检测底座依赖（Volta、Node.js LTS、uv），若缺失则自动安装，随后批量或指定安装/更新各 AI CLI 工具。
#>
[CmdletBinding()]
param(
    [string[]]$Clis = @('all'),
    [switch]$CheckOnly
)

$ErrorActionPreference = 'Continue'
Write-Host "==> [CLI Install] 开始检查底层运行时环境与 AI CLI 工具集 (Windows)..." -ForegroundColor Cyan

# ------------------------------------------------------------------------------
# 1. 核心底座依赖自动检测与安装 (Volta + Node.js LTS + uv)
# ------------------------------------------------------------------------------
function Ensure-VoltaAndNode {
    Write-Host "--> [底座检查] 检查 Volta 与 Node.js 运行时..." -ForegroundColor Cyan

    $volta = Get-Command volta -ErrorAction SilentlyContinue
    if (-not $volta) {
        $commonVoltaPaths = @(
            'C:\Program Files\Volta\volta.exe',
            (Join-Path $env:LOCALAPPDATA 'Volta\bin\volta.exe')
        )
        foreach ($p in $commonVoltaPaths) {
            if (Test-Path $p) {
                $voltaDir = Split-Path $p -Parent
                $env:Path = "$voltaDir;$env:Path"
                $volta = Get-Command volta -ErrorAction SilentlyContinue
                break
            }
        }
    }

    if (-not $volta) {
        if ($CheckOnly) {
            Write-Warning "    [MISSING] 未检测到 Volta。"
            return
        }
        Write-Host "    [!] 未检测到 Volta，正在自动尝试安装 Volta..." -ForegroundColor Yellow
        $winget = Get-Command winget -ErrorAction SilentlyContinue
        if ($winget) {
            Write-Host "    -> 通过 winget 自动安装 Volta.Volta..." -ForegroundColor Gray
            & winget install Volta.Volta --silent --accept-package-agreements --accept-source-agreements
        } else {
            Write-Host "    -> winget 不可用，尝试从 GitHub 下载官方 MSI 安装包..." -ForegroundColor Gray
            try {
                $msiUrl = "https://github.com/volta-cli/volta/releases/latest/download/volta-2.0.2-windows-x86_64.msi"
                $tempMsi = Join-Path $env:TEMP 'volta-installer.msi'
                [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
                Invoke-WebRequest -Uri $msiUrl -OutFile $tempMsi
                Start-Process msiexec.exe -ArgumentList "/i `"$tempMsi`" /qn /norestart" -Wait
                Remove-Item $tempMsi -Force -ErrorAction SilentlyContinue
            } catch {
                Write-Warning "Volta 自动下载失败: $_"
            }
        }

        # 刷新当前进程 PATH
        $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
        $machinePath = [Environment]::GetEnvironmentVariable('Path', 'Machine')
        $env:Path = "$userPath;$machinePath;$env:LOCALAPPDATA\Volta\bin;C:\Program Files\Volta;$env:Path"
        $volta = Get-Command volta -ErrorAction SilentlyContinue
        if ($volta) {
            Write-Host "    [OK] Volta 自动安装成功: $($volta.Source)" -ForegroundColor Green
        } else {
            Write-Warning "Volta 安装后需重新打开终端。手动安装地址: https://volta.sh"
            return
        }
    } else {
        $ver = (& volta --version 2>&1 | Select-Object -First 1)
        Write-Host "    [OK] Volta 已就绪: $($volta.Source) (v$ver)" -ForegroundColor Green
    }

    # 检查 Node.js 运行时
    $node = Get-Command node -ErrorAction SilentlyContinue
    $needNode = $false
    if (-not $node) {
        $needNode = $true
    } else {
        $managedNode = (& volta which node 2>$null)
        if (-not $managedNode) {
            $needNode = $true
        }
    }

    if ($needNode) {
        if ($CheckOnly) {
            Write-Warning "    [MISSING] 未检测到 Volta 托管的 Node.js 环境。"
            return
        }
        Write-Host "    [!] 正在通过 Volta 自动安装 Node.js LTS (v22)..." -ForegroundColor Yellow
        & volta install node@22
        & volta install npm@latest
        $node = Get-Command node -ErrorAction SilentlyContinue
        if ($node) {
            Write-Host "    [OK] Node.js 自动安装就绪: $(& node -v)" -ForegroundColor Green
        }
    } else {
        Write-Host "    [OK] Node.js 运行时已就绪: $(& node -v)" -ForegroundColor Green
    }

    # 检查 uv
    $uv = Get-Command uv -ErrorAction SilentlyContinue
    if (-not $uv -and -not $CheckOnly) {
        Write-Host "    [!] 未检测到 uv，尝试自动安装..." -ForegroundColor Yellow
        $winget = Get-Command winget -ErrorAction SilentlyContinue
        if ($winget) {
            & winget install astral-sh.uv --silent --accept-package-agreements --accept-source-agreements
            $env:Path = "$env:USERPROFILE\.local\bin;$env:Path"
        }
    }
}

Ensure-VoltaAndNode

# ------------------------------------------------------------------------------
# 2. 定义各 CLI 的安装描述清单
# ------------------------------------------------------------------------------
$volta = Get-Command volta -ErrorAction SilentlyContinue
$uv = Get-Command uv -ErrorAction SilentlyContinue
$npm = Get-Command npm -ErrorAction SilentlyContinue

$cliRegistry = @{
    'copilot' = @{
        'Name' = 'GitHub Copilot CLI';
        'Package' = '@github/copilot';
        'Type' = 'volta';
        'Command' = 'copilot'
    };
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
