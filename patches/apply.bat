@echo off
rem The part that both "DRAG ROM HERE" files share. They set ROM, PATCH, WANT (the MD5 of the result), OUT and QUIET.
title Smash 64 at 60 fps
rem (xdelta takes options from a variable called XDELTA: it has to be empty)
set "XDELTA="
set "XD_EXE=%~dp0..\xdelta3\xdelta3.exe"

if not defined PATCH (
  echo Drag your ROM onto one of the "DRAG ROM HERE" files instead of opening this one.
  goto fail
)
if not defined ROM (
  echo Don't open this file: drag your Smash 64 ROM onto it. It has to be the US version, in .z64 format.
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
if not defined QUIET pause
exit /b 0

:fail
echo.
if not defined QUIET pause
exit /b 1

rem (FILE and not an argument: call would trip over a % in the name, and so would running certutil inside the for.)
rem The second line certutil prints is the hash (with spaces in it on old versions of Windows)
:md5
set "MD5="
set "HASH=%TEMP%\smash64-60fps-%RANDOM%.txt"
certutil -hashfile "%FILE%" MD5 > "%HASH%"
for /f "usebackq skip=1 delims=" %%h in ("%HASH%") do if not defined MD5 set "MD5=%%h"
del "%HASH%"
set "MD5=%MD5: =%"
exit /b 0
