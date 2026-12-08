$ErrorActionPreference='Stop'
Set-Location (Join-Path $PSScriptRoot '..')
dart format --output=none --set-exit-if-changed lib test tool
if($LASTEXITCODE){exit $LASTEXITCODE}
& (Join-Path $PSScriptRoot 'check_layers.ps1')
if($LASTEXITCODE){exit $LASTEXITCODE}
& (Join-Path $PSScriptRoot 'check_structure.ps1')
if($LASTEXITCODE){exit $LASTEXITCODE}
flutter analyze --no-pub
if($LASTEXITCODE){exit $LASTEXITCODE}
flutter test --no-pub --concurrency=8
exit $LASTEXITCODE
