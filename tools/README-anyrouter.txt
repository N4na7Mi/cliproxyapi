1. Edit `add-anyrouter-to-cliproxyapi.ps1`
   Fill:
   - `$managementKey`
   - `$managementBase` if your CLIProxyAPI management port is not 8317
   - `$anyrouterBaseUrl`
   - `$anyrouterApiKey`

2. Run:
   powershell -ExecutionPolicy Bypass -File .\tools\add-anyrouter-to-cliproxyapi.ps1

3. Edit `test-anyrouter-via-cliproxyapi.ps1` if needed
   Fill:
   - `$proxyApiBase`
   - `$proxyApiKey`
   - `$model`

4. Run:
   powershell -ExecutionPolicy Bypass -File .\tools\test-anyrouter-via-cliproxyapi.ps1

Notes:
- The add script merges with your existing `claude-api-key` entries instead of blindly overwriting them.
- It replaces an existing entry when either the same `base-url` or the same `prefix` is found.
- The local test goes through `CLIProxyAPI -> anyrouter` using `/v1/chat/completions`.
- Model aliases are namespaced under `anyrouter/` to avoid collisions.
