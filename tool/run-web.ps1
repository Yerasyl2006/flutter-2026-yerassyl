param([switch]$Fakes)
$ErrorActionPreference='Stop'
$root=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
Set-Location $root
$owned=$null
try {
 if(-not $Fakes){
  $ready=$false
  try {$ready=(Invoke-WebRequest 'http://127.0.0.1:3002/screenings' -UseBasicParsing -TimeoutSec 2).StatusCode -eq 200}catch{$ready=$false}
  if(-not $ready){
   if(-not (Test-Path backend/db.json)){Copy-Item -LiteralPath backend/db.example.json -Destination backend/db.json}
   if(-not (Test-Path backend/node_modules/json-server)){Push-Location backend;try{npm ci --no-audit --no-fund;if($LASTEXITCODE){throw 'npm ci failed'}}finally{Pop-Location}}
   New-Item -ItemType Directory -Force -Path build/logs|Out-Null
   $owned=Start-Process -FilePath (Get-Command node.exe).Source -ArgumentList 'node_modules/json-server/lib/cli/bin.js','db.json','--host','127.0.0.1','--port','3002' -WorkingDirectory (Join-Path $root 'backend') -WindowStyle Hidden -PassThru -RedirectStandardOutput (Join-Path $root 'build/logs/backend.txt') -RedirectStandardError (Join-Path $root 'build/logs/backend-errors.txt')
   for($attempt=0;$attempt -lt 20;$attempt++){
    try{$ready=(Invoke-WebRequest 'http://127.0.0.1:3002/screenings' -UseBasicParsing -TimeoutSec 1).StatusCode -eq 200}catch{$ready=$false}
    if($ready){break};Start-Sleep -Milliseconds 500
   }
   if(-not $ready){throw 'Local server did not start; see build/logs'}
  }
 }
 $config=if($Fakes){'env/demo.json'}elseif(Test-Path env/omdb.local.json){'env/omdb.local.json'}else{'env/web.json'}
 $port=if($Fakes){7371}else{7372}
 flutter run -d chrome --web-port=$port --dart-define-from-file=$config
} finally {if($null -ne $owned -and -not $owned.HasExited){Stop-Process -Id $owned.Id -ErrorAction SilentlyContinue}}
