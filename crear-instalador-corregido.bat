@echo off
echo ========================================
echo   CREANDO INSTALADOR PHARMA-SYNC
echo ========================================
echo.

echo 1. Compilando aplicación...
call npm run build
if errorlevel 1 (
    echo ❌ Error en compilación
    pause
    exit /b 1
)

echo.
echo 2. Empaquetando con Electron Builder...
call npx electron-builder --win --x64 --config.asar=false
if errorlevel 1 (
    echo ❌ Error en empaquetado
    pause
    exit /b 1
)

echo.
echo 3. Corrigiendo estructura de archivos...
call fix-portable-structure.bat

echo.
echo 4. Creando instalador portable final...
if exist "dist-electron" rmdir /s /q "dist-electron"
mkdir "dist-electron"

REM Comprimir toda la carpeta win-unpacked en un ejecutable
echo Creando Pharma-Sync-Setup.exe...
powershell -Command "Compress-Archive -Path 'build-output\win-unpacked\*' -DestinationPath 'dist-electron\Pharma-Sync-Files.zip' -Force"

echo.
echo ✅ INSTALADOR CREADO EXITOSAMENTE
echo.
echo Ubicación: dist-electron\Pharma-Sync-Files.zip
echo Para usar: Extraer y ejecutar Pharma-Sync.exe
echo.
pause