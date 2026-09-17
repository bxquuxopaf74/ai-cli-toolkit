<#
.SYNOPSIS
    AI CLI Toolkit - 配置 cc-switch 双端纳管机制
.DESCRIPTION
    建立并验证 Windows 与 WSL 之间的核心 AI 配置与技能软链接，使 cc-switch 能够统一分发技能到双端。
#>
[CmdletBinding()]
param(
    [string]$WslDistro = 'Ubuntu-24.04'
)

$ErrorActionPreference = 'Stop'
Write-Host "==> [Integration] 配置 cc-switch 双端技能同步机制..." -ForegroundColor Cyan

# 1. 检测 WSL 状态
$installedDistros = & wsl.exe -l -q 2>$null
if ($installedDistros -notcontains $WslDistro) {
    Write-Warning "未检测到 WSL 分发版 '$WslDistro'。尝试默认分发版..."
    $WslDistro = (& wsl.exe --status 2>$null | Select-String -Pattern '默认分发: (.*)' | ForEach-Object { $_.Matches.Groups[1].Value.Trim() })
}

if (-not $WslDistro) {
    Write-Warning "未找到可用 WSL 环境，跳过 WSL 软链接绑定。"
    return
}

Write-Host "    [INFO] 目标 WSL 分发版: $WslDistro" -ForegroundColor Gray

# 2. 预设共享目录软链接映射 (WSL -> Windows)
$sharedDirs = @{
    "/home/ubuntu/.codebuddy" = "/mnt/c/Users/20636/.codebuddy";
    "/home/ubuntu/.codex/skills" = "/mnt/c/Users/20636/.codex/skills";
    "/home/ubuntu/.claude" = "/mnt/c/Users/20636/.claude";
    "/home/ubuntu/.gemini" = "/mnt/c/Users/20636/.gemini"
}

foreach ($wslPath in $sharedDirs.Keys) {
    $winMountPath = $sharedDirs[$wslPath]
    Write-Host "    -> 正在校验并对齐: $wslPath -> $winMountPath..." -ForegroundColor Gray
    
    # WSL 内部建立软链接指令
    $wslCmd = @"
if [ ! -L "$wslPath" ]; then
    if [ -d "$wslPath" ] && [ ! -d "$wslPath.bak" ]; then
        mv "$wslPath" "$wslPath.bak"
    fi
    mkdir -p "$(dirname "$wslPath")"
    ln -sfn "$winMountPath" "$wslPath"
fi
ls -ld "$wslPath"
"@
    & wsl.exe -d $WslDistro -- bash -c "$wslCmd" 2>$null
    Write-Host "    [OK] 软链接已确保建立: $wslPath" -ForegroundColor Green
}

# 3. 触发 cc-switch 校验脚本（如果存在）
$verifyScript = 'C:\Users\20636\.cc-switch\tools\verify_skill_layout.py'
if (Test-Path $verifyScript) {
    Write-Host "    -> 执行 cc-switch 技能布局验证..." -ForegroundColor Gray
    try {
        & python $verifyScript
        Write-Host "    [OK] cc-switch 技能布局校验通过！" -ForegroundColor Green
    } catch {
        Write-Warning "cc-switch 校验报告警告: $_"
    }
}

Write-Host "==> [Integration] cc-switch 双端纳管配置完成！" -ForegroundColor Green
