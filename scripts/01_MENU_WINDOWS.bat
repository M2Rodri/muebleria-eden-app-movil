@echo off
setlocal
cd /d "%~dp0\.."

:menu
cls
echo ============================================================
echo PROYECTO FINAL 360 - SESION 2 - WINDOWS
echo ============================================================
echo 1. DEMO - elegir dispositivo
echo 2. DEMO - Chrome
echo 3. SUPABASE - elegir dispositivo
echo 4. SUPABASE - Chrome
echo 5. Ver dispositivos
echo 0. Salir
echo ============================================================
set /p option=Opcion: 

if "%option%"=="1" flutter run --dart-define-from-file=config/demo.json
if "%option%"=="2" flutter run -d chrome --dart-define-from-file=config/demo.json
if "%option%"=="3" flutter run --dart-define-from-file=config/local.json
if "%option%"=="4" flutter run -d chrome --dart-define-from-file=config/local.json
if "%option%"=="5" flutter devices
if "%option%"=="0" exit /b 0

echo.
pause
goto menu
