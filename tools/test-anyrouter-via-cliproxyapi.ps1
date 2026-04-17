$ErrorActionPreference = "Stop"

# Fill these values before running.
$proxyApiBase = "http://127.0.0.1:8317"
$proxyApiKey = "wjw030415"
$model = "anyrouter/claude-opus-4-6"

$body = @{
  model = $model
  messages = @(
    @{
      role = "user"
      content = "Reply with exactly one visible character: A"
    }
  )
  max_tokens = 1
  temperature = 0
  stream = $false
} | ConvertTo-Json -Depth 10

Write-Host "POST $proxyApiBase/v1/chat/completions"
Write-Host "Model: $model"
Write-Host ""

try {
  $response = Invoke-RestMethod `
    -Method Post `
    -Uri "$proxyApiBase/v1/chat/completions" `
    -Headers @{ Authorization = "Bearer $proxyApiKey" } `
    -ContentType "application/json" `
    -Body $body

  Write-Host "Response JSON:"
  $response | ConvertTo-Json -Depth 20
}
catch {
  Write-Host "Request failed."
  if ($_.Exception.Response -and $_.Exception.Response.GetResponseStream) {
    $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
    $errorBody = $reader.ReadToEnd()
    $reader.Close()
    Write-Host $errorBody
  } else {
    Write-Host $_.Exception.Message
  }
  throw
}
