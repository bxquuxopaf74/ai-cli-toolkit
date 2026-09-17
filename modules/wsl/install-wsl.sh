#!/bin/bash
# ==============================================================================
# AI CLI Toolkit - WSL Ubuntu Bash 环境独立安装器
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TOOLKIT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

echo -e "\033[36m==> [WSL] 正在初始化 WSL Ubuntu Bash 环境...\033[0m"

# 1. 检测 Windows 用户挂载目录
WIN_USER_DIR=""
if command -v powershell.exe >/dev/null 2>&1; then
    WIN_USER_RAW="$(powershell.exe -NoProfile -Command '[Environment]::GetFolderPath("UserProfile")' 2>/dev/null | tr -d '\r\n')"
    if [ -n "$WIN_USER_RAW" ]; then
        WIN_USER_DIR="$(wslpath -u "$WIN_USER_RAW" 2>/dev/null || true)"
    fi
fi

if [ -n "$WIN_USER_DIR" ] && [ -d "$WIN_USER_DIR" ]; then
    CENTRAL_AI_CLI="$WIN_USER_DIR/.ai-cli"
else
    CENTRAL_AI_CLI="$HOME/.ai-cli"
fi

mkdir -p "$CENTRAL_AI_CLI/shell" "$CENTRAL_AI_CLI/bin"

# 2. 部署 shortcuts.bash
SOURCE_SHORTCUTS="$TOOLKIT_ROOT/shell/shortcuts.bash"
TARGET_SHORTCUTS="$CENTRAL_AI_CLI/shell/shortcuts.bash"

if [ -f "$SOURCE_SHORTCUTS" ]; then
    cp -f "$SOURCE_SHORTCUTS" "$TARGET_SHORTCUTS"
    chmod +r "$TARGET_SHORTCUTS"
    echo -e "    \033[32m[OK] 已部署 shortcuts.bash -> $TARGET_SHORTCUTS\033[0m"
else
    echo -e "    \033[31m[ERROR] 未找到源文件: $SOURCE_SHORTCUTS\033[0m" >&2
    exit 1
fi

# 3. 挂载到 ~/.bash_aliases
BASH_ALIASES="$HOME/.bash_aliases"
LOADER_LINE="[ -f \"$TARGET_SHORTCUTS\" ] && . \"$TARGET_SHORTCUTS\""

if [ -f "$BASH_ALIASES" ]; then
    if [ ! -f "$BASH_ALIASES.bak-ai-cli" ]; then
        cp "$BASH_ALIASES" "$BASH_ALIASES.bak-ai-cli"
    fi
    # 避免重复追加
    if ! grep -Fq "shortcuts.bash" "$BASH_ALIASES"; then
        echo "" >> "$BASH_ALIASES"
        echo "$LOADER_LINE" >> "$BASH_ALIASES"
    fi
else
    echo "$LOADER_LINE" > "$BASH_ALIASES"
fi
echo -e "    \033[32m[OK] 已将快捷命令加载器写入 $BASH_ALIASES\033[0m"

# 确保 ~/.bashrc 会加载 ~/.bash_aliases
BASHRC="$HOME/.bashrc"
if [ -f "$BASHRC" ]; then
    if ! grep -Fq ".bash_aliases" "$BASHRC"; then
        cat << 'EOF' >> "$BASHRC"

if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi
EOF
    fi
fi

# 4. 部署跨端可执行工具到 ~/.local/bin
mkdir -p "$HOME/.local/bin"
if [ -f "$TOOLKIT_ROOT/bin/aga" ]; then
    cp -f "$TOOLKIT_ROOT/bin/aga" "$HOME/.local/bin/aga"
    chmod +x "$HOME/.local/bin/aga"
    echo -e "    \033[32m[OK] 已部署 aga 账号管理工具 -> $HOME/.local/bin/aga\033[0m"
fi

echo -e "\033[32m==> [WSL] 安装配置完成！执行 'source ~/.bash_aliases' 或新开终端即可生效。\033[0m"
