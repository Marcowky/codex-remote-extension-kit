#!/usr/bin/env bash
set -euo pipefail

# 从路径中提取以 .vscode-server 结尾的根目录
extract_vscode_root() {
  local path="$1"
  local needle=".vscode-server"

  if [[ "$path" != *"$needle"* ]]; then
    return 1
  fi

  printf '%s\n' "${path%%${needle}*}${needle}"
}

# 确保始终从脚本所在目录读取 .env，避免工作目录变化导致失败
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="$SCRIPT_DIR/.env"

# 没有 .env 就直接退出，避免使用到未定义的变量
if [ ! -f "$ENV_FILE" ]; then
  echo "Missing .env file at $ENV_FILE" >&2
  exit 1
fi

# 读取配置，导出其中的变量
set -a
# shellcheck disable=SC1090
. "$ENV_FILE"
set +a

: "${CODEX_VERSION:?CODEX_VERSION env var is required}"
: "${PROXY_HOST:?PROXY_HOST env var is required}"
: "${PROXY_PORT:?PROXY_PORT env var is required}"

PROXY_URL="http://${PROXY_HOST}:${PROXY_PORT}"
NO_PROXY_LIST="localhost,127.0.0.1,::1"

# 优先使用 VSCODE_GIT_ASKPASS_NODE 推断 .vscode-server 路径；否则回退 .env 中的 VSCODE_PATH
VSCODE_SERVER_ROOT=""

if [ -n "${VSCODE_GIT_ASKPASS_NODE:-}" ]; then
  if VSCODE_SERVER_ROOT="$(extract_vscode_root "$VSCODE_GIT_ASKPASS_NODE")"; then
    :
  else
    echo "VSCODE_GIT_ASKPASS_NODE 不包含 .vscode-server 段，忽略该值" >&2
  fi
fi

if [ -z "$VSCODE_SERVER_ROOT" ]; then
  : "${VSCODE_PATH:?VSCODE_PATH env var is required when VSCODE_GIT_ASKPASS_NODE is absent}"
  if [[ "$VSCODE_PATH" == *".vscode-server"* ]]; then
    VSCODE_SERVER_ROOT="$(extract_vscode_root "$VSCODE_PATH")"
  else
    VSCODE_SERVER_ROOT="$VSCODE_PATH/.vscode-server"
  fi
fi

TARGET_DIR="$VSCODE_SERVER_ROOT/extensions/openai.chatgpt-${CODEX_VERSION}-linux-x64/bin/linux-x86_64"
# 兼容两种目录结构：带 -linux-x64 或不带
TARGET_DIR_ALT="$VSCODE_SERVER_ROOT/extensions/openai.chatgpt-${CODEX_VERSION}/bin/linux-x86_64"

SELECTED_DIR=""
for candidate in "$TARGET_DIR" "$TARGET_DIR_ALT"; do
  if [ -d "$candidate" ]; then
    SELECTED_DIR="$candidate"
    break
  fi
done

if [ -z "$SELECTED_DIR" ]; then
  echo "Codex binary directory not found. Tried:" >&2
  echo "  $TARGET_DIR" >&2
  echo "  $TARGET_DIR_ALT" >&2
  exit 1
fi

echo "Using Codex path: $SELECTED_DIR"
TARGET_DIR="$SELECTED_DIR"

cd "$TARGET_DIR"

# 确定真实的 codex 可执行文件位置
CODEX_REAL=codex.real

mv codex $CODEX_REAL

if [ ! -x "$CODEX_REAL" ]; then
  echo "$CODEX_REAL is not executable; remove or fix before continuing" >&2
  exit 1
fi

# 先写入临时文件再替换，避免写入中断导致半成品
cat > codex.new <<EOF
#!/usr/bin/env bash
export HTTPS_PROXY="${PROXY_URL}"
export HTTP_PROXY="${PROXY_URL}"
export NO_PROXY="${NO_PROXY_LIST}"
# ------------------------------------------------
HERE="\$(cd -- "\$(dirname -- "\${BASH_SOURCE[0]}")" && pwd)"
exec "\$HERE/${CODEX_REAL}" "\$@"
EOF

chmod +x codex.new
mv codex.new codex
