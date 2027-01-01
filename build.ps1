<#
.SYNOPSIS Fast Note Sync Service Windows build script.
.DESCRIPTION
    This project is a Go service that embeds the frontend and docs directories
    at compile time (//go:embed), so it must be built into a binary before
    running. This script compiles it and optionally launches the built service.
.PARAMETER Run
    Start the service after a successful build.
.PARAMETER Config
    Path to an optional config file passed to the service (-c flag).
#>
param(
    [switch]$Run,
    [string]$Config = ""
)

$ErrorActionPreference = "Stop"
Set-Location -Path $PSScriptRoot

Write-Host "==> Checking Go toolchain..." -ForegroundColor Cyan
$goCmd = Get-Command go -ErrorAction SilentlyContinue
if (-not $goCmd) {
    # Go is not in PATH; check common install locations as a fallback.
    foreach ($candidate in @("C:\Program Files\Go\bin", "$env:LOCALAPPDATA\Programs\Go\bin", "$env:USERPROFILE\go\bin")) {
        if (Test-Path (Join-Path $candidate "go.exe")) {
            $env:PATH = "$candidate;$env:PATH"
            $goCmd = Get-Command go
            break
        }
    }
}
if (-not $goCmd) {
    throw "Go is not installed or not in PATH. Install Go 1.27+ from https://go.dev/dl/ and re-run."
}

$binary = Join-Path $PSScriptRoot "fast-note-sync-service.exe"

Write-Host "==> Building fast-note-sync-service.exe ..." -ForegroundColor Cyan
if (-not (Test-Path (Join-Path $PSScriptRoot "frontend")) -or -not (Test-Path (Join-Path $PSScriptRoot "docs"))) {
    throw "Required embed directories 'frontend' and/or 'docs' not found in project root. The build would fail."
}

go build -trimpath -o $binary .
if ($LASTEXITCODE -ne 0) {
    throw "Build failed."
}
Write-Host "==> Build succeeded: $binary" -ForegroundColor Green

if ($Run) {
    $argList = @("run")
    if ($Config) {
        $argList += @("-c", $Config)
    }
    Write-Host "==> Starting service... (Ctrl+C to stop)" -ForegroundColor Yellow
    & $binary @argList
    $LASTEXITCODE
} else {
    Write-Host "==> Done. Run manually with: .\fast-note-sync-service.exe run [-c <config>] [-p <port>] [-d <dir>]" -ForegroundColor Green
}