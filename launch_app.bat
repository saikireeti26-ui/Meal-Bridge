@echo off
title Meal Bridge Launcher
color 0A
echo ===================================================
echo          MEAL BRIDGE - LAUNCHER
echo ===================================================
echo.

:: 1. Start Backend
echo [1/2] Switch to Backend Directory...
cd "Meal Bridge\Food"
echo [1/2] Starting Django Server (Port 8000)...
start "Meal Bridge Backend" cmd /k "venv\Scripts\activate && python manage.py runserver"

:: 2. Return to Root and Switch to Frontend
cd ..\..
cd "frontend"

:: 3. Start Frontend
echo [2/2] Starting React Frontend (Port 5173)...
start "Meal Bridge Frontend" cmd /k "npm run dev"

echo.
echo ===================================================
echo    SUCCESS! Both servers are starting up.
echo    You can minimize the command windows.
echo ===================================================
timeout /t 5 >nul
exit
