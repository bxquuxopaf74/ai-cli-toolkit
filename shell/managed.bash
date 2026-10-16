# Shared management overrides. Load after the platform script and local overrides.
_AI_CLI_SHELL_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
_ai_cli_node=""
if [ -x "${VOLTA_HOME:-$HOME/.volta}/bin/volta" ]; then
    _ai_cli_node="$("${VOLTA_HOME:-$HOME/.volta}/bin/volta" which node 2>/dev/null)"
fi
if [ ! -x "$_ai_cli_node" ]; then _ai_cli_node="$(type -P node)"; fi
if [ -x "$_ai_cli_node" ]; then
    export PATH="$_AI_CLI_SHELL_DIR/../bin:$(dirname -- "$_ai_cli_node"):$PATH"
fi
ai-cli() { node "$_AI_CLI_SHELL_DIR/../tools/ai-cli.mjs" "$@"; }
alias cli-status='ai-cli status'
alias cli-doctor='ai-cli doctor'
# Undo only the historical Copilot alias; preserve unrelated user cp aliases.
if [[ "$(alias cp 2>/dev/null || true)" == "alias cp='copilot'" ]]; then unalias cp; fi
alias cpl='copilot'
alias cpy='copilot --allow-all'
alias copilot-yolo='copilot --allow-all'
codebuddy() {
    local executable="${VOLTA_HOME:-$HOME/.volta}/bin/codebuddy"
    [ -x "$executable" ] || executable="$(type -P codebuddy)" || return 127
    local clean_node_options="${NODE_OPTIONS:-}"
    clean_node_options="${clean_node_options//--no-deprecation/}"
    NODE_OPTIONS="$clean_node_options" "$executable" "$@"
}
update-codex() { ai-cli update codex "$@"; }
update-claude() { ai-cli update claude "$@"; }
update-codebuddy() { ai-cli update codebuddy "$@"; }
update-copilot() { ai-cli update copilot "$@"; }
update-gemini() { ai-cli update gemini "$@"; }
update-pi() { ai-cli update pi "$@"; }
update-grok() { ai-cli update grok "$@"; }
update-hermes() { ai-cli update hermes "$@"; }
update-kimi() { ai-cli update kimi "$@"; }
update-agy() { ai-cli update agy "$@"; }
update-playwright() { ai-cli update playwright "$@" && ai-cli update playwright-mcp "$@"; }
update-ai-clis() { ai-cli update all "$@"; }
[ ! -f "$_AI_CLI_SHELL_DIR/shortcuts.local.bash" ] || . "$_AI_CLI_SHELL_DIR/shortcuts.local.bash"
