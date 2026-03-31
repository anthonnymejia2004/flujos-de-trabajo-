@echo off
echo ========================================
echo PRUEBA DE SERVIDOR LARAVEL
echo ========================================
echo.

echo Iniciando servidor Laravel en puerto 8000...
echo Presiona Ctrl+C para detener
echo.
echo Si ves "Laravel development server started" el servidor funciona correctamente
echo Luego abre http://127.0.0.1:8002 en tu navegador para verificar
echo.

php artisan serve --port=8000 --host=127.0.0.1