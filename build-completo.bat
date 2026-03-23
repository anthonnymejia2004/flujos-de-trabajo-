@echo off
echo ========================================
echo BUILD COMPLETO - PHARMA-SYNC
echo ========================================
echo.

REM Limpiar builds anteriores
echo [PASO 1/4] Limpiando builds anteriores...
if exist "build-output" (
    echo Eliminando build-output...
    rmdir /s /q build-output
)
if exist "dist-electron" (
    echo Eliminando dist-electron...
    rmdir /s /q dist-electron
)
if exist "dist-electron-new" (
    echo Eliminando dist-electron-new...
    rmdir /s /q dist-electron-new
)
echo [OK] Limpieza completada
echo.

REM Actualizar dependencias PHP (sin NativePHP)
echo [PASO 2/4] Actualizando dependencias PHP...
echo Ejecutando composer update para remover NativePHP...
call composer update --no-dev --optimize-autoloader
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Composer update fallo
    pause
    exit /b 1
)
echo [OK] Dependencias PHP actualizadas
echo.

REM Build de Vite
echo [PASO 3/4] Compilando assets con Vite...
call npm run build
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Vite build fallo
    pause
    exit /b 1
)
echo [OK] Assets compilados
echo.

REM Build de Electron
echo [PASO 4/4] Compilando aplicacion Electron...
call npm run electron:build
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Electron build fallo
    pause
    exit /b 1
)
echo.

echo ========================================
echo [EXITO] BUILD COMPLETADO
echo ========================================
echo.
echo El instalador esta en:
echo   build-output\Pharma-Sync-Portable.exe
echo.
echo Siguiente paso:
echo   1. Probar el instalador en esta PC
echo   2. Probar en una PC limpia (sin PHP ni Composer)
echo   3. Verificar que no muestre error 500
echo   4. Revisar log en: %%APPDATA%%\Pharma-Sync\debug_log.txt
echo.
pause
