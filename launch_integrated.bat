@echo off
title Meal Bridge Integrated Launcher
color 0B
echo ===================================================
echo   MEAL BRIDGE - INTEGRATED LAUNCHER (Single Port)
echo ===================================================
echo.

:: 1. Build Frontend
echo [1/2] Building React Frontend...
cd "frontend"
call npm install
call npm run build
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Frontend build failed!
    pause
    exit /b %ERRORLEVEL%
)
cd ..

:: 2. Start Backend
echo.
echo [2/2] Starting Django Server (Port 8000)...
echo      The app will be available at http://localhost:8000
cd "Meal Bridge\Food"
cmd /k "venv\Scripts\activate && python manage.py runserver"
