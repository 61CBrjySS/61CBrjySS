# ProjectGenius - Complete Installation Guide

## Overview

ProjectGenius is a multi-component development environment that combines:
- **Python Backend** with Streamlit for web dashboards
- **Pygame** for game development
- **React Frontend** for modern web interfaces
- **Development Tools** (Git, Node.js, VS Code, Docker)

## System Requirements

### Windows 10/11
- **RAM**: 6GB minimum (8GB+ recommended)
- **Disk Space**: 10GB free minimum
- **Administrator Access**: Required
- **Internet Connection**: Required for package downloads

### Linux (Amazon Linux 2023 / Ubuntu / Debian)
- **RAM**: 4GB minimum (6GB+ recommended)
- **Disk Space**: 8GB free minimum
- **sudo Access**: Required
- **Internet Connection**: Required

## Installation

### Windows Installation

1. **Download the installer**:
   ```powershell
   # Save install_projectgenius.ps1 to your system
   ```

2. **Run as Administrator**:
   ```powershell
   # Right-click PowerShell -> Run as Administrator
   Set-ExecutionPolicy Bypass -Scope Process -Force
   .\install_projectgenius.ps1
   ```

3. **Custom Installation**:
   ```powershell
   # Custom installation path
   .\install_projectgenius.ps1 -InstallPath "D:\MyProjects\ProjectGenius"
   
   # Force reinstall
   .\install_projectgenius.ps1 -Force
   
   # Custom log location
   .\install_projectgenius.ps1 -LogPath "C:\Logs\install.log"
   ```

### Linux Installation

1. **Download and make executable**:
   ```bash
   chmod +x install_projectgenius.sh
   ```

2. **Run the installer**:
   ```bash
   sudo ./install_projectgenius.sh
   ```

3. **Custom Installation**:
   ```bash
   # Custom installation path
   sudo ./install_projectgenius.sh --install-path /opt/projectgenius
   
   # Force reinstall
   sudo ./install_projectgenius.sh --force
   
   # Skip specific components
   sudo ./install_projectgenius.sh --skip-docker
   ```

## Project Structure

```
ProjectGenius/
├── Core/                   # Python Streamlit application
│   ├── main_app.py        # Main Streamlit dashboard
│   └── modules/           # Additional Python modules
├── Game/                   # Pygame game files
│   ├── main_game.py       # Main game entry point
│   └── assets/            # Game assets (sprites, sounds)
├── Frontend/               # React web application
│   ├── src/               # React source code
│   ├── public/            # Static assets
│   └── package.json       # Node.js dependencies
├── Templates/              # Project templates
├── Generated/              # Auto-generated files
├── Configs/                # Configuration files
├── Logs/                   # Application logs
├── Reports/                # Installation and runtime reports
├── venv/                   # Python virtual environment
├── start_projectgenius.bat # Windows launcher
├── start_projectgenius.sh  # Linux launcher
└── README.md              # This file
```

## Usage

### Windows

**Option 1: Desktop Shortcut**
- Double-click the "ProjectGenius" shortcut on your desktop
- Select from the interactive menu

**Option 2: Command Line**
```powershell
cd C:\ProjectGenius
.\start_projectgenius.bat
```

### Linux

**Option 1: Command Line**
```bash
cd ~/ProjectGenius
./start_projectgenius.sh
```

**Option 2: Direct Launch**
```bash
# Launch Streamlit app
~/ProjectGenius/start_projectgenius.sh --streamlit

# Launch Pygame
~/ProjectGenius/start_projectgenius.sh --game

# Launch React frontend
~/ProjectGenius/start_projectgenius.sh --react
```

## Components

### 1. Streamlit Dashboard (Core/main_app.py)
- Web-based dashboard interface
- Access at: `http://localhost:8501`
- Features:
  - Project overview
  - Game launcher integration
  - Configuration management

### 2. Pygame Application (Game/main_game.py)
- Desktop game window
- 640x480 resolution (configurable)
- Event-driven architecture

### 3. React Frontend (Frontend/)
- Modern web interface
- Development server: `http://localhost:3000`
- Production build support

## Development

### Python Development

```bash
# Activate virtual environment
# Windows:
C:\ProjectGenius\venv\Scripts\activate

# Linux:
source ~/ProjectGenius/venv/bin/activate

# Install additional packages
pip install package-name

# Run Streamlit app
streamlit run Core/main_app.py
```

### React Development

```bash
cd Frontend
npm start              # Development server
npm run build          # Production build
npm test              # Run tests
```

### Adding Python Dependencies

Edit `requirements.txt` and run:
```bash
pip install -r requirements.txt
```

Current dependencies:
- pygame
- streamlit
- openai
- pandas
- matplotlib
- requests
- cryptography
- pyarrow

## Configuration

### Environment Variables

Create a `.env` file in the project root:

```env
# API Keys
OPENAI_API_KEY=your_api_key_here

# Paths
PROJECT_ROOT=/path/to/ProjectGenius
LOG_LEVEL=INFO

# Ports
STREAMLIT_PORT=8501
REACT_PORT=3000
```

### Streamlit Configuration

Edit `~/.streamlit/config.toml`:

```toml
[server]
port = 8501
enableCORS = false

[theme]
primaryColor = "#F63366"
backgroundColor = "#FFFFFF"
secondaryBackgroundColor = "#F0F2F6"
textColor = "#262730"
font = "sans serif"
```

## Troubleshooting

### Windows Issues

**Issue: "Script execution is disabled"**
```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force
```

**Issue: "Python not found"**
- Ensure Python is in PATH
- Restart PowerShell after installation
- Check: `python --version`

**Issue: "npm not found"**
- Restart PowerShell after Node.js installation
- Check: `node --version` and `npm --version`

### Linux Issues

**Issue: "Permission denied"**
```bash
chmod +x install_projectgenius.sh
sudo ./install_projectgenius.sh
```

**Issue: "Python3 not found"**
```bash
# Amazon Linux 2023
sudo dnf install python3 python3-pip -y

# Ubuntu/Debian
sudo apt-get update
sudo apt-get install python3 python3-pip python3-venv -y
```

**Issue: "Node.js not found"**
```bash
# Amazon Linux 2023
sudo dnf install nodejs -y

# Ubuntu/Debian
curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash -
sudo apt-get install -y nodejs
```

### Common Issues

**Issue: Port already in use**
```bash
# Find process using port 8501
# Windows:
netstat -ano | findstr :8501

# Linux:
lsof -i :8501

# Kill the process or change port in config
```

**Issue: Virtual environment activation fails**
- Ensure venv was created successfully
- Check Python installation
- Recreate venv: `python -m venv venv`

## Uninstallation

### Windows
```powershell
# Run uninstaller
.\uninstall_projectgenius.ps1

# Manual removal
Remove-Item -Recurse -Force C:\ProjectGenius
```

### Linux
```bash
# Run uninstaller
sudo ./uninstall_projectgenius.sh

# Manual removal
sudo rm -rf ~/ProjectGenius
```

## Logs

Installation and runtime logs are stored in:
- **Windows**: `C:\ProjectGenius\Logs\`
- **Linux**: `~/ProjectGenius/Logs/`

Installation report:
- `Reports/installation_report.json`

## Security Considerations

1. **Administrator/sudo Access**: Required for system-wide package installation
2. **API Keys**: Store in `.env` file, never commit to version control
3. **Firewall**: Ensure ports 8501 and 3000 are accessible if needed
4. **Updates**: Regularly update dependencies for security patches

## Updates

### Update Python Packages
```bash
source venv/bin/activate  # Linux
# or
venv\Scripts\activate     # Windows

pip install --upgrade pip
pip install --upgrade -r requirements.txt
```

### Update Node.js Packages
```bash
cd Frontend
npm update
npm audit fix
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

[Specify your license here]

## Support

For issues and questions:
- Check the Troubleshooting section
- Review logs in `Logs/` directory
- Check installation report in `Reports/installation_report.json`

## Version History

- **v1.0.0** (Initial Release)
  - Windows PowerShell installer
  - Linux bash installer
  - Streamlit + Pygame + React integration
  - Interactive launcher menus

---

**Last Updated**: November 10, 2025
