@echo off
cd /d "%~dp0"
echo ==================================
echo   MotoCare - Flutter no Edge
 echo ==================================
flutter --version >nul 2>&1
if errorlevel 1 (
  echo Flutter nao encontrado no PATH.
  pause
  exit /b 1
)
flutter pub get
if errorlevel 1 (pause & exit /b 1)
flutter run -d edge
pause
