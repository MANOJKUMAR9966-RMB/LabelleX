$ErrorActionPreference = "Stop"

Write-Host ""
Write-Host "==============================================" -ForegroundColor Cyan
Write-Host " METRIFY - PADDLEOCR WEB BUNDLE PREPARATION" -ForegroundColor Cyan
Write-Host "==============================================" -ForegroundColor Cyan
Write-Host ""

# ------------------------------------------------------------
# Verify Node.js and npm
# ------------------------------------------------------------

try {
    $nodeVersion = node --version
    $npmVersion = npm --version
}
catch {
    Write-Host ""
    Write-Host "Node.js and npm are required for the Web OCR bundle." -ForegroundColor Red
    Write-Host "Install Node.js, then run this script again." -ForegroundColor Yellow
    exit 1
}

Write-Host "Node.js : $nodeVersion" -ForegroundColor Green
Write-Host "npm     : $npmVersion" -ForegroundColor Green
Write-Host ""

# ------------------------------------------------------------
# Project paths
# ------------------------------------------------------------

$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$webDirectory = Join-Path $projectRoot "web"
$outputBundle = Join-Path $webDirectory "paddleocr_bundle.js"

if (-not (Test-Path $webDirectory)) {
    New-Item -ItemType Directory -Path $webDirectory -Force | Out-Null
}

# ------------------------------------------------------------
# Temporary working directory
# ------------------------------------------------------------

$tempDirectory = Join-Path `
    ([System.IO.Path]::GetTempPath()) `
    ("metrify_paddleocr_" + [Guid]::NewGuid().ToString("N"))

New-Item -ItemType Directory -Path $tempDirectory -Force | Out-Null

try {
    Write-Host "Preparing temporary OCR build directory..." -ForegroundColor Cyan

    # --------------------------------------------------------
    # package.json
    # --------------------------------------------------------

    $packageJson = @'
{
  "name": "metrify-paddleocr-web-bundle",
  "private": true,
  "type": "module",
  "dependencies": {
    "@paddleocr/paddleocr-js": "0.3.2"
  }
}
'@

    Set-Content `
        -Path (Join-Path $tempDirectory "package.json") `
        -Value $packageJson `
        -Encoding UTF8

    # --------------------------------------------------------
    # Entry point that exposes PaddleOCR globally
    # --------------------------------------------------------

    $entryJavascript = @'
import { PaddleOCR } from '@paddleocr/paddleocr-js';

window.PaddleOCR = PaddleOCR;
'@

    Set-Content `
        -Path (Join-Path $tempDirectory "entry.js") `
        -Value $entryJavascript `
        -Encoding UTF8

    # --------------------------------------------------------
    # Install PaddleOCR JavaScript package
    # --------------------------------------------------------

    Write-Host ""
    Write-Host "Installing @paddleocr/paddleocr-js@0.3.2..." -ForegroundColor Cyan

    Push-Location $tempDirectory

    try {
        npm install --silent
    }
    finally {
        Pop-Location
    }

    # --------------------------------------------------------
    # Bundle with esbuild
    # --------------------------------------------------------

    Write-Host ""
    Write-Host "Bundling PaddleOCR for Flutter Web..." -ForegroundColor Cyan

    $entryFile = Join-Path $tempDirectory "entry.js"

    npx --yes esbuild $entryFile `
        --bundle `
        --format=iife `
        --target=es2020 `
        --loader:.mjs=js `
        --define:process.env.NODE_ENV='"production"' `
        --external:fs `
        --external:path `
        --external:crypto `
        --external:node:fs `
        --external:node:path `
        --external:node:crypto `
        --outfile=$outputBundle

    # --------------------------------------------------------
    # Verify generated bundle
    # --------------------------------------------------------

    if (-not (Test-Path $outputBundle)) {
        throw "The PaddleOCR bundle was not generated."
    }

    $bundleInfo = Get-Item $outputBundle
    $bundleSizeMb = [Math]::Round(
        $bundleInfo.Length / 1MB,
        2
    )

    Write-Host ""
    Write-Host "==============================================" -ForegroundColor Green
    Write-Host " WEB OCR BUNDLE CREATED SUCCESSFULLY" -ForegroundColor Green
    Write-Host "==============================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "File:" -ForegroundColor Cyan
    Write-Host $outputBundle -ForegroundColor White
    Write-Host ""
    Write-Host "Size: $bundleSizeMb MB" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Step 8 completed." -ForegroundColor Green
}
catch {
    Write-Host ""
    Write-Host "==============================================" -ForegroundColor Red
    Write-Host " WEB OCR BUNDLE CREATION FAILED" -ForegroundColor Red
    Write-Host "==============================================" -ForegroundColor Red
    Write-Host ""
    Write-Host $_.Exception.Message -ForegroundColor Yellow
    Write-Host ""
    exit 1
}
finally {
    if (Test-Path $tempDirectory) {
        Remove-Item `
            -Path $tempDirectory `
            -Recurse `
            -Force `
            -ErrorAction SilentlyContinue
    }
}