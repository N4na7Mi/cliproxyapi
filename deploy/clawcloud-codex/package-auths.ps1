$source = "C:\Users\EDY\.cli-proxy-api"
$target = "C:\Users\EDY\Desktop\工作\codex-auths.zip"

if (!(Test-Path -LiteralPath $source)) {
  throw "Source auth directory not found: $source"
}

$files = Get-ChildItem -LiteralPath $source -Filter "codex-*.json" -File
if ($files.Count -eq 0) {
  throw "No codex auth json files found in $source"
}

Compress-Archive -Path ($files.FullName) -DestinationPath $target -Force
Write-Output $target
