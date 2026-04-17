#!/bin/sh
set -eu

APP_PORT="${PORT:-8080}"
DOWNSTREAM_API_KEY="${DOWNSTREAM_API_KEY:-}"
MANAGEMENT_SECRET_KEY="${MANAGEMENT_SECRET_KEY:-}"
ENABLE_REMOTE_MANAGEMENT="${ENABLE_REMOTE_MANAGEMENT:-true}"
WS_AUTH="${WS_AUTH:-false}"

if [ -z "$DOWNSTREAM_API_KEY" ]; then
  echo "DOWNSTREAM_API_KEY is required" >&2
  exit 1
fi

AUTH_DIR="/data/auth"
mkdir -p "${AUTH_DIR}"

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

echo "CLIProxyAPI config generated:"
echo "  port=${APP_PORT}"
echo "  auth-dir=${AUTH_DIR}"

exec /app/cliproxyapi --config /app/config.yaml
