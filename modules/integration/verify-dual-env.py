#!/usr/bin/env python3
"""
AI CLI Toolkit - 双端环境一致性与健康度校验脚本
智能自适应运行环境（可在 Windows 宿主或 WSL 内部无缝运行）。
"""

from __future__ import annotations

import os
import shutil
import subprocess
import sys
from pathlib import Path

# 终端 ANSI 颜色
GREEN = "\033[32m"
RED = "\033[31m"
YELLOW = "\033[33m"
CYAN = "\033[36m"
RESET = "\033[0m"


def log_ok(msg: str):
    print(f"  {GREEN}[OK]{RESET} {msg}")


def log_warn(msg: str):
    print(f"  {YELLOW}[WARN]{RESET} {msg}")


def log_err(msg: str):
    print(f"  {RED}[ERROR]{RESET} {msg}")


def is_running_in_wsl() -> bool:
    return "WSL_DISTRO_NAME" in os.environ or os.path.exists("/proc/sys/fs/binfmt_misc/WSLInterop")


def main() -> int:
    if os.name != "nt" and not is_running_in_wsl():
        return subprocess.run(["node", str(Path(__file__).resolve().parents[2] / "tools" / "ai-cli.mjs"), "doctor"]).returncode
    in_wsl = is_running_in_wsl()
    env_name = "WSL 内部" if in_wsl else "Windows 宿主"

    print(f"\n{CYAN}======================================================{RESET}")
    print(f"{CYAN}   AI CLI Toolkit - 双端环境健康检查 (当前: {env_name})   {RESET}")
    print(f"{CYAN}======================================================{RESET}\n")

    errors = 0
    warnings = 0

    # 1. 确定两端关键路径
    if in_wsl:
        wsl_home = Path.home()
        # 寻找 Windows 用户目录
        win_user_home = Path("/mnt/c/Users/20636")
        if not win_user_home.exists():
            for p in Path("/mnt/c/Users").iterdir():
                if p.is_dir() and p.name not in ("Default", "Default User", "Public", "All Users"):
                    win_user_home = p
                    break
    else:
        win_user_home = Path(os.environ.get("USERPROFILE", str(Path.home())))
        wsl_home = None

    # --------------------------------------------------------------------------
    # 0. 检查运行时底座 (Volta / Node.js / uv)
    # --------------------------------------------------------------------------
    print(f"{CYAN}--> 0. 检查运行时基础底座 (Volta / Node.js / uv)...{RESET}")
    volta_cmd = shutil.which("volta")
    if not volta_cmd and in_wsl:
        cand_volta = Path.home() / ".volta" / "bin" / "volta"
        if cand_volta.is_file():
            volta_cmd = str(cand_volta)

    if volta_cmd:
        try:
            v_res = subprocess.run([volta_cmd, "--version"], capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=3)
            v_ver = v_res.stdout.strip() if v_res.returncode == 0 else "unknown"
            log_ok(f"Volta 包管理器已就绪: v{v_ver} ({volta_cmd})")
        except Exception:
            log_ok(f"Volta 可执行文件存在: {volta_cmd}")
    else:
        log_err("缺失 Volta 包管理器！(可通过运行 scripts/install 自动安装)")
        errors += 1

    node_cmd = shutil.which("node")
    if node_cmd:
        try:
            n_res = subprocess.run([node_cmd, "-v"], capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=3)
            n_ver = n_res.stdout.strip() if n_res.returncode == 0 else "unknown"
            log_ok(f"Node.js 运行时已就绪: {n_ver} ({node_cmd})")
        except Exception:
            log_ok(f"Node.js 可执行文件存在: {node_cmd}")
    else:
        log_err("缺失 Node.js 运行时！AI CLI (Codex/Claude/CodeBuddy 等) 依赖 Node 环境。(可运行 scripts/install 自动安装)")
        errors += 1

    uv_cmd = shutil.which("uv")
    if uv_cmd:
        try:
            u_res = subprocess.run([uv_cmd, "--version"], capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=3)
            u_ver = u_res.stdout.strip() if u_res.returncode == 0 else "unknown"
            log_ok(f"uv Python 加速器已就绪: {u_ver} ({uv_cmd})")
        except Exception:
            log_ok(f"uv 工具存在: {uv_cmd}")
    else:
        log_warn("未检测到 uv 工具 (用于 Kimi 等 CLI 工具加速)")
        warnings += 1

    # --------------------------------------------------------------------------
    # 检查 Windows 宿主端环境
    # --------------------------------------------------------------------------
    print(f"\n{CYAN}--> 1. 检查 Windows 宿主端环境 ({win_user_home})...{RESET}")
    shortcuts_ps1 = win_user_home / ".ai-cli" / "shell" / "shortcuts.ps1"
    ai_cli_bin = win_user_home / ".ai-cli" / "bin"

    if shortcuts_ps1.is_file():
        log_ok(f"PowerShell 快捷命令文件存在: {shortcuts_ps1}")
    else:
        log_err(f"缺失 PowerShell 快捷命令文件: {shortcuts_ps1}")
        errors += 1

    if ai_cli_bin.is_dir():
        log_ok(f"跨端启动工具目录存在: {ai_cli_bin}")
    else:
        log_warn(f"未找到跨端工具目录: {ai_cli_bin}")
        warnings += 1

    ps_profile = win_user_home / "Documents" / "PowerShell" / "Microsoft.PowerShell_profile.ps1"
    if ps_profile.is_file() and "shortcuts.ps1" in ps_profile.read_text(encoding="utf-8", errors="ignore"):
        log_ok(f"PowerShell Profile 已挂载快捷命令: {ps_profile}")
    else:
        log_warn(f"PowerShell Profile 未挂载 shortcuts.ps1: {ps_profile}")
        warnings += 1

    # --------------------------------------------------------------------------
    # 检查 WSL Ubuntu 端环境
    # --------------------------------------------------------------------------
    print(f"\n{CYAN}--> 2. 检查 WSL 子系统端环境...{RESET}")
    symlink_targets = [
        ".codebuddy",
        ".codex/skills",
        ".claude",
        ".gemini",
    ]

    if in_wsl:
        # 直接本地检查
        log_ok(f"WSL 运行正常，当前用户主目录: {wsl_home}")
        bash_shortcuts = win_user_home / ".ai-cli" / "shell" / "shortcuts.bash"
        if bash_shortcuts.is_file():
            log_ok(f"WSL 可正常访问挂载的 shortcuts.bash: {bash_shortcuts}")
        else:
            log_err(f"WSL 无法访问: {bash_shortcuts}")
            errors += 1

        bash_aliases = wsl_home / ".bash_aliases"
        if bash_aliases.is_file() and "shortcuts.bash" in bash_aliases.read_text(encoding="utf-8", errors="ignore"):
            log_ok(f"WSL ~/.bash_aliases 已包含 shortcuts.bash 挂载")
        else:
            log_warn(f"WSL ~/.bash_aliases 未包含 shortcuts.bash 挂载")
            warnings += 1

        for sub in symlink_targets:
            p = wsl_home / sub
            if p.is_symlink():
                log_ok(f"WSL 软链接正常: {p} -> {p.resolve(strict=False)}")
            elif p.is_dir():
                log_ok(f"WSL 目录就绪 (非软链接): {p}")
            else:
                log_warn(f"WSL 目标不存在: {p}")
                warnings += 1
    else:
        # 在 Windows 端通过 wsl.exe 查询
        try:
            wsl_check = subprocess.run(
                ["wsl.exe", "-e", "bash", "-c", "echo $HOME"],
                capture_output=True,
                text=True,
                encoding="utf-8",
                errors="replace",
                timeout=5,
            )
            if wsl_check.returncode == 0:
                detected_home = wsl_check.stdout.strip()
                log_ok(f"WSL 运行正常，用户主目录: {detected_home}")

                check_bash = subprocess.run(
                    ["wsl.exe", "-e", "bash", "-c", f"[ -f '{win_user_home.as_posix().replace('C:', '/mnt/c')}/.ai-cli/shell/shortcuts.bash' ] && echo 1 || echo 0"],
                    capture_output=True,
                    text=True,
                    encoding="utf-8",
                    errors="replace",
                )
                if check_bash.stdout.strip() == "1":
                    log_ok("WSL 可正常访问挂载的 shortcuts.bash")
                else:
                    log_err("WSL 无法访问挂载的 shortcuts.bash")
                    errors += 1

                check_alias = subprocess.run(
                    ["wsl.exe", "-e", "bash", "-c", "grep -q 'shortcuts.bash' ~/.bash_aliases 2>/dev/null && echo 1 || echo 0"],
                    capture_output=True,
                    text=True,
                    encoding="utf-8",
                    errors="replace",
                )
                if check_alias.stdout.strip() == "1":
                    log_ok("WSL ~/.bash_aliases 已包含 shortcuts.bash 挂载")
                else:
                    log_warn("WSL ~/.bash_aliases 未包含 shortcuts.bash 挂载")
                    warnings += 1

                for sub in symlink_targets:
                    cmd = f'[ -e "$HOME/{sub}" ] && echo 1 || echo 0'
                    res = subprocess.run(
                        ["wsl.exe", "-e", "bash", "-c", cmd],
                        capture_output=True,
                        text=True,
                        encoding="utf-8",
                        errors="replace",
                    )
                    if res.stdout.strip() == "1":
                        log_ok(f"WSL 共享路径正常: $HOME/{sub}")
                    else:
                        log_warn(f"WSL 共享路径缺失: $HOME/{sub}")
                        warnings += 1
            else:
                log_err("WSL 返回非零退出码")
                errors += 1
        except Exception as e:
            log_err(f"无法调用 WSL 环境: {e}")
            errors += 1

    # --------------------------------------------------------------------------
    # 检查各 AI CLI 核心工具可用性
    # --------------------------------------------------------------------------
    print(f"\n{CYAN}--> 3. 检查各 AI CLI 核心工具可用性 ({env_name})...{RESET}")
    clis_to_test = ["codex", "claude", "codebuddy", "pi", "hermes", "grok", "agy", "herdr"]
    for cli in clis_to_test:
        cmd_path = shutil.which(cli)
        if not cmd_path and in_wsl:
            # WSL 备选路径
            for cand in [f"/usr/local/bin/{cli}", f"{wsl_home}/.local/bin/{cli}", f"{wsl_home}/.volta/bin/{cli}"]:
                if os.path.isfile(cand):
                    cmd_path = cand
                    break

        if cmd_path:
            try:
                res = subprocess.run(
                    [cmd_path, "--version"],
                    capture_output=True,
                    text=True,
                    encoding="utf-8",
                    errors="replace",
                    timeout=3,
                )
                if res.returncode == 0:
                    ver = res.stdout.strip().splitlines()[0] if res.stdout.strip() else "available"
                    log_ok(f"CLI [{cli}]: {ver} ({cmd_path})")
                else:
                    log_ok(f"CLI [{cli}]: 已就绪 ({cmd_path})")
            except Exception:
                log_ok(f"CLI [{cli}]: 已安装 ({cmd_path})")
        else:
            log_warn(f"CLI [{cli}]: 当前环境中未在 PATH 找到 (可使用 up-{cli} 安装)")

    print(f"\n{CYAN}------------------------------------------------------{RESET}")
    print(f"检查汇总: {errors} 个错误, {warnings} 个警告")
    if errors == 0:
        print(f"{GREEN}✓ 双端环境健康度良好！随时可作为 herdr-toolkit 的前置底座运行。{RESET}\n")
        return 0
    else:
        print(f"{RED}✗ 检测到关键环境缺失，请运行安装脚本进行修复。{RESET}\n")
        return 1


if __name__ == "__main__":
    sys.exit(main())
