# PowerShell to Bash Conversion - ProjectGenius Installer

## Side-by-Side Comparison

This document shows how the Windows PowerShell installer was converted to a Linux Bash equivalent.

---

## 1. Script Header & Parameters

### PowerShell (Windows)
```powershell
param(
    [string]$InstallPath = "C:\ProjectGenius",
    [switch]$Force = $false,
    [string]$LogPath = "$env:USERPROFILE\ProjectGenius_install.log"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
```

### Bash (Linux)
```bash
#!/bin/bash
set -euo pipefail

INSTALL_PATH="${INSTALL_PATH:-/opt/ProjectGenius}"
FORCE="${FORCE:-false}"
LOG_PATH="${LOG_PATH:-$HOME/ProjectGenius_install.log}"
```

**Key Changes:**
- Parameters become environment variables with defaults
- `Set-StrictMode` → `set -euo pipefail` (strict error handling)
- Windows path `C:\` → Linux path `/opt/`

---

## 2. Logging Function

### PowerShell (Windows)
```powershell
function Log {
    param([string]$Message, [string]$Level="INFO")
    $timestamp = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    $line = "$timestamp [$Level] $Message"
    Write-Host $line
    Add-Content -Path $LogPath -Value $line
}
```

### Bash (Linux)
```bash
log() {
    local message="$1"
    local level="${2:-INFO}"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    local line="$timestamp [$level] $message"
    echo "$line"
    echo "$line" >> "$LOG_PATH"
}
```

**Key Changes:**
- `function Name {}` → `name() {}`
- `param()` → positional parameters `$1`, `$2`
- `Get-Date` → `date`
- `Write-Host` → `echo`
- `Add-Content` → `>>` append operator

---

## 3. Admin/Root Check

### PowerShell (Windows)
```powershell
function Assert-Admin {
    $isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $isAdmin) { 
        Fatal "Le script requiert des privilèges d'administrateur." 
    }
}
```

### Bash (Linux)
```bash
assert_root() {
    if [[ $EUID -ne 0 ]]; then
        fatal "This script requires root privileges. Run with sudo."
    fi
}
```

**Key Changes:**
- Windows .NET security classes → Linux `$EUID` (Effective User ID)
- `$EUID -ne 0` checks if not root (UID 0)
- Much simpler in Linux!

---

## 4. System Information

### PowerShell (Windows)
```powershell
$totalRamGB = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB, 2)
$freeDiskGB = [math]::Round((Get-PSDrive C).Free / 1GB, 2)
$os = (Get-CimInstance -ClassName Win32_OperatingSystem).Caption
```

### Bash (Linux)
```bash
total_ram_gb=$(free -g | awk '/^Mem:/{print $2}')
free_disk_gb=$(df -BG / | awk 'NR==2 {print $4}' | sed 's/G//')
. /etc/os-release  # Sources NAME and VERSION variables
```

**Key Changes:**
- WMI/CIM queries → Linux utilities (`free`, `df`)
- `Get-CimInstance` → `free` for RAM, `df` for disk
- OS info from `/etc/os-release` instead of WMI

---

## 5. Package Management

### PowerShell (Windows) - Chocolatey
```powershell
function Ensure-Chocolatey {
    if (Get-Command choco -ErrorAction SilentlyContinue) {
        Log "Chocolatey déjà installé."
    } else {
        Set-ExecutionPolicy Bypass -Scope Process -Force
        Invoke-Expression ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
    }
}

choco install git python nodejs-lts vscode docker-desktop -y
```

### Bash (Linux) - DNF/YUM
```bash
install_system_dependencies() {
    dnf update -y
    
    local packages=(
        "git"
        "python3"
        "python3-pip"
        "nodejs"
        "npm"
    )
    
    for pkg in "${packages[@]}"; do
        dnf install -y "$pkg"
    done
}
```

**Key Changes:**
- `choco` → `dnf` (or `yum`, `apt` depending on distro)
- Chocolatey needs installation → DNF is built-in
- Package names differ: `python` → `python3`, `nodejs-lts` → `nodejs`

---

## 6. Python Virtual Environment

### PowerShell (Windows)
```powershell
$venv = Join-Path $Root "venv"
$pythonExe = (Get-Command python).Source
& $pythonExe -m venv $venv

$pip = Join-Path $venv "Scripts\pip.exe"
& $pip install pygame streamlit openai
```

### Bash (Linux)
```bash
venv_path="$root/venv"
python3 -m venv "$venv_path"

pip="$venv_path/bin/pip"
"$pip" install pygame streamlit openai
```

**Key Changes:**
- `Join-Path` → string concatenation with `/`
- `Scripts\` (Windows) → `bin/` (Linux)
- `.exe` extension not needed on Linux
- `python` → `python3` on most Linux systems

---

## 7. React Frontend Setup

### PowerShell (Windows)
```powershell
function Ensure-ReactFrontend {
    param([string]$FrontendPath)
    npx create-react-app "$FrontendPath" --template cra-template
    Push-Location $FrontendPath
    npm install
    Pop-Location
}
```

### Bash (Linux)
```bash
setup_react_frontend() {
    local frontend_path="$1"
    npx create-react-app "$frontend_path" --template cra-template
    cd "$frontend_path"
    npm install
    cd - > /dev/null
}
```

**Key Changes:**
- `Push-Location` / `Pop-Location` → `cd` / `cd -`
- `param()` → positional parameters
- Same npm commands work on both platforms!

---

## 8. File Creation (Here-Strings)

### PowerShell (Windows)
```powershell
$mainApp = @"
import streamlit as st
st.title('ProjectGenius')
"@
$mainApp | Out-File -FilePath $mainAppPath -Encoding UTF8
```

### Bash (Linux)
```bash
cat > "$main_app_path" << 'EOF'
import streamlit as st
st.title('ProjectGenius')
EOF
```

**Key Changes:**
- `@"..."@` (here-string) → `<< 'EOF'...EOF` (here-document)
- `Out-File` → `cat >` or direct redirection
- Single quotes in `<< 'EOF'` prevent variable expansion

---

## 9. Desktop Shortcut

### PowerShell (Windows)
```powershell
$WshShell = New-Object -ComObject WScript.Shell
$lnk = $WshShell.CreateShortcut((Join-Path $desk "ProjectGenius.lnk"))
$lnk.TargetPath = $batPath
$lnk.IconLocation = "$env:SystemRoot\system32\SHELL32.dll,0"
$lnk.Save()
```

### Bash (Linux)
```bash
cat > "$HOME/Desktop/ProjectGenius.desktop" << EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=ProjectGenius
Exec=$root/start_projectgenius.sh
Icon=applications-games
Terminal=true
Categories=Development;Game;
EOF
chmod +x "$HOME/Desktop/ProjectGenius.desktop"
```

**Key Changes:**
- `.lnk` files (Windows) → `.desktop` files (Linux)
- COM objects → simple text file format
- Must make `.desktop` file executable

---

## 10. Launcher Menu

### PowerShell (Windows)
```powershell
function Show-Menu {
    Clear-Host
    Write-Host '===== Lanceur ProjectGenius ====='
    Write-Host '1. Lancer le jeu'
    $c = Read-Host 'Choisir une option'
    switch ($c) {
        '1' { & "$venv\Scripts\python.exe" "$Root\Game\main_game.py" }
        '0' { Exit }
    }
}
```

### Bash (Linux)
```bash
show_menu() {
    clear
    echo "===== ProjectGenius Launcher ====="
    echo "1. Launch Game"
    read -p "Choose an option: " choice
    case $choice in
        1) "$venv/bin/python" "$root/Game/main_game.py" ;;
        0) exit 0 ;;
    esac
}
```

**Key Changes:**
- `Clear-Host` → `clear`
- `Write-Host` → `echo`
- `Read-Host` → `read -p`
- `switch` → `case...esac`
- Backslashes → forward slashes in paths

---

## 11. Command Execution

### PowerShell (Windows)
```powershell
& $pythonExe -m venv $venv
& $pip install pygame
```

### Bash (Linux)
```bash
"$python_exe" -m venv "$venv"
"$pip" install pygame
```

**Key Changes:**
- `&` call operator → just quote the variable
- Both use quotes to handle spaces in paths
- Bash requires quotes around variables for safety

---

## 12. Error Handling

### PowerShell (Windows)
```powershell
try {
    # code
} catch {
    Log ("Error: " + $_.Exception.Message) "ERROR"
    throw $_
}
```

### Bash (Linux)
```bash
# With set -e, script exits on error
command || {
    log "Error occurred" "ERROR"
    return 1
}

# Or explicit check
if ! command; then
    log "Command failed" "ERROR"
    exit 1
fi
```

**Key Changes:**
- `try/catch` → `set -e` or explicit `||` / `if !` checks
- `$_.Exception.Message` → `$?` exit code
- Bash error handling is more manual

---

## 13. Path Handling

### PowerShell (Windows)
```powershell
$path = Join-Path $Root "subfolder"
$path = Join-Path $path "file.txt"
# Result: C:\ProjectGenius\subfolder\file.txt
```

### Bash (Linux)
```bash
path="$root/subfolder"
path="$path/file.txt"
# Result: /opt/ProjectGenius/subfolder/file.txt
```

**Key Changes:**
- `Join-Path` → simple string concatenation with `/`
- `\` → `/` path separator
- Linux paths are simpler to construct

---

## 14. JSON Generation

### PowerShell (Windows)
```powershell
$report = @{
    installedAt = (Get-Date).ToString("o")
    path = $InstallPath
}
$report | ConvertTo-Json -Depth 5 | Out-File "report.json"
```

### Bash (Linux)
```bash
cat > "report.json" << EOF
{
    "installedAt": "$(date -Iseconds)",
    "path": "$install_path"
}
EOF
```

**Key Changes:**
- PowerShell has native JSON support
- Bash uses here-documents or `jq` tool
- `Get-Date` → `date -Iseconds` for ISO format

---

## Summary of Major Differences

| Aspect | PowerShell (Windows) | Bash (Linux) |
|--------|---------------------|--------------|
| **Syntax** | Verb-Noun cmdlets | Unix commands |
| **Variables** | `$var` | `$var` or `${var}` |
| **Functions** | `function Name {}` | `name() {}` |
| **Parameters** | `param()` block | Positional `$1, $2` |
| **Paths** | `\` separator | `/` separator |
| **Package Manager** | Chocolatey | dnf/yum/apt |
| **Python** | `python` | `python3` |
| **Venv Scripts** | `Scripts\` | `bin/` |
| **Admin Check** | .NET Security API | `$EUID -ne 0` |
| **Error Handling** | `try/catch` | `set -e` or `||` |
| **Objects** | Rich .NET objects | Text streams |
| **JSON** | Native support | Manual or `jq` |

---

## Testing Both Scripts

### Windows (PowerShell)
```powershell
# Run as Administrator
powershell -ExecutionPolicy Bypass -File install_projectgenius.ps1
```

### Linux (Bash)
```bash
# Run with sudo
sudo bash install_projectgenius.sh
```

Both scripts achieve the same result: a fully installed ProjectGenius environment!
