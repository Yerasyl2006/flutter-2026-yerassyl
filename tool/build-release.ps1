param([switch]$Production)
$ErrorActionPreference='Stop'
Set-Location (Join-Path $PSScriptRoot '..')
$config=if($Production){'env/prod.json'}else{'env/demo.json'}
if($Production){$data=Get-Content $config -Raw|ConvertFrom-Json;if([string]::IsNullOrWhiteSpace($data.API_HOST)){throw 'Set the actual hosted HTTPS API_HOST in env/prod.json before a production build.'}}
$line=Select-String -Path pubspec.yaml -Pattern '^version:\s*([^+\s]+)'
$version=$line.Matches[0].Groups[1].Value
flutter build apk --release --split-per-abi --obfuscate --split-debug-info="build/symbols/$version" --dart-define-from-file=$config
exit $LASTEXITCODE
