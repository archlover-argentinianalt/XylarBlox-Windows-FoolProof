[CmdletBinding()]
param(
    [string]$InstallDir = (Join-Path $env:LOCALAPPDATA 'Programs\XylarBlox'),
    [switch]$NoShortcut,
    [switch]$NoLaunch
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$release = 'v0.55.0-alpha.1'
$archiveName = "XylarBlox-$release-Windows-x64.zip"
$expectedHash = '860d6010eb2a564dbcb9f73c1a31930d4e1cf62f0b84dd7c97b0b5e570f2fdae'
$downloadUrl = "https://github.com/XylarBloxHQ/XylarBlox/releases/download/$release/$archiveName"
$issuesUrl = 'https://github.com/XylarBloxHQ/XylarBlox/issues'
$tempDir = Join-Path ([IO.Path]::GetTempPath()) "XylarBlox-APB-$([Guid]::NewGuid().ToString('N'))"
$exePath = Join-Path $InstallDir 'bin\XylarBlox.exe'
$versionPath = Join-Path $InstallDir '.apb-release'
$backupDir = $null

function Test-RobloxDesktop {
    $versionsDir = Join-Path $env:LOCALAPPDATA 'Roblox\Versions'

    if (-not (Test-Path -LiteralPath $versionsDir -PathType Container)) {
        return $false
    }

    $player = Get-ChildItem -LiteralPath $versionsDir -Filter 'RobloxPlayerBeta.exe' -Recurse -File -ErrorAction SilentlyContinue |
        Select-Object -First 1

    return [bool]$player
}

function New-DesktopShortcut {
    param([string]$TargetPath)

    $desktop = [Environment]::GetFolderPath('Desktop')
    $shortcutPath = Join-Path $desktop 'XylarBlox APB.lnk'
    $shell = New-Object -ComObject WScript.Shell
    $shortcut = $shell.CreateShortcut($shortcutPath)
    $shortcut.TargetPath = $TargetPath
    $shortcut.WorkingDirectory = Split-Path -Parent $TargetPath
    $shortcut.IconLocation = "$TargetPath,0"
    $shortcut.Description = "XylarBlox $release para Windows (experimental)"
    $shortcut.Save()

    return $shortcutPath
}

try {
    Write-Host 'XylarBlox APB - A Prueba de Boludos' -ForegroundColor Cyan
    Write-Host "Release oficial: $release"
    Write-Host ''

    if (-not [Environment]::Is64BitOperatingSystem) {
        throw 'Esta release necesita Windows de 64 bits.'
    }

    if ([Environment]::OSVersion.Version.Major -lt 10) {
        throw 'Esta release necesita Windows 10 u 11.'
    }

    if (-not (Test-RobloxDesktop)) {
        Start-Process 'https://www.roblox.com/download'
        throw 'No encontre Roblox de escritorio. Se abrio su descarga oficial; instalalo y ejecuta APB otra vez. La version de Microsoft Store no sirve.'
    }

    $installedRelease = $null

    if (Test-Path -LiteralPath $versionPath -PathType Leaf) {
        $installedRelease = (Get-Content -LiteralPath $versionPath -Raw).Trim()
    }

    if ($installedRelease -eq $release -and (Test-Path -LiteralPath $exePath -PathType Leaf)) {
        Write-Host 'Esta release ya esta instalada; no hace falta descargarla otra vez.' -ForegroundColor Green
    }
    else {
        New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
        $archivePath = Join-Path $tempDir $archiveName
        $unpackDir = Join-Path $tempDir 'unpack'

        Write-Host 'Descargando el ZIP desde la release oficial de GitHub...'
        Invoke-WebRequest -UseBasicParsing -Uri $downloadUrl -OutFile $archivePath

        Write-Host 'Comprobando SHA-256...'
        $actualHash = (Get-FileHash -LiteralPath $archivePath -Algorithm SHA256).Hash.ToLowerInvariant()

        if ($actualHash -ne $expectedHash) {
            throw "El SHA-256 no coincide. Se descarto la instalacion. Esperado: $expectedHash. Obtenido: $actualHash"
        }

        Write-Host 'SHA-256 correcto.' -ForegroundColor Green
        Write-Host 'Descomprimiendo el paquete completo...'
        Expand-Archive -LiteralPath $archivePath -DestinationPath $unpackDir -Force

        $packageDir = Join-Path $unpackDir 'XylarBlox'

        if (-not (Test-Path -LiteralPath (Join-Path $packageDir 'bin\XylarBlox.exe') -PathType Leaf)) {
            $packageDir = $unpackDir
        }

        if (-not (Test-Path -LiteralPath (Join-Path $packageDir 'bin\XylarBlox.exe') -PathType Leaf)) {
            throw 'El ZIP no contiene XylarBlox\bin\XylarBlox.exe como indica la documentacion.'
        }

        $installParent = Split-Path -Parent $InstallDir
        New-Item -ItemType Directory -Path $installParent -Force | Out-Null

        if (Test-Path -LiteralPath $InstallDir) {
            $backupDir = "$InstallDir.backup-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
            Move-Item -LiteralPath $InstallDir -Destination $backupDir
        }

        try {
            Move-Item -LiteralPath $packageDir -Destination $InstallDir
        }
        catch {
            if ($backupDir -and (Test-Path -LiteralPath $backupDir) -and -not (Test-Path -LiteralPath $InstallDir)) {
                Move-Item -LiteralPath $backupDir -Destination $InstallDir
            }

            throw
        }

        Set-Content -LiteralPath (Join-Path $InstallDir '.apb-release') -Value $release -Encoding ASCII -NoNewline
        Write-Host "Instalado en: $InstallDir" -ForegroundColor Green

        if ($backupDir) {
            Write-Host "La instalacion anterior quedo en: $backupDir"
        }
    }

    if (-not (Test-Path -LiteralPath $exePath -PathType Leaf)) {
        throw "No se encontro el ejecutable esperado: $exePath"
    }

    if (-not $NoShortcut) {
        $shortcutPath = New-DesktopShortcut -TargetPath $exePath
        Write-Host "Acceso directo creado en: $shortcutPath"
    }

    if (-not $NoLaunch) {
        Start-Process -FilePath $exePath -WorkingDirectory (Split-Path -Parent $exePath)
        Write-Host 'XylarBlox iniciado. Si Windows muestra el aviso de editor desconocido, revisa que provenga de esta instalacion.' -ForegroundColor Yellow
    }

    Write-Host ''
    Write-Host 'APB termino correctamente.' -ForegroundColor Green
}
catch {
    Write-Host ''
    Write-Host 'APB no pudo terminar:' -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    Write-Host "No desactives el antivirus. Si lo bloquea, dejalo bloqueado y avisa al proyecto en: $issuesUrl"
    exit 1
}
finally {
    if (Test-Path -LiteralPath $tempDir) {
        Remove-Item -LiteralPath $tempDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}
