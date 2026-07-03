#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DATA_DIR="${VOICE2VIDEO_AI_DATA_DIR:-$HOME/Library/Application Support/Voice2VideoAI}"
SEED_VOICE="$ROOT/seed_voice"
VOICE_DIR="$DATA_DIR/voices/wangkun-authorized"

if [ -d "$SEED_VOICE" ] && [ ! -f "$VOICE_DIR/profile.json" ]; then
  mkdir -p "$(dirname "$VOICE_DIR")"
  cp -R "$SEED_VOICE" "$VOICE_DIR"
fi

export PYTHONPATH="$ROOT/src:$ROOT/site-packages"
export PYTHONNOUSERSITE=1
export PYTHONDONTWRITEBYTECODE=1

exec "$ROOT/python/bin/python3.12" \
  -m uvicorn voice2video_ai.main:app \
  --host 127.0.0.1 \
  --port 8765
