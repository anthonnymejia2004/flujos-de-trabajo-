@echo off
echo ========================================
echo SOLUCION DEFINITIVA - PHARMA-SYNC
echo ========================================
echo.

echo [1/6] Terminando TODOS los procesos...
taskkill /f /im electron.exe 2>nul
taskkill /f /im "Pharma-Sync.exe" 2>nul
taskkill /f /im node.exe 2>nul
taskkill /f /im php.exe 2>nul
taskkill /f /im cmd.exe /fi "WINDOWTITLE eq *electron*" 2>nul

echo [2/6] Esperando 10 segundos para liberacion completa...
timeout /t 10 /nobreak

echo [3/6] Moviendo carpeta bloqueada con robocopy...
if exist "dist-electron" (
    set "backup_dir=dist-electron-backup-%random%"
    mkdir "%backup_dir%" 2>nul
    robocopy "dist-electron" "%backup_dir%" /E /MOVE /R:0 /W:0 2>nul
    if exist "dist-electron" (
        echo ⚠️ Robocopy no pudo mover todo, usando PowerShell...
        powershell -Command "try { Remove-Item -Path 'dist-electron' -Recurse -Force -ErrorAction Stop } catch { Write-Host 'Error PowerShell: ' + $_.Exception.Message }"
    )
    if exist "dist-electron" (
        echo ⚠️ Carpeta sigue existiendo, renombrando...
        ren "dist-electron" "dist-electron-locked-%random%" 2>nul
    )
)

echo [4/6] Compilando Vite...
call npm run build
if %errorlevel% neq 0 (
    echo ❌ Error en Vite
    pause
    exit /b 1
)

echo [5/6] Compilando Electron con configuracion nueva...
call npx electron-builder --win --x64 --config.directories.output=dist-electron-new

echo [6/6] Verificando resultado...
if exist "dist-electron-new\*.exe" (
    echo ========================================
    echo ✅ COMPILACION EXITOSA
    echo ========================================
    echo.
    echo Ejecutable creado en: dist-electron-new\
    dir "dist-electron-new\*.exe" /b
    echo.
    echo Renombrando carpeta final...
    if exist "dist-electron" rmdir /s /q "dist-electron" 2>nul
    ren "dist-electron-new" "dist-electron" 2>nul
) else (
    echo ========================================
    echo ❌ ERROR EN COMPILACION
    echo ========================================
    if exist "dist-electron-new" (
        echo Contenido de dist-electron-new:
        dir "dist-electron-new" /b
    )
)

echo.
pause