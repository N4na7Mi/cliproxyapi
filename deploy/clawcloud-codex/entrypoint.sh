#!/bin/sh
set -eu

APP_PORT="${PORT:-8080}"
DOWNSTREAM_API_KEY="${DOWNSTREAM_API_KEY:-}"
MANAGEMENT_SECRET_KEY="${MANAGEMENT_SECRET_KEY:-}"
ENABLE_REMOTE_MANAGEMENT="${ENABLE_REMOTE_MANAGEMENT:-true}"
WS_AUTH="${WS_AUTH:-false}"
MANAGEMENT_STATIC_PATH="${MANAGEMENT_STATIC_PATH:-/app/static}"
MANAGEMENT_PANEL_URL="${MANAGEMENT_PANEL_URL:-https://cpamc.router-for.me/}"

if [ -z "$DOWNSTREAM_API_KEY" ]; then
  echo "DOWNSTREAM_API_KEY is required" >&2
  exit 1
fi

AUTH_DIR="/data/auth"
mkdir -p "${AUTH_DIR}"
mkdir -p "${MANAGEMENT_STATIC_PATH}"

if [ ! -s "${MANAGEMENT_STATIC_PATH}/management.html" ]; then
  echo "Bootstrapping management.html from ${MANAGEMENT_PANEL_URL}"
  curl -fsSL "${MANAGEMENT_PANEL_URL}" -o "${MANAGEMENT_STATIC_PATH}/management.html" || true
fi

cat > /app/config.yaml <<EOF
host: "0.0.0.0"
port: ${APP_PORT}
remote-management:
  allow-remote: ${ENABLE_REMOTE_MANAGEMENT}
  secret-key: "${MANAGEMENT_SECRET_KEY}"
auth-dir: "${AUTH_DIR}"
api-keys:
  - "${DOWNSTREAM_API_KEY}"
debug: false
logging-to-file: false
ws-auth: ${WS_AUTH}
EOF

export MANAGEMENT_STATIC_PATH

echo "CLIProxyAPI config generated:"
echo "  port=${APP_PORT}"
echo "  auth-dir=${AUTH_DIR}"
echo "  management-static=${MANAGEMENT_STATIC_PATH}"

exec /app/cliproxyapi --config /app/config.yaml
