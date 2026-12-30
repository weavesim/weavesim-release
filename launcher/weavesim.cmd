@echo off
rem weavesim.cmd - start, stop and update the weavesim image on Windows (Docker Desktop with WSL 2). docs/prd-packaging.md 4.4. Not yet tested on Windows.
rem   weavesim [up|stop|status|logs|update|url|key|version]      weavesim-tools: set WEAVESIM_TOOLS=1 first       the projects folder: set WEAVESIM_VOLUME (default %USERPROFILE%\weavesim-projects)
setlocal
set NAME=weavesim
if "%WEAVESIM_PORT%"=="" set WEAVESIM_PORT=9091
if "%WEAVESIM_TAG%"=="" set WEAVESIM_TAG=latest
if "%WEAVESIM_VOLUME%"=="" set WEAVESIM_VOLUME=%USERPROFILE%\weavesim-projects
set IMG=weavesim
if "%WEAVESIM_TOOLS%"=="1" set IMG=weavesim-tools
if not "%WEAVESIM_IMAGE_BASE%"=="" (set IMAGE=%WEAVESIM_IMAGE_BASE%/%IMG%:%WEAVESIM_TAG%) else (set IMAGE=%IMG%:%WEAVESIM_TAG%)
set CMD=%1
if "%CMD%"=="" goto help
if "%CMD%"=="help" goto help
if "%CMD%"=="up" goto up
if "%CMD%"=="stop" goto stop
if "%CMD%"=="status" (docker ps --filter name=%NAME% & goto :eof)
if "%CMD%"=="logs" (docker logs %NAME% & goto :eof)
if "%CMD%"=="url" goto url
if "%CMD%"=="key" goto key
if "%CMD%"=="version" (docker run --rm %IMAGE% version & goto :eof)
if "%CMD%"=="update" (docker pull %IMAGE% & goto :eof)
echo platform: unknown command %CMD% (weavesim help) & exit /b 2
:help
echo Usage: weavesim COMMAND. A command is always needed: with none this help is shown and nothing is started.
echo   up       start the weavesim and print the address (your projects are in %%USERPROFILE%%\weavesim-projects)
echo   stop     stop it (the projects stay)
echo   status   logs   url   version   update
echo   key      print the access key; key new: another one, which signs every browser out
echo weavesim-tools: set WEAVESIM_TOOLS=1 first. The projects folder: set WEAVESIM_VOLUME. The port: WEAVESIM_PORT.
goto :eof
:up
if not exist "%WEAVESIM_VOLUME%" mkdir "%WEAVESIM_VOLUME%"
docker rm -f %NAME% >nul 2>&1
docker run -d --name %NAME% -e WEAVESIM_PUBLIC_PORT=%WEAVESIM_PORT% --init --restart unless-stopped --read-only --tmpfs /tmp:exec --tmpfs /app/build:exec,uid=1000,gid=1000 --cap-drop ALL --security-opt no-new-privileges -u 1000:1000 -p 127.0.0.1:%WEAVESIM_PORT%:9091 -v "%WEAVESIM_VOLUME%:/workspace" -e "WEAVESIM_VOLUME_HOST=%WEAVESIM_VOLUME%" %IMAGE% >nul || exit /b 1
echo weavesim is starting. Your projects are in %WEAVESIM_VOLUME%.
set N=0
:waitkey
if exist "%WEAVESIM_VOLUME%\.platform\access-key" goto url
set /a N+=1
if %N% GEQ 60 (echo The server has not made its key yet: weavesim logs, then weavesim url & exit /b 1)
timeout /t 1 /nobreak >nul
goto waitkey
goto :eof
:key
if "%2"=="new" (docker exec %NAME% /app/bin/weavesim key new >nul || exit /b 1) & goto url
if not exist "%WEAVESIM_VOLUME%\.platform\access-key" (echo platform: no key yet: weavesim up makes it & exit /b 1)
type "%WEAVESIM_VOLUME%\.platform\access-key"
echo.
goto :eof
:url
set KEY=
if exist "%WEAVESIM_VOLUME%\.platform\access-key" set /p KEY=<"%WEAVESIM_VOLUME%\.platform\access-key"
echo Open this link in your browser (it signs you in; "weavesim url" prints it again):
echo   http://127.0.0.1:%WEAVESIM_PORT%/#key=%KEY%
goto :eof
:stop
docker rm -f %NAME% >nul 2>&1
echo weavesim is stopped. Your projects are still in %WEAVESIM_VOLUME%.
