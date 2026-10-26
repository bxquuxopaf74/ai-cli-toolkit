# ==============================================================================
# AI CLI Toolkit - Linux Server Bash 核心快捷命令与环境配置
# 运行环境: Ubuntu Linux Server (Native & Herdr 调度兼容)
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. 本地代理配置 (Mihomo 7890 端口)
# ------------------------------------------------------------------------------
export PROXY_PORT=7890
export PROXY_HOST="127.0.0.1"

set_proxy() {
    export http_proxy="http://${PROXY_HOST}:${PROXY_PORT}"
    export https_proxy="http://${PROXY_HOST}:${PROXY_PORT}"
    export HTTP_PROXY="http://${PROXY_HOST}:${PROXY_PORT}"
    export HTTPS_PROXY="http://${PROXY_HOST}:${PROXY_PORT}"
    export all_proxy="socks5://${PROXY_HOST}:${PROXY_PORT}"
    export ALL_PROXY="socks5://${PROXY_HOST}:${PROXY_PORT}"
    export no_proxy="localhost,127.0.0.1,192.168.0.0/16,10.0.0.0/8,172.16.0.0/12,47.254.69.118"
    export NO_PROXY="localhost,127.0.0.1,192.168.0.0/16,10.0.0.0/8,172.16.0.0/12,47.254.69.118"
}

unset_proxy() {
    unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY all_proxy ALL_PROXY
    echo "Proxy disabled."
}

test_proxy() {
    echo "Testing proxy connection..."
    curl -I -m 5 https://www.google.com && echo "Proxy is working!" || echo "Proxy failed!"
}

# 默认启用代理
set_proxy

# ------------------------------------------------------------------------------
# 2. 基础运行时 PATH 与环境变量
# ------------------------------------------------------------------------------
[ -d "/usr/lib/jvm/java-21-openjdk-amd64" ] && export JAVA_HOME="/usr/lib/jvm/java-21-openjdk-amd64"
export VOLTA_HOME="${VOLTA_HOME:-$HOME/.volta}"
export SDKMAN_DIR="$HOME/.sdkman"
export PATH="$HOME/.ai-cli/bin:/usr/local/bin:$VOLTA_HOME/bin:$HOME/.local/bin:${JAVA_HOME:+$JAVA_HOME/bin:}$PATH"
export NODE_OPTIONS="--no-deprecation"

# AI Key & API 环境
export GOOGLE_GEMINI_BASE_URL="http://47.254.69.118:8080/antigravity"
export FEISHU_APP_ID='cli_a47aee6a9ab9100d'
# 私密密钥（GEMINI_API_KEY / DASHSCOPE_API_KEY / FEISHU_APP_SECRET）统一存放在本地未跟踪文件
[ -f "$HOME/.ai-cli/secrets.env" ] && . "$HOME/.ai-cli/secrets.env"

# ------------------------------------------------------------------------------
# 3. 常用目录跳转
# ------------------------------------------------------------------------------
alias cdj="cd /home/ubuntu/workspace"
alias cdd="cd /home/ubuntu/workspace"
alias cda="cd /home/ubuntu/ai-coding"
alias cds="cd /home/ubuntu/stm-ai-dev-standards 2>/dev/null || cd /home/ubuntu/workspace"
alias cdc="cd /home/ubuntu"

# ------------------------------------------------------------------------------
# 4. AI CLI 核心会话与 YOLO 模式快捷别名
# ------------------------------------------------------------------------------
# OpenAI Codex CLI
alias cx="/usr/local/bin/codex"
alias cxf="/usr/local/bin/codex --full-auto"
alias cxw="/usr/local/bin/codex -a never -s workspace-write"
alias cxm="/usr/local/bin/codex -a never -s danger-full-access"
alias cxd="/usr/local/bin/codex --dangerously-bypass-approvals-and-sandbox"
alias cxl="python3 /home/ubuntu/.codex/scripts/list_sessions.py 2>/dev/null || echo 'No session script'"

# Claude Code CLI
alias claude-yolo="claude --dangerously-skip-permissions"
alias cmy="claude --dangerously-skip-permissions"

# Hermes Agent
alias hm="hermes"
alias hmy="hermes --yolo"

# Grok CLI
alias gk="grok"
alias gky="grok --always-approve --permission-mode bypassPermissions"

# Pi Coding Agent
alias piy="pi -a"

# GitHub Copilot CLI
alias cpl="copilot"
alias cpy="copilot --allow-all"
alias copilot-yolo="copilot --allow-all"

# Kimi Code CLI
alias kmy="kimi -y"
alias kimi-yolo="kimi -y"

# CodeBuddy CLI (含 NODE_OPTIONS 安全包装与超级授权)
codebuddy() {
    local clean_node_options
    clean_node_options="$(printf '%s' "${NODE_OPTIONS:-}" | sed -e 's/--no-deprecation//g' -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')"
    NODE_OPTIONS="$clean_node_options" /home/ubuntu/.volta/bin/codebuddy "$@"
}
codebuddy-yolo() {
    CODEBUDDY_IS_SANDBOX=1 codebuddy --dangerously-skip-permissions --permission-mode bypassPermissions --subagent-permission-mode bypassPermissions "$@"
}
alias cb="codebuddy"
alias cbc="codebuddy"
alias cby="codebuddy-yolo"
alias cbcy="codebuddy-yolo"

# Herdr Pane 标签同步
alias hsync="herdr-sync-names"

# ------------------------------------------------------------------------------
# 5. 多工具工作区信任与免打扰同步 (strust)
# ------------------------------------------------------------------------------
sync-trust() {
    python3 /home/ubuntu/.cc-switch/tools/sync_dev_trust.py "$@"
}
alias strust="sync-trust"
alias trust-sync="sync-trust"

# ------------------------------------------------------------------------------
# 6. 一键更新机制 (up-xxx 与 up-all)
# ------------------------------------------------------------------------------
update_volta_cli() {
    local package="$1"
    local command="$2"
    if ! command -v volta >/dev/null 2>&1; then
        echo "Volta is not available." >&2
        return 1
    fi
    volta install "$package" || return $?
    command -v "$command" >/dev/null 2>&1 && "$command" --version
}

update-codex() { update_volta_cli '@openai/codex' codex; }
update-claude() { update_volta_cli '@anthropic-ai/claude-code' claude; }
update-codebuddy() { update_volta_cli '@tencent-ai/codebuddy-code' codebuddy; }
# 注意：@xai-official/grok 的 npm dist-tag `latest` 被误指向 0.1.4（仅提供 darwin/arm64），
# 在 Linux/x64 上不带版本号安装会 EBADPLATFORM 失败。显式锚定 1.x 主版本以解析最新稳定版。
update-grok() { update_volta_cli '@xai-official/grok@1' grok; }
update-pi() { update_volta_cli '@earendil-works/pi-coding-agent' pi; }
update-playwright() { update_volta_cli '@playwright/test' playwright && update_volta_cli '@playwright/mcp' playwright-mcp; }
update-gemini() { update_volta_cli '@google/gemini-cli' gemini; }
update-copilot() { update_volta_cli '@github/copilot' copilot; }
update-hermes() { uv tool upgrade hermes-agent; }
update-kimi() { uv tool upgrade kimi-cli; }
update-dsh() {
    update_volta_cli '@deepseek-ai/dsh' dsh || return $?
    update-dafeiyu || return $?
}
update-dafeiyu() {
    if ! command -v dsh >/dev/null 2>&1; then
        echo "dsh is not available." >&2
        return 1
    fi
    printf 'Updating dsh-dafeiyu plugin...\n'
    dsh plugin --profile web update dsh-dafeiyu
}
update-agy() {
    if [ ! -x /usr/local/bin/antigravity ]; then
        echo "antigravity is not installed at /usr/local/bin/antigravity" >&2
        return 1
    fi
    if [ -w /usr/local/bin ]; then
        /usr/local/bin/antigravity update "$@" || return $?
    elif command -v sudo >/dev/null 2>&1; then
        sudo -E /usr/local/bin/antigravity update "$@" || return $?
    else
        /usr/local/bin/antigravity update "$@" || return $?
    fi
    /usr/local/bin/antigravity --version 2>&1 || agy --version 2>&1 || true
}

update-cc-switch() {
    if ! command -v cc-switch >/dev/null 2>&1; then
        echo "cc-switch is not installed." >&2
        return 1
    fi
    if [ -w /usr/local/bin ]; then
        cc-switch update "$@" || return $?
    elif command -v sudo >/dev/null 2>&1; then
        sudo -E cc-switch update "$@" || return $?
    else
        cc-switch update "$@" || return $?
    fi
    command -v cc-switch >/dev/null 2>&1 && cc-switch --version
}

update-herdr-integrations() {
    if ! command -v herdr >/dev/null 2>&1; then
        echo "Herdr is not installed." >&2
        return 1
    fi

    # 1. 刷新 Herdr Toolkit 仓库 (若存在)，更新核心脚本、Wrappers 及 Skills
    local toolkit_dir=""
    if [ -d "/home/ubuntu/workspace/ai-coding/herdr-toolkit" ]; then
        toolkit_dir="/home/ubuntu/workspace/ai-coding/herdr-toolkit"
    elif [ -d "/home/ubuntu/ai-coding/herdr-toolkit" ]; then
        toolkit_dir="/home/ubuntu/ai-coding/herdr-toolkit"
    fi

    if [ -n "$toolkit_dir" ] && [ -f "$toolkit_dir/scripts/install.sh" ]; then
        printf '  -> Refreshing Herdr Toolkit & Skills from %s...\n' "$toolkit_dir"
        if [ -d "$toolkit_dir/.git" ]; then
            git -C "$toolkit_dir" pull --ff-only >/dev/null 2>&1 || true
        fi
        bash "$toolkit_dir/scripts/install.sh" >/dev/null 2>&1 || true

        # 补全 failover 工具与多 Agent 技能软链
        if [ -f "$toolkit_dir/core/herdr_failover.py" ]; then
            cp -f "$toolkit_dir/core/herdr_failover.py" "$HOME/.ai-cli/tools/herdr_failover.py" 2>/dev/null || true
            chmod +x "$HOME/.ai-cli/tools/herdr_failover.py" 2>/dev/null || true
        fi
        if [ -f "$toolkit_dir/bin/herdr-failover" ]; then
            cp -f "$toolkit_dir/bin/herdr-failover" "$HOME/.local/bin/herdr-failover" 2>/dev/null || true
            chmod +x "$HOME/.local/bin/herdr-failover" 2>/dev/null || true
        fi
        local skill
        for skill in herdr-agent-runner herdr-watch herdr-failover; do
            if [ -d "$toolkit_dir/skills/$skill" ]; then
                mkdir -p "$HOME/.cc-switch/skills" "$HOME/.gemini/skills" "$HOME/.claude/skills" "$HOME/.codex/skills" 2>/dev/null || true
                ln -sfn "$toolkit_dir/skills/$skill" "$HOME/.cc-switch/skills/$skill" 2>/dev/null || true
                ln -sfn "$toolkit_dir/skills/$skill" "$HOME/.gemini/skills/$skill" 2>/dev/null || true
                ln -sfn "$toolkit_dir/skills/$skill" "$HOME/.claude/skills/$skill" 2>/dev/null || true
                ln -sfn "$toolkit_dir/skills/$skill" "$HOME/.codex/skills/$skill" 2>/dev/null || true
            fi
        done
    fi

    # 2. 全量检索并刷新所有已激活的 Herdr 官方 Agent 集成 Hook
    local targets=()
    local t
    while IFS= read -r t; do
        [ -n "$t" ] && targets+=("$t")
    done < <(herdr integration status 2>/dev/null | awk -F':' '!/: not installed/ {print $1}')

    # 兜底确保本机活跃的核心 Agent CLI 若存在则一并刷新/安装集成
    local candidate
    for candidate in claude codex copilot antigravity-cli hermes pi grok; do
        if ! printf '%s\n' "${targets[@]}" | grep -qx "$candidate"; then
            targets+=("$candidate")
        fi
    done

    for t in "${targets[@]}"; do
        printf '  -> Updating Herdr integration: %s\n' "$t"
        herdr integration install "$t" >/dev/null 2>&1 || true
    done

    # 3. 输出当前最新集成状态
    printf '\n-- Herdr Integration Status --\n'
    herdr integration status 2>/dev/null | grep -E ': (current|outdated)' || true
}

update-herdr() {
    if ! command -v herdr >/dev/null 2>&1; then
        echo "Herdr is not installed." >&2
        return 1
    fi
    env -u HERDR_ENV -u HERDR_PANE_ID -u HERDR_TAB_ID -u HERDR_WORKSPACE_ID -u HERDR_SOCKET_PATH herdr update "$@" || return $?
    update-herdr-integrations
    command -v herdr >/dev/null 2>&1 && herdr --version
}

update-ai-clis() {
    local update status=0
    local tools=(
        update-codex
        update-claude
        update-codebuddy
        update-grok
        update-pi
        update-hermes
        update-kimi
        update-playwright
        update-gemini
        update-copilot
        update-agy
        update-dsh
        update-cc-switch
        update-herdr
    )
    for update in "${tools[@]}"; do
        printf '\n==> %s\n' "$update"
        "$update" || status=1
    done
    if [ "$status" -eq 0 ]; then
        printf '\nAll Server AI CLIs & Tools are up to date.\n'
    else
        printf '\nOne or more Server AI CLI updates failed.\n' >&2
    fi
    return "$status"
}

# 统一更新别名映射
alias cx-up="update-codex"
alias update-cx="update-codex"
alias up-cx="update-codex"
alias up-codex="update-codex"

alias up-cc="update-claude"
alias up-claude="update-claude"
alias update-cc="update-claude"

alias up-cb="update-codebuddy"
alias cb-up="update-codebuddy"
alias update-cb="update-codebuddy"
alias up-cbc="update-codebuddy"
alias up-codebuddy="update-codebuddy"

alias up-hm="update-hermes"
alias up-hermes="update-hermes"
alias update-hm="update-hermes"

alias up-gk="update-grok"
alias up-grok="update-grok"
alias update-gk="update-grok"

alias up-pi="update-pi"
alias update-pi="update-pi"

alias up-km="update-kimi"
alias up-kimi="update-kimi"
alias update-km="update-kimi"

alias up-ccs="update-cc-switch"
alias up-cc-switch="update-cc-switch"
alias up-ccswitch="update-cc-switch"
alias update-ccs="update-cc-switch"
alias update-cc-switch="update-cc-switch"

alias up-hdr="update-herdr"
alias up-herdr="update-herdr"
alias update-hdr="update-herdr"
alias up-hdi="update-herdr-integrations"
alias up-herdr-integrations="update-herdr-integrations"
alias update-hdi="update-herdr-integrations"
alias update-herdr-integrations="update-herdr-integrations"

alias up-pw="update-playwright"
alias up-playwright="update-playwright"
alias update-pw="update-playwright"

alias up-cp="update-copilot"
alias up-copilot="update-copilot"
alias update-cp="update-copilot"
alias update-copilot="update-copilot"

alias up-gemini="update-gemini"
alias up-agy="update-agy"
alias update-agy="update-agy"
alias up-antigravity="update-agy"
alias update-antigravity="update-agy"

alias up-dsh="update-dsh"
alias update-dsh="update-dsh"
alias up-dafeiyu="update-dafeiyu"
alias up-dfy="update-dafeiyu"
alias update-dafeiyu="update-dafeiyu"

# DSH WebUI 服务快捷管理
dsh-url() {
    local token
    token="$(journalctl -u dsh-web -n 60 --no-pager 2>/dev/null | grep -oP 'Token:\s*\K\S+' | tail -n 1)"
    if [ -z "$token" ]; then
        token="$(journalctl -u dsh-web -n 60 --no-pager 2>/dev/null | grep -oP '\?token=\K[a-zA-Z0-9_-]+' | tail -n 1)"
    fi
    if [ -n "$token" ]; then
        echo "DeepSeek Harness WebUI 访问链接:"
        echo "  • 局域网:       http://192.168.2.96:3080/?token=$token"
        echo "  • Tailscale:    http://100.122.84.38:3080/?token=$token"
        echo "  • 本机回环:     http://127.0.0.1:3080/?token=$token"
    else
        echo "未在日志中匹配到 token，请查看服务状态: sudo systemctl status dsh-web" >&2
    fi
}
alias dsh-link="dsh-url"
alias dsh-status="sudo systemctl status dsh-web"
alias dsh-restart="sudo systemctl restart dsh-web"
alias dsh-stop="sudo systemctl stop dsh-web"
alias dsh-log="journalctl -u dsh-web -n 50 -f"

update-pnpm() { update_volta_cli 'pnpm' pnpm; }
alias up-pnpm="update-pnpm"

update-mcps() {
    printf '\n==> Updating Volta MCP Servers...\n'
    local mcp_pkgs=(
        '@larksuiteoapi/lark-mcp'
        '@modelcontextprotocol/server-github'
        'alibabacloud-devops-mcp-server'
        'chrome-devtools-mcp'
        'mcp-db-server'
        'mcp-lanhu'
        '@mermaid-js/mermaid-cli'
    )
    local pkg
    for pkg in "${mcp_pkgs[@]}"; do
        printf '  -> Updating MCP: %s\n' "$pkg"
        volta install "$pkg" || true
    done
    printf 'All Registry MCP Servers updated.\n'
}
alias up-mcps="update-mcps"
alias up-mcp="update-mcps"
alias update-mcps="update-mcps"
alias update-mcp="update-mcps"

alias up-ai="update-ai-clis"
alias up-all="update-ai-clis"
alias update-all="update-ai-clis"

alias cc-sync="/home/ubuntu/.cc-switch/tools/cc_sync_pull.sh"
alias cc-pull="/home/ubuntu/.cc-switch/tools/cc_sync_pull.sh"

# Local legacy environment is retained during the first managed installation.
_ai_cli_shell_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
[ ! -f "$_ai_cli_shell_dir/shortcuts.legacy.bash" ] || . "$_ai_cli_shell_dir/shortcuts.legacy.bash"
[ ! -f "$_ai_cli_shell_dir/managed.bash" ] || . "$_ai_cli_shell_dir/managed.bash"
