$root = Join-Path $PSScriptRoot '../lib'
$violations = Get-ChildItem -LiteralPath $root -Recurse -Filter '*.dart' | Where-Object { (Select-String -LiteralPath $_.FullName -SimpleMatch 'package:http' -Quiet) -and $_.FullName -notmatch '[\\/]core[\\/]api[\\/]' -and $_.Name -notlike '*_repository.dart' }
if ($violations) { $violations.FullName; exit 1 }
