@echo off
setlocal
chcp 65001 >nul
cd /d "%~dp0"
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0jp.ps1" menu
if errorlevel 1 echo Operacion terminada con errores.
pause
endlocal
