param([Parameter(Mandatory=$true)][Uri]$TripsUrl)
$ErrorActionPreference='Stop'
if ($TripsUrl.Scheme -ne 'https' -or $TripsUrl.UserInfo -or $TripsUrl.Query -or $TripsUrl.Fragment) {
  throw 'Provide the HTTPS trips URL without credentials, query parameters or fragment.'
}
$resourcePath=$TripsUrl.AbsolutePath.TrimEnd('/')
if (-not $resourcePath.EndsWith('/trips')) { throw 'The resource URL must end with /trips.' }
$root=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$prefix=$resourcePath.Substring(0,$resourcePath.Length-6)
$config=[ordered]@{ENV='production';USE_FAKES='false';USE_HTTP='false';API_HOST=$TripsUrl.Authority;API_PATH=$prefix;CATALOGUE_HOST='countries.dev'}
$config | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $root 'env/prod.json') -Encoding utf8
$collectionPath=Join-Path $root 'docs/Tripfolio.postman_collection.json'
$collection=Get-Content -LiteralPath $collectionPath -Raw | ConvertFrom-Json
($collection.variable | Where-Object key -eq 'baseUrl').value='https://'+$TripsUrl.Authority+$prefix
$collection | ConvertTo-Json -Depth 32 | Set-Content -LiteralPath $collectionPath -Encoding utf8
Write-Output ('Configured HTTPS CRUD: https://'+$TripsUrl.Authority+$resourcePath)
