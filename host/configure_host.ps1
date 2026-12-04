# Run as the Windows user who will be signed in.
# No admin required and no Windows service is installed.
$ErrorActionPreference = 'Stop'

$cred = 'C:\Tools\RustDesk\credentials.txt'
$exe  = 'C:\Tools\RustDesk\app\rustdesk.exe'
$cfg  = Join-Path $env:APPDATA 'RustDesk\config\RustDesk.toml'

if (-not (Test-Path -LiteralPath $exe)) { throw "RustDesk executable not found: $exe" }
if (-not (Test-Path -LiteralPath $cred)) { throw "Credentials file not found: $cred" }
if (-not (Test-Path -LiteralPath $cfg)) { throw "Start RustDesk once first; config not found: $cfg" }

Get-Process -Name 'RustDesk' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 2

$credLines = @(Get-Content -LiteralPath $cred)
$pwLine = $credLines | Where-Object { $_ -match '^PASSWORD=' } | Select-Object -First 1
if (-not $pwLine) { throw 'PASSWORD= line missing from credentials.txt' }
$pw = $pwLine.Substring($pwLine.IndexOf('=') + 1)
if ($pw.Length -lt 8) { throw 'Password too short in credentials.txt' }

$chars = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789'
$rng = [Security.Cryptography.RandomNumberGenerator]::Create()
$buf = New-Object byte[] 32
$rng.GetBytes($buf)
$sb = New-Object System.Text.StringBuilder
foreach ($b in $buf) { [void]$sb.Append($chars[$b % $chars.Length]) }
$salt = $sb.ToString()

# RustDesk 1.5.3 permanent-password format: SHA-256(password + salt), base64, '00' prefix.
$sha = [Security.Cryptography.SHA256]::Create()
$hash = $sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($pw + $salt))
$storage = '00' + [Convert]::ToBase64String($hash)

$txt = [IO.File]::ReadAllText($cfg)
if ($txt -notmatch '(?m)^password\s*=.*$') { throw 'password key missing in config' }
if ($txt -notmatch '(?m)^salt\s*=.*$') { throw 'salt key missing in config' }
$txt = [regex]::Replace($txt, '(?m)^password\s*=.*$', "password = '$storage'")
$txt = [regex]::Replace($txt, '(?m)^salt\s*=.*$', "salt = '$salt'")
[IO.File]::WriteAllText($cfg, $txt, (New-Object Text.UTF8Encoding($false)))

$check = [IO.File]::ReadAllText($cfg)
if ($check -notmatch "(?m)^password\s*=\s*'00[A-Za-z0-9+/=]+'") { throw 'hashed password not written' }
if ($check -notmatch "(?m)^salt\s*=\s*'[A-Za-z0-9]{32}'") { throw 'salt not written' }

$run = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
New-Item -Path $run -Force | Out-Null
$runCmd = '"' + $exe + '" --tray'
Set-ItemProperty -Path $run -Name 'RustDesk' -Value $runCmd -Type String

Start-Process -FilePath $exe -ArgumentList '--tray' -WorkingDirectory 'C:\Tools\RustDesk\app' -WindowStyle Hidden
Start-Sleep -Seconds 7

$proc = Get-Process -Name 'RustDesk' -ErrorAction SilentlyContinue | Select-Object -First 1
'PROC=' + $(if ($proc) { 'RUNNING PID=' + $proc.Id } else { 'NOT_RUNNING' })
'ID=' + ((& $exe --get-id 2>$null | Where-Object { $_ -match '^[0-9]{6,12}$' } | Select-Object -Last 1).Trim())
'CONFIG_HASH_OK=' + ($check -match "(?m)^password\s*=\s*'00[A-Za-z0-9+/=]+'")
'CONFIG_SALT_OK=' + ($check -match "(?m)^salt\s*=\s*'[A-Za-z0-9]{32}'")
'RUN_KEY_OK=' + ((Get-ItemProperty -Path $run -Name RustDesk -ErrorAction SilentlyContinue).RustDesk -eq $runCmd)
if ($proc) { 'LISTEN=' + (@(Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue | Where-Object { $_.OwningProcess -eq $proc.Id }).LocalPort -join ',') }
