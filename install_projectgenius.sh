#!/bin/bash
#
# ProjectGenius Complete Installer for Linux/Unix
# Supports: Amazon Linux 2023, Ubuntu, Debian, CentOS, RHEL
# Run with: sudo ./install_projectgenius.sh
#

set -e  # Exit on error
set -u  # Exit on undefined variable

# ----------------------------
# Configuration
# ----------------------------
INSTALL_PATH="${HOME}/ProjectGenius"
FORCE_INSTALL=false
SKIP_DOCKER=false
LOG_PATH="${HOME}/projectgenius_install.log"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# ----------------------------
# Utility Functions
# ----------------------------
log() {
    local level="${2:-INFO}"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    local message="$timestamp [$level] $1"
    echo -e "${message}" | tee -a "$LOG_PATH"
}

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1" | tee -a "$LOG_PATH"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1" | tee -a "$LOG_PATH"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1" | tee -a "$LOG_PATH"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1" | tee -a "$LOG_PATH"
}

fatal() {
    log_error "$1"
    exit 1
}

# ----------------------------
# Check if running as root/sudo
# ----------------------------
check_sudo() {
    if [[ $EUID -ne 0 ]] && ! sudo -n true 2>/dev/null; then
        log_warn "This script requires sudo privileges for system package installation."
        log_info "Please run with: sudo $0"
        exit 1
    fi
}

# ----------------------------
# Detect OS and Package Manager
# ----------------------------
detect_os() {
    log_info "Detecting operating system..."
    
    if [[ -f /etc/os-release ]]; then
        . /etc/os-release
        OS_NAME=$ID
        OS_VERSION=$VERSION_ID
        log_info "Detected: $NAME $VERSION_ID"
    else
        fatal "Cannot detect OS. /etc/os-release not found."
    fi
    
    # Detect package manager
    if command -v dnf &> /dev/null; then
        PKG_MANAGER="dnf"
        PKG_INSTALL="dnf install -y"
        PKG_UPDATE="dnf update -y"
    elif command -v yum &> /dev/null; then
        PKG_MANAGER="yum"
        PKG_INSTALL="yum install -y"
        PKG_UPDATE="yum update -y"
    elif command -v apt-get &> /dev/null; then
        PKG_MANAGER="apt-get"
        PKG_INSTALL="apt-get install -y"
        PKG_UPDATE="apt-get update"
    else
        fatal "No supported package manager found (dnf, yum, or apt-get)"
    fi
    
    log_success "Package manager: $PKG_MANAGER"
}

# ----------------------------
# Test Environment
# ----------------------------
test_environment() {
    log_info "=== Testing Environment ==="
    
    # Check RAM
    local total_ram_mb=$(free -m | awk '/^Mem:/{print $2}')
    local total_ram_gb=$((total_ram_mb / 1024))
    log_info "Total RAM: ${total_ram_gb}GB"
    
    if [[ $total_ram_gb -lt 4 ]]; then
        log_warn "RAM < 4GB detected. Performance may be poor."
    fi
    
    # Check disk space
    local free_disk_gb=$(df -BG "$HOME" | awk 'NR==2 {print $4}' | sed 's/G//')
    log_info "Free disk space: ${free_disk_gb}GB"
    
    if [[ $free_disk_gb -lt 8 ]]; then
        log_warn "Free disk space < 8GB. Installation may fail."
    fi
    
    # Check for existing commands
    for cmd in python3 pip3 node npm git; do
        if command -v $cmd &> /dev/null; then
            local version=$($cmd --version 2>&1 | head -n1)
            log_info "$cmd: present -> $version"
        else
            log_info "$cmd: NOT FOUND"
        fi
    done
    
    log_info "=== Environment Test Complete ==="
}

# ----------------------------
# Install System Packages
# ----------------------------
install_system_packages() {
    log_info "Installing system packages..."
    
    # Update package lists
    log_info "Updating package lists..."
    sudo $PKG_UPDATE
    
    # Base packages
    local packages="git curl wget"
    
    # Python packages
    if [[ "$PKG_MANAGER" == "dnf" ]] || [[ "$PKG_MANAGER" == "yum" ]]; then
        packages="$packages python3 python3-pip python3-devel gcc"
    else
        packages="$packages python3 python3-pip python3-venv python3-dev build-essential"
    fi
    
    # Node.js
    if ! command -v node &> /dev/null; then
        if [[ "$PKG_MANAGER" == "dnf" ]] || [[ "$PKG_MANAGER" == "yum" ]]; then
            packages="$packages nodejs npm"
        else
            # For Ubuntu/Debian, we'll install Node.js from NodeSource
            log_info "Setting up NodeSource repository for Node.js LTS..."
            curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash -
            packages="$packages nodejs"
        fi
    fi
    
    # Install packages
    log_info "Installing: $packages"
    sudo $PKG_INSTALL $packages
    
    # Docker (optional)
    if [[ "$SKIP_DOCKER" == false ]]; then
        install_docker
    fi
    
    log_success "System packages installed."
}

# ----------------------------
# Install Docker
# ----------------------------
install_docker() {
    if command -v docker &> /dev/null; then
        log_info "Docker already installed."
        return
    fi
    
    log_info "Installing Docker..."
    
    if [[ "$PKG_MANAGER" == "dnf" ]] || [[ "$PKG_MANAGER" == "yum" ]]; then
        sudo $PKG_INSTALL docker
        sudo systemctl start docker
        sudo systemctl enable docker
    else
        # Ubuntu/Debian
        sudo apt-get install -y apt-transport-https ca-certificates curl software-properties-common
        curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo apt-key add -
        sudo add-apt-repository "deb [arch=amd64] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable"
        sudo apt-get update
        sudo apt-get install -y docker-ce docker-ce-cli containerd.io
    fi
    
    # Add current user to docker group
    sudo usermod -aG docker $USER || true
    
    log_success "Docker installed."
}

# ----------------------------
# Create Project Structure
# ----------------------------
create_project_structure() {
    log_info "Creating project structure at: $INSTALL_PATH"
    
    local folders=(
        "Templates"
        "Generated"
        "Core"
        "Core/modules"
        "Logs"
        "Frontend"
        "Game"
        "Game/assets"
        "Configs"
        "Reports"
    )
    
    for folder in "${folders[@]}"; do
        local path="$INSTALL_PATH/$folder"
        if [[ ! -d "$path" ]] || [[ "$FORCE_INSTALL" == true ]]; then
            mkdir -p "$path"
            log_info "Created: $path"
        else
            log_info "Exists: $path"
        fi
    done
    
    log_success "Project structure created."
}

# ----------------------------
# Setup Python Environment
# ----------------------------
setup_python_env() {
    log_info "Setting up Python virtual environment..."
    
    local venv_path="$INSTALL_PATH/venv"
    
    # Ensure pip is installed
    if ! command -v pip3 &> /dev/null; then
        log_info "Installing pip..."
        curl https://bootstrap.pypa.io/get-pip.py -o /tmp/get-pip.py
        python3 /tmp/get-pip.py --user
        rm /tmp/get-pip.py
    fi
    
    # Create virtual environment
    if [[ ! -d "$venv_path" ]] || [[ "$FORCE_INSTALL" == true ]]; then
        log_info "Creating virtual environment..."
        python3 -m venv "$venv_path"
    else
        log_info "Virtual environment already exists."
    fi
    
    # Activate and install packages
    source "$venv_path/bin/activate"
    
    log_info "Upgrading pip, setuptools, wheel..."
    pip install --upgrade pip setuptools wheel
    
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
        "python-dotenv"
    )
    
    log_info "Installing Python packages..."
    for pkg in "${packages[@]}"; do
        log_info "Installing: $pkg"
        pip install "$pkg"
    done
    
    # Create requirements.txt
    pip freeze > "$INSTALL_PATH/requirements.txt"
    
    deactivate
    
    log_success "Python environment setup complete."
}

# ----------------------------
# Setup React Frontend
# ----------------------------
setup_react_frontend() {
    local frontend_path="$INSTALL_PATH/Frontend"
    
    if [[ -f "$frontend_path/package.json" ]] && [[ "$FORCE_INSTALL" == false ]]; then
        log_info "React frontend already exists."
        return
    fi
    
    log_info "Creating React application..."
    
    # Check if npx is available
    if ! command -v npx &> /dev/null; then
        fatal "npx not found. Please ensure Node.js is properly installed."
    fi
    
    # Create React app
    cd "$(dirname "$frontend_path")"
    npx create-react-app "$(basename "$frontend_path")" --template cra-template
    
    cd "$frontend_path"
    npm install
    
    log_success "React frontend created."
}

# ----------------------------
# Create Essential Files
# ----------------------------
create_essential_files() {
    log_info "Creating essential application files..."
    
    local core_dir="$INSTALL_PATH/Core"
    local game_dir="$INSTALL_PATH/Game"
    local venv_path="$INSTALL_PATH/venv"
    
    # Create main Streamlit app
    cat > "$core_dir/main_app.py" << 'EOF'
import streamlit as st
import os
import sys
from pathlib import Path

# Add project root to path
PROJECT_ROOT = Path(__file__).parent.parent
sys.path.insert(0, str(PROJECT_ROOT))

st.set_page_config(
    page_title="ProjectGenius",
    page_icon="🚀",
    layout="wide"
)

st.title("🚀 ProjectGenius Dashboard")
st.write("Welcome to ProjectGenius - Your Multi-Component Development Environment")

col1, col2, col3 = st.columns(3)

with col1:
    st.subheader("📊 Streamlit App")
    st.write("You are here!")
    st.info("This is the main dashboard interface.")

with col2:
    st.subheader("🎮 Pygame Application")
    if st.button("Launch Game"):
        game_path = PROJECT_ROOT / "Game" / "main_game.py"
        python_path = PROJECT_ROOT / "venv" / "bin" / "python"
        os.system(f"{python_path} {game_path} &")
        st.success("Game launched!")

with col3:
    st.subheader("⚛️ React Frontend")
    st.write("Development server")
    st.code("cd Frontend && npm start", language="bash")

st.divider()

st.subheader("📁 Project Structure")
st.code(f"""
ProjectGenius/
├── Core/          # Streamlit app (you are here)
├── Game/          # Pygame application
├── Frontend/      # React web app
├── Templates/     # Project templates
├── Generated/     # Auto-generated files
├── Configs/       # Configuration files
├── Logs/          # Application logs
└── Reports/       # Installation reports
""", language="text")

st.divider()

st.subheader("🔧 Quick Actions")
col_a, col_b, col_c = st.columns(3)

with col_a:
    if st.button("📝 View Logs"):
        logs_dir = PROJECT_ROOT / "Logs"
        st.write(f"Logs directory: {logs_dir}")

with col_b:
    if st.button("⚙️ Configuration"):
        st.write("Configuration management coming soon...")

with col_c:
    if st.button("📊 Reports"):
        reports_dir = PROJECT_ROOT / "Reports"
        st.write(f"Reports directory: {reports_dir}")
EOF
    
    log_success "Created: $core_dir/main_app.py"
    
    # Create Pygame application
    cat > "$game_dir/main_game.py" << 'EOF'
import pygame
import sys

# Initialize Pygame
pygame.init()

# Constants
SCREEN_WIDTH = 640
SCREEN_HEIGHT = 480
FPS = 60
BACKGROUND_COLOR = (30, 30, 30)
TEXT_COLOR = (255, 255, 255)

# Create screen
screen = pygame.display.set_mode((SCREEN_WIDTH, SCREEN_HEIGHT))
pygame.display.set_caption('ProjectGenius - Game')

# Clock for FPS
clock = pygame.time.Clock()

# Font
font = pygame.font.Font(None, 36)

def main():
    running = True
    
    while running:
        # Handle events
        for event in pygame.event.get():
            if event.type == pygame.QUIT:
                running = False
            elif event.type == pygame.KEYDOWN:
                if event.key == pygame.K_ESCAPE:
                    running = False
        
        # Clear screen
        screen.fill(BACKGROUND_COLOR)
        
        # Draw text
        title_text = font.render('ProjectGenius Game', True, TEXT_COLOR)
        title_rect = title_text.get_rect(center=(SCREEN_WIDTH // 2, SCREEN_HEIGHT // 2 - 50))
        screen.blit(title_text, title_rect)
        
        info_font = pygame.font.Font(None, 24)
        info_text = info_font.render('Press ESC to exit', True, TEXT_COLOR)
        info_rect = info_text.get_rect(center=(SCREEN_WIDTH // 2, SCREEN_HEIGHT // 2 + 50))
        screen.blit(info_text, info_rect)
        
        # Update display
        pygame.display.flip()
        
        # Control FPS
        clock.tick(FPS)
    
    pygame.quit()
    sys.exit()

if __name__ == '__main__':
    main()
EOF
    
    log_success "Created: $game_dir/main_game.py"
    
    # Create .env template
    cat > "$INSTALL_PATH/.env.template" << 'EOF'
# ProjectGenius Environment Configuration
# Copy this file to .env and fill in your values

# API Keys
OPENAI_API_KEY=your_api_key_here

# Paths
PROJECT_ROOT=/path/to/ProjectGenius
LOG_LEVEL=INFO

# Ports
STREAMLIT_PORT=8501
REACT_PORT=3000

# Database (if needed)
# DATABASE_URL=postgresql://user:password@localhost:5432/dbname
EOF
    
    log_success "Created: $INSTALL_PATH/.env.template"
    
    # Create .gitignore
    cat > "$INSTALL_PATH/.gitignore" << 'EOF'
# Python
__pycache__/
*.py[cod]
*$py.class
*.so
.Python
venv/
env/
ENV/
*.egg-info/
dist/
build/

# Node
node_modules/
npm-debug.log*
yarn-debug.log*
yarn-error.log*
Frontend/build/

# Environment
.env
.env.local

# Logs
Logs/*.log
*.log

# IDE
.vscode/
.idea/
*.swp
*.swo

# OS
.DS_Store
Thumbs.db

# Generated
Generated/*
!Generated/.gitkeep

# Reports
Reports/*.json
!Reports/.gitkeep
EOF
    
    log_success "Created: $INSTALL_PATH/.gitignore"
    
    log_success "Essential files created."
}

# ----------------------------
# Create Launcher Scripts
# ----------------------------
create_launcher_scripts() {
    log_info "Creating launcher scripts..."
    
    local launcher="$INSTALL_PATH/start_projectgenius.sh"
    local venv_path="$INSTALL_PATH/venv"
    
    # Main launcher with menu
    cat > "$launcher" << EOF
#!/bin/bash
#
# ProjectGenius Launcher
#

INSTALL_PATH="$INSTALL_PATH"
VENV_PATH="$venv_path"

show_menu() {
    clear
    echo "====================================="
    echo "    ProjectGenius Launcher"
    echo "====================================="
    echo "1. Launch Pygame Application"
    echo "2. Launch Streamlit Dashboard"
    echo "3. Launch React Frontend (Dev)"
    echo "4. Open Logs Directory"
    echo "5. Open Project Directory"
    echo "0. Exit"
    echo "====================================="
    read -p "Choose an option: " choice
    
    case \$choice in
        1)
            echo "Launching Pygame..."
            source "\$VENV_PATH/bin/activate"
            python "\$INSTALL_PATH/Game/main_game.py"
            deactivate
            read -p "Press Enter to continue..."
            show_menu
            ;;
        2)
            echo "Launching Streamlit Dashboard..."
            echo "Access at: http://localhost:8501"
            source "\$VENV_PATH/bin/activate"
            streamlit run "\$INSTALL_PATH/Core/main_app.py"
            deactivate
            ;;
        3)
            echo "Launching React Frontend..."
            echo "Access at: http://localhost:3000"
            cd "\$INSTALL_PATH/Frontend"
            npm start
            ;;
        4)
            echo "Opening Logs directory..."
            cd "\$INSTALL_PATH/Logs"
            ls -lah
            read -p "Press Enter to continue..."
            show_menu
            ;;
        5)
            echo "Opening Project directory..."
            cd "\$INSTALL_PATH"
            ls -lah
            read -p "Press Enter to continue..."
            show_menu
            ;;
        0)
            echo "Goodbye!"
            exit 0
            ;;
        *)
            echo "Invalid option!"
            sleep 2
            show_menu
            ;;
    esac
}

# Parse command line arguments
case "\${1:-}" in
    --game)
        source "\$VENV_PATH/bin/activate"
        python "\$INSTALL_PATH/Game/main_game.py"
        deactivate
        ;;
    --streamlit)
        source "\$VENV_PATH/bin/activate"
        streamlit run "\$INSTALL_PATH/Core/main_app.py"
        deactivate
        ;;
    --react)
        cd "\$INSTALL_PATH/Frontend"
        npm start
        ;;
    *)
        show_menu
        ;;
esac
EOF
    
    chmod +x "$launcher"
    log_success "Created: $launcher"
    
    log_success "Launcher scripts created."
}

# ----------------------------
# Create Installation Report
# ----------------------------
create_installation_report() {
    log_info "Creating installation report..."
    
    local report_file="$INSTALL_PATH/Reports/installation_report.json"
    
    cat > "$report_file" << EOF
{
  "installedAt": "$(date -Iseconds)",
  "installPath": "$INSTALL_PATH",
  "venvPath": "$INSTALL_PATH/venv",
  "osName": "$OS_NAME",
  "osVersion": "$OS_VERSION",
  "packageManager": "$PKG_MANAGER",
  "pythonVersion": "$(python3 --version 2>&1)",
  "nodeVersion": "$(node --version 2>&1)",
  "npmVersion": "$(npm --version 2>&1)",
  "components": {
    "streamlit": true,
    "pygame": true,
    "react": true,
    "docker": $(command -v docker &> /dev/null && echo "true" || echo "false")
  },
  "paths": {
    "core": "$INSTALL_PATH/Core",
    "game": "$INSTALL_PATH/Game",
    "frontend": "$INSTALL_PATH/Frontend",
    "logs": "$INSTALL_PATH/Logs",
    "configs": "$INSTALL_PATH/Configs"
  }
}
EOF
    
    log_success "Installation report created: $report_file"
}

# ----------------------------
# Parse Command Line Arguments
# ----------------------------
parse_arguments() {
    while [[ $# -gt 0 ]]; do
        case $1 in
            --install-path)
                INSTALL_PATH="$2"
                shift 2
                ;;
            --force)
                FORCE_INSTALL=true
                shift
                ;;
            --skip-docker)
                SKIP_DOCKER=true
                shift
                ;;
            --log-path)
                LOG_PATH="$2"
                shift 2
                ;;
            --help)
                echo "Usage: $0 [OPTIONS]"
                echo ""
                echo "Options:"
                echo "  --install-path PATH    Installation directory (default: ~/ProjectGenius)"
                echo "  --force                Force reinstall even if exists"
                echo "  --skip-docker          Skip Docker installation"
                echo "  --log-path PATH        Log file path (default: ~/projectgenius_install.log)"
                echo "  --help                 Show this help message"
                exit 0
                ;;
            *)
                log_error "Unknown option: $1"
                echo "Use --help for usage information"
                exit 1
                ;;
        esac
    done
}

# ----------------------------
# Main Installation Function
# ----------------------------
main() {
    echo "====================================="
    echo "  ProjectGenius Installer for Linux"
    echo "====================================="
    echo ""
    
    parse_arguments "$@"
    
    log_info "=== Installation Started ==="
    log_info "Install path: $INSTALL_PATH"
    log_info "Log path: $LOG_PATH"
    
    check_sudo
    detect_os
    test_environment
    install_system_packages
    create_project_structure
    setup_python_env
    setup_react_frontend
    create_essential_files
    create_launcher_scripts
    create_installation_report
    
    log_success "=== Installation Complete ==="
    echo ""
    echo "====================================="
    echo "  Installation Successful!"
    echo "====================================="
    echo ""
    echo "To launch ProjectGenius:"
    echo "  $INSTALL_PATH/start_projectgenius.sh"
    echo ""
    echo "Or use direct commands:"
    echo "  $INSTALL_PATH/start_projectgenius.sh --streamlit"
    echo "  $INSTALL_PATH/start_projectgenius.sh --game"
    echo "  $INSTALL_PATH/start_projectgenius.sh --react"
    echo ""
    echo "Installation log: $LOG_PATH"
    echo "Installation report: $INSTALL_PATH/Reports/installation_report.json"
    echo ""
}

# ----------------------------
# Run Main
# ----------------------------
main "$@"
