@echo off
rem The one file people double-click. It works from an unzipped folder, from inside the zip, or all by itself.
title Ofesi
color F0
rem Windows unpacks only this file, into its temporary folder, when it is double-clicked inside a zip.
set "HERE=%~dp0"
call set "REST=%%HERE:%TEMP%=%%"
if exist "%~dp0drive\START.bat" if /i "%REST%"=="%HERE%" "%~dp0drive\START.bat"
rem So Ofesi lives in the user's own folder: easy to find, and not copied to OneDrive like Documents and Desktop.
set "HOME_DIR=%USERPROFILE%\Ofesi"
if exist "%HOME_DIR%\drive\START.bat" "%HOME_DIR%\drive\START.bat"

echo.
echo   Welcome to Ofesi.
echo   Setting it up for you. You do not need to do anything.
echo.
if not defined OFESI_REPO set OFESI_REPO=https://github.com/mapaalo/ofesi
set "NEW=%HOME_DIR%.new"
set TRIES=0
:get
rmdir /s /q "%NEW%" 2>nul
mkdir "%NEW%"
set TAG=
for /f "delims=" %%u in ('curl.exe -s -m 10 -o NUL -w "%%{redirect_url}" %OFESI_REPO%/releases/latest') do set TAG=%%~nxu
if defined TAG curl.exe -sL -m 120 --fail -o "%NEW%\u.tgz" %OFESI_REPO%/archive/refs/tags/%TAG%.tar.gz
if exist "%NEW%\u.tgz" "%SystemRoot%\System32\tar.exe" -xzf "%NEW%\u.tgz" -C "%NEW%" --strip-components 1 && del "%NEW%\u.tgz"
if exist "%NEW%\drive\app\version.txt" move "%NEW%" "%HOME_DIR%" >nul
if exist "%HOME_DIR%\drive\START.bat" "%HOME_DIR%\drive\START.bat"
set /a TRIES+=1
if %TRIES%==1 echo   No internet yet. Please connect to Wi-Fi. Ofesi keeps trying by itself.
if %TRIES% LSS 60 (
  ping -n 6 127.0.0.1 >nul
  goto :get
)
echo.
echo   Ofesi could not reach the internet. Connect to Wi-Fi, then double-click START OFESI again.
echo.
pause
