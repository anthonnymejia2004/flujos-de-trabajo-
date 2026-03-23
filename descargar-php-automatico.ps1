# Script PowerShell para descargar PHP automáticamente
Write-Host "========================================" -ForegroundColor Green
Write-Host "DESCARGA AUTOMATICA DE PHP 8.2" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

# URL de descarga de PHP 8.2.30 x64 Thread Safe (más reciente)
$phpUrl = "https://windows.php.net/downloads/releases/php-8.2.30-Win32-vs16-x64.zip"
$phpZip = "php-8.2.30-Win32-vs16-x64.zip"
$phpDir = "php"

try {
    # Crear directorio php si no existe
    if (!(Test-Path $phpDir)) {
        Write-Host "[1/5] Creando directorio php..." -ForegroundColor Yellow
        New-Item -ItemType Directory -Path $phpDir | Out-Null
        Write-Host "[OK] Directorio php creado" -ForegroundColor Green
    } else {
        Write-Host "[1/5] Directorio php ya existe" -ForegroundColor Green
    }

    # Verificar si PHP ya está instalado
    if (Test-Path "$phpDir\php.exe") {
        Write-Host "[INFO] PHP ya está instalado, verificando versión..." -ForegroundColor Cyan
        & "$phpDir\php.exe" --version
        if ($LASTEXITCODE -eq 0) {
            Write-Host "[OK] PHP ya está funcionando correctamente" -ForegroundColor Green
            Write-Host "Saltando descarga..." -ForegroundColor Yellow
            $skipDownload = $true
        }
    }

    if (-not $skipDownload) {
        # Descargar PHP
        Write-Host "[2/5] Descargando PHP 8.2.30..." -ForegroundColor Yellow
        Write-Host "URL: $phpUrl" -ForegroundColor Cyan
        
        # Usar WebClient para descarga con progreso
        $webClient = New-Object System.Net.WebClient
        $webClient.DownloadFile($phpUrl, $phpZip)
        
        Write-Host "[OK] PHP descargado exitosamente" -ForegroundColor Green

        # Extraer ZIP
        Write-Host "[3/5] Extrayendo PHP..." -ForegroundColor Yellow
        Expand-Archive -Path $phpZip -DestinationPath $phpDir -Force
        Write-Host "[OK] PHP extraído exitosamente" -ForegroundColor Green

        # Limpiar archivo ZIP
        Remove-Item $phpZip -Force
        Write-Host "[OK] Archivo ZIP eliminado" -ForegroundColor Green
    }

    # Configurar php.ini
    Write-Host "[4/5] Configurando php.ini..." -ForegroundColor Yellow
    
    $phpIniPath = "$phpDir\php.ini"
    $phpIniProdPath = "$phpDir\php.ini-production"
    
    # Copiar php.ini-production a php.ini si no existe
    if (!(Test-Path $phpIniPath)) {
        if (Test-Path $phpIniProdPath) {
            Copy-Item $phpIniProdPath $phpIniPath
            Write-Host "[OK] php.ini creado desde php.ini-production" -ForegroundColor Green
        } else {
            # Crear php.ini básico
            $basicIni = @"
; PHP Configuration for Pharma-Sync
extension_dir = "ext"

; Extensiones necesarias
extension=pdo_sqlite
extension=sqlite3
extension=mbstring
extension=openssl
extension=fileinfo
extension=curl

; Configuración básica
memory_limit = 256M
max_execution_time = 300
upload_max_filesize = 50M
post_max_size = 50M
"@
            Set-Content -Path $phpIniPath -Value $basicIni
            Write-Host "[OK] php.ini básico creado" -ForegroundColor Green
        }
    }

    # Habilitar extensiones necesarias
    $phpIniContent = Get-Content $phpIniPath
    $extensions = @("pdo_sqlite", "sqlite3", "mbstring", "openssl", "fileinfo", "curl")
    
    foreach ($ext in $extensions) {
        $pattern = ";extension=$ext"
        $replacement = "extension=$ext"
        
        if ($phpIniContent -match $pattern) {
            $phpIniContent = $phpIniContent -replace $pattern, $replacement
            Write-Host "[OK] Extensión $ext habilitada" -ForegroundColor Green
        } elseif ($phpIniContent -notmatch "extension=$ext") {
            $phpIniContent += "extension=$ext"
            Write-Host "[OK] Extensión $ext agregada" -ForegroundColor Green
        }
    }
    
    Set-Content -Path $phpIniPath -Value $phpIniContent

    # Verificar instalación
    Write-Host "[5/5] Verificando instalación..." -ForegroundColor Yellow
    
    if (Test-Path "$phpDir\php.exe") {
        Write-Host "Probando PHP..." -ForegroundColor Cyan
        & "$phpDir\php.exe" --version
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host ""
            Write-Host "[EXITO] PHP instalado y configurado correctamente" -ForegroundColor Green
            Write-Host ""
            Write-Host "Extensiones verificadas:" -ForegroundColor Cyan
            & "$phpDir\php.exe" -m | Select-String -Pattern "pdo_sqlite|sqlite3|mbstring|openssl|fileinfo|curl"
            Write-Host ""
            Write-Host "========================================" -ForegroundColor Green
            Write-Host "PHP LISTO PARA USAR" -ForegroundColor Green
            Write-Host "========================================" -ForegroundColor Green
        } else {
            throw "PHP no funciona correctamente"
        }
    } else {
        throw "php.exe no encontrado después de la instalación"
    }

} catch {
    Write-Host ""
    Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    Write-Host "Soluciones:" -ForegroundColor Yellow
    Write-Host "1. Verifica tu conexión a internet" -ForegroundColor White
    Write-Host "2. Ejecuta PowerShell como administrador" -ForegroundColor White
    Write-Host "3. Desactiva temporalmente el antivirus" -ForegroundColor White
    Write-Host "4. Descarga manualmente desde: $phpUrl" -ForegroundColor White
    exit 1
}

Write-Host ""
Write-Host "Presiona Enter para continuar..."
Read-Host