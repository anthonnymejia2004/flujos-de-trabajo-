Write-Host "========================================" -ForegroundColor Green
Write-Host "DESCARGA SIMPLE DE PHP 8.2.30" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green

$phpUrl = "https://windows.php.net/downloads/releases/php-8.2.30-Win32-vs16-x64.zip"
$phpZip = "php-8.2.30.zip"
$phpDir = "php"

# Crear directorio
if (!(Test-Path $phpDir)) {
    New-Item -ItemType Directory -Path $phpDir | Out-Null
    Write-Host "[OK] Directorio php creado" -ForegroundColor Green
}

# Verificar si ya existe
if (Test-Path "$phpDir\php.exe") {
    Write-Host "[INFO] PHP ya existe, verificando..." -ForegroundColor Cyan
    try {
        & "$phpDir\php.exe" --version | Out-Null
        if ($LASTEXITCODE -eq 0) {
            Write-Host "[OK] PHP ya funciona correctamente" -ForegroundColor Green
            Write-Host "Saltando descarga..." -ForegroundColor Yellow
            exit 0
        }
    } catch {
        Write-Host "[WARN] PHP existe pero no funciona, reemplazando..." -ForegroundColor Yellow
    }
}

# Descargar
Write-Host "[1/4] Descargando PHP..." -ForegroundColor Yellow
try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest -Uri $phpUrl -OutFile $phpZip -UseBasicParsing
    Write-Host "[OK] Descarga completada" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] No se pudo descargar: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Extraer
Write-Host "[2/4] Extrayendo..." -ForegroundColor Yellow
try {
    if (Test-Path "$phpDir\*") {
        Remove-Item "$phpDir\*" -Recurse -Force
    }
    Expand-Archive -Path $phpZip -DestinationPath $phpDir -Force
    Remove-Item $phpZip -Force
    Write-Host "[OK] Extracción completada" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] No se pudo extraer: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Configurar php.ini
Write-Host "[3/4] Configurando php.ini..." -ForegroundColor Yellow
$phpIniPath = "$phpDir\php.ini"
$phpIniProd = "$phpDir\php.ini-production"

if (Test-Path $phpIniProd) {
    Copy-Item $phpIniProd $phpIniPath
} else {
    $basicIni = @"
extension_dir = "ext"
extension=pdo_sqlite
extension=sqlite3
extension=mbstring
extension=openssl
extension=fileinfo
extension=curl
memory_limit = 256M
max_execution_time = 300
"@
    Set-Content -Path $phpIniPath -Value $basicIni
}

# Habilitar extensiones
$content = Get-Content $phpIniPath
$content = $content -replace ";extension=pdo_sqlite", "extension=pdo_sqlite"
$content = $content -replace ";extension=sqlite3", "extension=sqlite3"
$content = $content -replace ";extension=mbstring", "extension=mbstring"
$content = $content -replace ";extension=openssl", "extension=openssl"
$content = $content -replace ";extension=fileinfo", "extension=fileinfo"
$content = $content -replace ";extension=curl", "extension=curl"
Set-Content -Path $phpIniPath -Value $content

Write-Host "[OK] php.ini configurado" -ForegroundColor Green

# Verificar
Write-Host "[4/4] Verificando..." -ForegroundColor Yellow
if (Test-Path "$phpDir\php.exe") {
    try {
        $version = & "$phpDir\php.exe" --version
        Write-Host "[EXITO] PHP instalado correctamente:" -ForegroundColor Green
        Write-Host $version.Split("`n")[0] -ForegroundColor Cyan
        
        Write-Host ""
        Write-Host "Extensiones verificadas:" -ForegroundColor Cyan
        $modules = & "$phpDir\php.exe" -m
        $required = @("pdo_sqlite", "sqlite3", "mbstring", "openssl", "fileinfo")
        foreach ($ext in $required) {
            if ($modules -contains $ext) {
                Write-Host "  ✓ $ext" -ForegroundColor Green
            } else {
                Write-Host "  ✗ $ext" -ForegroundColor Red
            }
        }
        
        Write-Host ""
        Write-Host "========================================" -ForegroundColor Green
        Write-Host "PHP LISTO PARA USAR" -ForegroundColor Green
        Write-Host "========================================" -ForegroundColor Green
        
    } catch {
        Write-Host "[ERROR] PHP no funciona: $($_.Exception.Message)" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "[ERROR] php.exe no encontrado" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "Presiona Enter para continuar..."
Read-Host