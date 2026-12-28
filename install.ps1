# Vim- installer (Windows)
# Joke project, but the script is serious enough.

$ErrorActionPreference = "Stop"

$Repo = "Xomagat/Vim-"
$Asset = "vimm.exe" # asset name in GitHub Releases (latest)
$InstallDir = if ($env:INSTALL_DIR) { $env:INSTALL_DIR } else { Join-Path $env:USERPROFILE "vimm" }
$BinName = "vimm.exe"

New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null

$Url = "https://github.com/$Repo/releases/latest/download/$Asset"
$Out = Join-Path $InstallDir $BinName

Write-Host "Downloading Vim- ($Asset) from $Repo..."
Invoke-WebRequest -Uri $Url -OutFile $Out -UseBasicParsing

# Download syntax files (optional, for highlighting)
$SyntaxDir = Join-Path $InstallDir "syntax"
New-Item -ItemType Directory -Force -Path $SyntaxDir | Out-Null
foreach ($f in @("cpp.json", "c.json", "cs.json", "fab.json")) {
    try {
        $SyntaxUrl = "https://raw.githubusercontent.com/$Repo/main/syntax/$f"
        Invoke-WebRequest -Uri $SyntaxUrl -OutFile (Join-Path $SyntaxDir $f) -UseBasicParsing
    } catch {
        # syntax file is optional
    }
}

# Add install dir to user PATH (persistent) if it's not there yet
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
if (-not $userPath) { $userPath = "" }
$pathParts = $userPath.Split(";") | Where-Object { $_ -ne "" }
if ($pathParts -notcontains $InstallDir) {
    $newUserPath = if ($userPath.TrimEnd(";")) { $userPath.TrimEnd(";") + ";" + $InstallDir } else { $InstallDir }
    [Environment]::SetEnvironmentVariable("Path", $newUserPath, "User")

    $sessionParts = $env:Path.Split(";") | Where-Object { $_ -ne "" }
    if ($sessionParts -notcontains $InstallDir) {
        $env:Path = $env:Path.TrimEnd(";") + ";" + $InstallDir
    }

    Write-Host "Added to PATH (User): $InstallDir"
} else {
    Write-Host "PATH already contains: $InstallDir"
}

Write-Host "Done: $Out"
Write-Host "Open a new terminal, then run: vimm"