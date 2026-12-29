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
foreach ($f in @("bash.json", "bat.json", "c.json", "cc.json", "conf.json", "cpp.json", "cs.json", "css.json", "dart.json", "dockerfile.json", "env.json", "fab.json", "go.json", "h.json", "hpp.json", "hs.json", "html.json", "hxx.json", "ini.json", "java.json", "js.json", "json.json", "jsx.json", "kt.json", "less.json", "lua.json", "md.json", "php.json", "ps1.json", "py.json", "rb.json", "rs.json", "sass.json", "scala.json", "scss.json", "sh.json", "sql.json", "swift.json", "toml.json", "ts.json", "tsx.json", "vue.json", "xml.json", "yaml.json", "yml.json", "zig.json", "zsh.json")) {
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