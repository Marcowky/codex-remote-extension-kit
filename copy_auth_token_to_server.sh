#!/usr/bin/env bash
set -euo pipefail

# 复制当前目录的 auth.json 到 服务器 的 codex 目录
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

# 若 codex 目录不存在，则创建
mkdir -p "$CODEX_DIR"

# 从 当前目录 复制 auth.json 到 codex 目录
cp ./auth.json "$CODEX_DIR" || {
  echo "Failed to copy auth.json. Please ensure it exists in the current directory"
  exit 1
}
echo "auth.json copied successfully."
