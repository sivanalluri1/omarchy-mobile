#!/bin/sh
set -eu
project_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
python3 "$project_root/scripts/local-model-server.py" start
export CODEX_HOME="$HOME/.codex-omarchy-local"
exec codex "$@"
