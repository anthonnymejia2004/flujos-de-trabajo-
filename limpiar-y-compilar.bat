@echo off
echo ========================================
echo LIMPIEZA Y COMPILACION PHARMA-SYNC
echo ========================================
echo.

echo [1/6] Terminando procesos de Electron...
taskkill /f /im electron.exe 2>nul
taskkill /f /im "Pharma-Sync.exe" 2>nul
timeout /t 2 /nobreak >nul

echo [2/6] Eliminando carpetas de compilacion...
if exist "dist-electron" (
    echo Eliminando dist-electron...
    rmdir /s /q "dist-electron" 2>nul
)
if exist "dist" (
    echo Eliminando dist...
    rmdir /s /q "dist" 2>nul
)

echo [3/6] Limpiando cache de npm...
npm cache clean --force

echo [4/6] Instalando dependencias...
npm install

echo [5/6] Compilando con Vite...
npm run build
if %errorlevel% neq 0 (
    echo ERROR: Fallo la compilacion de Vite
    pause
    exit /b 1
)

echo [6/6] Compilando Electron...
npx electron-builder --win --x64
if %errorlevel% neq 0 (
    echo ERROR: Fallo la compilacion de Electron
    pause
    exit /b 1
)

echo.
echo ========================================
echo COMPILACION COMPLETADA EXITOSAMENTE
echo ========================================
echo.
echo El instalador esta en: dist-electron\
echo.
pause