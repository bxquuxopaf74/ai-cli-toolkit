#!/bin/bash
# ==============================================================================
# AI CLI Toolkit - 主安装器 (WSL Ubuntu)
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TOOLKIT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
MODULES_DIR="$TOOLKIT_ROOT/modules"

show_header() {
    clear 2>/dev/null || true
    echo -e "\033[36m============================================================\033[0m"
    echo -e "\033[36m        AI CLI Toolkit - 环境治理与双端协同安装器 (Linux / WSL)      \033[0m"
    echo -e "\033[90m        (作为 herdr-toolkit 与多 Agent 开发前置底座)        \033[0m"
    echo -e "\033[36m============================================================\033[0m\n"
}

step_wsl() {
    bash "$MODULES_DIR/wsl/install-wsl.sh" "${INSTALL_OPTIONS[@]}"
}

step_clis() {
    bash "$MODULES_DIR/clis/install-clis.sh"
}

step_verify() {
    node "$TOOLKIT_ROOT/tools/ai-cli.mjs" doctor
}

ARG="${1:-}"
INSTALL_OPTIONS=("${@:2}")
if [[ " ${INSTALL_OPTIONS[*]} " == *" --dry-run "* && "$ARG" != '--shortcuts-only' && "$ARG" != '-s' ]]; then
    echo 'DRY-RUN: no runtime, CLI, shell or integration changes will be made.'
    node "$TOOLKIT_ROOT/tools/install-shortcuts.mjs" --dry-run
    exit 0
fi

case "$ARG" in
    --all|-a)
        show_header
        step_wsl
        step_clis
        step_verify
        echo -e "\n\033[32m[DONE] 全量安装执行完成！\033[0m"
        exit 0
        ;;
    --shortcuts-only|-s)
        show_header
        step_wsl
        exit 0
        ;;
    --clis-only|-c)
        show_header
        step_clis
        exit 0
        ;;
    --verify-only|-v)
        show_header
        step_verify
        exit 0
        ;;
    *)
        show_header
        echo -e "\033[33m请选择需要执行的安装或配置操作:\033[0m\n"
        echo -e "  [1] 全量安装 (Full Setup，推荐)"
        echo -e "  [2] 仅配置 Linux/WSL 快捷命令与 .bash_aliases"
        echo -e "  [3] 仅检查并安装 AI CLI 工具集 (Volta)"
        echo -e "  [4] 仅执行双端环境健康检查 (Verify Only)"
        echo -e "  [0] 退出安装\n"
        read -rp "请输入数字选项 [默认 1]: " choice
        choice="${choice:-1}"
        case "$choice" in
            1)
                step_wsl
                step_clis
                step_verify
                ;;
            2) step_wsl ;;
            3) step_clis ;;
            4) step_verify ;;
            0) echo "已退出。"; exit 0 ;;
            *) echo "无效选项。"; exit 1 ;;
        esac
        ;;
esac

echo -e "\n\033[32m============================================================\033[0m"
echo -e "\033[32m            AI CLI Toolkit WSL 端安装配置完成！              \033[0m"
echo -e "\033[32m============================================================\033[0m"
