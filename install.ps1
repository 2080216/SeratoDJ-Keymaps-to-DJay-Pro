<#
.SYNOPSIS
    Installs SeratoDJ Keymaps to DJay Pro: Serato DJ Pro keyboard shortcuts in djay Pro for Windows.
.DESCRIPTION
    - Installs AutoHotkey v2 for the current user (via winget) if it is missing.
    - Copies SeratoDJ-Keymaps.ahk to %LOCALAPPDATA%\SeratoDJ-Keymaps-to-DJay-Pro.
    - Creates a "djay Pro (Serato keys)" shortcut in the Start menu (and on the Desktop unless -NoDesktopShortcut).
    No administrator rights needed.
.EXAMPLE
    irm https://raw.githubusercontent.com/2080216/SeratoDJ-Keymaps-to-DJay-Pro/main/install.ps1 | iex
.EXAMPLE
    .\install.ps1 -NoDesktopShortcut
#>
param([switch]$NoDesktopShortcut)
$ErrorActionPreference = 'Stop'

$Repo       = '2080216/SeratoDJ-Keymaps-to-DJay-Pro'
$ScriptName = 'SeratoDJ-Keymaps.ahk'
$InstallDir = Join-Path $env:LOCALAPPDATA 'SeratoDJ-Keymaps-to-DJay-Pro'
$LinkName   = 'djay Pro (Serato keys).lnk'

Write-Host "`nSeratoDJ Keymaps to DJay Pro - installer`n" -ForegroundColor Cyan

# 1) djay Pro present?
$djay = Get-AppxPackage -Name '59BEBC1A.djay' -ErrorAction SilentlyContinue
if (-not $djay) {
    Write-Warning 'djay Pro (Microsoft Store version) was not found. Install it first; the shortcut launches it.'
}

# 2) AutoHotkey v2
function Find-AutoHotkey {
    $candidates = @(
        "$env:LOCALAPPDATA\Programs\AutoHotkey\v2\AutoHotkey64.exe",
        "$env:ProgramFiles\AutoHotkey\v2\AutoHotkey64.exe",
        "$env:ProgramFiles\AutoHotkey\AutoHotkey64.exe"
    )
    $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
}
$ahk = Find-AutoHotkey
if (-not $ahk) {
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        throw 'AutoHotkey v2 is missing and winget is not available. Install AutoHotkey v2 from https://www.autohotkey.com and run this again.'
    }
    Write-Host 'Installing AutoHotkey v2 (winget, current user)...'
    winget install --id AutoHotkey.AutoHotkey -e --source winget --scope user --silent `
        --accept-package-agreements --accept-source-agreements | Out-Null
    $ahk = Find-AutoHotkey
    if (-not $ahk) { throw 'AutoHotkey v2 install did not complete. Install it from https://www.autohotkey.com and run this again.' }
}
Write-Host "AutoHotkey: $ahk"

# 3) Copy the script (from this folder if present, otherwise from GitHub)
New-Item -ItemType Directory -Force $InstallDir | Out-Null
$dest  = Join-Path $InstallDir $ScriptName
$local = if ($PSScriptRoot) { Join-Path $PSScriptRoot $ScriptName }
if ($local -and (Test-Path $local)) {
    Copy-Item $local $dest -Force
} else {
    Invoke-WebRequest -UseBasicParsing "https://raw.githubusercontent.com/$Repo/main/$ScriptName" -OutFile $dest
}
Write-Host "Script:     $dest"

# 4) Shortcuts
$icon = if ($djay) { Join-Path $djay.InstallLocation 'djayApp.exe' } else { $ahk }
$shell = New-Object -ComObject WScript.Shell
$dirs = @([Environment]::GetFolderPath('Programs'))
if (-not $NoDesktopShortcut) { $dirs += [Environment]::GetFolderPath('Desktop') }
foreach ($dir in $dirs) {
    $lnk = $shell.CreateShortcut((Join-Path $dir $LinkName))
    $lnk.TargetPath       = $ahk
    $lnk.Arguments        = "`"$dest`""
    $lnk.WorkingDirectory = $InstallDir
    $lnk.IconLocation     = "$icon,0"
    $lnk.Description      = 'Opens djay Pro with Serato DJ keyboard shortcuts'
    $lnk.Save()
    Write-Host "Shortcut:   $(Join-Path $dir $LinkName)"
}

Write-Host "`nDone. Open djay with the 'djay Pro (Serato keys)' shortcut." -ForegroundColor Green
Write-Host 'Tip: right-click it in the Start menu > Pin to taskbar, and unpin the plain djay icon.'
