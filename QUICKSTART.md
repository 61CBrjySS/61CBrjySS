# ProjectGenius - Quick Start Guide

## 🚀 Quick Installation

### Linux (Amazon Linux 2023 / Ubuntu / Debian)

```bash
# 1. Make installer executable
chmod +x install_projectgenius.sh

# 2. Run installer
sudo ./install_projectgenius.sh

# 3. Launch ProjectGenius
~/ProjectGenius/start_projectgenius.sh
```

### Windows 10/11

```powershell
# 1. Open PowerShell as Administrator

# 2. Allow script execution
Set-ExecutionPolicy Bypass -Scope Process -Force

# 3. Run installer
.\install_projectgenius.ps1

# 4. Use desktop shortcut or run:
C:\ProjectGenius\start_projectgenius.bat
```

## 📦 What Gets Installed

### System Packages
- **Git** - Version control
- **Python 3** - Backend runtime
- **Node.js LTS** - Frontend runtime
- **Docker** - Containerization (optional)

### Python Packages
- pygame - Game development
- streamlit - Web dashboards
- openai - AI integration
- pandas - Data analysis
- matplotlib - Visualization
- requests - HTTP client
- cryptography - Security
- pyarrow - Data processing

### Applications
- **Streamlit Dashboard** - `http://localhost:8501`
- **Pygame Application** - Desktop game window
- **React Frontend** - `http://localhost:3000`

## 🎯 First Steps After Installation

### 1. Launch the Dashboard
```bash
# Linux
~/ProjectGenius/start_projectgenius.sh --streamlit

# Windows
C:\ProjectGenius\start_projectgenius.bat
# Then select option 2
```

### 2. Try the Game
```bash
# Linux
~/ProjectGenius/start_projectgenius.sh --game

# Windows
C:\ProjectGenius\start_projectgenius.bat
# Then select option 1
```

### 3. Start React Development
```bash
# Linux
cd ~/ProjectGenius/Frontend
npm start

# Windows
cd C:\ProjectGenius\Frontend
npm start
```

## 🔧 Common Commands

### Activate Python Environment
```bash
# Linux
source ~/ProjectGenius/venv/bin/activate

# Windows
C:\ProjectGenius\venv\Scripts\activate
```

### Install Additional Python Packages
```bash
# After activating venv
pip install package-name
pip freeze > requirements.txt
```

### Update Node Packages
```bash
cd Frontend
npm update
npm audit fix
```

## 📁 Project Structure

```
ProjectGenius/
├── Core/                   # Streamlit app
│   └── main_app.py        # Main dashboard
├── Game/                   # Pygame app
│   └── main_game.py       # Game entry point
├── Frontend/               # React app
│   ├── src/               # Source code
│   └── package.json       # Dependencies
├── venv/                   # Python virtual env
├── Logs/                   # Application logs
├── Configs/                # Configuration files
└── Reports/                # Installation reports
```

## 🐛 Troubleshooting

### "Command not found" errors
```bash
# Linux - Reload shell
source ~/.bashrc

# Windows - Restart PowerShell
```

### Port already in use
```bash
# Linux - Find and kill process
lsof -i :8501
kill -9 <PID>

# Windows - Find and kill process
netstat -ano | findstr :8501
taskkill /PID <PID> /F
```

### Python packages not found
```bash
# Ensure venv is activated
source ~/ProjectGenius/venv/bin/activate  # Linux
C:\ProjectGenius\venv\Scripts\activate    # Windows

# Reinstall packages
pip install -r requirements.txt
```

## 🔄 Updating

### Update Python Packages
```bash
source venv/bin/activate
pip install --upgrade pip
pip install --upgrade -r requirements.txt
```

### Update Node Packages
```bash
cd Frontend
npm update
```

## 🗑️ Uninstallation

### Linux
```bash
sudo ./uninstall_projectgenius.sh
```

### Windows
```powershell
# Run as Administrator
.\uninstall_projectgenius.ps1
```

## 📚 Next Steps

1. **Read the full README.md** for detailed documentation
2. **Configure your environment** - Copy `.env.template` to `.env`
3. **Explore the code** - Check out `Core/main_app.py` and `Game/main_game.py`
4. **Customize** - Modify the applications to fit your needs
5. **Build** - Create your own features and modules

## 🆘 Getting Help

- Check logs in `Logs/` directory
- Review installation report in `Reports/installation_report.json`
- Ensure all prerequisites are installed
- Try running with `--force` flag to reinstall

## 🎉 You're Ready!

ProjectGenius is now installed and ready to use. Start building amazing things!

---

**Quick Links:**
- Full Documentation: [README.md](README.md)
- Installation Logs: `~/projectgenius_install.log` (Linux) or `%USERPROFILE%\ProjectGenius_install.log` (Windows)
- Project Directory: `~/ProjectGenius` (Linux) or `C:\ProjectGenius` (Windows)
