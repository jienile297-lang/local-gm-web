@echo off
setlocal
title LocalExile send bridge
cd /d "%~dp0"
echo.
echo   Starting LocalExile send bridge (Chinese panel)...
echo   Keep this window open. Close it (or press Ctrl+C) to stop sending.
echo.
powershell -NoProfile -ExecutionPolicy Bypass -STA -File ".\send-bridge.ps1" -Port 17777 -Lang zh
echo.
echo   Bridge stopped.
pause
