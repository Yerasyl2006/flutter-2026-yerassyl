$ErrorActionPreference='Stop'
$root=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$problems=[Collections.Generic.List[string]]::new()
Get-ChildItem -LiteralPath (Join-Path $root 'lib') -Recurse -Filter '*.dart' | ForEach-Object {
  $source=[IO.File]::ReadAllText($_.FullName)
  $count=[regex]::Matches($source,'(?m)^(?:(?:abstract|interface|final|sealed|base)\s+)*class\s+\w+').Count
  if($count -gt 1){$problems.Add("More than one class: $($_.FullName)")}
  if($_.Name -eq 'utils.dart'){$problems.Add("Forbidden utils.dart: $($_.FullName)")}
  $match=[regex]::Match($source,'Widget build\(BuildContext context\)\s*(\{|=>)')
  if($match.Success){
    $start=$match.Index
    if($match.Groups[1].Value -eq '=>'){$end=$source.IndexOf(';',$start)}
    else{
      $depth=0;$end=$start
      for($i=$source.IndexOf('{',$start);$i -lt $source.Length;$i++){
        if($source[$i] -eq '{'){$depth++}
        if($source[$i] -eq '}'){$depth--;if($depth -eq 0){$end=$i;break}}
      }
    }
    if($end -gt $start -and ($source.Substring($start,$end-$start+1) -split "\n").Count -gt 60){$problems.Add("build longer than 60 lines: $($_.FullName)")}
  }
}
Get-ChildItem -LiteralPath (Join-Path $root 'test') -Recurse -Filter '*_test.dart' | ForEach-Object {
  $relative=$_.FullName.Substring((Join-Path $root 'test').Length+1).Replace('_test.dart','.dart')
  if(-not (Test-Path -LiteralPath (Join-Path (Join-Path $root 'lib') $relative))){$problems.Add("Test does not mirror lib: $relative")}
}
if($problems.Count){$problems;exit 1}
