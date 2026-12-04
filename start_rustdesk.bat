@echo off
setlocal EnableExtensions
set "USB=%~d0"
set "APP=%USB%\RustDesk\app"

if not exist "%APP%\rustdesk.exe" (
  echo RustDesk is missing from %APP%
  echo Extract the portable release so rustdesk.exe is in RustDesk\app.
  pause
  exit /b 1
)
if not exist "%APP%\data\app.so" (
  echo RustDesk runtime is incomplete: data\app.so is missing.
  echo Repair the USB copy, then run this launcher again.
  pause
  exit /b 1
)

rem Clear an inherited Electron mode; RustDesk is not a Node runtime.
set "ELECTRON_RUN_AS_NODE="

rem Full paths: Git's usr\bin can shadow find.exe in PATH.
"%SystemRoot%\System32\tasklist.exe" /FI "IMAGENAME eq rustdesk.exe" 2>nul | "%SystemRoot%\System32\find.exe" /I "rustdesk.exe" >nul && (
  echo RustDesk is already running.
  exit /b 0
)

echo Starting RustDesk portable from %USB% ...
start "RustDesk" /D "%APP%" "%APP%\rustdesk.exe"
exit /b 0
