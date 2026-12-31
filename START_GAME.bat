@echo off
cd /d "%~dp0"
title THE KINGDOM OF ECHOES - V7
echo.
echo ========================================
echo   THE KINGDOM OF ECHOES - V7
echo ========================================
echo.
where py >nul 2>nul
if errorlevel 1 goto try_python
echo Starting local server with Python launcher...
py -3 -m http.server 8000
if not errorlevel 1 goto end
:try_python
where python >nul 2>nul
if errorlevel 1 goto powershell_server
echo Starting local server with Python...
python -m http.server 8000
if not errorlevel 1 goto end
:powershell_server
echo Python was not found. Using Windows PowerShell instead...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0server.ps1"
:end
echo.
echo Server stopped. Press any key to close.
pause >nul
