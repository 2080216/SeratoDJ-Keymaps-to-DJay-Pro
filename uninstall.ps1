<#
.SYNOPSIS
    Removes SeratoDJ Keymaps to DJay Pro (script and shortcuts). AutoHotkey itself is left installed.
.EXAMPLE
    irm https://raw.githubusercontent.com/2080216/SeratoDJ-Keymaps-to-DJay-Pro/main/uninstall.ps1 | iex
#>
$InstallDir = Join-Path $env:LOCALAPPDATA 'SeratoDJ-Keymaps-to-DJay-Pro'
$LinkName   = 'djay Pro (Serato keys).lnk'

# Stop the running script, if any
Get-CimInstance Win32_Process -Filter "Name LIKE 'AutoHotkey%'" |
    Where-Object { $_.CommandLine -like '*SeratoDJ-Keymaps.ahk*' } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -ErrorAction SilentlyContinue }

foreach ($dir in [Environment]::GetFolderPath('Programs'), [Environment]::GetFolderPath('Desktop')) {
    $p = Join-Path $dir $LinkName
    if (Test-Path $p) { Remove-Item $p; Write-Host "Removed $p" }
}
if (Test-Path $InstallDir) { Remove-Item $InstallDir -Recurse; Write-Host "Removed $InstallDir" }

Write-Host 'SeratoDJ Keymaps to DJay Pro removed. (AutoHotkey was left installed; remove it in Settings > Apps if you no longer need it.)' -ForegroundColor Green
