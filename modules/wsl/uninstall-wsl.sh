#!/bin/bash
# ==============================================================================
# AI CLI Toolkit - WSL Ubuntu Bash 环境卸载器
# ==============================================================================
set -euo pipefail

echo -e "\033[36m==> [WSL] 正在清理 WSL 环境配置...\033[0m"

BASH_ALIASES="$HOME/.bash_aliases"
if [ -f "$BASH_ALIASES" ]; then
    # 移除包含 shortcuts.bash 的行
    sed -i '/shortcuts\.bash/d' "$BASH_ALIASES"
    echo -e "    \033[32m[OK] 已从 $BASH_ALIASES 中移除快捷命令挂载行\033[0m"
fi

echo -e "\033[32m==> [WSL] 卸载完成！\033[0m"
