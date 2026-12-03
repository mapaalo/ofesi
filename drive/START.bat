@echo off
title Ofesi - keep this window open while you work
cd /d "%~dp0"
set PORT=8765

rem Already running (or still loading)? Open that one. A second copy would load the whole model again.
curl.exe -s -m 2 http://127.0.0.1:%PORT%/health >nul 2>&1
if not errorlevel 1 (
  start "" http://127.0.0.1:%PORT%/
  exit /b
)

rem Double-clicked inside the zip? Windows runs it from a temporary folder and deletes it later.
set "HERE=%~dp0"
call set "REST=%%HERE:%TEMP%=%%"
if /i not "%REST%"=="%HERE%" (
  echo Ofesi is still inside the zip file.
  echo.
  echo 1. Close this window.
  echo 2. Right-click the Ofesi zip file and choose "Extract All", then click Extract.
  echo 3. Open the new folder and double-click START OFESI there.
  echo.
  pause
  exit /b 1
)

rem Updates: with internet on and a newer release out, fetch it (under 1 MB) and start again. A developer's git checkout is left alone.
rem shortcut: replaces the app and launchers only; a new engine or model version needs its own step here.
if not defined OFESI_REPO set OFESI_REPO=https://github.com/mapaalo/ofesi
set HAVE=
if exist app\version.txt set /p HAVE=<app\version.txt
rem LATEST always holds something: cmd mangles the substring test below on an undefined variable.
set LATEST=none
if not "%~1"=="updated" if not exist ..\.git for /f "delims=" %%u in ('curl.exe -s -m 4 -o NUL -w "%%{redirect_url}" %OFESI_REPO%/releases/latest') do set LATEST=%%u
if not "%LATEST:/tag/=%"=="%LATEST%" for %%t in ("%LATEST%") do if not "%%~nxt"=="%HAVE%" call :update %%~nxt

rem The engine is not in git: a copy downloaded from GitHub fetches it once. A leftover zip means unpacking was cut off.
if exist bin\engine.zip call :unpack
if not exist bin\windows\llama-server.exe call :engine
if not exist bin\windows\llama-server.exe (
  pause
  exit /b 1
)

for /f %%m in ('powershell -NoProfile -Command "[math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory/1GB)"') do set RAM=%%m
rem Low-memory computers get the small model. A copy sent without models downloads the right one once.
set MODEL=models\model.gguf
if %RAM% LSS 12 set MODEL=models\small.gguf
if not exist %MODEL% if exist models\model.gguf set MODEL=models\model.gguf
rem Advanced: any other .gguf in the models folder makes the engine serve the whole folder, and the app's Advanced page picks one.
set SERVE=-m %MODEL%
for %%g in (models\*.gguf) do if /i not "%%~nxg"=="model.gguf" if /i not "%%~nxg"=="small.gguf" set SERVE=--models-dir models --models-max 1
rem Someone who brought their own model is not made to download ours.
if not exist %MODEL% if "%SERVE%"=="-m %MODEL%" call :download
if not exist %MODEL% if "%SERVE%"=="-m %MODEL%" (
  pause
  exit /b 1
)
for %%n in (%MODEL%) do set OWN=%%~nn
if %RAM% LSS 12 if "%MODEL%"=="models\model.gguf" (
  echo WARNING: this computer has %RAM% GB of memory. Ofesi works best with 16 GB.
  echo It may be slow, or fail to start. Close other programs first.
  echo.
)

echo Starting Ofesi. This takes about a minute.
echo Your browser will open by itself. Close this window to stop Ofesi.
echo.

rem Opens the browser once the engine answers; the engine itself runs in this window.
start "" /b powershell -NoProfile -WindowStyle Hidden -Command "for($i=0;$i -lt 600;$i++){try{if((Invoke-RestMethod http://127.0.0.1:%PORT%/health -TimeoutSec 2).status -eq 'ok'){Start-Process 'http://127.0.0.1:%PORT%/?own=%OWN%';break}}catch{};Start-Sleep 1}"

rem --ui-mcp-proxy lets the app fetch internet search results; --cors-origins stops other websites reading Ofesi.
bin\windows\llama-server.exe %SERVE% --path app --host 127.0.0.1 --port %PORT% -c 8192 --jinja --ui-mcp-proxy --cors-origins http://127.0.0.1:%PORT%
if errorlevel 1 (
  echo.
  echo Ofesi could not start. If it is already open in another window, use that one.
  pause
)
goto :eof

:update
echo A newer Ofesi is out: %1. Updating, this takes a moment...
set UP=%TEMP%\ofesi-update
rmdir /s /q "%UP%" 2>nul
mkdir "%UP%"
curl.exe -sL -m 60 --fail -o "%UP%\u.tgz" %OFESI_REPO%/archive/refs/tags/%1.tar.gz
if not errorlevel 1 "%SystemRoot%\System32\tar.exe" -xzf "%UP%\u.tgz" -C "%UP%" --strip-components 1
if not exist "%UP%\drive\app\version.txt" (
  echo Could not update just now. Carrying on with %HAVE%.
  echo.
  goto :eof
)
rem One block: cmd reads all of it before running it, so replacing this very file mid-run is safe.
(
  xcopy /e /y /q "%UP%\drive\*" "%~dp0." >nul
  start "" "%~f0" updated
  exit
)

:engine
rem Official llama.cpp build named in bin\VERSION.txt, checked against its published checksum.
set URL=https://github.com/ggml-org/llama.cpp/releases/download/b12262/llama-b12262-bin-win-cpu-x64.zip
set SHA=7d28975f1acc6c142954c4a0d1dfb9c3a3a13736c41f898890748cc067487d7a
echo Welcome to Ofesi. Getting your office ready. This happens only once.
echo.
echo Step 1 of 2: downloading the Ofesi engine, 25 MB.
curl.exe -L -# -C - --fail -o bin\engine.zip.part %URL%
if errorlevel 1 goto :offline
call :hash bin\engine.zip.part
if not "%GOT%"=="%SHA%" (
  del bin\engine.zip.part
  echo The engine download was damaged. Double-click START OFESI again to download it fresh.
  goto :eof
)
move /y bin\engine.zip.part bin\engine.zip >nul
:unpack
echo Unpacking the engine...
"%SystemRoot%\System32\tar.exe" -xf bin\engine.zip -C bin\windows && del bin\engine.zip
echo.
goto :eof

:download
rem Official model files, pinned to one version; the checksum decides whether the download is whole.
set URL=https://huggingface.co/unsloth/Qwen3.5-9B-GGUF/resolve/3885219b6810b007914f3a7950a8d1b469d598a5/Qwen3.5-9B-Q4_K_M.gguf
set SHA=03b74727a860a56338e042c4420bb3f04b2fec5734175f4cb9fa853daf52b7e8
set SIZE=5.7
set NEED=7
if "%MODEL%"=="models\small.gguf" set URL=https://huggingface.co/unsloth/Qwen3.5-4B-GGUF/resolve/e87f176479d0855a907a41277aca2f8ee7a09523/Qwen3.5-4B-Q4_K_M.gguf
if "%MODEL%"=="models\small.gguf" set SHA=00fe7986ff5f6b463e62455821146049db6f9313603938a70800d1fb69ef11a4
if "%MODEL%"=="models\small.gguf" set SIZE=2.7
if "%MODEL%"=="models\small.gguf" set NEED=4
set FREE=999
for /f %%f in ('powershell -NoProfile -Command "[math]::Floor((Get-PSDrive (Get-Location).Drive.Name).Free/1GB)"') do set FREE=%%f
if not exist %MODEL%.part if %FREE% LSS %NEED% (
  echo This computer needs %NEED% GB of free space for Ofesi, and has %FREE% GB.
  echo Delete some old videos or downloads, then double-click START OFESI again.
  goto :eof
)
echo Step 2 of 2: downloading your AI staff, %SIZE% GB. This happens only once.
echo Wi-Fi is best. On a slow connection this can take an hour or more.
echo If the power or the internet goes off, just double-click START OFESI again later.
echo It carries on from where it stopped. Nothing is lost.
echo.
curl.exe -L -# -C - --fail -o %MODEL%.part %URL%
if errorlevel 1 goto :offline
echo.
echo Checking the download. This takes a minute...
call :hash %MODEL%.part
if "%GOT%"=="%SHA%" (
  move /y %MODEL%.part %MODEL% >nul
  echo All done. Your AI staff are ready.
  echo.
) else (
  del %MODEL%.part
  echo The download was damaged. Double-click START OFESI again to download it fresh.
)
goto :eof

:hash
set GOT=
for /f %%h in ('powershell -NoProfile -Command "(Get-FileHash -Algorithm SHA256 '%~1').Hash.ToLower()"') do set GOT=%%h
goto :eof

:offline
echo.
echo The download stopped. This computer may not be connected to the internet.
echo Connect to Wi-Fi, then double-click START OFESI again.
echo It carries on from where it stopped. Nothing is lost.
goto :eof
