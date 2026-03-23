@echo off
echo ========================================
echo LIBERACION FORZADA Y COMPILACION
echo ========================================
echo.

echo [1/8] Terminando procesos relacionados...
taskkill /f /im electron.exe 2>nul
taskkill /f /im "Pharma-Sync.exe" 2>nul
taskkill /f /im node.exe 2>nul
taskkill /f /im php.exe 2>nul
taskkill /f /im cmd.exe /fi "WINDOWTITLE eq Administrator*" 2>nul

echo [2/8] Esperando liberacion de procesos...
timeout /t 5 /nobreak >nul

echo [3/8] Intentando liberar handles con PowerShell...
powershell -Command "Get-Process | Where-Object {$_.ProcessName -like '*electron*' -or $_.ProcessName -like '*node*'} | Stop-Process -Force -ErrorAction SilentlyContinue"

echo [4/8] Renombrando carpeta bloqueada...
if exist "dist-electron" (
    set "timestamp=%date:~-4,4%%date:~-10,2%%date:~-7,2%-%time:~0,2%%time:~3,2%%time:~6,2%"
    set "timestamp=%timestamp: =0%"
    ren "dist-electron" "dist-electron-old-%timestamp%" 2>nul
    if exist "dist-electron" (
        echo ⚠️ No se pudo renombrar, continuando de todas formas...
    ) else (
        echo ✅ Carpeta renombrada exitosamente
    )
)

echo [5/8] Limpiando cache...
npm cache clean --force

echo [6/8] Compilando Vite...
call npm run build
if %errorlevel% neq 0 (
    echo ❌ Error en Vite
    pause
    exit /b 1
)

echo [7/8] Compilando Electron (intento 1)...
call npx electron-builder --win --x64 --config.compression=store
if %errorlevel% equ 0 (
    echo ✅ Compilacion exitosa
    goto :success
)

echo [8/8] Reintentando compilacion...
timeout /t 3 /nobreak >nul
call npx electron-builder --win --x64 --config.compression=store --config.nsis.oneClick=false
if %errorlevel% equ 0 (
    echo ✅ Compilacion exitosa en segundo intento
    goto :success
) else (
    echo ❌ Compilacion fallo en ambos intentos
    goto :error
)

:success
echo.
echo ========================================
echo COMPILACION COMPLETADA
echo ========================================
if exist "dist-electron\*.exe" (
    echo ✅ Instalador creado:
    dir "dist-electron\*.exe" /b
) else (
    echo ⚠️ No se encontro instalador .exe
)
goto :end

:error
echo.
echo ========================================
echo ERROR EN COMPILACION
echo ========================================
echo Revisa los errores mostrados arriba

:end
echo.
pause