# Script PowerShell robusto para descargar PHP
Write-Host "========================================" -ForegroundColor Green
Write-Host "DESCARGA ROBUSTA DE PHP 8.2.30" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

$phpUrl = "https://windows.php.net/downloads/releases/php-8.2.30-Win32-vs16-x64.zip"
$phpZip = "php-8.2.30-Win32-vs16-x64.zip"
$phpDir = "php"

try {
    # Crear directorio php si no existe
    if (!(Test-Path $phpDir)) {
        Write-Host "[1/6] Creando directorio php..." -ForegroundColor Yellow
        New-Item -ItemType Directory -Path $phpDir | Out-Null
        Write-Host "[OK] Directorio php creado" -ForegroundColor Green
    } else {
        Write-Host "[1/6] Directorio php ya existe" -ForegroundColor Green
    }

    # Verificar si PHP ya está instalado y funciona
    if (Test-Path "$phpDir\php.exe") {
        Write-Host "[INFO] Verificando PHP existente..." -ForegroundColor Cyan
        try {
            $phpVersion = & "$phpDir\php.exe" --version 2>$null
            if ($LASTEXITCODE -eq 0) {
                Write-Host "[OK] PHP ya está funcionando:" -ForegroundColor Green
                Write-Host $phpVersion.Split("`n")[0] -ForegroundColor Cyan
                Write-Host "Saltando descarga..." -ForegroundColor Yellow
                $skipDownload = $true
            }
        } catch {
            Write-Host "[WARN] PHP existe pero no funciona, reemplazando..." -ForegroundColor Yellow
        }
    }

    if (-not $skipDownload) {
        # Limpiar archivos anteriores
        if (Test-Path $phpZip) {
            Write-Host "[2/6] Eliminando descarga anterior..." -ForegroundColor Yellow
            Remove-Item $phpZip -Force
        }

        # Descargar usando diferentes métodos
        Write-Host "[2/6] Descargando PHP 8.2.30..." -ForegroundColor Yellow
        Write-Host "URL: $phpUrl" -ForegroundColor Cyan
        
        # Método 1: Invoke-WebRequest con configuración robusta
        try {
            $progressPreference = 'SilentlyContinue'
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
            
            Invoke-WebRequest -Uri $phpUrl -OutFile $phpZip -UseBasicParsing -TimeoutSec 300
            Write-Host "[OK] PHP descargado con Invoke-WebRequest" -ForegroundColor Green
        } catch {
            Write-Host "[WARN] Invoke-WebRequest falló, intentando con WebClient..." -ForegroundColor Yellow
            
            # Método 2: WebClient
            try {
                $webClient = New-Object System.Net.WebClient
                $webClient.Headers.Add("User-Agent", "PowerShell")
                $webClient.DownloadFile($phpUrl, $phpZip)
                Write-Host "[OK] PHP descargado con WebClient" -ForegroundColor Green
            } catch {
                throw "No se pudo descargar PHP: $($_.Exception.Message)"
            }
        }

        # Verificar que el archivo se descargó correctamente
        if (!(Test-Path $phpZip)) {
            throw "El archivo ZIP no se descargó"
        }

        $zipSize = (Get-Item $phpZip).Length
        Write-Host "[INFO] Tamaño del archivo: $([math]::Round($zipSize/1MB, 2)) MB" -ForegroundColor Cyan

        if ($zipSize -lt 1MB) {
            throw "El archivo descargado es demasiado pequeño, posiblemente corrupto"
        }

        # Extraer usando diferentes métodos
        Write-Host "[3/6] Extrayendo PHP..." -ForegroundColor Yellow
        
        # Limpiar directorio php antes de extraer
        if (Test-Path "$phpDir\*") {
            Remove-Item "$phpDir\*" -Recurse -Force
        }

        # Método 1: Expand-Archive nativo de PowerShell
        try {
            Add-Type -AssemblyName System.IO.Compression.FileSystem
            [System.IO.Compression.ZipFile]::ExtractToDirectory($phpZip, $phpDir)
            Write-Host "[OK] PHP extraído con System.IO.Compression" -ForegroundColor Green
        } catch {
            Write-Host "[WARN] System.IO.Compression falló, intentando Expand-Archive..." -ForegroundColor Yellow
            
            # Método 2: Expand-Archive
            try {
                Expand-Archive -Path $phpZip -DestinationPath $phpDir -Force
                Write-Host "[OK] PHP extraído con Expand-Archive" -ForegroundColor Green
            } catch {
                throw "No se pudo extraer el archivo ZIP: $($_.Exception.Message)"
            }
        }

        # Limpiar archivo ZIP
        Remove-Item $phpZip -Force
        Write-Host "[OK] Archivo ZIP eliminado" -ForegroundColor Green
    }

    # Verificar extracción
    if (!(Test-Path "$phpDir\php.exe")) {
        throw "php.exe no encontrado después de la extracción"
    }

    # Configurar php.ini
    Write-Host "[4/6] Configurando php.ini..." -ForegroundColor Yellow
    
    $phpIniPath = "$phpDir\php.ini"
    $phpIniProdPath = "$phpDir\php.ini-production"
    
    # Crear php.ini desde php.ini-production o crear uno básico
    if (!(Test-Path $phpIniPath)) {
        if (Test-Path $phpIniProdPath) {
            Copy-Item $phpIniProdPath $phpIniPath
            Write-Host "[OK] php.ini creado desde php.ini-production" -ForegroundColor Green
        } else {
            # Crear php.ini básico optimizado para Laravel
            $basicIni = @"
; PHP Configuration for Pharma-Sync Laravel Application
; Configuración optimizada para aplicaciones Laravel

; Directorio de extensiones
extension_dir = "ext"

; Extensiones necesarias para Laravel
extension=pdo_sqlite
extension=sqlite3
extension=mbstring
extension=openssl
extension=fileinfo
extension=curl
extension=json
extension=tokenizer
extension=xml
extension=ctype

; Configuración de memoria y tiempo
memory_limit = 512M
max_execution_time = 300
max_input_time = 300

; Configuración de archivos
upload_max_filesize = 50M
post_max_size = 50M
max_file_uploads = 20

; Configuración de sesiones
session.save_handler = files
session.save_path = "tmp"
session.gc_maxlifetime = 1440

; Configuración de errores (producción)
display_errors = Off
display_startup_errors = Off
log_errors = On
error_log = "php_errors.log"

; Configuración de zona horaria
date.timezone = "America/Mexico_City"

; Configuración de OPcache (opcional, mejora rendimiento)
;zend_extension=opcache
;opcache.enable=1
;opcache.memory_consumption=128
;opcache.max_accelerated_files=4000
;opcache.revalidate_freq=60
"@
            Set-Content -Path $phpIniPath -Value $basicIni -Encoding UTF8
            Write-Host "[OK] php.ini básico creado con configuración Laravel" -ForegroundColor Green
        }
    }

    # Verificar y habilitar extensiones
    Write-Host "[5/6] Verificando extensiones..." -ForegroundColor Yellow
    
    $phpIniContent = Get-Content $phpIniPath -Encoding UTF8
    $extensions = @("pdo_sqlite", "sqlite3", "mbstring", "openssl", "fileinfo", "curl", "json", "tokenizer", "xml", "ctype")
    $modified = $false
    
    foreach ($ext in $extensions) {
        $pattern = ";extension=$ext"
        $replacement = "extension=$ext"
        
        if ($phpIniContent -match [regex]::Escape($pattern)) {
            $phpIniContent = $phpIniContent -replace [regex]::Escape($pattern), $replacement
            Write-Host "[OK] Extensión $ext habilitada" -ForegroundColor Green
            $modified = $true
        } elseif ($phpIniContent -notmatch "extension=$ext") {
            $phpIniContent += "`nextension=$ext"
            Write-Host "[OK] Extensión $ext agregada" -ForegroundColor Green
            $modified = $true
        } else {
            Write-Host "[OK] Extensión $ext ya habilitada" -ForegroundColor Cyan
        }
    }
    
    if ($modified) {
        Set-Content -Path $phpIniPath -Value $phpIniContent -Encoding UTF8
    }

    # Verificar instalación final
    Write-Host "[6/6] Verificando instalación..." -ForegroundColor Yellow
    
    if (Test-Path "$phpDir\php.exe") {
        Write-Host "Probando PHP..." -ForegroundColor Cyan
        $phpOutput = & "$phpDir\php.exe" --version 2>&1
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host ""
            Write-Host "[EXITO] PHP instalado y configurado correctamente" -ForegroundColor Green
            Write-Host ""
            Write-Host "Versión instalada:" -ForegroundColor Cyan
            Write-Host $phpOutput.Split("`n")[0] -ForegroundColor White
            Write-Host ""
            Write-Host "Extensiones críticas verificadas:" -ForegroundColor Cyan
            
            # Verificar extensiones críticas
            $extOutput = & "$phpDir\php.exe" -m 2>&1
            $criticalExts = @("pdo_sqlite", "sqlite3", "mbstring", "openssl", "fileinfo")
            
            foreach ($ext in $criticalExts) {
                if ($extOutput -match $ext) {
                    Write-Host "  ✓ $ext" -ForegroundColor Green
                } else {
                    Write-Host "  ✗ $ext (FALTA)" -ForegroundColor Red
                }
            }
            
            Write-Host ""
            Write-Host "========================================" -ForegroundColor Green
            Write-Host "PHP LISTO PARA PHARMA-SYNC" -ForegroundColor Green
            Write-Host "========================================" -ForegroundColor Green
        } else {
            throw "PHP no funciona correctamente: $phpOutput"
        }
    } else {
        throw "php.exe no encontrado después de la instalación"
    }

} catch {
    Write-Host ""
    Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    Write-Host "Soluciones alternativas:" -ForegroundColor Yellow
    Write-Host "1. Ejecuta PowerShell como administrador" -ForegroundColor White
    Write-Host "2. Desactiva temporalmente el antivirus" -ForegroundColor White
    Write-Host "3. Verifica tu conexión a internet" -ForegroundColor White
    Write-Host "4. Descarga manualmente desde:" -ForegroundColor White
    Write-Host "   $phpUrl" -ForegroundColor Cyan
    Write-Host "5. Extrae manualmente en la carpeta 'php'" -ForegroundColor White
    Write-Host ""
    exit 1
}

Write-Host ""
Write-Host "Presiona Enter para continuar..."
Read-Host