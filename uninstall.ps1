# ==============================================================================
# Lemon NEX - Uninstaller Script (uninstall.ps1)
# Removes Shell Extension, Registry entries, and Program Files (x86)\Lemon NEX
# ==============================================================================

$ErrorActionPreference = "Continue"

# --- Auto-Elevate to Administrator ---
$currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "[!] Requesting Administrator privileges to uninstall..." -ForegroundColor Yellow
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = "powershell.exe"
    $psi.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$($MyInvocation.MyCommand.Definition)`""
    $psi.Verb = "runas"
    try {
        [System.Diagnostics.Process]::Start($psi) | Out-Null
    } catch {
        Write-Host "[ERROR] Administrator privileges are required to uninstall Lemon NEX." -ForegroundColor Red
        Read-Host "Press ENTER to close"
    }
    exit
}

Clear-Host
Write-Host "============================================================" -ForegroundColor Red
Write-Host "             LEMON NEX - COMPATIBILITY UNINSTALLER          " -ForegroundColor Red
Write-Host "============================================================" -ForegroundColor Red
Write-Host ""

$clsid = "{7B4E2A91-5C3D-4F8A-9E12-6A4B8C9D0E1F}"

# --- 1. Detect Install Path ---
$baseProgFiles = ${env:ProgramFiles(x86)}
if ([string]::IsNullOrEmpty($baseProgFiles) -or -not (Test-Path $baseProgFiles)) {
    $baseProgFiles = $env:ProgramFiles
}
$installRoot = Join-Path $baseProgFiles "Lemon NEX"

if (Test-Path "HKLM:\SOFTWARE\LemonNEX") {
    $regDir = (Get-ItemProperty -Path "HKLM:\SOFTWARE\LemonNEX" -Name "InstallDir" -ErrorAction SilentlyContinue).InstallDir
    if (-not [string]::IsNullOrEmpty($regDir)) {
        $installRoot = $regDir
    }
}

$shellExtDll = Join-Path (Join-Path $installRoot "Bin") "LemonNEX.ShellExt.dll"

# --- 2. Unregister COM Shell Extension ---
Write-Host "[1/4] Unregistering COM and Lemon NEX Properties tab..." -ForegroundColor Yellow

function Find-RegAsm {
    param([string]$RootDir)
    if (-not (Test-Path $RootDir)) { return $null }
    $dirs = Get-ChildItem -Path $RootDir | Where-Object { $_.PSIsContainer -and $_.Name -match "^v[0-9]" } | Sort-Object Name -Descending
    foreach ($d in $dirs) {
        $candidate = Join-Path $d.FullName "RegAsm.exe"
        if (Test-Path $candidate) { return $candidate }
    }
    return $null
}

$regAsm64 = Find-RegAsm -RootDir (Join-Path $env:SystemRoot "Microsoft.NET\Framework64")
$regAsm32 = Find-RegAsm -RootDir (Join-Path $env:SystemRoot "Microsoft.NET\Framework")

if (Test-Path $shellExtDll) {
    if ($regAsm64) { Start-Process -FilePath $regAsm64 -ArgumentList "`"$shellExtDll`" /unregister /silent" -NoNewWindow -Wait | Out-Null }
    if ($regAsm32) { Start-Process -FilePath $regAsm32 -ArgumentList "`"$shellExtDll`" /unregister /silent" -NoNewWindow -Wait | Out-Null }
}

# --- 3. Clean Registry Entries ---
Write-Host "[2/4] Removing Lemon NEX Registry entries..." -ForegroundColor Yellow

$keysToRemove = @(
    "HKLM:\SOFTWARE\Classes\exefile\shellex\PropertySheetHandlers\LemonNEX",
    "HKLM:\SOFTWARE\Classes\CLSID\$clsid",
    "HKLM:\SOFTWARE\Classes\WOW6432Node\CLSID\$clsid",
    "HKLM:\SOFTWARE\Classes\LemonNEX.LemonNexPropSheet",
    "HKLM:\SOFTWARE\LemonNEX",
    "HKCU:\Software\LemonNEX"
)

foreach ($k in $keysToRemove) {
    if (Test-Path $k) {
        Remove-Item -Path $k -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host "      - Removed: $k" -ForegroundColor DarkGray
    }
}

$approvedKey = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Shell Extensions\Approved"
if (Test-Path $approvedKey) {
    Remove-ItemProperty -Path $approvedKey -Name $clsid -ErrorAction SilentlyContinue
}

# --- 4. Restart Explorer to Unlock DLL & Remove Install Folder ---
Write-Host "[3/4] Unlocking DLL from File Explorer and removing Lemon NEX folder..." -ForegroundColor Yellow

$explorerWasRunning = $false
if (Get-Process -Name "explorer" -ErrorAction SilentlyContinue) {
    $explorerWasRunning = $true
    Stop-Process -Name "explorer" -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 2
}

if (Test-Path $installRoot) {
    Remove-Item -Path $installRoot -Recurse -Force -ErrorAction SilentlyContinue
    if (Test-Path $installRoot) {
        Start-Sleep -Seconds 1
        cmd.exe /c "rd /s /q `"$installRoot`"" 2>$null
    }
}

Write-Host "[4/4] Restarting File Explorer..." -ForegroundColor Yellow
if ($explorerWasRunning -and -not (Get-Process -Name "explorer" -ErrorAction SilentlyContinue)) {
    Start-Process "explorer.exe"
}

Write-Host ""
Write-Host "============================================================" -ForegroundColor Green
Write-Host "  LEMON NEX UNINSTALLATION COMPLETE!" -ForegroundColor Green
Write-Host "============================================================" -ForegroundColor Green
Write-Host "  Folder '$installRoot' has been deleted."
Write-Host "  The 'Lemon NEX' tab has been removed from .exe Properties."
Write-Host ""
Read-Host "Press ENTER to close this window"