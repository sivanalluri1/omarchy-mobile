#!/bin/sh
set -eu
# Dedicated local state avoids loading cloud plugins and long inherited context.
export CODEX_HOME="$HOME/.codex-omarchy-local"
exec codex "$@"
