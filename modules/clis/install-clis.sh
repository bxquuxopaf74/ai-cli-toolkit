#!/bin/bash
# ==============================================================================
# AI CLI Toolkit - 各 AI CLI 工具安装器 (WSL Ubuntu)
# ==============================================================================
set -euo pipefail

CHECK_ONLY="${1:-}"

echo -e "\033[36m==> [CLI Install] 开始检查并安装 AI CLI 工具集 (WSL)...\033[0m"

# 1. 检测 Volta 与 Node
VOLTA_BIN="${VOLTA_HOME:-$HOME/.volta}/bin/volta"
if [ ! -x "$VOLTA_BIN" ] && ! command -v volta >/dev/null 2>&1; then
    echo -e "    \033[33m[WARN] 未检测到 WSL Volta。推荐安装 Volta: curl https://get.volta.sh | bash\033[0m"
fi

# 2. 检查列表
VOLTA_PACKAGES=(
    "@openai/codex:codex"
    "@anthropic-ai/claude-code:claude"
    "@tencent-ai/codebuddy-code:codebuddy"
    "@earendil-works/pi-coding-agent:pi"
    "@google/gemini-cli:gemini"
    "@playwright/test:playwright"
    "@playwright/mcp:playwright-mcp"
)

for entry in "${VOLTA_PACKAGES[@]}"; do
    pkg="${entry%%:*}"
    cmd="${entry##*:}"

    if command -v "$cmd" >/dev/null 2>&1; then
        ver="$("$cmd" --version 2>&1 | head -n 1 || true)"
        echo -e "    \033[32m[EXIST] $cmd 已就绪: $(which "$cmd") ($ver)\033[0m"
    else
        echo -e "    \033[33m[MISSING] $cmd 未安装\033[0m"
        if [ "$CHECK_ONLY" != "--check-only" ]; then
            if command -v volta >/dev/null 2>&1; then
                echo -e "    -> 正在通过 Volta 安装 $pkg..."
                volta install "$pkg" || true
            fi
        fi
    fi
done

echo -e "\033[32m==> [CLI Install] WSL CLI 检查完成！\033[0m"
