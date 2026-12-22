@echo off
title Ofesi - keep this window open while you work
color F0
cd /d "%~dp0"
set PORT=8765

rem Already running (or still loading)? Open that one. A second copy would load the whole model again.
curl.exe -s -m 2 http://127.0.0.1:%PORT%/health >nul 2>&1
if not errorlevel 1 (
  start "" http://127.0.0.1:%PORT%/
  exit /b
)

rem Double-clicked inside the zip? Windows unpacks only this one file. START OFESI handles that case.
if not exist app\index.html (
  echo.
  echo   Please go back one folder and double-click START OFESI instead.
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
  echo   This computer is a little small for Ofesi, so it may be slow.
  echo   Close your other programs to help it.
  echo.
)

call :icon

rem Speech to text: an empty second engine. The app downloads its model into the voice folder when someone first asks to speak.
rem It can fetch models, so it only answers to a key made fresh at each start, which other websites cannot read.
set EAR_KEY=
for /f %%k in ('powershell -NoProfile -Command "[guid]::NewGuid().ToString()"') do set EAR_KEY=%%k
if defined EAR_KEY (
  >app\voice.txt echo %EAR_KEY%
  set "LLAMA_CACHE=%~dp0voice"
  start "" /b bin\windows\llama-server.exe --host 127.0.0.1 --port 8766 --api-key %EAR_KEY% --models-max 1 -c 4096 --sleep-idle-seconds 120 --cors-origins http://127.0.0.1:%PORT% >nul 2>&1
)

cls
echo.
echo   OFESI IS ON
echo.
echo   Ofesi opens in your internet browser by itself.
echo   Leave this window open while you work.
echo.
echo   To switch Ofesi off, close this window.
echo.

rem Opens the browser as soon as the page is there; the page itself says when the model has loaded.
start "" /b powershell -NoProfile -WindowStyle Hidden -Command "for($i=0;$i -lt 600;$i++){curl.exe -s -m 2 -o NUL http://127.0.0.1:%PORT%/health;if($LASTEXITCODE -eq 0){Start-Process 'http://127.0.0.1:%PORT%/?own=%OWN%';break};Start-Sleep 1}"

rem --ui-mcp-proxy lets the app fetch internet search results; --cors-origins stops other websites reading Ofesi.
bin\windows\llama-server.exe %SERVE% --path app --host 127.0.0.1 --port %PORT% -c 8192 --jinja --ui-mcp-proxy --cors-origins http://127.0.0.1:%PORT% >"%TEMP%\ofesi.log" 2>&1
rem A crash gives a negative code, which "if errorlevel 1" misses.
if not "%ERRORLEVEL%"=="0" (
  echo.
  echo   OFESI COULD NOT START
  echo.
  echo   Restart the computer, then double-click Ofesi again.
  echo   If it still does not start, take a photo of this window and send it to the person who gave you Ofesi.
  echo.
  powershell -NoProfile -Command "Get-Content '%TEMP%\ofesi.log' -Tail 5"
  echo.
  pause
)
rem Stops only the speech engine this window started, found by its key.
if defined EAR_KEY powershell -NoProfile -Command "Get-CimInstance Win32_Process -Filter \"name='llama-server.exe'\" | Where-Object CommandLine -match '%EAR_KEY%' | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }" >nul 2>&1
goto :eof

:icon
rem An Ofesi picture on the desktop. Made once, so a deleted one stays deleted; kept pointing here if the folder moves.
rem Left out on USB drives and in a developer's git checkout.
if exist ..\.git goto :eof
powershell -NoProfile -Command "$l=[Environment]::GetFolderPath('Desktop')+'\Ofesi.lnk'; if((New-Object IO.DriveInfo '%~d0').DriveType -eq 'Fixed' -and ((Test-Path $l) -or -not (Test-Path icon-made.txt))){$s=(New-Object -ComObject WScript.Shell).CreateShortcut($l);$s.TargetPath='%~f0';$s.WorkingDirectory='%~dp0';$s.IconLocation='%~dp0app\ofesi.ico';$s.Save();'made'>icon-made.txt}" >nul 2>&1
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
echo.
echo   Getting your office ready. This happens only once.
echo.
echo   Part 1 of 2: a small download.
call :fetch bin\engine.zip.part
if errorlevel 1 goto :offline
call :hash bin\engine.zip.part
if not "%GOT%"=="%SHA%" (
  del bin\engine.zip.part
  echo   Something went wrong with the download. Double-click Ofesi again to get it fresh.
  goto :eof
)
move /y bin\engine.zip.part bin\engine.zip >nul
:unpack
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
  echo   This computer is too full. Ofesi needs %NEED% GB of free space, and there is %FREE% GB.
  echo   Delete some old videos or downloads, then double-click Ofesi again.
  goto :eof
)
echo.
echo   Part 2 of 2: a big download, %SIZE% GB. Use Wi-Fi.
echo   It can take an hour or more. Go and do something else, and leave the computer on.
echo   If the power goes off, just double-click Ofesi again later. Nothing is lost.
echo.
call :fetch %MODEL%.part
if errorlevel 1 goto :offline
echo.
echo   Checking the download. This takes a minute.
call :hash %MODEL%.part
if "%GOT%"=="%SHA%" (
  move /y %MODEL%.part %MODEL% >nul
) else (
  del %MODEL%.part
  echo   Something went wrong with the download. Double-click Ofesi again to get it fresh.
)
goto :eof

:fetch
rem Downloads %URL% into the file named, and carries on by itself when the internet drops.
set TRIES=0
:again
curl.exe -L -# -C - --fail -o %1 %URL%
if not errorlevel 1 exit /b 0
set /a TRIES+=1
if %TRIES% GEQ 60 exit /b 1
echo   The internet stopped. Ofesi tries again by itself. Please leave this window open.
ping -n 11 127.0.0.1 >nul
goto :again

:hash
set GOT=
for /f %%h in ('powershell -NoProfile -Command "(Get-FileHash -Algorithm SHA256 '%~1').Hash.ToLower()"') do set GOT=%%h
goto :eof

:offline
echo.
echo   There is no internet. Connect to Wi-Fi, then double-click Ofesi again.
echo   It carries on from where it stopped. Nothing is lost.
echo.
goto :eof
