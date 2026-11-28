@echo off
echo ========================================================
echo   CLASS TRACKER - ANDROID APK & AAB BUILD SCRIPT
echo ========================================================
echo.

where flutter >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Flutter SDK is not found in your system PATH.
    echo Please install Flutter or add Flutter bin to your PATH.
    echo You can also push this project to GitHub to build the APK
    echo automatically via the included GitHub Actions workflow!
    echo.
    pause
    exit /b 1
)

echo [1/4] Running flutter clean...
call flutter clean

echo [2/4] Fetching dependencies (flutter pub get)...
call flutter pub get

echo [3/4] Building Release APK...
call flutter build apk --release

echo [4/4] Building Android App Bundle (AAB)...
call flutter build appbundle --release

echo.
echo ========================================================
echo   BUILD COMPLETED SUCCESSFULLY!
echo ========================================================
echo   Release APK:  build\app\outputs\flutter-apk\app-release.apk
echo   AAB Bundle:   build\app\outputs\bundle\release\app-release.aab
echo ========================================================
echo.
pause
