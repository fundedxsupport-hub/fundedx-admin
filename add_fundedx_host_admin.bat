@echo off
set "HOSTS=%SystemRoot%\System32\drivers\etc\hosts"
set "ENTRY=127.0.0.1 fundedx-admin.local"

findstr /C:"fundedx-admin.local" "%HOSTS%" >nul
if %errorlevel% equ 0 (
  echo fundedx-admin.local already exists in hosts file.
) else (
  echo %ENTRY%>>"%HOSTS%"
  echo fundedx-admin.local added to hosts file.
)

pause
