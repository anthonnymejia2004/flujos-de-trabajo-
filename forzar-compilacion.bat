@echo off
echo ========================================
echo COMPILACION FORZADA PHARMA-SYNC
echo ========================================
echo.

echo [1/7] Terminando TODOS los procesos relacionados...
taskkill /f /im electron.exe 2>nul
taskkill /f /im "Pharma-Sync.exe" 2>nul
taskkill /f /im node.exe 2>nul
taskkill /f /im php.exe 2>nul
echo Esperando 5 segundos...
timeout /t 5 /nobreak >nul

echo [2/7] Liberando handles de archivos...
handle.exe -p electron -y 2>nul
handle.exe -p node -y 2>nul

echo [3/7] Eliminando carpetas con PowerShell...
powershell -Command "if (Test-Path 'dist-electron') { Remove-Item -Recurse -Force 'dist-electron' -ErrorAction SilentlyContinue }"
powershell -Command "if (Test-Path 'dist') { Remove-Item -Recurse -Force 'dist' -ErrorAction SilentlyContinue }"

echo [4/7] Esperando liberacion de recursos...
timeout /t 3 /nobreak >nul

echo [5/7] Compilando Vite...
call npm run build
if %errorlevel% neq 0 (
    echo ERROR: Fallo Vite
    pause
    exit /b 1
)

echo [6/7] Compilando Electron con configuracion minima...
call npx electron-builder --win --x64 --config.compression=store --config.removePackageScripts=false

echo [7/7] Verificando resultado...
if exist "dist-electron\*.exe" (
    echo ========================================
    echo COMPILACION EXITOSA
    echo ========================================
    dir "dist-electron\*.exe"
) else (
    echo ========================================
    echo COMPILACION FALLO
    echo ========================================
)

pause