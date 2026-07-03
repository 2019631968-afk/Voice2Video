#!/usr/bin/env bash
set -euo pipefail

APP_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REPO_ROOT="$(cd "$APP_ROOT/.." && pwd)"
SERVICE_ROOT="$REPO_ROOT/AIService"
DESTINATION="${1:?AI runtime destination is required}"
PYTHON_RUNTIME="${PYTHON_RUNTIME:-$HOME/.local/share/uv/python/cpython-3.12.13-macos-aarch64-none}"
SITE_PACKAGES="$SERVICE_ROOT/.venv/lib/python3.12/site-packages"

if [ ! -x "$PYTHON_RUNTIME/bin/python3.12" ]; then
  echo "Missing Python runtime: $PYTHON_RUNTIME" >&2
  exit 1
fi
if [ ! -d "$SITE_PACKAGES" ]; then
  echo "Missing AI environment. Run AIService/scripts/setup.sh first." >&2
  exit 1
fi

rm -rf "$DESTINATION"
mkdir -p "$DESTINATION/scripts"

ditto "$PYTHON_RUNTIME" "$DESTINATION/python"
rsync -a \
  --exclude '__pycache__' \
  --exclude '*.pyc' \
  "$SITE_PACKAGES/" "$DESTINATION/site-packages/"
rsync -a \
  --exclude '__pycache__' \
  --exclude '*.pyc' \
  "$SERVICE_ROOT/src/" "$DESTINATION/src/"
cp "$SERVICE_ROOT/scripts/start_bundled.sh" "$DESTINATION/scripts/start.sh"
chmod +x "$DESTINATION/scripts/start.sh"

if [ -n "${AI_VOICE_PROFILE_DIR:-}" ]; then
  if [ ! -f "$AI_VOICE_PROFILE_DIR/profile.json" ]; then
    echo "Invalid voice profile: $AI_VOICE_PROFILE_DIR" >&2
    exit 1
  fi
  ditto "$AI_VOICE_PROFILE_DIR" "$DESTINATION/seed_voice"
fi

find "$DESTINATION" -type d -name '__pycache__' -prune -exec rm -rf {} +
find "$DESTINATION" -type f -name '*.pyc' -delete
