@echo off
echo ========================================
echo VERIFICACION DE INSTALACION PHARMA-SYNC
echo ========================================
echo.

set ERROR=0
set WARNINGS=0

echo [VERIFICANDO INSTALADOR GENERADO]
echo.

REM Verificar que existe el instalador
if exist "build-output\Pharma-Sync-Portable.exe" (
    echo [OK] Instalador encontrado: Pharma-Sync-Portable.exe
    
    REM Mostrar información del archivo
    for %%A in ("build-output\Pharma-Sync-Portable.exe") do (
        echo     Tamaño: %%~zA bytes
        echo     Fecha: %%~tA
    )
) else (
    echo [ERROR] Instalador no encontrado
    echo         Ejecuta build-final.bat primero
    set ERROR=1
)

echo.

REM Verificar estructura del build
echo [VERIFICANDO ESTRUCTURA DEL BUILD]
echo.

if exist "build-output\win-unpacked" (
    echo [OK] Carpeta win-unpacked existe
    
    REM Verificar archivos críticos en el build
    if exist "build-output\win-unpacked\resources\app.asar.unpacked\artisan" (
        echo [OK] Laravel artisan incluido
    ) else (
        echo [ERROR] Laravel artisan no incluido
        set ERROR=1
    )
    
    if exist "build-output\win-unpacked\resources\app.asar.unpacked\.env.example" (
        echo [OK] .env.example incluido
    ) else (
        echo [ERROR] .env.example no incluido
        set ERROR=1
    )
    
    if exist "build-output\win-unpacked\resources\app.asar.unpacked\vendor" (
        echo [OK] Vendor de Laravel incluido
    ) else (
        echo [ERROR] Vendor de Laravel no incluido
        set ERROR=1
    )
    
    if exist "build-output\win-unpacked\resources\app.asar.unpacked\php" (
        echo [OK] Runtime PHP incluido
        
        REM Verificar php.exe
        if exist "build-output\win-unpacked\resources\app.asar.unpacked\php\php.exe" (
            echo [OK] php.exe incluido
        ) else (
            echo [ERROR] php.exe no incluido
            set ERROR=1
        )
        
        REM Verificar php.ini
        if exist "build-output\win-unpacked\resources\app.asar.unpacked\php\php.ini" (
            echo [OK] php.ini incluido
            
            REM Verificar extensiones en php.ini
            findstr /C:"extension=pdo_sqlite" "build-output\win-unpacked\resources\app.asar.unpacked\php\php.ini" >nul
            if %ERRORLEVEL% EQU 0 (
                echo [OK] Extensión pdo_sqlite habilitada
            ) else (
                echo [WARN] Extensión pdo_sqlite no habilitada
                set WARNINGS=1
            )
        ) else (
            echo [ERROR] php.ini no incluido
            set ERROR=1
        )
    ) else (
        echo [ERROR] Runtime PHP no incluido
        echo         Ejecuta descargar-php.bat y build-final.bat
        set ERROR=1
    )
    
    REM Verificar electron/main.js
    if exist "build-output\win-unpacked\resources\app.asar\electron\main.js" (
        echo [OK] electron/main.js incluido en ASAR
    ) else (
        echo [ERROR] electron/main.js no incluido
        set ERROR=1
    )
    
) else (
    echo [ERROR] Carpeta win-unpacked no existe
    echo         El build no se completó correctamente
    set ERROR=1
)

echo.

REM Verificar archivos fuente
echo [VERIFICANDO ARCHIVOS FUENTE]
echo.

if exist "electron\main.js" (
    findstr /C:"ensureAppKey" electron\main.js >nul
    if %ERRORLEVEL% EQU 0 (
        echo [OK] electron/main.js tiene función ensureAppKey
    ) else (
        echo [ERROR] electron/main.js no tiene función ensureAppKey
        set ERROR=1
    )
) else (
    echo [ERROR] electron/main.js no existe en fuente
    set ERROR=1
)

if exist "php\php.exe" (
    echo [OK] PHP runtime disponible en fuente
) else (
    echo [ERROR] PHP runtime no disponible en fuente
    echo         Ejecuta descargar-php.bat
    set ERROR=1
)

echo.

REM Verificar package.json
echo [VERIFICANDO CONFIGURACION]
echo.

findstr /C:"php/\*\*/\*" package.json >nul
if %ERRORLEVEL% EQU 0 (
    echo [OK] package.json incluye php/**/* en files
) else (
    echo [ERROR] package.json no incluye php/**/* en files
    set ERROR=1
)

findstr /C:"php/\*\*/\*" package.json >nul
if %ERRORLEVEL% EQU 0 (
    echo [OK] package.json incluye php/**/* en asarUnpack
) else (
    echo [WARN] package.json podría no incluir php/**/* en asarUnpack
    set WARNINGS=1
)

echo.

REM Resumen final
echo ========================================
echo RESUMEN DE VERIFICACION
echo ========================================

if %ERROR% EQU 0 (
    if %WARNINGS% EQU 0 (
        echo [EXITO] Instalación verificada correctamente
        echo.
        echo El instalador está listo para distribuir:
        echo - Pharma-Sync-Portable.exe
        echo.
        echo Próximos pasos:
        echo 1. Probar instalador en PC limpia
        echo 2. Verificar que no aparezca error 500
        echo 3. Revisar log en %%APPDATA%%\Pharma-Sync\debug_log.txt
        echo 4. Distribuir a usuarios finales
    ) else (
        echo [EXITO CON ADVERTENCIAS] Instalación verificada con advertencias
        echo.
        echo El instalador debería funcionar, pero revisa las advertencias.
    )
) else (
    echo [ERROR] Verificación falló
    echo.
    echo Errores encontrados: %ERROR%
    echo Advertencias: %WARNINGS%
    echo.
    echo Corrige los errores y ejecuta build-final.bat nuevamente.
)

echo.
pause