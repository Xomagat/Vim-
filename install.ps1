# Vim- installer (Windows)
# Joke project, but the script is serious enough.

$ErrorActionPreference = "Stop"

$Repo = "Xomagat/Vim-"
$Asset = "vimm.exe" # asset name in GitHub Releases (latest)
$InstallDir = if ($env:INSTALL_DIR) { $env:INSTALL_DIR } else { Join-Path $env:USERPROFILE ".local\bin" }
$BinName = "vimm.exe"

New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null

$Url = "https://github.com/$Repo/releases/latest/download/$Asset"
$Out = Join-Path $InstallDir $BinName

Write-Host "Downloading Vim- ($Asset) from $Repo..."
Invoke-WebRequest -Uri $Url -OutFile $Out -UseBasicParsing

Write-Host "Done: $Out"
Write-Host "If 'vimm' is not found, add this folder to PATH: $InstallDir"