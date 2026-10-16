#!/bin/bash
# ==============================================================================
# AI CLI Toolkit - WSL Ubuntu Bash 环境卸载器
# ==============================================================================
set -euo pipefail

TOOLKIT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
exec node "$TOOLKIT_ROOT/tools/install-shortcuts.mjs" --uninstall "$@"
