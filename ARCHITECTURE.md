# ProjectGenius - Architecture Documentation

## System Overview

ProjectGenius is a multi-component development environment designed to support rapid prototyping and development across different platforms and technologies.

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                     ProjectGenius System                     │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │   Streamlit  │  │    Pygame    │  │    React     │      │
│  │   Dashboard  │  │  Application │  │   Frontend   │      │
│  │              │  │              │  │              │      │
│  │  Port: 8501  │  │   Desktop    │  │  Port: 3000  │      │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘      │
│         │                 │                  │               │
│         └─────────────────┴──────────────────┘               │
│                           │                                  │
│                  ┌────────▼────────┐                         │
│                  │  Python Virtual │                         │
│                  │   Environment   │                         │
│                  │     (venv)      │                         │
│                  └────────┬────────┘                         │
│                           │                                  │
│         ┌─────────────────┼─────────────────┐               │
│         │                 │                 │               │
│    ┌────▼────┐      ┌────▼────┐      ┌────▼────┐          │
│    │  Core   │      │  Game   │      │Frontend │          │
│    │ Modules │      │ Assets  │      │  Build  │          │
│    └─────────┘      └─────────┘      └─────────┘          │
│                                                               │
│  ┌───────────────────────────────────────────────────────┐  │
│  │              Shared Resources                         │  │
│  ├───────────────────────────────────────────────────────┤  │
│  │  • Configs/  - Configuration files                    │  │
│  │  • Logs/     - Application logs                       │  │
│  │  • Templates/- Project templates                      │  │
│  │  • Generated/- Auto-generated files                   │  │
│  │  • Reports/  - System reports                         │  │
│  └───────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

## Component Details

### 1. Streamlit Dashboard (Core/)

**Purpose**: Web-based control panel and dashboard interface

**Technology Stack**:
- Python 3.x
- Streamlit framework
- Pandas for data manipulation
- Matplotlib for visualization

**Key Features**:
- Central control interface
- Launch other components
- Configuration management
- Real-time monitoring
- Data visualization

**Entry Point**: `Core/main_app.py`

**Dependencies**:
```python
streamlit
pandas
matplotlib
openai
requests
python-dotenv
```

**Port**: 8501 (configurable)

### 2. Pygame Application (Game/)

**Purpose**: Desktop game/interactive application

**Technology Stack**:
- Python 3.x
- Pygame library
- Event-driven architecture

**Key Features**:
- 640x480 window (configurable)
- 60 FPS game loop
- Event handling system
- Asset management
- Extensible game logic

**Entry Point**: `Game/main_game.py`

**Dependencies**:
```python
pygame
```

**Structure**:
```
Game/
├── main_game.py      # Main entry point
├── assets/           # Game assets
│   ├── sprites/      # Image files
│   ├── sounds/       # Audio files
│   └── fonts/        # Font files
└── modules/          # Game modules
    ├── player.py     # Player logic
    ├── enemies.py    # Enemy logic
    └── levels.py     # Level management
```

### 3. React Frontend (Frontend/)

**Purpose**: Modern web interface

**Technology Stack**:
- React 18.x
- Node.js
- npm package manager
- Create React App

**Key Features**:
- Component-based architecture
- Hot module replacement
- Production build optimization
- Modern ES6+ JavaScript

**Entry Point**: `Frontend/src/index.js`

**Development Server**: Port 3000

**Structure**:
```
Frontend/
├── public/           # Static assets
│   ├── index.html
│   └── favicon.ico
├── src/              # Source code
│   ├── App.js        # Main component
│   ├── index.js      # Entry point
│   ├── components/   # React components
│   └── styles/       # CSS files
├── package.json      # Dependencies
└── build/            # Production build
```

## Data Flow

### 1. User Interaction Flow

```
User Input
    │
    ├─→ Streamlit Dashboard
    │       │
    │       ├─→ Launch Pygame
    │       ├─→ View Reports
    │       └─→ Configure Settings
    │
    ├─→ Pygame Application
    │       │
    │       └─→ Game Events → Game Logic → Render
    │
    └─→ React Frontend
            │
            └─→ API Calls → State Updates → Re-render
```

### 2. Configuration Flow

```
.env File
    │
    ├─→ Environment Variables
    │       │
    │       ├─→ Streamlit Config
    │       ├─→ API Keys
    │       └─→ Port Settings
    │
    └─→ Configs/
            │
            ├─→ app_config.json
            ├─→ game_config.json
            └─→ frontend_config.json
```

### 3. Logging Flow

```
Application Events
    │
    ├─→ Python Logging
    │       │
    │       └─→ Logs/streamlit.log
    │           Logs/game.log
    │
    ├─→ Console Output
    │       │
    │       └─→ Terminal/PowerShell
    │
    └─→ Error Tracking
            │
            └─→ Logs/errors.log
```

## Installation Architecture

### Installation Process Flow

```
1. Environment Check
   ├─→ OS Detection
   ├─→ RAM Check
   ├─→ Disk Space Check
   └─→ Existing Tools Check

2. System Packages
   ├─→ Package Manager Detection
   ├─→ Python Installation
   ├─→ Node.js Installation
   ├─→ Git Installation
   └─→ Docker Installation (optional)

3. Project Structure
   ├─→ Create Directories
   ├─→ Set Permissions
   └─→ Initialize Git (optional)

4. Python Environment
   ├─→ Create Virtual Environment
   ├─→ Upgrade pip
   └─→ Install Python Packages

5. React Setup
   ├─→ Create React App
   └─→ Install npm Packages

6. Application Files
   ├─→ Create Python Scripts
   ├─→ Create Config Files
   └─→ Create Launcher Scripts

7. Finalization
   ├─→ Create Desktop Shortcuts
   ├─→ Generate Installation Report
   └─→ Display Success Message
```

## Security Architecture

### 1. Credential Management

```
Secrets Storage
    │
    ├─→ .env File (gitignored)
    │       │
    │       ├─→ API Keys
    │       ├─→ Database URLs
    │       └─→ Tokens
    │
    └─→ Environment Variables
            │
            └─→ System-level secrets
```

### 2. Access Control

- **File Permissions**: Proper Unix permissions on sensitive files
- **Virtual Environment**: Isolated Python dependencies
- **No Hardcoded Secrets**: All secrets in .env
- **Gitignore**: Prevents committing sensitive data

### 3. Network Security

- **Local Development**: Default to localhost
- **Firewall Rules**: Configure as needed
- **HTTPS**: Enable for production
- **CORS**: Configure appropriately

## Scalability Considerations

### Horizontal Scaling

```
Load Balancer
    │
    ├─→ Streamlit Instance 1
    ├─→ Streamlit Instance 2
    └─→ Streamlit Instance N
```

### Vertical Scaling

- Increase RAM allocation
- Add CPU cores
- Optimize database queries
- Implement caching

### Containerization

```
Docker Compose
    │
    ├─→ Streamlit Container
    ├─→ React Container (nginx)
    ├─→ Database Container
    └─→ Redis Cache Container
```

## Deployment Architecture

### Development Environment

```
Local Machine
    │
    ├─→ Streamlit (localhost:8501)
    ├─→ React Dev Server (localhost:3000)
    └─→ Pygame (Desktop)
```

### Production Environment

```
Cloud Server
    │
    ├─→ Nginx Reverse Proxy
    │       │
    │       ├─→ Streamlit (gunicorn)
    │       └─→ React (static build)
    │
    ├─→ Database Server
    └─→ File Storage
```

## Monitoring and Observability

### Logging Strategy

1. **Application Logs**: `Logs/` directory
2. **Error Logs**: Separate error tracking
3. **Access Logs**: Web server logs
4. **Performance Logs**: Timing and metrics

### Metrics to Track

- Response times
- Error rates
- Resource usage (CPU, RAM)
- Active users
- Request counts

## Backup and Recovery

### Backup Strategy

```
Backup Schedule
    │
    ├─→ Daily: Application data
    ├─→ Weekly: Full system backup
    └─→ Monthly: Archive backup
```

### Recovery Procedures

1. **Data Recovery**: Restore from backups
2. **System Recovery**: Reinstall from scripts
3. **Configuration Recovery**: Version-controlled configs

## Performance Optimization

### Python Optimization

- Use virtual environments
- Implement caching
- Optimize database queries
- Use async/await where appropriate

### React Optimization

- Code splitting
- Lazy loading
- Memoization
- Production builds

### Pygame Optimization

- Sprite groups
- Dirty rect rendering
- Asset preloading
- FPS limiting

## Technology Choices Rationale

### Why Streamlit?
- Rapid prototyping
- Python-native
- Built-in widgets
- Easy deployment

### Why Pygame?
- Simple API
- Cross-platform
- Active community
- Good for 2D games

### Why React?
- Component reusability
- Large ecosystem
- Virtual DOM performance
- Industry standard

## Future Architecture Considerations

### Potential Enhancements

1. **Microservices**: Split into independent services
2. **Message Queue**: Add RabbitMQ/Redis for async tasks
3. **API Gateway**: Centralized API management
4. **Service Mesh**: For complex deployments
5. **Kubernetes**: Container orchestration

### Migration Paths

- **Cloud Migration**: AWS, Azure, GCP
- **Serverless**: Lambda functions
- **Edge Computing**: CDN deployment
- **Mobile Apps**: React Native integration

---

**Document Version**: 1.0  
**Last Updated**: November 10, 2025  
**Maintained By**: ProjectGenius Team
