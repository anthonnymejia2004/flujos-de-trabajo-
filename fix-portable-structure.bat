@echo off
echo Corrigiendo estructura del instalador portable...

REM Crear directorio de destino
if not exist "build-output\win-unpacked\resources\app" (
    echo Creando directorio resources\app...
    mkdir "build-output\win-unpacked\resources\app"
)

REM Copiar archivos Laravel al directorio correcto
echo Copiando archivos Laravel...
xcopy "app" "build-output\win-unpacked\resources\app\app\" /E /I /Y >nul
xcopy "bootstrap" "build-output\win-unpacked\resources\app\bootstrap\" /E /I /Y >nul
xcopy "config" "build-output\win-unpacked\resources\app\config\" /E /I /Y >nul
xcopy "database" "build-output\win-unpacked\resources\app\database\" /E /I /Y >nul
xcopy "public" "build-output\win-unpacked\resources\app\public\" /E /I /Y >nul
xcopy "resources" "build-output\win-unpacked\resources\app\resources\" /E /I /Y >nul
xcopy "routes" "build-output\win-unpacked\resources\app\routes\" /E /I /Y >nul
xcopy "storage" "build-output\win-unpacked\resources\app\storage\" /E /I /Y >nul
xcopy "vendor" "build-output\win-unpacked\resources\app\vendor\" /E /I /Y >nul

REM Copiar archivos individuales
copy "artisan" "build-output\win-unpacked\resources\app\" >nul
copy "composer.json" "build-output\win-unpacked\resources\app\" >nul
copy "composer.lock" "build-output\win-unpacked\resources\app\" >nul
copy ".env.example" "build-output\win-unpacked\resources\app\" >nul

echo ✅ Estructura corregida
echo.
echo Ahora puedes ejecutar:
echo build-output\win-unpacked\Pharma-Sync.exe
echo.
pause