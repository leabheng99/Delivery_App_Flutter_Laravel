@echo off
title Food Delivery - Dev Server
color 0A

echo ================================================
echo   Food Delivery App - Dev Server Starter
echo ================================================
echo.

:: Setup adb reverse so phone can reach localhost
echo [1/2] Setting up phone port forwarding...
set ADB="%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe"
%ADB% reverse tcp:8000 tcp:8000
if %errorlevel% == 0 (
    echo      OK - Phone connected, port forwarding active!
) else (
    echo      WARNING - Phone not detected via USB. Connect phone and try again.
)

echo.
echo [2/2] Starting Laravel API server...
echo      Server will be available at: http://127.0.0.1:8000/api
echo.
echo ================================================
echo   Press Ctrl+C to stop the server
echo ================================================
echo.

cd /d "%~dp0food_delivery_api"
php artisan serve --host=127.0.0.1 --port=8000
