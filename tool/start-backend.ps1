$ErrorActionPreference='Stop'
Set-Location (Join-Path $PSScriptRoot '../backend')
if(-not (Test-Path db.json)){Copy-Item -LiteralPath db.example.json -Destination db.json}
if(-not (Test-Path node_modules/json-server)){npm ci --no-audit --no-fund;if($LASTEXITCODE){exit $LASTEXITCODE}}
npm start
