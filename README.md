# ProjectGenius - Linux Installer

Complete installation and setup script for ProjectGenius on Linux systems (Amazon Linux 2023 / RHEL-based distributions).

## Overview

This is a Linux/Bash port of the original Windows PowerShell installer. It sets up a complete development environment including:

- **Python Environment**: Virtual environment with pygame, streamlit, openai, pandas, matplotlib, and more
- **React Frontend**: Full React application scaffolded with create-react-app
- **Game Component**: Pygame-based game application
- **Streamlit Dashboard**: Web-based control panel
- **Launcher System**: Interactive menu for launching different components

## Features

- ✅ Automated dependency installation (Python, Node.js, Git, SDL2 libraries)
- ✅ Virtual environment setup with all required packages
- ✅ React frontend initialization
- ✅ Project structure creation
- ✅ Interactive launcher menu
- ✅ Comprehensive logging
- ✅ Installation report generation
- ✅ Desktop launcher (if GUI available)

## Requirements

- **OS**: Amazon Linux 2023, RHEL 8+, CentOS 8+, or compatible
- **RAM**: 6 GB minimum (recommended)
- **Disk Space**: 10 GB free minimum
- **Privileges**: Root/sudo access required

## Installation

### Quick Install

```bash
# Download the installer
curl -O https://your-repo/install_projectgenius.sh

# Make it executable
chmod +x install_projectgenius.sh

# Run with sudo
sudo bash install_projectgenius.sh
```

### Custom Installation Path

```bash
# Install to custom location
sudo INSTALL_PATH=/home/user/ProjectGenius bash install_projectgenius.sh
```

### Force Reinstall

```bash
# Force reinstall even if components exist
sudo FORCE=true bash install_projectgenius.sh
```

### Custom Log Path

```bash
# Specify custom log file location
sudo LOG_PATH=/var/log/projectgenius_install.log bash install_projectgenius.sh
```

## Usage

After installation, you can launch ProjectGenius in several ways:

### 1. Interactive Menu (Recommended)

```bash
sudo bash /opt/ProjectGenius/start_projectgenius.sh
```

This opens an interactive menu with options:
1. Launch Pygame Game
2. Launch Streamlit App
3. Launch React Frontend
4. Open Logs Folder
5. Show Installation Info
0. Quit

### 2. Direct Component Launch

#### Launch Pygame Game
```bash
/opt/ProjectGenius/venv/bin/python /opt/ProjectGenius/Game/main_game.py
```

#### Launch Streamlit App
```bash
/opt/ProjectGenius/venv/bin/streamlit run /opt/ProjectGenius/Core/main_app.py
```
Access at: http://localhost:8501

#### Launch React Frontend
```bash
cd /opt/ProjectGenius/Frontend
npm start
```
Access at: http://localhost:3000

### 3. Desktop Launcher

If you have a desktop environment, a launcher icon will be created on your desktop.

## Project Structure

```
/opt/ProjectGenius/
├── Models/          # AI/ML models
├── Generated/       # Generated content
├── Core/            # Core application files
│   └── main_app.py  # Streamlit dashboard
├── Logs/            # Application logs
├── Frontend/        # React application
│   ├── src/
│   ├── public/
│   └── package.json
├── Game/            # Pygame game files
│   └── main_game.py # Main game script
├── Configs/         # Configuration files
├── Reports/         # Installation and runtime reports
│   └── installation_report.json
├── venv/            # Python virtual environment
├── start_projectgenius.sh    # Main launcher
└── menu_launcher.sh          # Interactive menu
```

## What Gets Installed

### System Packages (via dnf)
- git
- python3 & python3-pip
- python3-devel
- gcc & gcc-c++
- make
- SDL2 libraries (for pygame)
- Node.js & npm

### Python Packages (in virtual environment)
- pygame - Game development
- streamlit - Web dashboard
- openai - AI integration
- pandas - Data analysis
- matplotlib - Visualization
- requests - HTTP client
- cryptography - Security
- pyarrow - Data processing

### Frontend
- React application (via create-react-app)
- All standard React dependencies

## Logs and Reports

### Installation Log
Default location: `~/ProjectGenius_install.log`

Contains timestamped entries of all installation steps, warnings, and errors.

### Installation Report
Location: `/opt/ProjectGenius/Reports/installation_report.json`

JSON file containing:
- Installation timestamp
- Installation path
- Virtual environment path
- Component paths
- Python/Node/npm versions

## Troubleshooting

### Permission Denied
```bash
# Ensure you're running with sudo
sudo bash install_projectgenius.sh
```

### Python Package Installation Fails
```bash
# Manually install problematic package
/opt/ProjectGenius/venv/bin/pip install <package-name>
```

### React App Won't Start
```bash
# Reinstall node modules
cd /opt/ProjectGenius/Frontend
rm -rf node_modules package-lock.json
npm install
```

### SDL2 Libraries Missing (Pygame won't work)
```bash
# Install SDL2 development libraries
sudo dnf install -y SDL2-devel SDL2_image-devel SDL2_mixer-devel SDL2_ttf-devel
```

### Check Installation Status
```bash
# View installation report
cat /opt/ProjectGenius/Reports/installation_report.json

# Check log file
tail -f ~/ProjectGenius_install.log
```

## Uninstallation

To remove ProjectGenius:

```bash
# Remove installation directory
sudo rm -rf /opt/ProjectGenius

# Remove desktop launcher (if exists)
rm -f ~/Desktop/ProjectGenius.desktop

# Remove log file
rm -f ~/ProjectGenius_install.log
```

## Environment Variables

The installer supports these environment variables:

| Variable | Default | Description |
|----------|---------|-------------|
| `INSTALL_PATH` | `/opt/ProjectGenius` | Installation directory |
| `FORCE` | `false` | Force reinstall existing components |
| `LOG_PATH` | `~/ProjectGenius_install.log` | Log file location |

Example:
```bash
sudo INSTALL_PATH=/custom/path FORCE=true LOG_PATH=/tmp/install.log bash install_projectgenius.sh
```

## Development

### Adding New Python Packages

Edit the `packages` array in the `setup_python_env()` function:

```bash
local packages=(
    "pygame"
    "streamlit"
    "your-new-package"
)
```

### Modifying Project Structure

Edit the `folders` array in the `create_project_structure()` function:

```bash
local folders=(
    "Models"
    "YourNewFolder"
)
```

## Comparison with Windows Version

| Feature | Windows (PowerShell) | Linux (Bash) |
|---------|---------------------|--------------|
| Package Manager | Chocolatey | dnf (yum) |
| Python Command | `python` | `python3` |
| Admin Check | `IsInRole(Administrator)` | `EUID -ne 0` |
| Desktop Shortcut | `.lnk` file | `.desktop` file |
| Path Separator | `\` | `/` |
| Virtual Env | `venv\Scripts\` | `venv/bin/` |

## License

[Your License Here]

## Support

For issues, questions, or contributions:
- Check the log file: `~/ProjectGenius_install.log`
- Review installation report: `/opt/ProjectGenius/Reports/installation_report.json`
- Open an issue on GitHub

## Credits

Ported from the original Windows PowerShell installer to Linux/Bash for cross-platform compatibility.
