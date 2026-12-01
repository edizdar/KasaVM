@echo off
chcp 65001 >nul
setlocal
echo [KasaVM] VeraCrypt ve Oracle VirtualBox kuruluyor...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "Start-Process powershell -Verb RunAs -Wait -ArgumentList '-NoProfile -ExecutionPolicy Bypass -Command \"winget install --id IDRIX.VeraCrypt --exact --accept-source-agreements --accept-package-agreements; winget install --id Oracle.VirtualBox --exact --accept-source-agreements --accept-package-agreements; pause\"'"
exit /b 0
