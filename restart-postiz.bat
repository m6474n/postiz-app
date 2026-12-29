@echo off
setlocal enabledelayedexpansion
title Postiz - Complete Restart & Start

echo ========================================================
echo [1/3] Checking Administrator Privileges...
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
echo [2/3] Resetting Windows Network Ports (Fixing EACCES)...
echo ========================================================
net stop winnat >nul 2>&1
timeout /t 2 /nobreak >nul
net start winnat >nul 2>&1
echo Windows NAT service restarted. Port locks cleared.

echo.
echo ========================================================
echo [3/3] Starting Postiz...
echo ========================================================
call "%~dp0start-postiz.bat" %*

