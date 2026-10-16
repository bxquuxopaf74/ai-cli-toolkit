#!/bin/bash
# ==============================================================================
# AI CLI Toolkit - 各 AI CLI 工具安装器 (WSL Ubuntu)
# 自动检测并安装 Volta、Node.js LTS、uv 底座，随后安装各 CLI
# ==============================================================================
set -euo pipefail

CHECK_ONLY=0
for arg in "$@"; do
    if [ "$arg" = "--check-only" ]; then
        CHECK_ONLY=1
    fi
done

echo -e "\033[36m==> [WSL CLI Install] 开始检查底层运行时环境与 AI CLI 工具集...\033[0m"

# ------------------------------------------------------------------------------
# 1. 检测并安装 Volta 与 Node.js LTS
# ------------------------------------------------------------------------------
export VOLTA_HOME="$HOME/.volta"
export PATH="$VOLTA_HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH"

if ! command -v volta &>/dev/null; then
    if [ $CHECK_ONLY -eq 1 ]; then
        echo -e "  \033[33m[MISSING] 未检测到 Volta\033[0m"
    else
        echo -e "  \033[33m[!] 未检测到 Volta，正在自动安装 Volta...\033[0m"
        curl -sSf https://get.volta.sh | bash -s -- --skip-setup
        export PATH="$VOLTA_HOME/bin:$PATH"
        echo -e "  \033[32m[OK] Volta 自动安装完成: $(volta --version 2>/dev/null || echo 'installed')\033[0m"
    fi
else
    echo -e "  \033[32m[OK] Volta 已就绪: $(which volta) (v$(volta --version 2>/dev/null || echo 'unknown'))\033[0m"
fi

if command -v volta &>/dev/null; then
    if ! volta which node &>/dev/null && ! command -v node &>/dev/null; then
        if [ $CHECK_ONLY -eq 1 ]; then
            echo -e "  \033[33m[MISSING] 未检测到 Node.js\033[0m"
        else
            echo -e "  \033[33m[!] 正在通过 Volta 自动安装 Node.js LTS (v22)...\033[0m"
            volta install node@22
            volta install npm@latest
            echo -e "  \033[32m[OK] Node.js 自动安装就绪: $(node -v 2>/dev/null || echo 'done')\033[0m"
        fi
    else
        echo -e "  \033[32m[OK] Node.js 运行时已就绪: $(node -v 2>/dev/null || echo 'installed')\033[0m"
    fi
fi

# 检查 uv
if ! command -v uv &>/dev/null; then
    if [ $CHECK_ONLY -eq 0 ]; then
        echo -e "  \033[33m[!] 未检测到 uv，正在安装...\033[0m"
        curl -LsSf https://astral.sh/uv/install.sh | sh || true
        export PATH="$HOME/.local/bin:$PATH"
    fi
fi

# ------------------------------------------------------------------------------
# 2. 批量检查与安装各 CLI
# ------------------------------------------------------------------------------
VOLTA_PKGS=(
    "@openai/codex:codex"
    "@anthropic-ai/claude-code:claude"
    "@tencent-ai/codebuddy-code:codebuddy"
    "@earendil-works/pi-coding-agent:pi"
    "@google/gemini-cli:gemini"
    "@github/copilot:copilot"
    "@playwright/test:playwright"
    "@playwright/mcp:playwright-mcp"
)

for item in "${VOLTA_PKGS[@]}"; do
    pkg="${item%%:*}"
    cmd="${item##*:}"

    if command -v "$cmd" &>/dev/null; then
        echo -e "  \033[32m[EXIST] $cmd 已安装: $(which "$cmd")\033[0m"
    else
        echo -e "  \033[33m[MISSING] $cmd 未安装\033[0m"
        if [ $CHECK_ONLY -eq 0 ] && command -v volta &>/dev/null; then
            echo -e "    -> 正在通过 Volta 安装 $pkg..."
            volta install "$pkg" || echo "    [!] 安装 $pkg 失败，请检查网络"
        fi
    fi
done

# Kimi (uv)
if command -v kimi &>/dev/null; then
    echo -e "  \033[32m[EXIST] kimi 已安装: $(which kimi)\033[0m"
elif [ $CHECK_ONLY -eq 0 ] && command -v uv &>/dev/null; then
    echo -e "    -> 正在通过 uv tool 安装 kimi-cli..."
    uv tool install kimi-cli --upgrade || true
fi

echo -e "\033[32m==> [WSL CLI Install] 运行时与 CLI 检查/安装完成！\033[0m"
