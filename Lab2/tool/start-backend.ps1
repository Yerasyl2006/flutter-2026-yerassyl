Set-Location (Join-Path $PSScriptRoot '../backend')
$env:npm_config_cache = Join-Path $PSScriptRoot '../.npm-cache'
if (-not (Test-Path node_modules/json-server)) { npm install; if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE } }
if (-not (Test-Path 'db.json')) { Copy-Item -LiteralPath 'db.example.json' -Destination 'db.json' }
npm start
