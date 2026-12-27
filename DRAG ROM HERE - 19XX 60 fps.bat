@echo off
rem Drag your Smash 64 ROM onto this file to make the version with the features of 19XX Tournament Edition at 60 fps.
rem It makes a patched copy next to your ROM, which isn't changed.
setlocal DisableDelayedExpansion
set "ROM=%~f1"
set "QUIET=%~2"
set "PATCH=%~dp0patches\smash64-19xx-60fps.xdelta"
set "WANT=5b01d0397314619e15ad8ca09c36e960"
set "OUT=%~dp1Smash 64 - 19XX 60 fps.z64"
if not exist "%~dp0patches\apply.bat" (
  echo patches\apply.bat is missing. If this is still inside the zip, extract the whole folder first.
  pause
  exit /b 1
)
"%~dp0patches\apply.bat"
