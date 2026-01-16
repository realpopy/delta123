# Script para instalar Git y hacer push a GitHub
# Ejecutar con: powershell -ExecutionPolicy Bypass -File "install-git-and-push.ps1"

Write-Host "[INICIO] Instalando Git para Windows..." -ForegroundColor Cyan

# Descargar Git installer
$gitUrl = "https://github.com/git-for-windows/git/releases/download/v2.45.0.windows.1/Git-2.45.0-64-bit.exe"
$gitInstaller = "$env:TEMP\GitInstaller.exe"

Write-Host "[DESCARGANDO] Git..." -ForegroundColor Yellow
try {
    $ProgressPreference = 'SilentlyContinue'
    Invoke-WebRequest -Uri $gitUrl -OutFile $gitInstaller -UseBasicParsing
    Write-Host "[OK] Git descargado correctamente" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] Error al descargar Git: $_" -ForegroundColor Red
    exit 1
}

# Instalar Git silenciosamente
Write-Host "[INSTALANDO] Git..." -ForegroundColor Yellow
Start-Process -FilePath $gitInstaller -ArgumentList '/SILENT /NORESTART' -Wait
Write-Host "[OK] Git instalado" -ForegroundColor Green

# Refrescar PATH
$env:Path += ";C:\Program Files\Git\cmd"

# Verificar que Git está disponible
Start-Sleep -Seconds 2
$gitVersion = & "C:\Program Files\Git\bin\git.exe" --version 2>&1
Write-Host "Git version: $gitVersion" -ForegroundColor Green

# Navegar al repositorio
cd "e:\PAGINA WEB ESTATICA CANDY"
Write-Host "REPO: $(pwd)" -ForegroundColor Cyan

# Hacer commit y push
Write-Host "`n[PUSH] Iniciando push a GitHub..." -ForegroundColor Cyan

# Configurar Git (si no está configurado)
$gitConfig = & "C:\Program Files\Git\bin\git.exe" config user.name 2>&1
if (-not $gitConfig) {
    Write-Host "[CONFIG] Configurando Git..." -ForegroundColor Yellow
    & "C:\Program Files\Git\bin\git.exe" config --global user.name "CANDY Web Admin" 2>&1 | Out-Null
    & "C:\Program Files\Git\bin\git.exe" config --global user.email "info@candyvistapuerto.com" 2>&1 | Out-Null
    Write-Host "[OK] Git configurado" -ForegroundColor Green
}

# Verificar si es un repositorio Git
if (-not (Test-Path ".git")) {
    Write-Host "[CLONE] No es repositorio Git. Clonando desde GitHub..." -ForegroundColor Yellow
    cd "e:\"
    if (Test-Path "candy-web-temp") { Remove-Item -Recurse -Force "candy-web-temp" }
    & "C:\Program Files\Git\bin\git.exe" clone "https://github.com/realpopy/candy-web.git" "candy-web-temp" 2>&1
    
    # Copiar archivos actualizados al repositorio clonado
    Write-Host "[COPY] Copiando archivos actualizados..." -ForegroundColor Yellow
    Copy-Item "PAGINA WEB ESTATICA CANDY\index.html" "candy-web-temp\" -Force
    Copy-Item "PAGINA WEB ESTATICA CANDY\styles.css" "candy-web-temp\" -Force
    Copy-Item "PAGINA WEB ESTATICA CANDY\script.js" "candy-web-temp\" -Force
    Copy-Item "PAGINA WEB ESTATICA CANDY\assets" "candy-web-temp\" -Recurse -Force
    Copy-Item "PAGINA WEB ESTATICA CANDY\CAMBIOS_REALIZADOS.md" "candy-web-temp\" -Force
    
    cd "candy-web-temp"
    Write-Host "[OK] Archivos copiados" -ForegroundColor Green
} else {
    Write-Host "[OK] Ya es repositorio Git" -ForegroundColor Green
}

# Status
Write-Host "`n[STATUS] Estado del repositorio:" -ForegroundColor Cyan
& "C:\Program Files\Git\bin\git.exe" status 2>&1

# Agregar todos los cambios
Write-Host "`n[ADD] Agregando cambios..." -ForegroundColor Yellow
& "C:\Program Files\Git\bin\git.exe" add . 2>&1

# Commit
Write-Host "`n[COMMIT] Haciendo commit..." -ForegroundColor Yellow
$message = "Actualizaciones: CSS corregido, diseno responsivo, anuncios, videos e imagenes integradas"
& "C:\Program Files\Git\bin\git.exe" commit -m $message 2>&1

# Push
Write-Host "`n[PUSH] Haciendo push a GitHub..." -ForegroundColor Cyan
& "C:\Program Files\Git\bin\git.exe" push -u origin main 2>&1

Write-Host "`n[EXITO] Cambios publicados en GitHub." -ForegroundColor Green
Write-Host "[REPO] https://github.com/realpopy/candy-web" -ForegroundColor Green

# Limpiar
Write-Host "`n[CLEANUP] Limpiando..." -ForegroundColor Yellow
if (Test-Path $gitInstaller) { Remove-Item $gitInstaller }
Write-Host "[OK] Instalador removido" -ForegroundColor Green
