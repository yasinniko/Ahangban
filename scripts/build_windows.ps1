#!/usr/bin/env pwsh
<#
.SYNOPSIS
  MuseSync Windows release build (Rust + Flutter, obfuscated).

.DESCRIPTION
  1. Compiles the flutter_rust_bridge crate in release mode (LTO / stripped).
  2. Builds an obfuscated Flutter Windows release with split debug info.
  3. Stages artifacts under dist/windows/.

.EXAMPLE
  .\scripts\build_windows.ps1
  .\scripts\build_windows.ps1 -SkipRust -SkipIcons
#>
[CmdletBinding()]
param(
  [switch]$SkipRust,
  [switch]$SkipIcons,
  [switch]$SkipPubGet,
  [string]$BuildName = '1.0.0',
  [string]$BuildNumber = '1'
)

$ErrorActionPreference = 'Stop'
$RepoRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
$AppDir = Join-Path $RepoRoot 'app'
$RustDir = Join-Path $AppDir 'rust'
$DistDir = Join-Path $RepoRoot 'dist\windows'
$SymbolsDir = Join-Path $DistDir 'symbols'

function Assert-Command([string]$Name) {
  if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
    throw "Required command not found on PATH: $Name"
  }
}

Write-Host '==> MuseSync Windows release build' -ForegroundColor Cyan
Assert-Command flutter
Assert-Command cargo
Assert-Command rustc

Push-Location $AppDir
try {
  if (-not $SkipPubGet) {
    Write-Host '==> flutter pub get' -ForegroundColor Cyan
    flutter pub get
    if ($LASTEXITCODE -ne 0) { throw 'flutter pub get failed' }
  }

  if (-not $SkipIcons) {
    Write-Host '==> Generating launcher icons / splash' -ForegroundColor Cyan
    dart run flutter_launcher_icons
    if ($LASTEXITCODE -ne 0) { throw 'flutter_launcher_icons failed' }
    dart run flutter_native_splash:create
    if ($LASTEXITCODE -ne 0) { throw 'flutter_native_splash failed' }
  }

  if (-not $SkipRust) {
    Write-Host '==> Cargo release build (LTO + strip)' -ForegroundColor Cyan
    Push-Location $RustDir
    try {
      $env:CARGO_TERM_COLOR = 'always'
      cargo build --release --locked
      if ($LASTEXITCODE -ne 0) { throw 'cargo build --release failed' }
    } finally {
      Pop-Location
    }
  }

  New-Item -ItemType Directory -Force -Path $DistDir, $SymbolsDir | Out-Null

  Write-Host '==> Flutter Windows release (obfuscated)' -ForegroundColor Cyan
  flutter build windows `
    --release `
    --obfuscate `
    --split-debug-info="$SymbolsDir" `
    --build-name="$BuildName" `
    --build-number="$BuildNumber"
  if ($LASTEXITCODE -ne 0) { throw 'flutter build windows failed' }

  $bundle = Join-Path $AppDir 'build\windows\x64\runner\Release'
  if (-not (Test-Path $bundle)) {
    # Fallback for alternate Flutter layout.
    $bundle = Get-ChildItem -Path (Join-Path $AppDir 'build\windows') -Recurse -Filter 'musesync.exe' |
      Select-Object -First 1 -ExpandProperty DirectoryName
  }
  if (-not $bundle -or -not (Test-Path $bundle)) {
    throw 'Could not locate Windows Release bundle (musesync.exe).'
  }

  $stage = Join-Path $DistDir 'MuseSync'
  if (Test-Path $stage) { Remove-Item -Recurse -Force $stage }
  Copy-Item -Recurse $bundle $stage

  Write-Host ''
  Write-Host 'Release ready:' -ForegroundColor Green
  Write-Host "  Bundle : $stage"
  Write-Host "  Symbols: $SymbolsDir"
  Write-Host "  Run    : $(Join-Path $stage 'musesync.exe')"
} finally {
  Pop-Location
}
