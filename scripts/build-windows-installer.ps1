<#
.SYNOPSIS
    Builds MouseRoaming release binary and packages the Windows Inno Setup installer (.exe),
    Portable ZIP archive (.zip), and SHA256SUMS.txt into dist/.

.EXAMPLE
    .\scripts\build-windows-installer.ps1

.EXAMPLE
    .\scripts\build-windows-installer.ps1 -Version 0.3.0 -SkipCargoBuild
#>
[CmdletBinding()]
param(
    [string]$Version = "",
    [switch]$SkipCargoBuild,
    [switch]$SkipInstaller,
    [switch]$SkipPortable,
    [string]$InnoSetupCompiler = ""
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Resolve-WorkspaceVersion {
    param([string]$CargoTomlPath)
    $content = Get-Content -Raw -Encoding UTF8 $CargoTomlPath
    if ($content -match '(?ms)\[workspace\.package\].*?^\s*version\s*=\s*"([^"]+)"') {
        return $Matches[1]
    }
    throw "Could not determine [workspace.package] version from $CargoTomlPath"
}

function Find-Iscc {
    param([string]$ExplicitPath)
    if ($ExplicitPath) {
        if (Test-Path $ExplicitPath) { return (Resolve-Path $ExplicitPath).Path }
        throw "Specified ISCC.exe not found: $ExplicitPath"
    }

    $cmd = Get-Command "ISCC.exe" -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }

    $candidates = @(
        "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe",
        "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe",
        "$env:ProgramFiles\Inno Setup 6\ISCC.exe"
    )
    foreach ($candidate in $candidates) {
        if ($candidate -and (Test-Path $candidate)) {
            return $candidate
        }
    }

    throw "Inno Setup 6 (ISCC.exe) was not found. Install it via: winget install --id JRSoftware.InnoSetup -e"
}

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$cargoToml = Join-Path $repoRoot "Cargo.toml"

if (-not $Version) {
    $Version = Resolve-WorkspaceVersion -CargoTomlPath $cargoToml
}
$Version = $Version.TrimStart("v")

# Normalize Inno Setup numeric VersionInfoVersion (strips pre-release suffix like -beta.1)
$numericVersion = ($Version -split "-")[0]

Write-Host "=== MouseRoaming Windows Packaging ===" -ForegroundColor Cyan
Write-Host "Repository : $repoRoot"
Write-Host "Version    : $Version"

# 1. Build Release Binary
if (-not $SkipCargoBuild) {
    Write-Host "`n[1/4] Building Rust release binary..." -ForegroundColor Yellow
    Push-Location $repoRoot
    try {
        & cargo build --release --bin mouseroaming
        if ($LASTEXITCODE -ne 0) {
            throw "cargo build --release failed with exit code $LASTEXITCODE"
        }
    }
    finally {
        Pop-Location
    }
} else {
    Write-Host "`n[1/4] Skipping cargo build (-SkipCargoBuild)." -ForegroundColor DarkGray
}

$exePath = Join-Path $repoRoot "target\release\mouseroaming.exe"
if (-not (Test-Path $exePath)) {
    throw "Release binary not found at $exePath"
}

$verInfo = (Get-Item $exePath).VersionInfo
Write-Host ("Binary     : {0} ({1:N2} MB)" -f $exePath, ((Get-Item $exePath).Length / 1MB))
Write-Host ("PE Info    : Product='{0}', FileVersion='{1}'" -f $verInfo.ProductName, $verInfo.FileVersion)

$distDir = Join-Path $repoRoot "dist"
New-Item -ItemType Directory -Force -Path $distDir | Out-Null

$artifacts = New-Object System.Collections.Generic.List[string]

# 2. Build Portable ZIP
if (-not $SkipPortable) {
    Write-Host "`n[2/4] Creating Portable ZIP archive..." -ForegroundColor Yellow
    $portableName = "MouseRoaming-$Version-windows-x64-portable"
    $stageRoot = Join-Path $distDir "_portable_stage"
    $stageDir = Join-Path $stageRoot $portableName
    $zipPath = Join-Path $distDir "$portableName.zip"

    if (Test-Path $stageRoot) { Remove-Item -Recurse -Force $stageRoot }
    if (Test-Path $zipPath) { Remove-Item -Force $zipPath }

    New-Item -ItemType Directory -Force -Path $stageDir | Out-Null

    $docs = @("LICENSE", "README.md", "README.zh-CN.md", "README.en.md", "CHANGELOG.md")
    Copy-Item $exePath -Destination (Join-Path $stageDir "mouseroaming.exe")
    foreach ($doc in $docs) {
        $docPath = Join-Path $repoRoot $doc
        if (Test-Path $docPath) {
            Copy-Item $docPath -Destination (Join-Path $stageDir $doc)
        }
    }

    Compress-Archive -Path $stageDir -DestinationPath $zipPath -CompressionLevel Optimal
    Remove-Item -Recurse -Force $stageRoot

    $artifacts.Add($zipPath)
    Write-Host ("Portable   : {0} ({1:N2} MB)" -f $zipPath, ((Get-Item $zipPath).Length / 1MB)) -ForegroundColor Green
} else {
    Write-Host "`n[2/4] Skipping Portable ZIP (-SkipPortable)." -ForegroundColor DarkGray
}

# 3. Build Inno Setup Installer (.exe)
if (-not $SkipInstaller) {
    Write-Host "`n[3/4] Compiling Inno Setup installer (.exe)..." -ForegroundColor Yellow
    $iscc = Find-Iscc -ExplicitPath $InnoSetupCompiler
    $issPath = Join-Path $repoRoot "installer\windows\mouseroaming.iss"
    Write-Host "ISCC.exe   : $iscc"

    & $iscc `
        "/DMyAppVersion=$numericVersion" `
        "/DMyAppDisplayVersion=$Version" `
        "/DRepoRoot=$repoRoot" `
        "/DMyAppExePath=$exePath" `
        $issPath

    if ($LASTEXITCODE -ne 0) {
        throw "ISCC.exe failed with exit code $LASTEXITCODE"
    }

    $setupPath = Join-Path $distDir "MouseRoaming-Setup-$Version-x64.exe"
    if (-not (Test-Path $setupPath)) {
        # Fallback if numericVersion differed from Version
        $fallbackSetup = Join-Path $distDir "MouseRoaming-Setup-$numericVersion-x64.exe"
        if (Test-Path $fallbackSetup) {
            $setupPath = $fallbackSetup
        } else {
            throw "Expected installer not found at $setupPath"
        }
    }

    $artifacts.Add($setupPath)
    Write-Host ("Installer  : {0} ({1:N2} MB)" -f $setupPath, ((Get-Item $setupPath).Length / 1MB)) -ForegroundColor Green
} else {
    Write-Host "`n[3/4] Skipping Inno Setup installer (-SkipInstaller)." -ForegroundColor DarkGray
}

# 4. Generate SHA256SUMS.txt
Write-Host "`n[4/4] Generating SHA-256 checksums..." -ForegroundColor Yellow
$checksumPath = Join-Path $distDir "SHA256SUMS.txt"
$lines = New-Object System.Collections.Generic.List[string]
foreach ($artifact in $artifacts) {
    $hash = (Get-FileHash -Algorithm SHA256 -Path $artifact).Hash.ToLowerInvariant()
    $name = Split-Path $artifact -Leaf
    $lines.Add("$hash  $name")
}
[System.IO.File]::WriteAllLines($checksumPath, $lines, [System.Text.UTF8Encoding]::new($false))

Write-Host "`n=== Build Complete ===" -ForegroundColor Green
foreach ($line in $lines) {
    Write-Host "  $line"
}
Write-Host "Checksums  : $checksumPath"
