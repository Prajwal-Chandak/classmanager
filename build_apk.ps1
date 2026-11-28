# PowerShell Build Script for Class Tracker Android APK & AAB
Write-Host "========================================================" -ForegroundColor Cyan
Write-Host "  CLASS TRACKER - ANDROID APK & AAB BUILD AUTOMATION" -ForegroundColor Cyan
Write-Host "========================================================" -ForegroundColor Cyan

$flutterCmd = Get-Command flutter -ErrorAction SilentlyContinue

if (-not $flutterCmd) {
    Write-Host "[!] Flutter SDK was not detected in PATH." -ForegroundColor Yellow
    Write-Host "To build locally, install Flutter from https://docs.flutter.dev/get-started/install" -ForegroundColor Yellow
    Write-Host "Alternatively, push this repository to GitHub to build the APK" -ForegroundColor Green
    Write-Host "automatically in the cloud via .github/workflows/build-apk.yml" -ForegroundColor Green
    exit 1
}

Write-Host "`n[1/4] Running flutter clean..." -ForegroundColor Gray
flutter clean

Write-Host "`n[2/4] Running flutter pub get..." -ForegroundColor Gray
flutter pub get

Write-Host "`n[3/4] Building Release APK..." -ForegroundColor Cyan
flutter build apk --release

Write-Host "`n[4/4] Building Android App Bundle (AAB)..." -ForegroundColor Cyan
flutter build appbundle --release

Write-Host "`n========================================================" -ForegroundColor Green
Write-Host " BUILD COMPLETED SUCCESSFULLY!" -ForegroundColor Green
Write-Host "========================================================" -ForegroundColor Green
Write-Host " Release APK: build/app/outputs/flutter-apk/app-release.apk" -ForegroundColor White
Write-Host " AAB Bundle:  build/app/outputs/bundle/release/app-release.aab" -ForegroundColor White
