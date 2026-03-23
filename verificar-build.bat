@echo off
echo ========================================
echo VERIFICACION PRE-BUILD - PHARMA-SYNC
echo ========================================
echo.

set ERROR=0

echo [1/6] Verificando PHP...
if exist "php\php.exe" (
    php\php.exe --version >nul 2>&1
    if %ERRORLEVEL% EQU 0 (
        echo [OK] PHP encontrado y funcional
    ) else (
        echo [ERROR] PHP existe pero no funciona
        set ERROR=1
    )
) else (
    echo [ERROR] php\php.exe no encontrado
    set ERROR=1
)
echo.

echo [2/6] Verificando php.ini...
if exist "php\php.ini" (
    findstr /C:"extension=pdo_sqlite" php\php.ini >nul
    if %ERRORLEVEL% EQU 0 (
        echo [OK] php.ini existe y tiene extensiones
    ) else (
        echo [WARN] php.ini existe pero puede faltar configuracion
    )
) else (
    echo [ERROR] php\php.ini no encontrado
    set ERROR=1
)
echo.

echo [3/6] Verificando archivos Laravel...
if exist ".env.example" (
    echo [OK] .env.example existe
) else (
    echo [ERROR] .env.example no encontrado
    set ERROR=1
)

if exist "vendor" (
    echo [OK] vendor/ existe
) else (
    echo [ERROR] vendor/ no encontrado - ejecutar: composer install --no-dev
    set ERROR=1
)

if exist "database\database.sqlite" (
    echo [OK] database.sqlite existe
) else (
    echo [WARN] database.sqlite no encontrado - se creara en el build
)

if exist "artisan" (
    echo [OK] artisan existe
) else (
    echo [ERROR] artisan no encontrado
    set ERROR=1
)
echo.

echo [4/6] Verificando archivos Electron...
if exist "electron\main.js" (
    findstr /C:"ensureAppKey" electron\main.js >nul
    if %ERRORLEVEL% EQU 0 (
        echo [OK] main.js tiene generacion de APP_KEY
    ) else (
        echo [ERROR] main.js NO tiene funcion ensureAppKey
        set ERROR=1
    )
) else (
    echo [ERROR] electron\main.js no encontrado
    set ERROR=1
)

if exist "electron\preload.js" (
    echo [OK] preload.js existe
) else (
    echo [ERROR] electron\preload.js no encontrado
    set ERROR=1
)
echo.

echo [5/6] Verificando package.json...
if exist "package.json" (
    findstr /C:".env.example" package.json >nul
    if %ERRORLEVEL% EQU 0 (
        echo [OK] package.json incluye .env.example en build
    ) else (
        echo [ERROR] package.json NO incluye .env.example
        set ERROR=1
    )
) else (
    echo [ERROR] package.json no encontrado
    set ERROR=1
)
echo.

echo [6/6] Verificando node_modules...
if exist "node_modules" (
    echo [OK] node_modules existe
) else (
    echo [ERROR] node_modules no encontrado - ejecutar: npm install
    set ERROR=1
)
echo.

echo ========================================
if %ERROR% EQU 0 (
    echo [EXITO] Todas las verificaciones pasaron
    echo.
    echo Puedes ejecutar el build con:
    echo   npm run electron:build
    echo.
) else (
    echo [ERROR] Hay problemas que deben corregirse
    echo.
    echo Revisa los errores arriba y corrigelos antes de hacer el build
    echo.
)
echo ========================================
pause
