param([switch]$Production)
$env:PUB_CACHE = Join-Path $PSScriptRoot '../.pub-cache'
$env:GRADLE_USER_HOME = Join-Path $PSScriptRoot '../.gradle-cache'
Set-Location (Join-Path $PSScriptRoot '..')
$environment = if ($Production) { 'env/prod.json' } else { 'env/demo.json' }
if ($Production) {
  $config = Get-Content $environment -Raw | ConvertFrom-Json
  if ([string]::IsNullOrWhiteSpace($config.API_HOST)) { throw 'Заполните API_HOST в env/prod.json адресом вашего MockAPI.' }
}
$versionLine = Select-String -Path pubspec.yaml -Pattern '^version:\s*([^+\s]+)'
$version = $versionLine.Matches[0].Groups[1].Value
flutter --suppress-analytics build apk --release --split-per-abi --obfuscate --split-debug-info="build/symbols/$version" --dart-define-from-file=$environment
exit $LASTEXITCODE
