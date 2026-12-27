@echo off
rem Drag your Smash 64 ROM onto this file. It makes a patched copy next to it; your ROM isn't changed.
rem From a command line: patch.bat "rom.z64" [1|2]   (1: 60 fps, 2: 60 fps with 19XX's features)
setlocal DisableDelayedExpansion
title Smash 64 at 60 fps
set "ROM=%~f1"
set "PICK=%~2"
rem (xdelta takes options from a variable called XDELTA: it has to be empty)
set "XDELTA="
set "XD_EXE=%~dp0xdelta3\xdelta3.exe"

if "%~1"=="" (
  echo Drag your Smash 64 ROM onto patch.bat. It has to be the US version, in .z64 format.
  goto fail
)
if not exist "%ROM%" (
  echo Can't find that file.
  goto fail
)
if not exist "%XD_EXE%" (
  echo xdelta3\xdelta3.exe is missing. If this is still inside the zip, extract the whole folder first.
  goto fail
)

echo Checking your ROM...
set "FILE=%ROM%"
call :md5
if /i not "%MD5%"=="f7c52568a31aadf26e14dc2b6416b2ed" (
  echo.
  echo This isn't the unmodified US version of Smash 64 in .z64 format, so the patch won't fit.
  echo .n64 and .v64 files have to be converted to .z64 first. ROMs that are already patched don't work.
  goto fail
)

if not defined PICK (
  echo.
  echo   1. The original game at 60 fps
  echo   2. 60 fps with the features of 19XX Tournament Edition
  echo.
  choice /c 12 /n /m "Which one? Press 1 or 2: "
  if errorlevel 2 (set "PICK=2") else set "PICK=1"
)
if "%PICK%"=="1" (
  set "PATCH=%~dp0patches\smash64-60fps.xdelta"
  set "WANT=37c08f40c0d1b303ddd3ec4931cf0977"
  set "OUT=%~dp1Smash 64 - 60 fps.z64"
) else if "%PICK%"=="2" (
  set "PATCH=%~dp0patches\smash64-19xx-60fps.xdelta"
  set "WANT=3e42191d899dc9346be4222663167906"
  set "OUT=%~dp1Smash 64 - 19XX 60 fps.z64"
) else (
  echo The version has to be 1 or 2.
  goto fail
)

if exist "%OUT%" (
  echo.
  echo There already is one: "%OUT%"
  choice /c YN /m "Replace it?"
  if errorlevel 2 goto fail
)

echo Patching...
"%XD_EXE%" -d -f -s "%ROM%" "%PATCH%" "%OUT%"
if errorlevel 1 (
  echo The patch didn't work.
  goto fail
)
set "FILE=%OUT%"
call :md5
if /i not "%MD5%"=="%WANT%" (
  del "%OUT%"
  echo The result didn't come out right, so it was deleted.
  goto fail
)
echo.
echo Done: "%OUT%"
if "%~2"=="" pause
exit /b 0

:fail
echo.
if "%~2"=="" pause
exit /b 1

rem (FILE and not an argument: call would trip over a % in the name.)
rem The second line certutil prints is the hash (with spaces in it on old versions of Windows)
:md5
set "MD5="
for /f "skip=1 delims=" %%h in ('certutil -hashfile "%FILE%" MD5') do if not defined MD5 set "MD5=%%h"
set "MD5=%MD5: =%"
exit /b 0
