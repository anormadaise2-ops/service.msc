# RapidGlass one-line installer for Windows PowerShell 5.1 and PowerShell 7+
# Usage: irm https://raw.githubusercontent.com/anormadaise2-ops/service.msc/main/install.ps1 | iex
# Keep this script ASCII-only: Windows PowerShell 5.1 may decode irm text using a legacy code page.
& {
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

function Get-RapidGlassSha256 {
    param([Parameter(Mandatory = $true)][string]$Path)
    $sha = [System.Security.Cryptography.SHA256]::Create()
    $stream = $null
    try {
        $stream = [System.IO.File]::OpenRead($Path)
        $bytes = $sha.ComputeHash($stream)
        return ([BitConverter]::ToString($bytes) -replace '-', '').ToLowerInvariant()
    } finally {
        if ($stream) { $stream.Dispose() }
        $sha.Dispose()
    }
}

$workDir = Join-Path ([System.IO.Path]::GetTempPath()) ('RapidGlass-' + [Guid]::NewGuid().ToString('N'))
$extractDir = Join-Path $workDir 'package'
$archivePath = Join-Path $workDir 'RapidGlass-Windows.zip'

try {
    # Windows PowerShell 5.1 may default to TLS 1.0; GitHub requires TLS 1.2+.
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    } catch { }

    $repo = 'anormadaise2-ops/service.msc'
    $releaseUrl = "https://api.github.com/repos/$repo/releases/latest"
    $release = Invoke-RestMethod -UseBasicParsing -Uri $releaseUrl -Headers @{
        Accept = 'application/vnd.github+json'
        'X-GitHub-Api-Version' = '2022-11-28'
        'User-Agent' = 'RapidGlass-Installer'
    }
    $assets = @($release.assets | Where-Object { $_.name -eq 'RapidGlass-Windows.zip' })
    if ($assets.Count -ne 1) {
        throw 'Latest GitHub release must contain one RapidGlass-Windows.zip asset.'
    }
    $asset = $assets[0]
    $digestMatch = [regex]::Match([string]$asset.digest, '^sha256:([A-Fa-f0-9]{64})$')
    if (-not $digestMatch.Success) {
        throw 'GitHub did not provide a valid SHA-256 digest; installation cancelled.'
    }
    $expectedHash = $digestMatch.Groups[1].Value.ToLowerInvariant()

    New-Item -ItemType Directory -Force -Path $workDir, $extractDir | Out-Null
    Write-Host ("Downloading RapidGlass {0} from GitHub..." -f $release.tag_name) -ForegroundColor Cyan
    Invoke-WebRequest -UseBasicParsing -Uri $asset.browser_download_url -OutFile $archivePath

    $actualHash = Get-RapidGlassSha256 -Path $archivePath
    if ($actualHash -ne $expectedHash) {
        throw "SHA-256 mismatch; package rejected (expected $expectedHash, got $actualHash)."
    }

    Expand-Archive -LiteralPath $archivePath -DestinationPath $extractDir -Force
    $installer = Join-Path $extractDir 'Install-RapidGlass.ps1'
    if (-not (Test-Path -LiteralPath $installer -PathType Leaf)) {
        throw 'Invalid package: Install-RapidGlass.ps1 is missing.'
    }

    Write-Host 'Installing RapidGlass and its RAM Windows service. Accept the UAC prompt.' -ForegroundColor Cyan
    & $installer -DesktopShortcut -InstallRamService
    Write-Host 'RapidGlass installed. The RAM Windows service is configured to start automatically.' -ForegroundColor Green
} catch {
    Write-Host ("RapidGlass installation failed: {0}" -f $_.Exception.Message) -ForegroundColor Red
    throw
} finally {
    Remove-Item -LiteralPath $workDir -Recurse -Force -ErrorAction SilentlyContinue
}
}
