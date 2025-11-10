# ProjectGenius - Quick Start Guide

## 🚀 Installation (3 Steps)

### Step 1: Download
```bash
curl -O https://raw.githubusercontent.com/your-repo/projectgenius/main/install_projectgenius.sh
```

### Step 2: Make Executable
```bash
chmod +x install_projectgenius.sh
```

### Step 3: Install
```bash
sudo bash install_projectgenius.sh
```

That's it! ✅

---

## 🎮 Launch ProjectGenius

### Interactive Menu (Easiest)
```bash
sudo bash /opt/ProjectGenius/start_projectgenius.sh
```

### Direct Launch Options

**Pygame Game:**
```bash
/opt/ProjectGenius/venv/bin/python /opt/ProjectGenius/Game/main_game.py
```

**Streamlit Dashboard:**
```bash
/opt/ProjectGenius/venv/bin/streamlit run /opt/ProjectGenius/Core/main_app.py
```
→ Open browser: http://localhost:8501

**React Frontend:**
```bash
cd /opt/ProjectGenius/Frontend && npm start
```
→ Open browser: http://localhost:3000

---

## 📁 What Gets Installed?

```
/opt/ProjectGenius/
├── Core/           → Streamlit app
├── Game/           → Pygame game
├── Frontend/       → React app
├── venv/           → Python packages
├── Logs/           → Application logs
├── Reports/        → Installation info
└── Configs/        → Configuration files
```

---

## 🔧 Custom Installation

**Custom Path:**
```bash
sudo INSTALL_PATH=/home/user/MyProject bash install_projectgenius.sh
```

**Force Reinstall:**
```bash
sudo FORCE=true bash install_projectgenius.sh
```

**Custom Log:**
```bash
sudo LOG_PATH=/var/log/install.log bash install_projectgenius.sh
```

---

## 📊 Check Installation

**View Report:**
```bash
cat /opt/ProjectGenius/Reports/installation_report.json
```

**Check Logs:**
```bash
tail -f ~/ProjectGenius_install.log
```

---

## ❌ Uninstall

```bash
sudo rm -rf /opt/ProjectGenius
rm -f ~/Desktop/ProjectGenius.desktop
rm -f ~/ProjectGenius_install.log
```

---

## 🆘 Troubleshooting

**Permission Error?**
```bash
# Always use sudo
sudo bash install_projectgenius.sh
```

**Python Package Failed?**
```bash
# Install manually
/opt/ProjectGenius/venv/bin/pip install <package-name>
```

**React Won't Start?**
```bash
cd /opt/ProjectGenius/Frontend
rm -rf node_modules package-lock.json
npm install
```

**Pygame Won't Work?**
```bash
# Install SDL2 libraries
sudo dnf install -y SDL2-devel SDL2_image-devel SDL2_mixer-devel SDL2_ttf-devel
```

---

## 📦 Requirements

- **OS**: Amazon Linux 2023, RHEL 8+, CentOS 8+
- **RAM**: 6 GB minimum
- **Disk**: 10 GB free
- **Access**: Root/sudo privileges

---

## 🎯 Quick Commands Reference

| Action | Command |
|--------|---------|
| Install | `sudo bash install_projectgenius.sh` |
| Launch Menu | `sudo bash /opt/ProjectGenius/start_projectgenius.sh` |
| Run Game | `/opt/ProjectGenius/venv/bin/python /opt/ProjectGenius/Game/main_game.py` |
| Run Dashboard | `/opt/ProjectGenius/venv/bin/streamlit run /opt/ProjectGenius/Core/main_app.py` |
| Run Frontend | `cd /opt/ProjectGenius/Frontend && npm start` |
| View Report | `cat /opt/ProjectGenius/Reports/installation_report.json` |
| Check Logs | `tail -f ~/ProjectGenius_install.log` |
| Uninstall | `sudo rm -rf /opt/ProjectGenius` |

---

## 💡 Tips

1. **First Time?** Use the interactive menu - it's the easiest way
2. **Development?** Each component can run independently
3. **Logs?** Always check `~/ProjectGenius_install.log` if something fails
4. **Updates?** Run with `FORCE=true` to reinstall components

---

## 📚 More Information

- Full documentation: `README.md`
- PowerShell comparison: `COMPARISON.md`
- Installation log: `~/ProjectGenius_install.log`

---

**Happy Coding! 🎉**
