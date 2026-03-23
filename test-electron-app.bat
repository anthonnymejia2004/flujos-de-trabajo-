@echo off
echo ========================================
echo   PROBANDO APLICACION ELECTRON MEJORADA
echo ========================================
echo.

echo 1. Compilando assets...
call npm run build

echo.
echo 2. Iniciando aplicacion Electron en modo desarrollo...
echo   - Se abrira la ventana con zoom 70%
echo   - Se creara log en: %APPDATA%\Pharma-Sync\error.log
echo   - Presiona Ctrl+C para detener
echo.

call npm run electron:dev

echo.
echo ========================================
echo   APLICACION DETENIDA
echo ========================================
pause