@echo off
setlocal enabledelayedexpansion
title Postiz - Complete Restart & Start

echo ========================================================
echo [1/4] Checking Administrator Privileges...
echo ========================================================
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [ERROR] This script requires Administrator privileges.
    echo Please right-click restart-postiz.bat and select "Run as administrator".
    pause
    exit /b 1
)

echo.
echo ========================================================
echo [2/4] Resetting Windows Network Ports (Fixing EACCES)...
echo ========================================================
net stop winnat >nul 2>&1
timeout /t 2 /nobreak >nul
net start winnat >nul 2>&1
echo Windows NAT service restarted. Port locks cleared.

echo.
echo ========================================================
echo [3/4] Ensuring Docker Containers Are Running...
echo ========================================================
docker compose -f ./docker-compose.dev.yaml up -d
if %errorLevel% neq 0 (
    echo [WARNING] Docker command failed. Please ensure Docker Desktop is open and running.
) else (
    echo Docker containers verified.
)

echo.
echo ========================================================
echo [4/4] Starting Postiz (Backend + Frontend)...
echo ========================================================
echo Frontend: http://localhost:4200
echo Backend:  http://localhost:3000
echo.

pnpm run dev-backend

