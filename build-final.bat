@echo off
echo ========================================
echo BUILD FINAL - PHARMA-SYNC v1.0
echo ========================================
echo.

set ERROR=0

echo [VERIFICACION PREVIA]
echo.

REM Verificar PHP
echo Verificando PHP...
if exist "php\php.exe" (
    php\php.exe --version >nul 2>&1
    if %ERRORLEVEL% EQU 0 (
        echo [OK] PHP encontrado y funcional
    ) else (
        echo [ERROR] PHP no funciona
        set ERROR=1
    )
) else (
    echo [ERROR] PHP no encontrado - ejecuta descargar-php.bat primero
    set ERROR=1
)

REM Verificar Node.js
echo Verificando Node.js...
node --version >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo [OK] Node.js encontrado
) else (
    echo [ERROR] Node.js no encontrado
    set ERROR=1
)

REM Verificar archivos críticos
echo Verificando archivos críticos...
if exist "electron\main.js" (
    findstr /C:"ensureAppKey" electron\main.js >nul
    if %ERRORLEVEL% EQU 0 (
        echo [OK] electron/main.js tiene función ensureAppKey
    ) else (
        echo [ERROR] electron/main.js no tiene función ensureAppKey
        set ERROR=1
    )
) else (
    echo [ERROR] electron/main.js no existe
    set ERROR=1
)

if exist ".env.example" (
    echo [OK] .env.example existe
) else (
    echo [ERROR] .env.example no existe
    set ERROR=1
)

if exist "vendor" (
    echo [OK] vendor/ existe
) else (
    echo [WARN] vendor/ no existe - se instalará automáticamente
)

if %ERROR% NEQ 0 (
    echo.
    echo [ERROR] Verificación previa falló. Corrige los errores antes de continuar.
    pause
    exit /b 1
)

echo.
echo [INICIANDO BUILD]
echo.

REM Limpiar builds anteriores
echo [1/6] Limpiando builds anteriores...
if exist "build-output" (
    rmdir /s /q build-output
    echo Build-output eliminado
)
if exist "dist" (
    rmdir /s /q dist
    echo Dist eliminado
)
if exist "public\build" (
    rmdir /s /q public\build
    echo Public/build eliminado
)

REM Instalar/actualizar dependencias PHP
echo [2/6] Instalando dependencias PHP...
call composer install --no-dev --optimize-autoloader
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Composer install falló
    pause
    exit /b 1
)

REM Instalar/actualizar dependencias Node
echo [3/6] Instalando dependencias Node...
call npm install
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] npm install falló
    pause
    exit /b 1
)

REM Crear base de datos SQLite si no existe
echo [4/6] Preparando base de datos...
if not exist "database\database.sqlite" (
    echo Creando database.sqlite...
    type nul > database\database.sqlite
)

REM Build de Vite
echo [5/6] Compilando assets con Vite...
call npm run build
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Vite build falló
    pause
    exit /b 1
)

REM Build de Electron
echo [6/6] Compilando aplicación Electron...
call npm run electron:build
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Electron build falló
    pause
    exit /b 1
)

echo.
echo ========================================
echo BUILD COMPLETADO EXITOSAMENTE
echo ========================================
echo.

REM Mostrar información del instalador
if exist "build-output\Pharma-Sync-Portable.exe" (
    echo [EXITO] Instalador creado:
    echo build-output\Pharma-Sync-Portable.exe
    echo.
    
    REM Mostrar tamaño del archivo
    for %%A in ("build-output\Pharma-Sync-Portable.exe") do (
        echo Tamaño: %%~zA bytes
    )
    
    echo.
    echo [SIGUIENTE PASO] Probar el instalador:
    echo 1. Copia Pharma-Sync-Portable.exe a otro PC
    echo 2. Ejecuta el instalador
    echo 3. Verifica que la aplicación abre sin error 500
    echo 4. Revisa el log en %%APPDATA%%\Pharma-Sync\debug_log.txt
    
) else (
    echo [ERROR] No se encontró el instalador generado
    echo Revisa los errores anteriores
)

echo.
pause