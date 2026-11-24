@echo off
setlocal enabledelayedexpansion
title Postiz - Single Command Start

echo ========================================================
echo [1/3] Starting Docker Database & Redis...
echo ========================================================
docker compose -f ./docker-compose.dev.yaml up -d postiz-postgres postiz-redis
if %errorLevel% neq 0 (
    echo [ERROR] Docker failed to start. Is Docker Desktop running?
    pause
    exit /b 1
)

echo.
echo [2/3] Waiting 5 seconds for PostgreSQL and Redis to be ready...
timeout /t 5 /nobreak >nul

echo.
echo ========================================================
echo [3/3] Starting Postiz Backend and Frontend...
echo ========================================================
echo Frontend: http://localhost:4200
echo Backend:  http://localhost:3000
echo.

pnpm run dev-backend

