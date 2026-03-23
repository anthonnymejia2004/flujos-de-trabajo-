# ========================================
# COMPILACION PHARMA-SYNC CON POWERSHELL
# ========================================

Write-Host "========================================" -ForegroundColor Green
Write-Host "COMPILACION PHARMA-SYNC CON POWERSHELL" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

# [1/6] Terminar procesos
Write-Host "[1/6] Terminando procesos..." -ForegroundColor Yellow
Get-Process -Name "electron" -ErrorAction SilentlyContinue | Stop-Process -Force
Get-Process -Name "Pharma-Sync" -ErrorAction SilentlyContinue | Stop-Process -Force
Get-Process -Name "node" -ErrorAction SilentlyContinue | Stop-Process -Force
Get-Process -Name "php" -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Seconds 3

# [2/6] Limpiar directorios con fuerza
Write-Host "[2/6] Limpiando directorios..." -ForegroundColor Yellow
if (Test-Path "dist-electron") {
    try {
        Remove-Item -Path "dist-electron" -Recurse -Force -ErrorAction Stop
        Write-Host "✅ dist-electron eliminado" -ForegroundColor Green
    } catch {
        Write-Host "⚠️ Error eliminando dist-electron: $($_.Exception.Message)" -ForegroundColor Red
        # Intentar eliminar archivos individuales
        Get-ChildItem -Path "dist-electron" -Recurse | Remove-Item -Force -Recurse -ErrorAction SilentlyContinue
    }
}

if (Test-Path "dist") {
    Remove-Item -Path "dist" -Recurse -Force -ErrorAction SilentlyContinue
}

# [3/6] Limpiar cache
Write-Host "[3/6] Limpiando cache..." -ForegroundColor Yellow
& npm cache clean --force

# [4/6] Instalar dependencias
Write-Host "[4/6] Instalando dependencias..." -ForegroundColor Yellow
& npm install
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Error instalando dependencias" -ForegroundColor Red
    Read-Host "Presiona Enter para continuar"
    exit 1
}

# [5/6] Compilar Vite
Write-Host "[5/6] Compilando con Vite..." -ForegroundColor Yellow
& npm run build
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Error compilando Vite" -ForegroundColor Red
    Read-Host "Presiona Enter para continuar"
    exit 1
}

# [6/6] Compilar Electron
Write-Host "[6/6] Compilando Electron..." -ForegroundColor Yellow
& npx electron-builder --win --x64

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "COMPILACION EXITOSA" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    
    if (Test-Path "dist-electron\*.exe") {
        Write-Host "Instalador creado:" -ForegroundColor Green
        Get-ChildItem -Path "dist-electron\*.exe" | ForEach-Object { 
            Write-Host "  📦 $($_.Name)" -ForegroundColor Cyan 
        }
    }
} else {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Red
    Write-Host "ERROR EN COMPILACION" -ForegroundColor Red
    Write-Host "========================================" -ForegroundColor Red
}

Write-Host ""
Read-Host "Presiona Enter para continuar"