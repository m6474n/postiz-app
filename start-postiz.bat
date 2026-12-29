@echo off
setlocal
title Postiz Master Startup

:: Usage:  start-postiz.bat         starts everything, builds only what is missing
::         start-postiz.bat build   rebuilds all apps first (after code or .env changes)

:: Run from the folder this script lives in
cd /d "%~dp0"

:: Docker Desktop installed per-user is not on PATH
if exist "%LOCALAPPDATA%\Programs\DockerDesktop\resources\bin\docker.exe" set "PATH=%PATH%;%LOCALAPPDATA%\Programs\DockerDesktop\resources\bin"

echo ========================================================
echo [1/5] Freeing Ports 3000, 3002 and 4200...
echo ========================================================
powershell -NoProfile -Command "$ports = @(3000, 3002, 4200); foreach ($port in $ports) { $conns = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue; foreach ($c in $conns) { try { Stop-Process -Id $c.OwningProcess -Force -ErrorAction SilentlyContinue; Write-Host ('Freed port ' + $port + ' (PID: ' + $c.OwningProcess + ')') } catch {} } }"
taskkill /F /IM cloudflared.exe >nul 2>&1

echo.
echo ========================================================
echo [2/5] Starting Postgres, Redis and Temporal...
echo ========================================================
docker info >nul 2>&1
if %errorLevel% neq 0 (
    if exist "%LOCALAPPDATA%\Programs\DockerDesktop\Docker Desktop.exe" start "" "%LOCALAPPDATA%\Programs\DockerDesktop\Docker Desktop.exe"
    echo Waiting for Docker Desktop...
)
set TRIES=0
:wait_docker
docker info >nul 2>&1
if %errorLevel% neq 0 (
    set /a TRIES+=1
    call :check_tries "Docker Desktop did not start." || exit /b 1
    timeout /t 5 /nobreak >nul
    goto wait_docker
)
docker compose -f ./docker-compose.dev.yaml up -d postiz-postgres postiz-redis temporal-postgresql temporal-elasticsearch temporal temporal-admin-tools temporal-ui
if %errorLevel% neq 0 (
    echo [ERROR] Docker failed to start the containers.
    pause
    exit /b 1
)

echo Waiting for Temporal...
set TRIES=0
:wait_temporal
docker exec temporal-admin-tools temporal operator cluster health --address temporal:7233 2>nul | findstr SERVING >nul
if %errorLevel% neq 0 (
    set /a TRIES+=1
    call :check_tries "Temporal is not healthy. See: docker logs temporal" || exit /b 1
    timeout /t 5 /nobreak >nul
    goto wait_temporal
)

echo.
echo ========================================================
echo [3/5] Checking Cloudflare Windows Service...
echo ========================================================
sc query cloudflared >nul 2>&1
if %errorLevel% equ 0 (
    net start cloudflared >nul 2>&1
    echo Cloudflare Windows Service is active.
    set RUN_TUNNEL_STANDALONE=0
) else (
    echo Cloudflare Windows Service not installed, running in terminal.
    set RUN_TUNNEL_STANDALONE=1
)
if not exist "%USERPROFILE%\.cloudflared\config.yml" (
    echo No tunnel configured, running locally only.
    set RUN_TUNNEL_STANDALONE=0
)

echo.
echo ========================================================
echo [4/5] Building the apps...
echo ========================================================
set NODE_OPTIONS=--max-old-space-size=4096
set BUILD_ALL=0
if /i "%~1"=="build" set BUILD_ALL=1

set NEEDS_BUILD=%BUILD_ALL%
if not exist "apps\backend\dist\apps\backend\src\main.js" set NEEDS_BUILD=1
if "%NEEDS_BUILD%"=="1" call pnpm --filter ./apps/backend run build || goto build_failed

set NEEDS_BUILD=%BUILD_ALL%
if not exist "apps\orchestrator\dist\apps\orchestrator\src\main.js" set NEEDS_BUILD=1
if "%NEEDS_BUILD%"=="1" call pnpm --filter ./apps/orchestrator run build || goto build_failed

:: build:sentry is the frontend build that loads the root .env
set NEEDS_BUILD=%BUILD_ALL%
if not exist "apps\frontend\.next\BUILD_ID" set NEEDS_BUILD=1
if "%NEEDS_BUILD%"=="1" call pnpm --filter ./apps/frontend run build:sentry || goto build_failed

echo.
echo ========================================================
echo [5/5] Starting Postiz Services...
echo ========================================================
echo Public Frontend: https://postiz.mosen.dev
echo Public API:      https://api-postiz.mosen.dev
echo Local Frontend:  http://localhost:4200
echo Local API:       http://localhost:3000
echo Temporal UI:     http://localhost:8080
echo.

:: Lets the backend start the workflow that picks up posts missed while offline
set RUN_CRON=true

if "%RUN_TUNNEL_STANDALONE%"=="1" (
    pnpm dlx concurrently -k -p "[{name}]" -n "tunnel,backend,orchestrator,frontend" -c "magenta.bold,blue.bold,yellow.bold,green.bold" ^
      "cloudflared tunnel run postiz" ^
      "pnpm --filter ./apps/backend start" ^
      "pnpm --filter ./apps/orchestrator start" ^
      "pnpm --filter ./apps/frontend start"
) else (
    pnpm dlx concurrently -k -p "[{name}]" -n "backend,orchestrator,frontend" -c "blue.bold,yellow.bold,green.bold" ^
      "pnpm --filter ./apps/backend start" ^
      "pnpm --filter ./apps/orchestrator start" ^
      "pnpm --filter ./apps/frontend start"
)
exit /b %errorLevel%

:: About 5 minutes of 5-second retries, then give up
:check_tries
if %TRIES% lss 60 exit /b 0
echo [ERROR] %~1
pause
exit /b 1

:build_failed
echo [ERROR] Build failed. Fix the error above and run again.
pause
exit /b 1
