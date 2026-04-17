#!/bin/sh
set -eu

APP_PORT="${PORT:-8080}"
DOWNSTREAM_API_KEY="${DOWNSTREAM_API_KEY:-}"
MANAGEMENT_SECRET_KEY="${MANAGEMENT_SECRET_KEY:-}"
UPSTREAM_API_KEY="${UPSTREAM_API_KEY:-}"
UPSTREAM_BASE_URL="${UPSTREAM_BASE_URL:-https://anyrouter.top}"
ENABLE_MODEL_OPUS_46="${ENABLE_MODEL_OPUS_46:-true}"
ENABLE_MODEL_OPUS_47="${ENABLE_MODEL_OPUS_47:-true}"
ENABLE_MODEL_SONNET_4="${ENABLE_MODEL_SONNET_4:-true}"

if [ -z "$DOWNSTREAM_API_KEY" ]; then
  echo "DOWNSTREAM_API_KEY is required" >&2
  exit 1
fi

if [ -z "$UPSTREAM_API_KEY" ]; then
  echo "UPSTREAM_API_KEY is required" >&2
  exit 1
fi

if [ -n "$MANAGEMENT_SECRET_KEY" ]; then
  MGMT_ALLOW_REMOTE="true"
else
  MGMT_ALLOW_REMOTE="false"
fi

cat > /app/config.yaml <<EOF
host: "0.0.0.0"
port: ${APP_PORT}
remote-management:
  allow-remote: ${MGMT_ALLOW_REMOTE}
  secret-key: "${MANAGEMENT_SECRET_KEY}"
auth-dir: "/data/auth"
api-keys:
  - "${DOWNSTREAM_API_KEY}"
debug: false
logging-to-file: false
claude-api-key:
  - api-key: "${UPSTREAM_API_KEY}"
    base-url: "${UPSTREAM_BASE_URL}"
    models:
EOF

append_model() {
  NAME="$1"
  ALIAS="$2"
  cat >> /app/config.yaml <<EOF
      - name: "${NAME}"
        alias: "${ALIAS}"
EOF
}

if [ "$ENABLE_MODEL_OPUS_46" = "true" ] || [ "$ENABLE_MODEL_OPUS_46" = "1" ]; then
  append_model "claude-opus-4-6" "anyrouter/claude-opus-4-6[1m]"
fi

if [ "$ENABLE_MODEL_OPUS_47" = "true" ] || [ "$ENABLE_MODEL_OPUS_47" = "1" ]; then
  append_model "claude-opus-4-7" "anyrouter/claude-opus-4-7[1m]"
fi

if [ "$ENABLE_MODEL_SONNET_4" = "true" ] || [ "$ENABLE_MODEL_SONNET_4" = "1" ]; then
  append_model "claude-sonnet-4" "anyrouter/claude-sonnet-4[1m]"
fi

exec /app/cliproxyapi --config /app/config.yaml
