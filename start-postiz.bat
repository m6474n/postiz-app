@echo off
setlocal
title Postiz Master Startup

:: Navigate to Postiz project directory
cd /d D:\next_js\postiz-app

echo ========================================================
echo [1/5] Freeing Ports 3000 and 4200 (Killing Zombie Processes)...
echo ========================================================
powershell -NoProfile -Command "$ports = @(3000, 4200); foreach ($port in $ports) { $conns = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue; foreach ($c in $conns) { try { Stop-Process -Id $c.OwningProcess -Force -ErrorAction SilentlyContinue; Write-Host ('Freed port ' + $port + ' (PID: ' + $c.OwningProcess + ')') } catch {} } }"
taskkill /F /IM cloudflared.exe >nul 2>&1

echo Ports 3000 and 4200 cleared.

echo.
echo ========================================================
echo [2/5] Starting Docker Postgres and Redis...
echo ========================================================
docker compose -f ./docker-compose.dev.yaml up -d postiz-postgres postiz-redis
if %errorLevel% neq 0 (
    echo [WARNING] Docker failed to start containers. Ensure Docker Desktop is running.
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

echo.
echo ========================================================
echo [4/5] Building Backend TypeScript...
echo ========================================================
cd /d D:\next_js\postiz-app\apps\backend
call npx tsc -p tsconfig.build.json
cd /d D:\next_js\postiz-app

echo.
echo ========================================================
echo [5/5] Starting Postiz Services...
echo ========================================================
echo Public Frontend: https://postiz.mosen.dev
echo Public API:      https://api-postiz.mosen.dev
echo Local Frontend:  http://localhost:4200
echo Local API:       http://localhost:3000
echo.

if "%RUN_TUNNEL_STANDALONE%"=="1" (
    pnpm dlx concurrently -k -p "[{name}]" -n "tunnel,backend,frontend" -c "magenta.bold,blue.bold,green.bold" ^
      "cloudflared tunnel run postiz" ^
      "pnpm --filter ./apps/backend start" ^
      "pnpm --filter ./apps/frontend dev"
) else (
    pnpm dlx concurrently -k -p "[{name}]" -n "backend,frontend" -c "blue.bold,green.bold" ^
      "pnpm --filter ./apps/backend start" ^
      "pnpm --filter ./apps/frontend dev"
)
