#!/bin/sh
set -eu
project_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
if ! mount | rg -q 'on /Volumes/Siva '; then
    echo 'Attach /Volumes/Siva first.' >&2
    exit 1
fi
mkdir -p /Volumes/Siva/Development/OmarchyModels/models
python3 "$project_root/scripts/local-model-server.py" start
export OLLAMA_HOST=127.0.0.1:11435
ollama pull qwen3.5:4b
ollama create omarchy-local:4b -f "$project_root/docs/local-models/Modelfile"
python3 - "$project_root" <<'PY'
from pathlib import Path
import sys
src=Path(sys.argv[1])/'docs/local-models'
dst=Path.home()/'.codex-omarchy-local'
dst.mkdir(exist_ok=True)
for name in ('config.toml','models.json'):
    target=dst/name
    if target.exists():
        raise SystemExit('Refusing to overwrite existing configuration: '+str(target))
s=(src/'profile.config.toml.example').read_text().replace('__CODEX_HOME__',str(dst))
(dst/'config.toml').write_text(s)
(dst/'models.json').write_text((src/'models.json').read_text())
PY
