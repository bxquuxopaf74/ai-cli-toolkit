#!/bin/bash
set -euo pipefail
TOOLKIT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
exec node "$TOOLKIT_ROOT/tools/ai-cli.mjs" update "${@:-all}"
