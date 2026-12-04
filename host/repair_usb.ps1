param(
  [switch]$Force,
  [string]$TestRoot,
  [string]$SourceApp = 'C:\Tools\RustDesk\portable_full'
)
$ErrorActionPreference = 'Stop'

$src = $SourceApp
if (-not (Test-Path -LiteralPath (Join-Path $src 'rustdesk.exe'))) { throw "Portable source missing: $src" }
if (-not (Test-Path -LiteralPath (Join-Path $src 'data\app.so'))) { throw "Portable source is incomplete: app.so missing in $src" }

if ($TestRoot) {
  $root = $TestRoot.TrimEnd('\') + '\'
} else {
  $cands = @(Get-Volume | Where-Object { $_.DriveType -eq 'Removable' -and $_.DriveLetter } | ForEach-Object { $_.DriveLetter + ':\' })
  $hits = @($cands | Where-Object { Test-Path -LiteralPath (Join-Path $_ 'RustDesk\app\rustdesk.exe') })
  if ($hits.Count -eq 1) { $root = $hits[0] }
  elseif ($hits.Count -gt 1 -and $Force) { $root = $hits[0] }
  elseif ($cands.Count -eq 1) { $root = $cands[0] }
  else {
    'Removable drives found: ' + ($cands -join ', ')
    'No single target USB found. Reinsert the USB drive, then run again.'
    exit 2
  }
}

if ($root -match '^[C-Fa-f]:\\') { throw "Refusing to write to internal drive: $root" }
if (-not (Test-Path -LiteralPath $root)) { throw "Target not found: $root" }

$destApp = Join-Path $root 'RustDesk\app'
New-Item -ItemType Directory -Path $destApp -Force | Out-Null
'Copying complete RustDesk runtime to ' + $root
& (Join-Path $env:SystemRoot 'System32\robocopy.exe') $src $destApp /E /COPY:DAT /R:2 /W:1 /NFL /NDL /NJH /NJS /NP | Out-Null
$rc = $LASTEXITCODE
if ($rc -ge 8) { throw "robocopy failed with exit code $rc" }

$ok = (Test-Path -LiteralPath (Join-Path $destApp 'rustdesk.exe')) -and (Test-Path -LiteralPath (Join-Path $destApp 'data\app.so'))
'USB_APP_OK=' + $ok
if (-not $ok) { throw 'Repair verification failed' }
'USB_APP_PATH=' + $destApp
'USB_APP_SO_BYTES=' + (Get-Item -LiteralPath (Join-Path $destApp 'data\app.so')).Length
