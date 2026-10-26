# ==============================================================================
# AI CLI Toolkit - WSL Ubuntu Bash 核心快捷命令与环境治理脚本
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. 代理环境与 WSLENV 穿透配置
# ------------------------------------------------------------------------------
export HTTP_PROXY="${HTTP_PROXY:-http://127.0.0.1:7897}"
export HTTPS_PROXY="${HTTPS_PROXY:-http://127.0.0.1:7897}"
export ALL_PROXY="${ALL_PROXY:-socks5://127.0.0.1:7897}"
export NO_PROXY="${NO_PROXY:-localhost,127.0.0.1,192.168.0.0/16,10.0.0.0/8,172.16.0.0/12,47.254.69.118}"
export http_proxy="$HTTP_PROXY"
export https_proxy="$HTTPS_PROXY"
export all_proxy="$ALL_PROXY"
export no_proxy="$NO_PROXY"

# 自动穿透代理环境变量至 Windows 宿主程序（如 WSL 中直接调用 agy.exe）
for ai_cli_wslenv_entry in HTTP_PROXY/w HTTPS_PROXY/w ALL_PROXY/w NO_PROXY/w http_proxy/w https_proxy/w all_proxy/w no_proxy/w; do
    case ":${WSLENV:-}:" in
        *":${ai_cli_wslenv_entry}:"*) ;;
        *) WSLENV="${WSLENV:+${WSLENV%:}:}${ai_cli_wslenv_entry}" ;;
    esac
done
export WSLENV
unset ai_cli_wslenv_entry

# ------------------------------------------------------------------------------
# 2. 基础运行时 PATH 与环境变量
# ------------------------------------------------------------------------------
[ -d "/usr/lib/jvm/java-21-openjdk-amd64" ] && export JAVA_HOME="/usr/lib/jvm/java-21-openjdk-amd64"
export VOLTA_HOME="${VOLTA_HOME:-$HOME/.volta}"

# 获取 Windows 用户目录挂载点
WIN_USER_DIR="$(powershell.exe -NoProfile -Command '[Environment]::GetFolderPath("UserProfile")' 2>/dev/null | tr -d '\r\n')"
if [ -n "$WIN_USER_DIR" ]; then
    WIN_AI_CLI_BIN="$(wslpath -u "$WIN_USER_DIR/.ai-cli/bin" 2>/dev/null)"
else
    WIN_AI_CLI_BIN="/mnt/c/Users/20636/.ai-cli/bin"
fi

export PATH="$WIN_AI_CLI_BIN:/usr/local/bin:$VOLTA_HOME/bin:$HOME/.local/bin:${JAVA_HOME:+$JAVA_HOME/bin:}$PATH"
export NODE_OPTIONS="--no-deprecation"

# ------------------------------------------------------------------------------
# 3. 常用目录跳转与 Explorer 交互
# ------------------------------------------------------------------------------
alias cdj="cd /mnt/d/java_project 2>/dev/null || cd /mnt/d"
alias cds="cd /mnt/d/stm-ai-dev-standards 2>/dev/null || cd /mnt/d"
alias cdd="cd /mnt/d"
alias cdc="cd /mnt/c/Users/20636 2>/dev/null || cd /mnt/c"
alias open="explorer.exe"

# ------------------------------------------------------------------------------
# 4. Windows 剪贴板与路径智能转换工具 (wcp & cdw)
# ------------------------------------------------------------------------------
# 获取 Windows 剪贴板内容或指定路径，并自动转换为 WSL POSIX 路径
wcp() {
    local raw="${*:-}"
    if [ -z "$raw" ]; then
        raw="$(powershell.exe -NoProfile -Command Get-Clipboard 2>/dev/null | tr -d '\r\n')"
    fi
    raw="$(printf '%s' "$raw" | sed -E -e "s/^[[:space:]\"']+//" -e "s/[[:space:]\"']+$//")"
    if [ -z "$raw" ]; then
        echo "wcp: 路径为空或剪贴板无内容" >&2
        return 1
    fi
    if [[ "$raw" =~ ^/ || "$raw" =~ ^~ ]]; then
        printf '%s\n' "$raw"
        return 0
    fi
    local res
    if res="$(wslpath -u "$raw" 2>/dev/null)" && [ -n "$res" ]; then
        if [ -e "$res" ] || [[ "$raw" == *\\* ]] || [[ "$raw" == */* ]]; then
            printf '%s\n' "$res"
            return 0
        fi
    fi

    # 兜底恢复：未加引号粘贴导致反斜杠被 Shell 吞掉时，基于磁盘真实目录树贪心还原
    local recovered
    recovered="$(python3 - "$raw" << 'PYEOF' 2>/dev/null
import os, sys

def recover(mangled):
    if len(mangled) < 2 or mangled[1] != ":":
        return None
    drive = mangled[0].lower()
    root = f"/mnt/{drive}"
    if not os.path.exists(root):
        return None
    rest = mangled[2:].lstrip("/\\")
    curr = root
    while rest:
        try:
            entries = os.listdir(curr)
        except OSError:
            return None
        matched = False
        for entry in sorted(entries, key=len, reverse=True):
            if rest.lower().startswith(entry.lower()):
                curr = os.path.join(curr, entry)
                rest = rest[len(entry):].lstrip("/\\")
                matched = True
                break
        if not matched:
            return None
    return curr

if len(sys.argv) > 1:
    res = recover(sys.argv[1])
    if res:
        print(res)
PYEOF
)"
    if [ -n "$recovered" ]; then
        printf '%s\n' "$recovered"
        return 0
    fi

    if [ -n "$res" ]; then
        printf '%s\n' "$res"
    else
        printf '%s\n' "$raw"
    fi
}

# 快速进入 Windows 格式路径或剪贴板中的路径（若目标是文件则自动进入所在父目录）
cdw() {
    local target
    target="$(wcp "$@")" || return $?
    if [ -d "$target" ]; then
        cd "$target" || return $?
        return 0
    elif [ -f "$target" ]; then
        local dir
        dir="$(dirname "$target")"
        echo "提示: 目标是文件，已进入所在目录 -> $dir"
        cd "$dir" || return $?
        return 0
    fi

    # 兜底恢复：尝试二次从剪贴板读取
    local clip_path
    clip_path="$(wcp)" 2>/dev/null
    if [ -n "$clip_path" ] && [ "$clip_path" != "$target" ]; then
        if [ -d "$clip_path" ]; then
            echo "提示: 检测到反斜杠被 Shell 转义，已自动从剪贴板恢复路径 -> $clip_path"
            cd "$clip_path" || return $?
            return 0
        elif [ -f "$clip_path" ]; then
            local dir
            dir="$(dirname "$clip_path")"
            echo "提示: 检测到反斜杠被 Shell 转义，已自动从剪贴板恢复并进入所在目录 -> $dir"
            cd "$dir" || return $?
            return 0
        fi
    fi

    echo "cdw: 目录或文件不存在: $target" >&2
    return 1
}

# ------------------------------------------------------------------------------
# 5. AI CLI 快捷命令与免审核模式别名
# ------------------------------------------------------------------------------
if [ -f "/usr/local/bin/codex" ]; then
    alias cx="/usr/local/bin/codex"
    alias cxf="/usr/local/bin/codex --full-auto"
    alias cxw="/usr/local/bin/codex -a never -s workspace-write"
    alias cxm="/usr/local/bin/codex -a never -s danger-full-access"
    alias cxd="/usr/local/bin/codex --dangerously-bypass-approvals-and-sandbox"
else
    alias cx="codex"
    alias cxf="codex --full-auto"
    alias cxw="codex -a never -s workspace-write"
    alias cxm="codex -a never -s danger-full-access"
    alias cxd="codex --dangerously-bypass-approvals-and-sandbox"
fi
alias cxl="python3 $HOME/.codex/scripts/list_sessions.py 2>/dev/null || python3 /mnt/c/Users/20636/.codex/scripts/list_sessions.py"

alias claude-yolo="claude --dangerously-skip-permissions"
alias cmy="claude --dangerously-skip-permissions"
alias hm="hermes"
alias hmy="hermes --yolo"
henv() {
    if [ -f "$HOME/.hermes/hermes-agent/venv/bin/activate" ]; then
        . "$HOME/.hermes/hermes-agent/venv/bin/activate"
        echo "已激活 Hermes 虚拟环境 ($HOME/.hermes/hermes-agent/venv)"
    elif [ -f "/mnt/d/tools/hermes-env/bin/activate" ]; then
        . "/mnt/d/tools/hermes-env/bin/activate"
        echo "已激活 Hermes 专属环境 (/mnt/d/tools/hermes-env)"
    else
        echo "未找到 Hermes 虚拟环境" >&2
    fi
}
alias gk="grok"
alias gky="grok --always-approve --permission-mode bypassPermissions"
alias piy="pi -a"

# GitHub Copilot CLI
alias cpl="copilot"
alias cpy="copilot --allow-all"
alias copilot-yolo="copilot --allow-all"

# CodeBuddy CLI 安全包装器（过滤 NODE_OPTIONS 中的 --no-deprecation）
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

alias hsync="herdr-sync-names"

agy-switch() {
    local name="${1:-}"
    if [ -z "$name" ]; then
        printf 'Agy account name: '
        read -r name
    fi
    aga use "$name"
}
alias asw="agy-switch"
alias gsw="agy-switch"

# ------------------------------------------------------------------------------
# 6. 各 AI CLI 统一更新函数
# ------------------------------------------------------------------------------
update_volta_cli() {
    local package="$1"
    local command="$2"
    if ! command -v volta >/dev/null 2>&1; then
        printf 'Volta is not available in PATH.\n' >&2
        return 1
    fi
    volta install "$package" || return $?
    command -v "$command" >/dev/null 2>&1 && "$command" --version
}

update-codex() { update_volta_cli '@openai/codex' codex; }
update-claude() { update_volta_cli '@anthropic-ai/claude-code' claude; }
update-codebuddy() { update_volta_cli '@tencent-ai/codebuddy-code' codebuddy; }
update-grok() {
    if command -v grok >/dev/null 2>&1; then
        grok update || return $?
        grok --version 2>&1
    else
        powershell.exe -NoProfile -Command ". 'C:\Users\20636\.ai-cli\shell\shortcuts.ps1'; update-grok"
    fi
}
update-pi() {
    if command -v pi >/dev/null 2>&1; then
        pi update || update_volta_cli '@earendil-works/pi-coding-agent' pi
        pi --version
    else
        update_volta_cli '@earendil-works/pi-coding-agent' pi
    fi
}
update-playwright() {
    update_volta_cli '@playwright/test' playwright && update_volta_cli '@playwright/mcp' playwright-mcp
}
update-agy() { powershell.exe -NoProfile -Command ". 'C:\Users\20636\.ai-cli\shell\shortcuts.ps1'; update-agy"; }
update-hermes() { powershell.exe -NoProfile -Command ". 'C:\Users\20636\.ai-cli\shell\shortcuts.ps1'; update-hermes"; }
update-kimi() { powershell.exe -NoProfile -Command ". 'C:\Users\20636\.ai-cli\shell\shortcuts.ps1'; update-kimi"; }
update-herdr() { powershell.exe -NoProfile -Command ". 'C:\Users\20636\.ai-cli\shell\shortcuts.ps1'; update-herdr"; }
update-gemini() { update_volta_cli '@google/gemini-cli' gemini; }
update-copilot() { update_volta_cli '@github/copilot' copilot; }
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

update-ai-clis() {
    local update status=0
    for update in update-codex update-claude update-codebuddy update-grok update-pi update-copilot update-hermes update-kimi update-agy update-dsh update-herdr update-playwright; do
        printf '\n==> %s\n' "$update"
        "$update" || status=1
    done
    if [ "$status" -eq 0 ]; then
        printf '\nAll WSL AI CLIs are up to date.\n'
    else
        printf '\nOne or more WSL AI CLI updates failed.\n' >&2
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
alias up-km="update-kimi"
alias up-kimi="update-kimi"
alias update-km="update-kimi"

alias up-hdr="update-herdr"
alias up-herdr="update-herdr"
alias update-hdr="update-herdr"

alias up-agy="update-agy"
alias up-pw="update-playwright"
alias up-playwright="update-playwright"
alias update-pw="update-playwright"

alias up-gemini="update-gemini"
alias up-cp="update-copilot"
alias up-copilot="update-copilot"
alias update-cp="update-copilot"
alias update-copilot="update-copilot"

alias up-dsh="update-dsh"
alias update-dsh="update-dsh"
alias up-dafeiyu="update-dafeiyu"
alias up-dfy="update-dafeiyu"
alias update-dafeiyu="update-dafeiyu"

alias up-ai="update-ai-clis"
alias up-all="update-ai-clis"
alias update-all="update-ai-clis"

# ------------------------------------------------------------------------------
# 7. 终端标题与 Agy 跨端包装
# ------------------------------------------------------------------------------
set_terminal_title_to_cwd() {
    local dir_name="${PWD##*/}"
    [ -z "$dir_name" ] && dir_name="/"
    printf '\033]0;%s\007' "$dir_name"
}
PROMPT_COMMAND='set_terminal_title_to_cwd'

agy() {
    set_terminal_title_to_cwd
    local exit_code=0
    if [[ "$PWD" == /mnt/* ]]; then
        agy.exe "$@"
        exit_code=$?
    else
        local win_cwd bridge_dir
        win_cwd="$(wslpath -w "$PWD" 2>/dev/null || printf '%s' "$PWD")"
        bridge_dir="/mnt/c/Users/20636/.gemini"
        mkdir -p "$bridge_dir"
        (
            cd "$bridge_dir" && agy.exe --add-dir "$win_cwd" "$@"
        )
        exit_code=$?
    fi
    set_terminal_title_to_cwd
    return "$exit_code"
}

# Local legacy environment is retained during the first managed installation.
_ai_cli_shell_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
[ ! -f "$_ai_cli_shell_dir/shortcuts.legacy.bash" ] || . "$_ai_cli_shell_dir/shortcuts.legacy.bash"
[ ! -f "$_ai_cli_shell_dir/managed.bash" ] || . "$_ai_cli_shell_dir/managed.bash"
