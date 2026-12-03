#!/usr/bin/env pwsh
$ErrorActionPreference = 'Stop'

Write-Host "Running cargo build..."
Push-Location app/rust
try {
    cargo build
    if ($LASTEXITCODE -ne 0) { throw "cargo build failed" }
} finally {
    Pop-Location
}

Push-Location app
try {
    Write-Host "Running flutter analyze..."
    flutter analyze --no-pub
    if ($LASTEXITCODE -ne 0) { throw "flutter analyze failed" }

    Write-Host "Running flutter test..."
    $testOutput = flutter test --no-pub
    $testOutput | Out-Host

    $skipCount = 0
    foreach ($line in $testOutput) {
        if ($line -match "~(\d+):\s+\d+\s+skipped tests") {
            $skipCount = [int]$matches[1]
            break
        }
        if ($line -match "~(\d+)\s+skipped") {
             $skipCount = [int]$matches[1]
             break
        }
    }
    if ($LASTEXITCODE -ne 0) { throw "flutter test failed" }
} finally {
    Pop-Location
}

Write-Host "Running cargo test..."
Push-Location app/rust
try {
    cargo test
    if ($LASTEXITCODE -ne 0) { throw "cargo test failed" }
} finally {
    Pop-Location
}

Write-Host "--------------------------------"
Write-Host "VERIFICATION RESULTS:"
Write-Host "flutter analyze : PASS"
Write-Host "flutter test    : PASS"
Write-Host "cargo test      : PASS"
Write-Host "Skipped tests   : $skipCount"
if ($skipCount -gt 0) {
    Write-Host "WARNING: There are skipped tests!" -ForegroundColor Yellow
}
Write-Host "--------------------------------"
