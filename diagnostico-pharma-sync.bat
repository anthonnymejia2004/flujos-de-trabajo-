@echo off
echo ========================================
echo DIAGNOSTICO PHARMA-SYNC
echo ========================================
echo.

echo [1/5] Verificando Node.js...
node --version
if %errorlevel% neq 0 (
    echo ERROR: Node.js no encontrado
    pause
    exit /b 1
)

echo [2/5] Verificando PHP...
php --version
if %errorlevel% neq 0 (
    echo ERROR: PHP no encontrado
    echo Instala PHP o agrega su ruta al PATH del sistema
    pause
    exit /b 1
)

echo [3/5] Verificando Composer...
composer --version
if %errorlevel% neq 0 (
    echo ERROR: Composer no encontrado
    pause
    exit /b 1
)

echo [4/5] Instalando dependencias de Node.js...
npm install
if %errorlevel% neq 0 (
    echo ERROR: Fallo al instalar dependencias de Node.js
    pause
    exit /b 1
)

echo [5/5] Instalando dependencias de Laravel...
composer install --no-dev --optimize-autoloader
if %errorlevel% neq 0 (
    echo ERROR: Fallo al instalar dependencias de Laravel
    pause
    exit /b 1
)

echo.
echo ========================================
echo DIAGNOSTICO COMPLETADO EXITOSAMENTE
echo ========================================
echo.
echo Ahora puedes:
echo 1. Ejecutar en modo desarrollo: npm run electron:dev
echo 2. Compilar para produccion: npm run electron:build
echo.
pause