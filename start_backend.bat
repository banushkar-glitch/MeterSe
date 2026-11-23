@echo off
title MeterSay Backend Server (Port 5000)
color 0A
echo ========================================================
echo   Starting MeterSay Spring Boot Backend on Port 5000
echo ========================================================
cd /d "%~dp0springboot-backend"

echo Checking if port 5000 is already running...
netstat -ano | findstr :5000 | findstr LISTENING >nul
if %ERRORLEVEL% equ 0 (
    echo [OK] Backend is already running on port 5000!
    echo.
    pause
    exit /b 0
)

echo Starting Spring Boot backend on http://localhost:5000 ...
java -jar "target\metersay-backend-1.0.1.jar"
pause
