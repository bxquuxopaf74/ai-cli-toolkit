#!/bin/bash
# ==============================================================================
# AI CLI Toolkit - 主卸载器 (WSL Ubuntu)
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TOOLKIT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

echo -e "\033[33m============================================================\033[0m"
echo -e "\033[33m        AI CLI Toolkit - 环境卸载与清理程序 (WSL)           \033[0m"
echo -e "\033[33m============================================================\033[0m\n"

bash "$TOOLKIT_ROOT/modules/wsl/uninstall-wsl.sh"

echo -e "\n\033[32m[DONE] WSL 卸载流程完成。\033[0m"
