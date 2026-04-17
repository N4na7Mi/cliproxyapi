# ClawCloud Deploy

This deployment package is optimized for the current anyrouter use case.

## What it does

- Builds the current CLIProxyAPI source into a Linux container image
- Generates `config.yaml` at runtime from environment variables
- Exposes the management panel and API on the same public service
- Stores auth files in `/data/auth`

## Required environment variables

- `DOWNSTREAM_API_KEY`
- `UPSTREAM_API_KEY`

## Optional environment variables

- `MANAGEMENT_SECRET_KEY`
- `UPSTREAM_BASE_URL` (default: `https://anyrouter.top`)
- `ENABLE_MODEL_OPUS_46` (default: `true`)
- `ENABLE_MODEL_OPUS_47` (default: `true`)
- `ENABLE_MODEL_SONNET_4` (default: `true`)
- `PORT` (default: `8080`)

## Recommended ClawCloud settings

- Container port: `8080`
- Public access: enabled
- Persistent storage: mount to `/data`

## Client connection

- Base URL: `https://<your-clawcloud-domain>`
- API Key: `DOWNSTREAM_API_KEY`
- Model examples:
  - `anyrouter/claude-opus-4-6[1m]`
  - `anyrouter/claude-opus-4-7[1m]`
  - `anyrouter/claude-sonnet-4[1m]`
