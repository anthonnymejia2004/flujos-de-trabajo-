@echo off
echo ========================================
echo   CREANDO INSTALADOR MEJORADO
echo ========================================
echo.

echo 1. Limpiando builds anteriores...
if exist "dist-electron" rmdir /s /q "dist-electron"
if exist "out" rmdir /s /q "out"

echo 2. Compilando assets...
call npm run build

echo 3. Creando instalador con configuracion mejorada...
call npm run electron:build

echo.
echo ========================================
echo   INSTALADOR CREADO EXITOSAMENTE
echo ========================================
echo.
echo Ubicacion: dist-electron\Pharma-Sync Setup 1.0.0.exe
echo.
echo INSTRUCCIONES:
echo 1. Ejecutar como ADMINISTRADOR
echo 2. Si Windows Defender bloquea, permitir
echo 3. Seguir el asistente de instalacion
echo.
pause