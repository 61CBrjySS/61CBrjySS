#
# ProjectGenius Uninstaller for Windows
# Run as Administrator
#

param(
    [string]$InstallPath = "C:\ProjectGenius",
    [switch]$KeepData = $false,
    [string]$LogPath = "$env:USERPROFILE\ProjectGenius_uninstall.log"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Log {
    param([string]$Message, [string]$Level="INFO")
    $timestamp = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    $line = "$timestamp [$Level] $Message"
    Write-Host $line
    Add-Content -Path $LogPath -Value $line
}

function Assert-Admin {
    $isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $isAdmin) {
        Write-Host "This script requires Administrator privileges." -ForegroundColor Red
        Write-Host "Please relaunch PowerShell as Administrator." -ForegroundColor Red
        exit 1
    }
}

Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "  ProjectGenius Uninstaller" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "This will remove ProjectGenius from:" -ForegroundColor Yellow
Write-Host "  $InstallPath" -ForegroundColor Yellow
Write-Host ""

$confirm = Read-Host "Are you sure you want to continue? (yes/no)"

if ($confirm -ne "yes") {
    Write-Host "Uninstallation cancelled." -ForegroundColor Green
    exit 0
}

Assert-Admin

Log "Starting uninstallation..."

# Stop any running processes
Log "Stopping any running ProjectGenius processes..."
Get-Process | Where-Object {$_.ProcessName -like "*streamlit*" -or $_.ProcessName -like "*python*"} | Stop-Process -Force -ErrorAction SilentlyContinue
Get-Process | Where-Object {$_.ProcessName -like "*node*"} | Stop-Process -Force -ErrorAction SilentlyContinue

# Remove desktop shortcut
$desktopShortcut = Join-Path ([Environment]::GetFolderPath('Desktop')) "ProjectGenius.lnk"
if (Test-Path $desktopShortcut) {
    Log "Removing desktop shortcut..."
    Remove-Item $desktopShortcut -Force
}

# Remove installation directory
if (Test-Path $InstallPath) {
    Log "Removing installation directory: $InstallPath"
    Remove-Item -Path $InstallPath -Recurse -Force
    Log "Directory removed."
} else {
    Log "Installation directory not found: $InstallPath" "WARN"
}

Log "Uninstallation complete!"

Write-Host ""
Write-Host "=====================================" -ForegroundColor Green
Write-Host "  Uninstallation Complete" -ForegroundColor Green
Write-Host "=====================================" -ForegroundColor Green
Write-Host ""
Write-Host "ProjectGenius has been removed from your system." -ForegroundColor Green
Write-Host "Log file: $LogPath" -ForegroundColor Cyan
Write-Host ""
