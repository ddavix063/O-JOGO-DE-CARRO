@echo off
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Package-UNDERGROUND-Win64.ps1" %*
if errorlevel 1 (
  echo.
  echo Packaging failed. Check the PowerShell output above.
  pause
  exit /b 1
)
echo.
echo UNDERGROUND Windows package created.
pause
endlocal
