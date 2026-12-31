@echo off
setlocal
set "UE_ROOT=C:\Program Files\Epic Games\UE_5.9"
set "UAT=%UE_ROOT%\Engine\Build\BatchFiles\RunUAT.bat"
set "PROJECT=%~dp0UNDERGROUND.uproject"
set "OUTPUT=%~dp0Build\Win64"
if not exist "%UAT%" (
  echo Unreal Engine 5.9 was not found at:
  echo %UE_ROOT%
  echo Install UE 5.9 with the C++ toolchain and Windows SDK, then retry.
  pause
  exit /b 1
)
if not exist "%PROJECT%" (
  echo UNDERGROUND.uproject was not found beside this script.
  pause
  exit /b 1
)
call "%UAT%" BuildCookRun -project="%PROJECT%" -noP4 -platform=Win64 -clientconfig=Development -build -cook -stage -pak -archive -archivedirectory="%OUTPUT%" -utf8output
if errorlevel 1 (
  echo Packaging failed. Check the Unreal Automation Tool output above.
  pause
  exit /b 1
)
echo Build complete: %OUTPUT%
pause
endlocal
