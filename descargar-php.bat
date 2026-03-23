@echo off
echo ========================================
echo DESCARGA Y CONFIGURACION DE PHP
echo ========================================
echo.

REM Crear directorio php si no existe
if not exist "php" (
    echo Creando directorio php...
    mkdir php
)

echo [1/4] Descargando PHP 8.2 para Windows...
echo.
echo IMPORTANTE: Debes descargar manualmente PHP desde:
echo https://windows.php.net/downloads/releases/php-8.2.26-Win32-vs16-x64.zip
echo.
echo Instrucciones:
echo 1. Descarga el archivo ZIP de PHP 8.2 x64 Thread Safe
echo 2. Extrae TODO el contenido en la carpeta 'php' de este proyecto
echo 3. Ejecuta este script nuevamente para configurar php.ini
echo.

REM Verificar si PHP ya está descargado
if exist "php\php.exe" (
    echo [OK] PHP encontrado, configurando...
    goto :configure
) else (
    echo [PENDIENTE] Descarga PHP y ejecuta este script nuevamente
    echo.
    pause
    exit /b 1
)

:configure
echo [2/4] Configurando php.ini...

REM Copiar php.ini-production a php.ini si no existe
if not exist "php\php.ini" (
    if exist "php\php.ini-production" (
        echo Copiando php.ini-production a php.ini...
        copy "php\php.ini-production" "php\php.ini"
    ) else (
        echo Creando php.ini básico...
        echo ; PHP Configuration for Pharma-Sync > php\php.ini
        echo extension_dir = "ext" >> php\php.ini
        echo. >> php\php.ini
    )
)

echo [3/4] Habilitando extensiones necesarias...

REM Habilitar extensiones en php.ini
powershell -Command "(Get-Content 'php\php.ini') -replace ';extension=pdo_sqlite', 'extension=pdo_sqlite' | Set-Content 'php\php.ini'"
powershell -Command "(Get-Content 'php\php.ini') -replace ';extension=sqlite3', 'extension=sqlite3' | Set-Content 'php\php.ini'"
powershell -Command "(Get-Content 'php\php.ini') -replace ';extension=mbstring', 'extension=mbstring' | Set-Content 'php\php.ini'"
powershell -Command "(Get-Content 'php\php.ini') -replace ';extension=openssl', 'extension=openssl' | Set-Content 'php\php.ini'"
powershell -Command "(Get-Content 'php\php.ini') -replace ';extension=fileinfo', 'extension=fileinfo' | Set-Content 'php\php.ini'"
powershell -Command "(Get-Content 'php\php.ini') -replace ';extension=curl', 'extension=curl' | Set-Content 'php\php.ini'"

echo [4/4] Verificando instalación...

REM Probar PHP
php\php.exe --version
if %ERRORLEVEL% EQU 0 (
    echo [OK] PHP configurado correctamente
    echo.
    echo Extensiones habilitadas:
    php\php.exe -m | findstr -i "pdo_sqlite sqlite3 mbstring openssl fileinfo"
    echo.
    echo [EXITO] PHP listo para usar
) else (
    echo [ERROR] PHP no funciona correctamente
    echo Verifica que descargaste la versión correcta
)

echo.
echo ========================================
echo CONFIGURACION COMPLETADA
echo ========================================
pause