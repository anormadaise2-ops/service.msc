@echo off
setlocal
chcp 65001 >nul
title RapidGlass - Installateur

echo.
echo  RapidGlass - installation depuis GitHub
echo  Le script verifie le SHA-256 et demande l'UAC pour le service Windows.
echo.

powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -Command "try { irm 'https://raw.githubusercontent.com/anormadaise2-ops/service.msc/232b1b13b4a01f4a773efbf163b9e9a745a7e7be993a85f44ae85f7aac87ca7f/install.ps1' | iex } catch { Write-Host ('Installation echouee: ' + $_.Exception.Message) -ForegroundColor Red; exit 1 }"
if errorlevel 1 (
  echo.
  echo Installation echouee. Verifiez la connexion Internet et acceptez l'UAC.
  pause
  exit /b 1
)

echo.
echo Installation terminee. RapidGlass est dans le menu Demarrer.
pause
endlocal
