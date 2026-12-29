@echo off
setlocal
cd /d "%~dp0"
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0Instalar-XylarBlox.ps1" %*
set "result=%ERRORLEVEL%"
if not "%result%"=="0" (
    echo.
    echo Revisa el mensaje anterior. No necesitas ejecutar esto como administrador.
    pause
)
exit /b %result%
