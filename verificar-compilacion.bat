@echo off
echo ========================================
echo VERIFICACION POST-COMPILACION
echo ========================================
echo.

if not exist "dist-electron" (
    echo ERROR: Carpeta dist-electron no existe
    echo La compilacion fallo completamente
    pause
    exit /b 1
)

echo [1/3] Verificando archivos generados...
if exist "dist-electron\*.exe" (
    echo ✅ Instalador .exe encontrado:
    dir "dist-electron\*.exe" /b
) else (
    echo ❌ No se encontro instalador .exe
)

if exist "dist-electron\win-unpacked" (
    echo ✅ Carpeta win-unpacked encontrada
) else (
    echo ❌ Carpeta win-unpacked no encontrada
)

echo.
echo [2/3] Verificando archivos criticos en win-unpacked...
if exist "dist-electron\win-unpacked\Pharma-Sync.exe" (
    echo ✅ Ejecutable principal encontrado
) else (
    echo ❌ Ejecutable principal NO encontrado
)

if exist "dist-electron\win-unpacked\resources\app.asar" (
    echo ✅ app.asar encontrado
) else (
    echo ❌ app.asar NO encontrado
)

if exist "dist-electron\win-unpacked\resources\app.asar.unpacked" (
    echo ✅ app.asar.unpacked encontrado
    echo    Contenido:
    dir "dist-electron\win-unpacked\resources\app.asar.unpacked" /b
) else (
    echo ❌ app.asar.unpacked NO encontrado
)

echo.
echo [3/3] Verificando estructura Laravel...
if exist "dist-electron\win-unpacked\resources\app.asar.unpacked\artisan" (
    echo ✅ artisan encontrado
) else (
    echo ❌ artisan NO encontrado - Laravel no funcionara
)

if exist "dist-electron\win-unpacked\resources\app.asar.unpacked\vendor" (
    echo ✅ vendor/ encontrado
) else (
    echo ❌ vendor/ NO encontrado - Laravel no funcionara
)

echo.
echo ========================================
echo VERIFICACION COMPLETADA
echo ========================================
echo.
echo Para probar la aplicacion:
echo 1. Ejecuta el instalador .exe
echo 2. O ejecuta directamente: dist-electron\win-unpacked\Pharma-Sync.exe
echo 3. Revisa logs en: %%APPDATA%%\Pharma-Sync\debug_log.txt
echo.
pause