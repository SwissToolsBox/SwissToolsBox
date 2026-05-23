@echo off
title Swiss ToolsBox - Lancement
cd /d "%~dp0"

echo.
echo  ================================================
echo   Swiss ToolsBox - Windows System Manager
echo  ================================================
echo.

:: Verifier Node.js
where node >nul 2>&1
if %errorlevel% neq 0 (
    echo  [ERREUR] Node.js n'est pas installe.
    echo  Telechargez-le sur : https://nodejs.org
    echo.
    pause
    exit /b 1
)

:: Verifier node_modules
if not exist "node_modules\electron" (
    echo  Installation des dependances Electron...
    echo  Cela peut prendre 2-3 minutes la premiere fois.
    echo.
    call npm install --prefer-offline
    if %errorlevel% neq 0 (
        echo  [ERREUR] Echec de l'installation.
        pause
        exit /b 1
    )
    echo.
    echo  [OK] Installation terminee.
    echo.
)

:: Lancer l'app
echo  Lancement de Swiss ToolsBox...
echo.
npx electron .
