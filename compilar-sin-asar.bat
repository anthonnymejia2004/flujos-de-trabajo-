@echo off
echo ========================================
echo COMPILACION SIN ASAR - PHARMA-SYNC
echo ========================================
echo.

echo [1/4] Terminando procesos...
taskkill /f /im electron.exe 2>nul
taskkill /f /im "Pharma-Sync.exe" 2>nul
timeout /t 2 /nobreak >nul

echo [2/4] Compilando Vite...
call npm run build
if %errorlevel% neq 0 (
    echo ❌ Error en Vite
    pause
    exit /b 1
)

echo [3/4] Compilando Electron (portable, sin asar)...
call npx electron-builder --win --x64

echo [4/4] Verificando resultado...
if exist "dist-electron\*.exe" (
    echo ========================================
    echo ✅ COMPILACION EXITOSA
    echo ========================================
    echo.
    echo Ejecutable portable creado:
    dir "dist-electron\*.exe" /b
    echo.
    echo Este ejecutable NO requiere instalacion.
    echo Simplemente ejecutalo directamente.
) else (
    echo ========================================
    echo ❌ ERROR EN COMPILACION
    echo ========================================
)

echo.
pause