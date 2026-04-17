# Codex OAuth on ClawCloud

This deployment keeps CLIProxyAPI in Codex OAuth mode.

## Required environment variables

- `DOWNSTREAM_API_KEY`

## Recommended environment variables

- `MANAGEMENT_SECRET_KEY`
- `ENABLE_REMOTE_MANAGEMENT=true`
- `WS_AUTH=false`
- `PORT=8080`
- `MANAGEMENT_STATIC_PATH=/app/static`
- `MANAGEMENT_PANEL_URL=https://cpamc.router-for.me/`

## Persistent storage

Mount a persistent volume to `/data`.

CLIProxyAPI will use:

- auth-dir: `/data/auth`
- management static dir: `/app/static`

Your existing Codex OAuth JSON files must be placed inside `/data/auth`.

## What to upload into /data/auth

Copy your local files from:

- `C:\Users\EDY\.cli-proxy-api\codex-*.json`

Optional:

- `C:\Users\EDY\.cli-proxy-api\config.yaml` is not required for cloud runtime.

## Client connection

- Base URL: `https://<your-clawcloud-domain>`
- API Key: `DOWNSTREAM_API_KEY`

## Recommended image name

- `ghcr.io/<owner>/flow-codex:latest`
