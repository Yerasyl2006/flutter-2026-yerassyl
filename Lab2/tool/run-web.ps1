param([switch]$Fakes)
$ErrorActionPreference = 'Stop'
$root = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
Set-Location $root
$env:PUB_CACHE = Join-Path $root '.pub-cache'
$ownedBackend = $null
try {
  if (-not $Fakes) {
    if (-not (Test-Path 'backend/db.json')) { Copy-Item -LiteralPath 'backend/db.example.json' -Destination 'backend/db.json' }
    $ready = $false
    try { $ready = (Invoke-WebRequest 'http://127.0.0.1:3000/trips' -UseBasicParsing -TimeoutSec 2).StatusCode -eq 200 } catch { $ready = $false }
    if (-not $ready) {
      if (-not (Test-Path 'backend/node_modules/json-server')) {
        $env:npm_config_cache = Join-Path $root '.npm-cache'
        Push-Location backend
        try { npm ci --no-audit --no-fund; if ($LASTEXITCODE -ne 0) { throw 'npm ci failed' } } finally { Pop-Location }
      }
      New-Item -ItemType Directory -Force -Path build/logs | Out-Null
      $ownedBackend = Start-Process -FilePath (Get-Command node.exe).Source -ArgumentList 'node_modules/json-server/lib/cli/bin.js','db.json','--host','127.0.0.1','--port','3000' -WorkingDirectory (Join-Path $root 'backend') -WindowStyle Hidden -PassThru -RedirectStandardOutput (Join-Path $root 'build/logs/backend.log') -RedirectStandardError (Join-Path $root 'build/logs/backend-error.log')
      for ($attempt=0; $attempt -lt 15; $attempt++) {
        try { $ready = (Invoke-WebRequest 'http://127.0.0.1:3000/trips' -UseBasicParsing -TimeoutSec 1).StatusCode -eq 200 } catch { $ready = $false }
        if ($ready) { break }; Start-Sleep -Seconds 1
      }
      if (-not $ready) { throw 'Local CRUD server did not start; see build/logs/backend-error.log' }
    }
  }
  $environment = if ($Fakes) { 'env/demo.json' } else { 'env/web.json' }
  $port = if ($Fakes) { 7361 } else { 7360 }
  flutter run -d chrome --web-port=$port --dart-define-from-file=$environment
} finally {
  if ($null -ne $ownedBackend -and -not $ownedBackend.HasExited) { Stop-Process -Id $ownedBackend.Id -ErrorAction SilentlyContinue }
}

