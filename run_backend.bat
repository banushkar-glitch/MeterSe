@echo off
title MeterSay Backend Server (Port 5000)
cd /d "%~dp0springboot-backend"

echo ================================================================
echo           Starting MeterSay Backend Server on Port 5000
echo ================================================================

echo Checking if port 5000 is already running...
netstat -ano | findstr :5000 | findstr LISTENING >nul
if %ERRORLEVEL% equ 0 (
    echo [OK] Backend is already running on port 5000!
    echo.
    pause
    exit /b 0
)

echo Starting Spring Boot backend on http://localhost:5000 ...
"C:\Program Files\Java\jdk-17\bin\java.exe" -jar target\metersay-backend-1.0.1.jar

pause
