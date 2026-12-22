<#
.SYNOPSIS
    Compila MSXCore_Modern en una maquina WSL2 (Debian trixie) y copia la ISO/IMG
    a Windows, para probar en hardware real sin descargar los artefactos de GitHub.

.DESCRIPTION
    1. Comprueba que la distribucion WSL existe y que estan las herramientas.
    2. Sincroniza el proyecto desde Windows al disco ext4 de WSL (rsync).
       No borra cache/ ni chroot/ en Linux: la cache de live-build y de
       apt-cacher-ng se conserva entre compilaciones.
    3. Opcionalmente ejecuta setup-msx.sh (-Setup).
    4. Ejecuta build-msx.sh (salvo -SkipBuild).
    5. Ejecuta tools/make-usb-img.sh (salvo -NoImg).
    6. Copia ISO, IMG y el .sha256 al directorio de salida (download/ por defecto).

.PARAMETER Setup
    Ejecuta setup-msx.sh tras sincronizar (instala dependencias y regenera config/).

.PARAMETER SkipBuild
    Solo sincroniza (y ejecuta setup si se indica -Setup). No compila ni copia.

.PARAMETER NoImg
    Compila la ISO pero no genera la imagen IMG con la particion MSXMEDIA.

.PARAMETER DataMB
    Tamano en MiB de la particion MSXMEDIA de la IMG (por defecto 1024).

.PARAMETER Distro
    Nombre de la distribucion WSL (por defecto Debian).

.PARAMETER LinuxDir
    Directorio de trabajo dentro de Linux (por defecto /root/MSXCore_Modern).

.PARAMETER OutDir
    Directorio de Windows donde dejar los artefactos (por defecto download/).

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools\wsl-build.ps1

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools\wsl-build.ps1 -Setup

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools\wsl-build.ps1 -NoImg -DataMB 2048
#>
[CmdletBinding()]
param(
    [switch]$Setup,
    [switch]$SkipBuild,
    [switch]$NoImg,
    [int]$DataMB = 1024,
    [string]$Distro = 'Debian',
    [string]$LinuxDir = '/root/MSXCore_Modern',
    [string]$OutDir
)

$ErrorActionPreference = 'Stop'
$env:WSL_UTF8 = '1'

$proj = Split-Path -Parent $PSScriptRoot
if (-not $OutDir) { $OutDir = Join-Path $proj 'download' }

function Write-Step {
    param([string]$Text)
    Write-Host ''
    Write-Host "== $Text" -ForegroundColor Cyan
}

function Invoke-Wsl {
    param([string]$Command, [switch]$AllowFail)
    # El comando se pasa por stdin (bash -s): asi wsl.exe no reinterpreta
    # comillas, $, tuberias ni barras invertidas del script.
    $text = ($Command -replace "`r", "") + "`n"
    $prevEncoding = $OutputEncoding
    $OutputEncoding = [System.Text.UTF8Encoding]::new($false)
    try {
        $text | & wsl.exe -d $Distro -u root -- bash -c "tr -d '\r' | bash"
    } finally {
        $OutputEncoding = $prevEncoding
    }
    $script:WslExit = $LASTEXITCODE
    if ($script:WslExit -ne 0 -and -not $AllowFail) {
        throw "Fallo el comando en WSL (codigo $script:WslExit): $Command"
    }
}

# wsl.exe pierde las barras invertidas al pasar argumentos, asi que la ruta se
# normaliza a "/" antes de llamar a wslpath.
function ConvertTo-WslPath {
    param([string]$WindowsPath)
    $win = $WindowsPath -replace '\\', '/'
    $p = (& wsl.exe -d $Distro -u root -- wslpath -a $win 2>$null)
    if ($LASTEXITCODE -ne 0 -or -not $p) { throw "No se pudo convertir la ruta $WindowsPath" }
    return "$p".Trim()
}

Write-Step "Comprobando WSL ($Distro)"
$dists = @(& wsl.exe -l -q | ForEach-Object { $_.Trim() } | Where-Object { $_ })
if ($dists -notcontains $Distro) {
    throw "La distribucion WSL '$Distro' no existe. Instalala con: wsl.exe --install $Distro --no-launch"
}
Invoke-Wsl 'true' | Out-Null
$kernel = (& wsl.exe -d $Distro -u root -- uname -r).Trim()
$debian = (& wsl.exe -d $Distro -u root -- cat /etc/debian_version).Trim()
Write-Host "   $Distro lista: Debian $debian, kernel $kernel"

Write-Step 'Comprobando herramientas en Linux'
$needTools = 'rsync python3 mformat mcopy mdir sfdisk sha256sum curl git'
$missing = (Invoke-Wsl "for t in $needTools; do command -v `$t >/dev/null 2>&1 || echo `$t; done") | Where-Object { $_ }
if ($missing) {
    Write-Host "   Instalando: $($missing -join ', ')"
    Invoke-Wsl 'export DEBIAN_FRONTEND=noninteractive; apt-get update -qq && apt-get install -y --no-install-recommends rsync python3 mtools fdisk curl git ca-certificates' | Out-Null
}

Write-Step "Sincronizando $proj -> $LinuxDir"
$src = ConvertTo-WslPath $proj
Invoke-Wsl "mkdir -p '$LinuxDir' && rsync -a --delete --exclude=/.git --exclude=/download --exclude=/config --exclude=/cache --exclude=/binary --exclude=/chroot --exclude=/.build --exclude=/.test --exclude='/msxcore-modern-*' '$src/' '$LinuxDir/'"
Write-Host '   Proyecto sincronizado (cache/ y chroot/ de Linux se conservan)'

if ($Setup) {
    Write-Step 'Ejecutando setup-msx.sh'
    Invoke-Wsl "cd '$LinuxDir' && ./setup-msx.sh"
}

if (-not $SkipBuild) {
    Write-Step 'Compilando ISO (build-msx.sh)'
    $t0 = Get-Date
    Invoke-Wsl "cd '$LinuxDir' && ./build-msx.sh"
    $mins = [math]::Round(((Get-Date) - $t0).TotalMinutes, 1)
    Write-Host "   ISO lista en $mins min"

    if (-not $NoImg) {
        Write-Step "Generando IMG (DATA_MB=$DataMB)"
        Invoke-Wsl "cd '$LinuxDir' && DATA_MB=$DataMB ./tools/make-usb-img.sh"
    }

    Write-Step "Copiando artefactos a $OutDir"
    New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
    $dst = ConvertTo-WslPath $OutDir
    foreach ($f in 'msxcore-modern-amd64.iso', 'msxcore-modern-amd64.img', 'msxcore-modern-amd64.img.sha256') {
        Invoke-Wsl "if [ -f '$LinuxDir/$f' ]; then cp -f '$LinuxDir/$f' '$dst/'; fi"
    }

    foreach ($f in 'msxcore-modern-amd64.iso', 'msxcore-modern-amd64.img', 'msxcore-modern-amd64.img.sha256') {
        $local = Join-Path $OutDir $f
        if (Test-Path $local) {
            $mb = [math]::Round((Get-Item $local).Length / 1MB, 1)
            Write-Host ("   {0,-38} {1,8} MiB" -f $f, $mb)
        }
    }
}

Write-Step 'Hecho'
Write-Host "   Linux : $LinuxDir"
Write-Host "   Windows: $OutDir"
