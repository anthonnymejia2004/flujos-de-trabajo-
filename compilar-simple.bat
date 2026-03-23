@echo off
echo ========================================
echo COMPILACION SIMPLE PHARMA-SYNC
echo ========================================
echo.

echo [1/4] Terminando procesos...
taskkill /f /im electron.exe 2>nul
taskkill /f /im "Pharma-Sync.exe" 2>nul
timeout /t 3 /nobreak >nul

echo [2/4] Limpiando directorios...
if exist "dist-electron" rmdir /s /q "dist-electron"
if exist "public\build" rmdir /s /q "public\build"

echo [3/4] Compilando assets con Vite...
call npm run build

echo [4/4] Compilando Electron (modo simple)...
call npx electron-builder --win --x64 --config.compression=store --config.nsis.oneClick=false

echo.
if exist "dist-electron\*.exe" (
    echo ========================================
    echo COMPILACION EXITOSA
    echo ========================================
    echo Instalador creado en: dist-electron\
    dir "dist-electron\*.exe"
) else (
    echo ========================================
    echo ERROR EN COMPILACION
    echo ========================================
    echo Revisa los errores arriba
)
echo.
pause