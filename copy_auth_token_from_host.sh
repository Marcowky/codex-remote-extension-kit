#!/usr/bin/env bash
set -euo pipefail

# 从 主机 中复制 auth.json 到 当前目录
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="$SCRIPT_DIR/.env"

if [ ! -f "$ENV_FILE" ]; then
  echo "Missing .env file at $ENV_FILE" >&2
  exit 1
fi

set -a
# shellcheck disable=SC1090
. "$ENV_FILE"
set +a

: "${CODEX_DIR:?CODEX_DIR env var is required}"

cp "$CODEX_DIR/auth.json" . || {
  echo "Failed to copy auth.json. Please ensure it exists in $CODEX_DIR"
  exit 1
}
echo "auth.json copied successfully."
