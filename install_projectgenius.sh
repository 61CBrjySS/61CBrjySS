#!/bin/bash
#
# ProjectGenius Complete Installer for Linux (Amazon Linux 2023 / RHEL-based)
# Run with: sudo bash install_projectgenius.sh
#

set -euo pipefail

# ----------------------------
# Configuration
# ----------------------------
INSTALL_PATH="${INSTALL_PATH:-/opt/ProjectGenius}"
FORCE="${FORCE:-false}"
LOG_PATH="${LOG_PATH:-$HOME/ProjectGenius_install.log}"

# ----------------------------
# Utility Functions
# ----------------------------
log() {
    local message="$1"
    local level="${2:-INFO}"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    local line="$timestamp [$level] $message"
    echo "$line"
    echo "$line" >> "$LOG_PATH"
}

fatal() {
    log "$1" "ERROR"
    exit 1
}

assert_root() {
    if [[ $EUID -ne 0 ]]; then
        fatal "This script requires root privileges. Run with sudo."
    fi
}

# ----------------------------
# Test Environment
# ----------------------------
test_environment() {
    log "=== Starting Environment Test ==="
    
    # OS Detection
    if [[ -f /etc/os-release ]]; then
        . /etc/os-release
        log "OS Detected: $NAME $VERSION"
    else
        log "OS: Unknown Linux" "WARNING"
    fi
    
    # RAM Check
    local total_ram_gb=$(free -g | awk '/^Mem:/{print $2}')
    log "RAM: ${total_ram_gb} GB"
    if [[ $total_ram_gb -lt 6 ]]; then
        log "RAM < 6 GB detected. Performance may be low." "WARNING"
    fi
    
    # Disk Space Check
    local free_disk_gb=$(df -BG / | awk 'NR==2 {print $4}' | sed 's/G//')
    log "Free Disk Space: ${free_disk_gb} GB"
    if [[ $free_disk_gb -lt 10 ]]; then
        log "Free disk < 10 GB." "WARNING"
    fi
    
    # Check for required commands
    for cmd in python3 pip3 npm node git; do
        if command -v "$cmd" &> /dev/null; then
            local version=$(command -v "$cmd")
            log "$cmd: present -> $version"
        else
            log "$cmd: NOT FOUND"
        fi
    done
    
    # Python version
    if command -v python3 &> /dev/null; then
        local py_version=$(python3 --version 2>&1)
        log "python3 --version: $py_version"
    fi
    
    log "=== End Environment Test ==="
    return 0
}

# ----------------------------
# Install System Dependencies
# ----------------------------
install_system_dependencies() {
    log "Installing system dependencies..."
    
    # Update package manager
    log "Updating package manager..."
    dnf update -y || log "dnf update failed" "WARNING"
    
    # Install essential packages
    local packages=(
        "git"
        "python3"
        "python3-pip"
        "python3-devel"
        "gcc"
        "gcc-c++"
        "make"
        "SDL2"
        "SDL2-devel"
        "SDL2_image"
        "SDL2_image-devel"
        "SDL2_mixer"
        "SDL2_mixer-devel"
        "SDL2_ttf"
        "SDL2_ttf-devel"
    )
    
    for pkg in "${packages[@]}"; do
        if dnf list installed "$pkg" &> /dev/null && [[ "$FORCE" != "true" ]]; then
            log "Package '$pkg' already installed."
        else
            log "Installing package: $pkg"
            dnf install -y "$pkg" || log "Failed to install $pkg" "WARNING"
        fi
    done
    
    # Install Node.js (if not present)
    if ! command -v node &> /dev/null; then
        log "Installing Node.js..."
        dnf install -y nodejs npm || fatal "Failed to install Node.js"
    else
        log "Node.js already installed: $(node --version)"
    fi
    
    log "System dependencies installed."
}

# ----------------------------
# Create Project Structure
# ----------------------------
create_project_structure() {
    local root="$1"
    local folders=(
        "Models"
        "Generated"
        "Core"
        "Logs"
        "Frontend"
        "Game"
        "Configs"
        "Reports"
    )
    
    log "Creating project structure at $root"
    
    for folder in "${folders[@]}"; do
        local path="$root/$folder"
        if [[ ! -d "$path" ]]; then
            mkdir -p "$path"
            log "Folder created: $path"
        else
            log "Folder exists: $path"
        fi
    done
}

# ----------------------------
# Setup Python Virtual Environment
# ----------------------------
setup_python_env() {
    local root="$1"
    local venv_path="$root/venv"
    
    # Ensure pip is installed
    if ! command -v pip3 &> /dev/null; then
        log "Installing pip..."
        python3 -m ensurepip --upgrade || fatal "Failed to install pip"
    fi
    
    if [[ ! -d "$venv_path" ]] || [[ "$FORCE" == "true" ]]; then
        log "Creating virtual environment with python3"
        python3 -m venv "$venv_path" || fatal "Failed to create virtual environment"
        sleep 1
    else
        log "venv already exists: $venv_path"
    fi
    
    local pip="$venv_path/bin/pip"
    if [[ ! -f "$pip" ]]; then
        fatal "pip not found at $pip"
    fi
    
    # Upgrade pip, setuptools, wheel
    log "Upgrading pip, setuptools, wheel..."
    "$venv_path/bin/python" -m pip install --upgrade pip setuptools wheel
    
    # Install Python packages
    local packages=(
        "pygame"
        "streamlit"
        "openai"
        "pandas"
        "matplotlib"
        "requests"
        "cryptography"
        "pyarrow"
    )
    
    for pkg in "${packages[@]}"; do
        log "Installing Python package: $pkg"
        "$pip" install "$pkg" || log "Failed to install $pkg" "WARNING"
    done
    
    echo "$venv_path"
}

# ----------------------------
# Setup React Frontend
# ----------------------------
setup_react_frontend() {
    local frontend_path="$1"
    
    if [[ -f "$frontend_path/package.json" ]] && [[ "$FORCE" != "true" ]]; then
        log "React frontend already present at $frontend_path"
        return 0
    fi
    
    log "Creating React app at $frontend_path"
    
    # Create React app
    npx create-react-app "$frontend_path" --template cra-template || {
        log "Failed to initialize React app" "ERROR"
        return 1
    }
    
    # Install dependencies
    cd "$frontend_path"
    npm install || log "npm install failed" "WARNING"
    cd - > /dev/null
    
    log "React app created."
}

# ----------------------------
# Write Essential Files
# ----------------------------
write_essential_files() {
    local root="$1"
    local venv_path="$2"
    local core_dir="$root/Core"
    local game_dir="$root/Game"
    
    # Main Streamlit App
    cat > "$core_dir/main_app.py" << EOF
import streamlit as st
import os
import subprocess

ROOT = r'$root'

st.title('ProjectGenius')
st.write('Welcome to ProjectGenius')

if st.button('Launch Pygame Game'):
    subprocess.Popen(['$venv_path/bin/python', '$game_dir/main_game.py'])
    st.success('Game launched!')

st.markdown('---')
st.subheader('System Information')
st.write(f'Installation Path: {ROOT}')
st.write(f'Python: $venv_path/bin/python')
EOF
    
    # Main Game File
    cat > "$game_dir/main_game.py" << EOF
import pygame
import sys

pygame.init()

# Screen setup
screen = pygame.display.set_mode((640, 480))
pygame.display.set_caption('ProjectGenius - Game')

# Colors
WHITE = (255, 255, 255)
BLACK = (0, 0, 0)
BLUE = (59, 130, 246)

# Game loop
running = True
clock = pygame.time.Clock()

while running:
    for event in pygame.event.get():
        if event.type == pygame.QUIT:
            running = False
    
    # Fill screen
    screen.fill(WHITE)
    
    # Draw title
    font = pygame.font.Font(None, 48)
    text = font.render('ProjectGenius', True, BLUE)
    text_rect = text.get_rect(center=(320, 240))
    screen.blit(text, text_rect)
    
    # Update display
    pygame.display.flip()
    clock.tick(60)

pygame.quit()
sys.exit()
EOF
    
    log "Essential Python files written."
    echo "$core_dir/main_app.py|$game_dir/main_game.py"
}

# ----------------------------
# Create Launcher and Menu
# ----------------------------
create_launcher() {
    local root="$1"
    local venv_path="$2"
    
    # Main launcher script
    cat > "$root/start_projectgenius.sh" << 'EOF'
#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$SCRIPT_DIR/menu_launcher.sh"
EOF
    chmod +x "$root/start_projectgenius.sh"
    
    # Menu launcher
    cat > "$root/menu_launcher.sh" << EOF
#!/bin/bash

VENV_PATH="$venv_path"
ROOT="$root"

show_menu() {
    clear
    echo "===== ProjectGenius Launcher ====="
    echo "1. Launch Pygame Game"
    echo "2. Launch Streamlit App"
    echo "3. Launch React Frontend"
    echo "4. Open Logs Folder"
    echo "5. Show Installation Info"
    echo "0. Quit"
    echo ""
    read -p "Choose an option: " choice
    
    case \$choice in
        1)
            echo "Launching Pygame Game..."
            "\$VENV_PATH/bin/python" "\$ROOT/Game/main_game.py"
            read -p "Press Enter to continue..."
            show_menu
            ;;
        2)
            echo "Launching Streamlit App..."
            echo "Access at: http://localhost:8501"
            "\$VENV_PATH/bin/streamlit" run "\$ROOT/Core/main_app.py"
            read -p "Press Enter to continue..."
            show_menu
            ;;
        3)
            echo "Launching React Frontend..."
            cd "\$ROOT/Frontend"
            npm start
            cd - > /dev/null
            show_menu
            ;;
        4)
            echo "Opening Logs folder..."
            ls -la "\$ROOT/Logs"
            read -p "Press Enter to continue..."
            show_menu
            ;;
        5)
            echo "=== Installation Information ==="
            cat "\$ROOT/Reports/installation_report.json" 2>/dev/null || echo "No report found"
            read -p "Press Enter to continue..."
            show_menu
            ;;
        0)
            echo "Goodbye!"
            exit 0
            ;;
        *)
            echo "Invalid option"
            sleep 1
            show_menu
            ;;
    esac
}

show_menu
EOF
    chmod +x "$root/menu_launcher.sh"
    
    # Create desktop launcher (if desktop environment exists)
    if [[ -d "$HOME/Desktop" ]]; then
        cat > "$HOME/Desktop/ProjectGenius.desktop" << EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=ProjectGenius
Comment=Launch ProjectGenius Application
Exec=$root/start_projectgenius.sh
Icon=applications-games
Terminal=true
Categories=Development;Game;
EOF
        chmod +x "$HOME/Desktop/ProjectGenius.desktop"
        log "Desktop launcher created."
    fi
    
    log "Launcher scripts created."
}

# ----------------------------
# Generate Installation Report
# ----------------------------
generate_report() {
    local root="$1"
    local venv_path="$2"
    local reports_dir="$root/Reports"
    
    cat > "$reports_dir/installation_report.json" << EOF
{
    "installedAt": "$(date -Iseconds)",
    "path": "$root",
    "venv": "$venv_path",
    "mainApp": "$root/Core/main_app.py",
    "game": "$root/Game/main_game.py",
    "frontend": "$root/Frontend",
    "pythonVersion": "$(python3 --version)",
    "nodeVersion": "$(node --version 2>/dev/null || echo 'N/A')",
    "npmVersion": "$(npm --version 2>/dev/null || echo 'N/A')"
}
EOF
    
    log "Installation report generated."
}

# ----------------------------
# Main Installation Function
# ----------------------------
main() {
    assert_root
    
    log "=== Starting ProjectGenius Installer ==="
    
    test_environment || log "Environment test returned warnings, continuing with caution."
    
    install_system_dependencies
    
    create_project_structure "$INSTALL_PATH"
    
    venv_path=$(setup_python_env "$INSTALL_PATH")
    
    setup_react_frontend "$INSTALL_PATH/Frontend"
    
    write_essential_files "$INSTALL_PATH" "$venv_path"
    
    create_launcher "$INSTALL_PATH" "$venv_path"
    
    generate_report "$INSTALL_PATH" "$venv_path"
    
    log "Installation completed successfully."
    log "Use the launcher script: $INSTALL_PATH/start_projectgenius.sh"
    log "=== Installation Complete ==="
    
    echo ""
    echo "=========================================="
    echo "ProjectGenius Installation Complete!"
    echo "=========================================="
    echo "Installation Path: $INSTALL_PATH"
    echo "Launch with: sudo bash $INSTALL_PATH/start_projectgenius.sh"
    echo "Log file: $LOG_PATH"
    echo "=========================================="
}

# ----------------------------
# Entry Point
# ----------------------------
main "$@"
