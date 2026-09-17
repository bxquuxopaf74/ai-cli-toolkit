#!/bin/bash
# ==============================================================================
# AI CLI Toolkit - 批量升级所有 AI CLI 工具 (WSL Ubuntu)
# ==============================================================================
set -euo pipefail

SHORTCUTS_PATH="/mnt/c/Users/20636/.ai-cli/shell/shortcuts.bash"
if [ -f "$SHORTCUTS_PATH" ]; then
    . "$SHORTCUTS_PATH"
fi

update-ai-clis
