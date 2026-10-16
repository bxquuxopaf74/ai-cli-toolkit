#!/bin/bash
# Platform-aware shortcuts installation. No CLI body is installed or upgraded.
set -euo pipefail
TOOLKIT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
command -v node >/dev/null || { echo 'Node.js 20+ is required.' >&2; exit 1; }
node "$TOOLKIT_ROOT/tools/install-shortcuts.mjs" "$@"
