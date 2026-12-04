param(
  [string]$Root = $env:APPDATA,
  [string[]]$Names = @('RustDesk','9router'),
  [string]$OutFile = (Join-Path (Split-Path -Parent $PSScriptRoot) 'appdata-inventory.json')
)
$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $Root)) { throw "AppData root not found: $Root" }
$base = (Resolve-Path -LiteralPath $Root).Path.TrimEnd('\')

$entries = New-Object System.Collections.Generic.List[object]
foreach ($name in $Names) {
  $dir = Join-Path $base $name
  if (-not (Test-Path -LiteralPath $dir)) { continue }
  foreach ($file in @(Get-ChildItem -LiteralPath $dir -Recurse -File -Force -ErrorAction SilentlyContinue)) {
    $relative = $file.FullName.Substring($base.Length).TrimStart('\')
    $entries.Add([pscustomobject]@{
      App = $name
      Path = $relative
      Bytes = $file.Length
      ModifiedUtc = $file.LastWriteTimeUtc.ToString('o')
    })
  }
}

$total = ($entries | Measure-Object -Property Bytes -Sum).Sum
$document = [pscustomobject]@{
  GeneratedUtc = (Get-Date).ToUniversalTime().ToString('o')
  Root = $base
  Names = $Names
  FileCount = $entries.Count
  TotalBytes = [long]$total
  Note = 'Inventory only. File contents are not read or copied.'
  Entries = $entries
}

$json = $document | ConvertTo-Json -Depth 6
[IO.File]::WriteAllText($OutFile, $json, (New-Object Text.UTF8Encoding($false)))
'INVENTORY_OK=' + (Test-Path -LiteralPath $OutFile)
'FILES=' + $entries.Count
'BYTES=' + $total
'OUT=' + (Resolve-Path -LiteralPath $OutFile).Path
