@echo off
chcp 65001 >nul
setlocal
set "ROOT=%~dp0"
if "%ROOT:~-1%"=="\" set "ROOT=%ROOT:~0,-1%"
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File "%ROOT%\src\Kasa-Boyut-Buyut.ps1"
exit /b %errorlevel%
