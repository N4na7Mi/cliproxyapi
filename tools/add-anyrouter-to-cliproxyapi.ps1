$ErrorActionPreference = "Stop"

# Fill these values before running.
$managementKey = "wjw030415"
$managementBase = "http://127.0.0.1:8317"
$anyrouterBaseUrl = "https://anyrouter.top"
$anyrouterApiKey = "YOUR_ANYROUTER_KEY"

# This prefix namespaces the routed models so they do not collide with other Claude channels.
$prefix = "anyrouter"

# Upstream model -> local alias mapping.
$models = @(
  @{
    name = "claude-opus-4-6"
    alias = "anyrouter/claude-opus-4-6"
  }
  @{
    name = "claude-sonnet-4"
    alias = "anyrouter/claude-sonnet-4"
  }
)

$headers = @{
  "x-app" = "cli"
  "anthropic-dangerous-direct-browser-access" = "true"
}

function Get-ClaudeKeyList {
  $resp = Invoke-RestMethod `
    -Method Get `
    -Uri "$managementBase/v0/management/claude-api-key" `
    -Headers @{ Authorization = "Bearer $managementKey" }

  if ($null -eq $resp) {
    return @()
  }

  $list = $resp.'claude-api-key'
  if ($null -eq $list) {
    return @()
  }

  if ($list -is [System.Array]) {
    return @($list)
  }

  return @($list)
}

function New-AnyrouterEntry {
  return @{
    "api-key" = $anyrouterApiKey
    "priority" = 0
    "prefix" = $prefix
    "base-url" = $anyrouterBaseUrl
    "proxy-url" = ""
    "models" = $models
    "headers" = $headers
    "excluded-models" = @()
  }
}

if ([string]::IsNullOrWhiteSpace($anyrouterApiKey) -or $anyrouterApiKey -eq "YOUR_ANYROUTER_KEY") {
  throw "Please edit `$anyrouterApiKey in this file before running."
}

$current = Get-ClaudeKeyList
$normalizedBase = $anyrouterBaseUrl.Trim().TrimEnd("/")
$merged = New-Object System.Collections.Generic.List[object]
$replaced = $false

foreach ($item in $current) {
  $itemBase = ""
  if ($null -ne $item.'base-url') {
    $itemBase = [string]$item.'base-url'
  } elseif ($null -ne $item.base_url) {
    $itemBase = [string]$item.base_url
  }

  $itemPrefix = ""
  if ($null -ne $item.prefix) {
    $itemPrefix = [string]$item.prefix
  }

  $sameBase = $itemBase.Trim().TrimEnd("/") -eq $normalizedBase
  $samePrefix = $itemPrefix.Trim() -eq $prefix

  if ($sameBase -or $samePrefix) {
    if (-not $replaced) {
      $merged.Add((New-AnyrouterEntry))
      $replaced = $true
    }
    continue
  }

  $merged.Add($item)
}

if (-not $replaced) {
  $merged.Add((New-AnyrouterEntry))
}

$payload = $merged | ConvertTo-Json -Depth 20

Write-Host "Writing merged Claude API key config to CLIProxyAPI..."
Write-Host "Management API: $managementBase"
Write-Host "Anyrouter base: $anyrouterBaseUrl"
Write-Host "Prefix: $prefix"

$result = Invoke-RestMethod `
  -Method Put `
  -Uri "$managementBase/v0/management/claude-api-key" `
  -Headers @{ Authorization = "Bearer $managementKey" } `
  -ContentType "application/json" `
  -Body $payload

Write-Host ""
Write-Host "CLIProxyAPI write result:"
$result | ConvertTo-Json -Depth 20

Write-Host ""
Write-Host "Current Claude API key entries:"
(Get-ClaudeKeyList) | ConvertTo-Json -Depth 20
