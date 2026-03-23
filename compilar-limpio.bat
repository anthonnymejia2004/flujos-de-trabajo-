@echo off
echo ========================================
echo COMPILACION LIMPIA - PHARMA-SYNC
echo ========================================
echo.

echo [1/3] Compilando Vite...
call npm run build
if %errorlevel% neq 0 (
    echo ❌ Error en Vite
    pause
    exit /b 1
)

echo [2/3] Compilando Electron en directorio nuevo...
call npx electron-builder --win --x64

echo [3/3] Verificando resultado...
if exist "build-output\*.exe" (
    echo ========================================
    echo ✅ COMPILACION EXITOSA
    echo ========================================
    echo.
    echo Ejecutable creado:
    dir "build-output\*.exe" /b
    echo.
    echo Ubicacion: build-output\
) else (
    echo ========================================
    echo ❌ ERROR EN COMPILACION
    echo ========================================
    if exist "build-output" (
        echo Contenido de build-output:
        dir "build-output" /s /b
    )
)

echo.
pause