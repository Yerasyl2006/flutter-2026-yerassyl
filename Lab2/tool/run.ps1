$env:PUB_CACHE = Join-Path $PSScriptRoot '..\.pub-cache'
Set-Location (Join-Path $PSScriptRoot '..')
flutter run --dart-define-from-file=env/demo.json
