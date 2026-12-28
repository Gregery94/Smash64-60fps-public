@echo off
rem Drag your Smash 64 ROM (US version, .z64) onto this file. It makes three patched copies next to your ROM, which isn't changed:
rem the original game, 19XX's features, and Smash Remix, all optimized.
title Smash 64 optimized
setlocal DisableDelayedExpansion
set "ROM=%~f1"
set "TO=%~dp1"
set "QUIET=%~2"
rem (xdelta takes options from a variable called XDELTA: it has to be empty)
set "XDELTA="
set "XD_EXE=%~dp0xdelta3\xdelta3.exe"
set "BAD="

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
  echo This isn't the unmodified US version of Smash 64 in .z64 format, so the patches won't fit.
  echo .n64 and .v64 files have to be converted to .z64 first. ROMs that are already patched don't work.
  goto fail
)

set "NAME=Smash 64 - optimized.z64"
set "PATCH=smash64-optimized.xdelta"
set "WANT=5d7a8d0655b4b5c05d1ab4157da63477"
call :make
set "NAME=Smash 64 - 19XX optimized.z64"
set "PATCH=smash64-19xx-optimized.xdelta"
set "WANT=27e9aa4e11376ed0c1ab76e33dc1106e"
call :make
set "NAME=Smash Remix 2.0.1 - optimized.z64"
set "PATCH=smash-remix-2.0.1-optimized.xdelta"
set "WANT=baada87a7efd3568eb529d2725eb2059"
call :make

echo.
if defined BAD goto fail
echo All done. They are next to your ROM.
if not defined QUIET pause
exit /b 0

:fail
echo.
if not defined QUIET pause
exit /b 1

rem One of the three. A finished one is left alone, so dragging the ROM again only makes what is missing or out of date.
:make
echo.
set "OUT=%TO%%NAME%"
if not exist "%OUT%" goto patch
set "FILE=%OUT%"
call :md5
if /i "%MD5%"=="%WANT%" (
  echo Already there: "%NAME%"
  exit /b 0
)
echo There already is another version of "%NAME%"
if defined QUIET goto patch
choice /c YN /m "Replace it?"
if errorlevel 2 exit /b 0
:patch
echo Making "%NAME%"...
"%XD_EXE%" -d -f -s "%ROM%" "%~dp0patches\%PATCH%" "%OUT%"
if errorlevel 1 (
  echo The patch didn't work.
  set "BAD=1"
  exit /b 1
)
set "FILE=%OUT%"
call :md5
if /i not "%MD5%"=="%WANT%" (
  del "%OUT%"
  echo The result didn't come out right, so it was deleted.
  set "BAD=1"
  exit /b 1
)
echo Done.
exit /b 0

rem (FILE and not an argument: call would trip over a % in the name, and so would running certutil inside the for.)
rem The second line certutil prints is the hash (with spaces in it on old versions of Windows)
:md5
set "MD5="
set "HASH=%TEMP%\smash64-optimized-%RANDOM%.txt"
certutil -hashfile "%FILE%" MD5 > "%HASH%"
for /f "usebackq skip=1 delims=" %%h in ("%HASH%") do if not defined MD5 set "MD5=%%h"
del "%HASH%"
set "MD5=%MD5: =%"
exit /b 0
