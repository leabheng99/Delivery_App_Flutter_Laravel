@echo off
title Build Fast Release APK
color 0A

echo ========================================================
echo   Building Food Delivery App - Release Mode (FAST)
echo ========================================================
echo.
echo Please wait, this might take a few minutes for the first time...
echo.

call flutter build apk --release

if %errorlevel% == 0 (
    echo.
    echo ========================================================
    echo   BUILD SUCCESSFUL!
    echo ========================================================
    echo.
    echo Installing the App on your connected phone...
    call flutter install
    if %errorlevel% == 0 (
        echo.
        echo Successfully installed! You can now open the app on your phone.
        echo It should run very fast and smooth without any freezing!
    ) else (
        echo.
        echo Could not install automatically. Make sure your phone is connected via USB.
        echo You can manually find the APK at:
        echo build\app\outputs\flutter-apk\app-release.apk
    )
) else (
    echo.
    echo Build failed. Please check the errors above.
)

echo.
pause
