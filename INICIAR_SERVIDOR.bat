@echo off
cd /d "%~dp0server"
echo ==================================
echo   MotoCare - API REST local
 echo ==================================
node --version >nul 2>&1
if errorlevel 1 (
  echo Node.js nao encontrado. Instale pelo site https://nodejs.org
  pause
  exit /b 1
)
node server.js
pause
