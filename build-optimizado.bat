@echo off
echo ========================================
echo    BUILD OPTIMIZADO PHARMA-SYNC
echo ========================================

echo.
echo [1/6] Limpiando builds anteriores...
if exist "build-output" rmdir /s /q "build-output"
if exist "dist" rmdir /s /q "dist"
if exist "node_modules\.vite" rmdir /s /q "node_modules\.vite"

echo.
echo [2/6] Verificando dependencias...
if not exist "vendor" (
    echo ERROR: Ejecuta 'composer install --no-dev' primero
    pause
    exit /b 1
)

if not exist "node_modules" (
    echo ERROR: Ejecuta 'npm install' primero
    pause
    exit /b 1
)

echo.
echo [3/6] Verificando configuracion...
if not exist ".env" (
    echo ERROR: Archivo .env no existe
    pause
    exit /b 1
)

echo.
echo [4/6] Compilando assets con Vite...
call npm run build
if errorlevel 1 (
    echo ERROR: Fallo en compilacion de Vite
    pause
    exit /b 1
)

echo.
echo [5/6] Construyendo aplicacion Electron...
call npm run electron:build
if errorlevel 1 (
    echo ERROR: Fallo en build de Electron
    pause
    exit /b 1
)

echo.
echo [6/6] Build completado!
echo.
echo Instalador generado en: build-output\
dir /b build-output\*.exe 2>nul
echo.
echo ========================================
echo           BUILD EXITOSO
echo ========================================
pause