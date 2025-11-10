#!/bin/bash
#
# ProjectGenius Uninstaller for Linux/Unix
# Run with: sudo ./uninstall_projectgenius.sh
#

set -e

# Configuration
INSTALL_PATH="${HOME}/ProjectGenius"
LOG_PATH="${HOME}/projectgenius_uninstall.log"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1" | tee -a "$LOG_PATH"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1" | tee -a "$LOG_PATH"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1" | tee -a "$LOG_PATH"
}

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --install-path)
            INSTALL_PATH="$2"
            shift 2
            ;;
        --keep-data)
            KEEP_DATA=true
            shift
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

echo "====================================="
echo "  ProjectGenius Uninstaller"
echo "====================================="
echo ""
echo "This will remove ProjectGenius from:"
echo "  $INSTALL_PATH"
echo ""
read -p "Are you sure you want to continue? (yes/no): " confirm

if [[ "$confirm" != "yes" ]]; then
    echo "Uninstallation cancelled."
    exit 0
fi

log_info "Starting uninstallation..."

# Stop any running processes
log_info "Stopping any running ProjectGenius processes..."
pkill -f "streamlit run.*main_app.py" || true
pkill -f "main_game.py" || true
pkill -f "npm start.*Frontend" || true

# Remove installation directory
if [[ -d "$INSTALL_PATH" ]]; then
    log_info "Removing installation directory: $INSTALL_PATH"
    rm -rf "$INSTALL_PATH"
    log_info "Directory removed."
else
    log_warn "Installation directory not found: $INSTALL_PATH"
fi

# Remove desktop shortcuts (if any)
if [[ -f "$HOME/Desktop/ProjectGenius.desktop" ]]; then
    log_info "Removing desktop shortcut..."
    rm -f "$HOME/Desktop/ProjectGenius.desktop"
fi

log_info "Uninstallation complete!"
echo ""
echo "====================================="
echo "  Uninstallation Complete"
echo "====================================="
echo ""
echo "ProjectGenius has been removed from your system."
echo "Log file: $LOG_PATH"
echo ""
