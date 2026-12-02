Get-ChildItem $PSScriptRoot -Filter *.ps1 | ForEach-Object {
  $scriptTokens=$null
  $scriptErrors=$null
  [System.Management.Automation.Language.Parser]::ParseFile($_.FullName,[ref]$scriptTokens,[ref]$scriptErrors) | Out-Null
  if ($scriptErrors.Count) { throw ($scriptErrors.Message -join '; ') }
}
$env:PUB_CACHE=Join-Path $PSScriptRoot '../.pub-cache'
Set-Location (Join-Path $PSScriptRoot '..')
dart format --output=none --set-exit-if-changed lib test tool
if($LASTEXITCODE -ne 0){exit $LASTEXITCODE}
& (Join-Path $PSScriptRoot 'check_layers.ps1')
if($LASTEXITCODE -ne 0){exit $LASTEXITCODE}
& (Join-Path $PSScriptRoot 'check_structure.ps1')
if($LASTEXITCODE -ne 0){exit $LASTEXITCODE}
flutter analyze --no-pub
if($LASTEXITCODE -ne 0){exit $LASTEXITCODE}
flutter test --no-pub --concurrency=8
exit $LASTEXITCODE

