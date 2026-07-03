#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
UV="${UV:-$HOME/.local/bin/uv}"

if [ ! -x "$ROOT/.venv/bin/python" ]; then
  "$UV" venv "$ROOT/.venv" --python 3.12
fi
"$UV" pip install --python "$ROOT/.venv/bin/python" --editable "$ROOT"

echo "Environment ready: $ROOT/.venv"
