<#
.SYNOPSIS
AI System Optimizer - Suite complète d'optimisation et maintenance système
.DESCRIPTION
Version 3.0 - Outil tout-en-un pour la maintenance, surveillance et optimisation des systèmes Windows
Fonctionnalités clés :
- Analyse intelligente du système
- Correction automatique des problèmes
- Surveillance en temps réel
- Rapports détaillés
- Intégration d'IA pour les diagnostics (Fonctionnalité future)
.NOTES
Version : 3.0.0
Auteur : Votre Nom
OS Requis : Windows 10/11, Windows Server 2016+
PowerShell : 5.1 ou ultérieur
Licence : MIT
#>

#region Initialisation
param (
    [switch]$AutoMode,
    [switch]$Silent,
    [string]$ConfigFile = "$PSScriptRoot\config.json"
)

#region Préférences d'exécution
# Configuration des préférences pour la gestion des erreurs et des flux de sortie
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
$VerbosePreference = if ($Silent) { "SilentlyContinue" } else { "Continue" }
#endregion

#region Variables Globales
# Initialisation des variables globales pour stocker l'état du système, les données de rapport et les informations d'analyse.
$global:StartTime = Get-Date
$global:ReportData = [System.Collections.Generic.List[object]]::new()
$global:SystemHealth = @{
    Security = "Unknown"
    Performance = "Unknown"
    Stability = "Unknown"
    Cleanliness = "Unknown"
    Network = "Unknown"
}
$global:SystemAnalysis = @{
    InitialSystemInfo = @{
        OS = $null
        CPU = $null
        RAMTotalGB = $null
        Disks = @()
        PythonVersions = @{}
    }
    Performance = @{
        CPUUsageCurrent = $null
        MemoryUsageCurrent = $null
        HighCPUProcesses = @()
        HighMemoryProcesses = @()
    }
    Security = @{
        AntivirusEnabled = $null
        FirewallEnabled = $null
    }
    Updates = @{
        Windows = @{} # Détails sur les mises à jour Windows
        Python = @{} # Détails sur les mises à jour Python
    }
    DiskSpace = @{
        TotalGB = $null
        FreeGB = $null
        FreePercent = $null
    }
    Network = @{
        ConnectivityStatus = "Unknown"
        Adapters = @() # Informations sur les cartes réseau
    }
}
#endregion

#region Configuration des Chemins
# Définition des chemins pour les logs, rapports, backups et fichiers temporaires.
$global:Paths = @{
    Logs = "$env:ProgramData\AISystemOptimizer\Logs"
    Reports = "$env:ProgramData\AISystemOptimizer\Reports"
    Backups = "$env:ProgramData\AISystemOptimizer\Backups"
    Temp = "$env:ProgramData\AISystemOptimizer\Temp"
}

# Création des répertoires nécessaires s'ils n'existent pas.
foreach ($path in $global:Paths.Values) {
    if (-not (Test-Path $path)) {
        try {
            New-Item -Path $path -ItemType Directory -Force | Out-Null
        } catch {
            Write-Host "Erreur lors de la création du répertoire '$path': $_" -ForegroundColor Red
            exit 1 # Arrêter le script en cas d'échec critique
        }
    }
}
#endregion

#region Gestion du Fichier de Log
# Configuration du fichier de log avec rotation pour éviter qu'il ne devienne trop volumineux.
$global:LogFile = Join-Path $global:Paths.Logs "Optimizer_$(Get-Date -Format 'yyyyMMdd').log"
$LogFileSizeLimitMB = 5

if (Test-Path $global:LogFile) {
    try {
        if ((Get-Item $global:LogFile).Length / 1MB -gt $LogFileSizeLimitMB) {
            $archiveLogFile = Join-Path $global:Paths.Logs "Optimizer_$(Get-Date -Format 'yyyyMMdd_HHmmss').log"
            Move-Item $global:LogFile $archiveLogFile -Force
        }
    } catch {
        Write-Warning "Erreur lors de la gestion du fichier de log: $_"
    }
}
#endregion

#region Chargement de la Configuration
# Tentative de chargement de la configuration depuis un fichier JSON. Si le fichier n'existe pas ou est corrompu, des valeurs par défaut sont utilisées et enregistrées.
$defaultConfig = @{
    EnableAI = $true
    AutoFix = $false
    ScanDepth = "Standard"
    ReportLevel = "Detailed"
    ExcludedItems = @()
    NotificationEmail = $null
    PerformanceThresholdCPU = 80
    PerformanceThresholdMemory = 80
    DiskSpaceThreshold = 15
    TopProcessCount = 5
}

if (Test-Path $ConfigFile) {
    try {
        $global:Config = Get-Content $ConfigFile -Raw | ConvertFrom-Json
        # Vérification de la présence des clés de configuration essentielles
        foreach ($key in $defaultConfig.Keys) {
            if (-not $global:Config.PSObject.Properties.Name.Contains($key)) {
                $global:Config | Add-Member -MemberType NoteProperty -Name $key -Value $defaultConfig[$key] -Force
                Write-Warning "Clé de configuration manquante '$key'. Utilisation de la valeur par défaut: '$($defaultConfig[$key])'."
            }
        }
    } catch {
        Write-Warning "Erreur lors du chargement de la configuration depuis '$ConfigFile': $_. Utilisation des valeurs par défaut."
        $global:Config = [PSCustomObject]$defaultConfig
        try {
            $global:Config | ConvertTo-Json -Depth 10 | Out-File $ConfigFile -Force
            Write-Host "Configuration par défaut enregistrée dans '$ConfigFile'." -ForegroundColor Yellow
        } catch {
            Write-Error "Erreur lors de l'enregistrement de la configuration par défaut: $_"
            exit 1
        }
    }
} else {
    $global:Config = [PSCustomObject]$defaultConfig
    try {
        $global:Config | ConvertTo-Json -Depth 10 | Out-File $ConfigFile -Force
        Write-Host "Fichier de configuration créé avec les valeurs par défaut dans '$ConfigFile'." -ForegroundColor Yellow
    } catch {
        Write-Error "Erreur lors de la création du fichier de configuration: $_"
        exit 1
    }
}
#endregion

#region Collecte des Informations Initiales du Système
# Collecte des informations de base sur le système d'exploitation, le processeur et la mémoire.
try {
    $osInfo = Get-WmiObject -Class Win32_OperatingSystem | Select-Object Caption
    $global:SystemAnalysis.InitialSystemInfo.OS = $osInfo.Caption
    Write-Verbose "Informations OS collectées: $($osInfo.Caption)"

    $cpuInfo = Get-WmiObject -Class Win32_Processor | Select-Object Name
    $global:SystemAnalysis.InitialSystemInfo.CPU = $cpuInfo.Name
    Write-Verbose "Informations CPU collectées: $($cpuInfo.Name)"

    $ramInfo = Get-WmiObject -Class Win32_ComputerSystem | Select-Object TotalPhysicalMemory
    $global:SystemAnalysis.InitialSystemInfo.RAMTotalGB = [int]($ramInfo.TotalPhysicalMemory / 1GB)
    Write-Verbose "Informations RAM collectées: $($global:SystemAnalysis.InitialSystemInfo.RAMTotalGB) GB"
} catch {
    Write-Warning "Erreur lors de la collecte des informations initiales du système: $_"
}

# Collecte des informations sur les disques logiques (type 3 = disque fixe).
try {
    $disksInfo = Get-WmiObject -Class Win32_LogicalDisk | Where-Object {$_.DriveType -eq 3} | Select-Object DeviceID, Size, FreeSpace
    $global:SystemAnalysis.InitialSystemInfo.Disks = $disksInfo | ForEach-Object {
        [PSCustomObject] @{
            DeviceID = $_.DeviceID
            SizeGB = [math]::Round($_.Size / 1GB, 2)
            FreeSpaceGB = [math]::Round($_.FreeSpace / 1GB, 2)
            FreePercent = if ($_.Size -gt 0) { [math]::Round(($_.FreeSpace / $_.Size) * 100, 2) } else { 0 }
        }
    }
    Write-Verbose "Informations sur les disques collectées."
} catch {
    Write-Warning "Erreur lors de la collecte des informations sur les disques: $_"
}

# Collecte des versions de Python installées en utilisant la fonction dédiée.
try {
    $global:SystemAnalysis.InitialSystemInfo.PythonVersions = Get-InstalledPythonVersions
    Write-Verbose "Versions de Python installées collectées: $($global:SystemAnalysis.InitialSystemInfo.PythonVersions | Out-String)"
} catch {
    Write-Warning "Erreur lors de la collecte des versions de Python: $_"
}

Write-Verbose "Informations initiales du système collectées."
#endregion

#endregion

#region Fonctions principales
function Write-OptimizerLog {
    param(
        [Parameter(Mandatory=$true)]
        [string]$Message,
        [ValidateSet('INFO','WARNING','ERROR','DEBUG','SUCCESS')]
        [string]$Level = "INFO",
        [switch]$NoConsole,
        [switch]$AddToReport
    )

    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss.fff"
    $logEntry = "[$timestamp][$Level] $Message"

    try {
        Add-Content -Path $global:LogFile -Value $logEntry -ErrorAction Stop
    } catch {
        if (-not $Silent) {
            Write-Host "Échec de l'écriture dans le journal: $_" -ForegroundColor Red
        }
    }

    if (-not $NoConsole -and -not $Silent) {
        switch ($Level) {
            "ERROR" { Write-Host $logEntry -ForegroundColor Red }
            "WARNING" { Write-Host $logEntry -ForegroundColor Yellow }
            "SUCCESS" { Write-Host $logEntry -ForegroundColor Green }
            "DEBUG" { Write-Host $logEntry -ForegroundColor Gray }
            default { Write-Host $logEntry -ForegroundColor Cyan }
        }
    }

    if ($AddToReport) {
        $global:ReportData.Add([PSCustomObject] @{
            Timestamp = $timestamp
            Level = $Level
            Message = $Message
            Module = (Get-PSCallStack)[1].Command
        })
    }
}

function Get-InstalledPythonVersions {
    $pythonVersions = @{}
    # Vérifier les installations standard
    if (Test-Path "C:\") {
        Get-ChildItem -Path "C:\Python*" -Directory -ErrorAction SilentlyContinue | ForEach-Object {
            if ($_.Name -match "^Python(\d+)(\d+)?$") {
                $version = $_.Name.Substring(6)
                $pythonVersions[$_.FullName] = $version
            }
        }
    }
    # Vérifier les installations via py.exe (Python Launcher)
    try {
        $pyOutput = & py --list 2>&1
        if ($pyOutput) {
            $pyOutput | ForEach-Object {
                if ($_ -match "^\s*-(\d+\.\d+)") {
                    $version = $matches[1]
                    $pythonVersions["py_$version"] = $version
                }
            }
        }
    } catch {
        Write-Verbose "Erreur lors de la récupération des versions Python via 'py.exe': $_"
    }
    return $pythonVersions
}

function Invoke-SystemHealthCheck {
    [CmdletBinding()]
    param(
        [ValidateSet('Full','Quick','Custom')]
        [string]$ScanType = "Full",
        [switch]$AutoRepair
    )

    begin {
        Write-OptimizerLog "Début de l'analyse de santé système ($ScanType)" -Level INFO -AddToReport
        $scanResults = @()
        $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
    }

    process {
        try {
            # Exécution des vérifications en fonction du type d'analyse
            if ($ScanType -in ("Full", "Quick", "Custom")) {
                $securityCheck = Test-SystemSecurity -ScanType $ScanType
                $scanResults += $securityCheck

                $perfCheck = Test-SystemPerformance -ScanType $ScanType
                $scanResults += $perfCheck

                $stabilityCheck = Test-SystemStability -ScanType $ScanType
                $scanResults += $stabilityCheck

                $cleanCheck = Test-SystemCleanliness -ScanType $ScanType
                $scanResults += $cleanCheck

                $updateCheck = Test-SystemUpdates -ScanType $ScanType
                $scanResults += $updateCheck

                $networkCheck = Test-NetworkConnectivity
                $scanResults += $networkCheck
            } else {
                Write-Warning "Type d'analyse '$ScanType' non reconnu. Exécution de l'analyse 'Full'."
                $securityCheck = Test-SystemSecurity -ScanType "Full"
                $scanResults += $securityCheck

                $perfCheck = Test-SystemPerformance -ScanType "Full"
                $scanResults += $perfCheck

                $stabilityCheck = Test-SystemStability -ScanType "Full"
                $scanResults += $stabilityCheck

                $cleanCheck = Test-SystemCleanliness -ScanType "Full"
                $scanResults += $cleanCheck

                $updateCheck = Test-SystemUpdates -ScanType "Full"
                $scanResults += $updateCheck

                $networkCheck = Test-NetworkConnectivity
                $scanResults += $networkCheck
            }

            if ($AutoRepair -or $global:Config.AutoFix) {
                $repairResults = Repair-SystemIssues -Issues $scanResults
                $scanResults += $repairResults
            }

            Update-SystemHealthStatus -Results $scanResults

            return $scanResults
        } catch {
            Write-OptimizerLog "Échec de l'analyse de santé: $_" -Level ERROR -AddToReport
            throw $_
        }
    }

    end {
        $stopwatch.Stop()
        Write-OptimizerLog "Analyse de santé terminée en $($stopwatch.Elapsed.TotalSeconds) secondes" -Level INFO -AddToReport
    }
}

function Test-SystemSecurity {
    param([string]$ScanType)

    $result = [PSCustomObject] @{
        Category = "Security"
        SubCategory = "General"
        Status = "Unknown"
        Issues = @()
        Metrics = @{}
        Timestamp = Get-Date
    }

    try {
        Write-OptimizerLog "Début de l'analyse de sécurité ($ScanType)" -Level INFO

        # Test d'antivirus
        try {
            $avStatus = Get-MpComputerStatus
            if (-not $avStatus.AntivirusEnabled) {
                $result.Issues += "Antivirus désactivé"
                $result.Status = "Critical"
                $result.Metrics.AntivirusEnabled = $false
            } else {
                $result.Metrics.AntivirusEnabled = $true
            }
        } catch {
            Write-Warning "Impossible de vérifier l'état de l'antivirus: $_"
            $result.Metrics.AntivirusCheckError = $_.Exception.Message
        }

        # Vérification des pare-feu
        try {
            $fwProfiles = Get-NetFirewallProfile | Where-Object { $_.Enabled -eq $false }
            if ($fwProfiles) {
                $disabledProfiles = $fwProfiles.Name -join ', '
                $result.Issues += "Pare-feu désactivé sur les profils: $disabledProfiles"
                $result.Status = if ($result.Status -ne "Critical") { "Warning" } else { $result.Status }
                $result.Metrics.FirewallEnabled = $false
                $result.Metrics.DisabledFirewallProfiles = $disabledProfiles
            } else {
                $result.Metrics.FirewallEnabled = $true
            }
        } catch {
            Write-Warning "Impossible de vérifier l'état du pare-feu: $_"
            $result.Metrics.FirewallCheckError = $_.Exception.Message
        }

        # Autres vérifications de sécurité en fonction du ScanType
        if ($ScanType -eq "Full") {
            # Vérification de l'état de l'UAC (User Account Control)
            try {
                $uacLevel = Get-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" -Name ConsentPromptBehaviorAdmin | Select-Object -ExpandProperty ConsentPromptBehaviorAdmin
                if ($uacLevel -lt 5) {
                    $result.Issues += "Le contrôle de compte d'utilisateur (UAC) est potentiellement configuré à un niveau moins sécurisé (Niveau: $uacLevel)."
                    $result.Status = if ($result.Status -ne "Critical") { "Warning" } else { $result.Status }
                    $result.Metrics.UACLevel = $uacLevel
                } else {
                    $result.Metrics.UACLevel = $uacLevel
                }
            } catch {
                Write-Warning "Impossible de vérifier l'état de l'UAC: $_"
                $result.Metrics.UACCheckError = $_.Exception.Message
            }
        }

        if ($result.Issues.Count -eq 0) {
            $result.Status = "Healthy"
            $result.Metrics.Message = "Aucun problème de sécurité critique détecté"
        }

        return $result
    } catch {
        Write-OptimizerLog "Erreur lors de l'analyse de sécurité: $_" -Level ERROR
        $result.Status = "Error"
        $result.Issues += "Échec de l'analyse: $_"
        return $result
    }
}

function Test-SystemPerformance {
    param([string]$ScanType)

    $result = [PSCustomObject] @{
        Category = "Performance"
        SubCategory = "General"
        Status = "Unknown"
        Issues = @()
        Metrics = @{}
        Timestamp = Get-Date
    }

    try {
        Write-OptimizerLog "Début de l'analyse des performances ($ScanType)" -Level INFO

        # Collecte des métriques de CPU et mémoire
        try {
            $cpuCounter = Get-Counter '\Processor(_Total)\% Processor Time' -SampleInterval 1 -MaxSamples 1 -ErrorAction SilentlyContinue
            $memCounter = Get-Counter '\Memory\% Committed Bytes In Use' -SampleInterval 1 -MaxSamples 1 -ErrorAction SilentlyContinue

            if ($cpuCounter -and $cpuCounter.CounterSamples) {
                $global:SystemAnalysis.Performance.CPUUsageCurrent = [math]::Round(($cpuCounter.CounterSamples | Select-Object -ExpandProperty CookedValue), 2)
                $result.Metrics.CPUUsage = $global:SystemAnalysis.Performance.CPUUsageCurrent
            } else {
                Write-Warning "Impossible de récupérer l'utilisation du CPU."
                $result.Metrics.CPUUsage = "N/A"
            }

            if ($memCounter -and $memCounter.CounterSamples) {
                $global:SystemAnalysis.Performance.MemoryUsageCurrent = [math]::Round(($memCounter.CounterSamples | Select-Object -ExpandProperty CookedValue), 2)
                $result.Metrics.MemoryUsage = $global:SystemAnalysis.Performance.MemoryUsageCurrent
            } else {
                Write-Warning "Impossible de récupérer l'utilisation de la mémoire."
                $result.Metrics.MemoryUsage = "N/A"
            }

            If ($global:SystemAnalysis.Performance.CPUUsageCurrent -gt $global:Config.PerformanceThresholdCPU -or $global:SystemAnalysis.Performance.MemoryUsageCurrent -gt $global:Config.PerformanceThresholdMemory) {
                $result.Status = "Warning"
                If ($global:SystemAnalysis.Performance.CPUUsageCurrent -gt ($global:Config.PerformanceThresholdCPU + 10)) {
                    $result.Issues += "Utilisation CPU élevée: $($global:SystemAnalysis.Performance.CPUUsageCurrent)%"
                    $result.Status = "Critical"
                }
                If ($global:SystemAnalysis.Performance.MemoryUsageCurrent -gt ($global:Config.PerformanceThresholdMemory + 10)) {
                    $result.Issues += "Utilisation mémoire élevée: $($global:SystemAnalysis.Performance.MemoryUsageCurrent)%"
                    $result.Status = if ($result.Status -ne "Critical") { "Critical" } else { $result.Status }
                }
            } else {
                $result.Status = "Healthy"
                $result.Metrics.Message = "Performances système dans les normes"
            }
        } catch {
            Write-Warning "Erreur lors de la collecte des métriques de performance: $_"
            $result.Metrics.PerformanceCheckError = $_.Exception.Message
        }

        # Collecte des informations sur les processus gourmands en ressources (si ScanType est Full)
        if ($ScanType -eq "Full") {
            try {
                $topCPUProcesses = Get-Process | Sort-Object CPU -Descending | Select-Object -First $global:Config.TopProcessCount | Select-Object ProcessName, CPU, Id
                $global:SystemAnalysis.Performance.HighCPUProcesses = $topCPUProcesses
                $result.Metrics.TopCPUProcesses = $topCPUProcesses

                $topMemoryProcesses = Get-Process | Sort-Object WS -Descending | Select-Object -First $global:Config.TopProcessCount | Select-Object ProcessName, @{Name="WorkingSetMB";Expression={[math]::Round($_.WorkingSet64 / 1MB, 2)}}, Id
                $global:SystemAnalysis.Performance.HighMemoryProcesses = $topMemoryProcesses
                $result.Metrics.TopMemoryProcesses = $topMemoryProcesses
            } catch {
                Write-Warning "Erreur lors de la collecte des informations sur les processus: $_"
                $result.Metrics.ProcessCollectionError = $_.Exception.Message
            }
        }

        return $result
    } catch {
        Write-OptimizerLog "Erreur lors de l'analyse des performances: $_" -Level ERROR
        $result.Status = "Error"
        $result.Issues += "Échec de l'analyse: $_"
        return $result
    }
}

function Test-SystemStability {
    param([string]$ScanType)

    $result = [PSCustomObject] @{
        Category = "Stability"
        SubCategory = "General"
        Status = "Unknown"
        Issues = @()
        Metrics = @{}
        Timestamp = Get-Date
    }

    try {
        Write-OptimizerLog "Début de l'analyse de stabilité ($ScanType)" -Level INFO

        # Vérification des erreurs système récentes
        $maxErrorEvents = 5
        if ($ScanType -eq "Quick") {
            $maxErrorEvents = 2
        } elseif ($ScanType -eq "Full") {
            $maxErrorEvents = 10
        }

        try {
            $errorEvents = Get-WinEvent -LogName System -MaxEvents $maxErrorEvents -FilterXPath "*[System[Level=1 or Level=2]]" -ErrorAction SilentlyContinue
            if ($errorEvents.Count -gt 0) {
                $result.Issues += "$($errorEvents.Count) erreurs système récentes détectées."
                $result.Status = "Warning"
                $result.Metrics.RecentSystemErrors = $errorEvents.Count
            } else {
                $result.Status = "Healthy"
                $result.Metrics.Message = "Aucun problème de stabilité majeur récent détecté."
            }
        } catch {
            Write-Warning "Erreur lors de la vérification des événements système: $_"
            $result.Metrics.EventLogCheckError = $_.Exception.Message
        }

        return $result
    } catch {
        Write-OptimizerLog "Erreur lors de l'analyse de stabilité: $_" -Level ERROR
        $result.Status = "Error"
        $result.Issues += "Échec de l'analyse: $_"
        return $result
    }
}

function Test-SystemCleanliness {
    param([string]$ScanType)

    $result = [PSCustomObject] @{
        Category = "Cleanliness"
        SubCategory = "General"
        Status = "Unknown"
        Issues = @()
        Metrics = @{}
        Timestamp = Get-Date
    }

    try {
        Write-OptimizerLog "Début de l'analyse de propreté ($ScanType)" -Level INFO

        # Vérification de la taille du dossier Temp utilisateur
        try {
            $tempPath = "$env:TEMP"
            if (Test-Path $tempPath) {
                $tempFolderSizeGB = [math]::Round((Get-ChildItem -Path $tempPath -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1GB, 2)
                $result.Metrics.TempFolderSizeGB = $tempFolderSizeGB
                if ($tempFolderSizeGB -gt 1) {
                    $result.Issues += "Le dossier Temp utilisateur est volumineux: $tempFolderSizeGB GB."
                    $result.Status = "Warning"
                } else {
                    $result.Status = "Healthy"
                    $result.Metrics.Message = "Le dossier Temp utilisateur est dans les limites."
                }
            } else {
                $result.Status = "Healthy"
                $result.Metrics.Message = "Le dossier Temp utilisateur n'existe pas."
            }
        } catch {
            Write-Warning "Erreur lors de la vérification du dossier Temp utilisateur: $_"
            $result.Metrics.TempFolderCheckError = $_.Exception.Message
        }

        return $result
    } catch {
        Write-OptimizerLog "Erreur lors de l'analyse de propreté: $_" -Level ERROR
        $result.Status = "Error"
        $result.Issues += "Échec de l'analyse: $_"
        return $result
    }
}

function Test-SystemUpdates {
    param([string]$ScanType)

    $result = [PSCustomObject] @{
        Category = "Updates"
        SubCategory = "Windows"
        Status = "Unknown"
        Issues = @()
        Metrics = @{}
        Timestamp = Get-Date
    }

    try {
        Write-OptimizerLog "Début de l'analyse des mises à jour ($ScanType)" -Level INFO

        # Vérification des mises à jour Windows (nécessite le module PSWindowsUpdate)
        if (Get-Module -ListAvailable -Name PSWindowsUpdate) {
            try {
                Import-Module PSWindowsUpdate -ErrorAction Stop
                $pendingUpdates = Get-WUList -Status Downloaded, Installed -NotCategory Security | Where-Object {$_.Title -notlike "*Security Update*"}
                if ($pendingUpdates.Count -gt 0) {
                    $result.Issues += "$($pendingUpdates.Count) mises à jour Windows non liées à la sécurité en attente."
                    $result.Status = "Warning"
                    $result.Metrics.PendingNonSecurityUpdates = $pendingUpdates.Count
                } else {
                    $result.Status = "Healthy"
                    $result.Metrics.Message = "Aucune mise à jour Windows non liée à la sécurité en attente."
                }
            } catch {
                Write-Warning "Le module PSWindowsUpdate n'a pas pu être utilisé: $_"
                $result.Issues += "Erreur lors de la vérification des mises à jour Windows."
                $result.Status = "Warning"
                $result.Metrics.WindowsUpdateCheckError = $_.Exception.Message
            }
        } else {
            Write-Warning "Le module PSWindowsUpdate n'est pas installé. La vérification des mises à jour Windows est ignorée."
            $result.Metrics.WindowsUpdateCheck = "Ignored (module absent)"
        }

        # Vérification des mises à jour Python
        if ($global:SystemAnalysis.InitialSystemInfo.PythonVersions.Count -gt 0) {
            $installedPythonVersions = $global:SystemAnalysis.InitialSystemInfo.PythonVersions.Values | Sort-Object -Unique
            $latestPythonMajor = "3"
            foreach ($version in $installedPythonVersions) {
                if ($version -notlike "$latestPythonMajor.*") {
                    $result.Issues += "Version Python potentiellement obsolète détectée: $version."
                    $result.SubCategory = "Python"
                    $result.Status = "Warning"
                    $result.Metrics.OutdatedPythonVersions = $global:SystemAnalysis.InitialSystemInfo.PythonVersions
                    break
                }
            }
            if ($result.Status -ne "Warning" -and $global:SystemAnalysis.InitialSystemInfo.PythonVersions.Count -gt 0) {
                $result.SubCategory = "Python"
                if (-not $result.Metrics.ContainsKey("Message")) {
                    $result.Status = "Healthy"
                    $result.Metrics.PythonUpToDate = "Potentiellement à jour (vérification basique)."
                }
            }
        } else {
            Write-Verbose "Aucune installation Python détectée pour la vérification des mises à jour."
        }

        return $result
    } catch {
        Write-OptimizerLog "Erreur lors de l'analyse des mises à jour: $_" -Level ERROR
        $result.Status = "Error"
        $result.Issues += "Échec de l'analyse: $_"
        return $result
    }
}

function Test-NetworkConnectivity {
    [CmdletBinding()]
    param()

    $result = [PSCustomObject] @{
        Category = "Network"
        SubCategory = "Connectivity"
        Status = "Unknown"
        Issues = @()
        Metrics = @{}
        Timestamp = Get-Date
    }

    try {
        Write-OptimizerLog "Début de l'analyse de connectivité réseau." -Level INFO

        # Vérification de la connectivité Internet
        $testPing = Test-Connection -Count 1 -ComputerName "www.google.com" -Quiet -ErrorAction SilentlyContinue
        if ($testPing) {
            $result.Status = "Healthy"
            $result.Metrics.InternetConnectivity = "OK"
        } else {
            $result.Status = "Warning"
            $result.Issues += "Pas de connectivité Internet détectée."
            $result.Metrics.InternetConnectivity = "Failed"
        }

        # Collecte des informations sur les cartes réseau
        try {
            $networkAdapters = Get-NetAdapter | Select-Object Name, Status, LinkSpeed
            $global:SystemAnalysis.Network.Adapters = $networkAdapters
            $result.Metrics.NetworkAdapters = $networkAdapters
        } catch {
            Write-Warning "Erreur lors de la récupération des informations sur les cartes réseau: $_"
            $result.Metrics.NetworkAdapterError = $_.Exception.Message
        }

        # Mise à jour du statut général du réseau
        if ($result.Status -eq "Healthy") {
            $global:SystemHealth.Network = "Healthy"
        } elseif ($global:SystemHealth.Network -ne "Critical") {
            $global:SystemHealth.Network = $result.Status
        }

        return $result
    } catch {
        Write-OptimizerLog "Erreur lors de l'analyse de connectivité réseau: $_" -Level ERROR
        $result.Status = "Error"
        $result.Issues += "Échec de l'analyse: $_"
        return $result
    }
}

function Update-SystemHealthStatus {
    param(
        [Parameter(Mandatory=$true)]
        [array]$Results
    )

    foreach ($result in $Results) {
        switch ($result.Category) {
            "Security" {
                if ($global:SystemHealth.Security -ne "Critical") {
                    $global:SystemHealth.Security = $result.Status
                }
            }
            "Performance" {
                if ($global:SystemHealth.Performance -ne "Critical") {
                    $global:SystemHealth.Performance = $result.Status
                }
            }
            "Stability" {
                if ($global:SystemHealth.Stability -ne "Critical") {
                    $global:SystemHealth.Stability = $result.Status
                }
            }
            "Cleanliness" {
                if ($global:SystemHealth.Cleanliness -ne "Critical") {
                    $global:SystemHealth.Cleanliness = $result.Status
                }
            }
            "Updates" {
                if ($result.SubCategory -eq "Windows") {
                    if ($global:SystemHealth.Security -ne "Critical") {
                        if ($result.Status -eq "Warning" -and $global:SystemHealth.Security -ne "Critical") {
                            $global:SystemHealth.Security = "Warning"
                        } elseif ($result.Status -eq "Error") {
                            $global:SystemHealth.Security = "Critical"
                        }
                    }
                }
            }
            "Network" {
                if ($global:SystemHealth.Network -ne "Critical") {
                    $global:SystemHealth.Network = $result.Status
                }
            }
        }
    }
}

function Repair-SystemIssues {
    param(
        [Parameter(Mandatory=$true)]
        [array]$Issues
    )

    $repairedIssues = @()
    if ($global:Config.AutoFix -or $AutoMode) {
        Write-OptimizerLog "Tentative de réparation automatique des problèmes détectés." -Level INFO -AddToReport
        foreach ($issue in $Issues) {
            switch ($issue.Category) {
                "Security" {
                    if ($issue.SubCategory -eq "General") {
                        if ($issue.Issues -contains "Antivirus désactivé") {
                            Write-OptimizerLog "Tentative de réactivation de l'antivirus (non implémenté)." -Level WARNING
                            $repairedIssues += [PSCustomObject] @{Category = "Security"; SubCategory = "General"; Issue = "Antivirus désactivé"; Status = "Attempted"}
                        }
                        if ($issue.Issues -like "Pare-feu désactivé sur les profils:*") {
                            Write-OptimizerLog "Tentative de réactivation du pare-feu (non implémenté)." -Level WARNING
                            $repairedIssues += [PSCustomObject] @{Category = "Security"; SubCategory = "General"; Issue = "Pare-feu désactivé"; Status = "Attempted"}
                        }
                    }
                }
                "Cleanliness" {
                    if ($issue.SubCategory -eq "General" -and $issue.Issues -like "Le dossier Temp utilisateur est volumineux:*") {
                        Write-OptimizerLog "Tentative de nettoyage du dossier Temp utilisateur." -Level INFO
                        try {
                            Get-ChildItem -Path "$env:TEMP" -Recurse -Force -ErrorAction SilentlyContinue | Where-Object {$_.PSIsContainer -eq $false} | Remove-Item -Force -ErrorAction SilentlyContinue
                            Get-ChildItem -Path "$env:TEMP" -Directory -Force -ErrorAction SilentlyContinue | Remove-Item -Force -Recurse -ErrorAction SilentlyContinue
                            $repairedIssues += [PSCustomObject] @{Category = "Cleanliness"; SubCategory = "General"; Issue = "Dossier Temp utilisateur volumineux"; Status = "Repaired"}
                            Write-OptimizerLog "Dossier Temp utilisateur nettoyé." -Level SUCCESS
                        } catch {
                            Write-OptimizerLog "Erreur lors du nettoyage du dossier Temp utilisateur: $_" -Level ERROR
                            $repairedIssues += [PSCustomObject] @{Category = "Cleanliness"; SubCategory = "General"; Issue = "Dossier Temp utilisateur volumineux"; Status = "Failed"}
                        }
                    }
                }
                default {
                    Write-Verbose "Aucune réparation automatique définie pour le problème: $($issue.Issues -join ', ')"
                }
            }
        }
    } else {
        Write-OptimizerLog "La réparation automatique est désactivée." -Level INFO
    }
    return $repairedIssues
}

function Generate-Report {
    param(
        [ValidateSet('HTML','Text','JSON','All')]
        [string]$Format = "HTML",
        [string]$OutputPath = $global:Paths.Reports,
        [hashtable]$Context
    )

    try {
        Write-OptimizerLog "Génération du rapport au format $Format" -Level INFO

        $reportDate = Get-Date -Format "yyyyMMdd_HHmmss"
        $reportNameBase = "SystemReport_$reportDate"

        if ($Format -in ("HTML", "All")) {
            $htmlReportPath = Join-Path $OutputPath "$reportNameBase.html"
            
            # Build disk info HTML
            $diskInfoHtml = ""
            foreach ($disk in $Context.SystemAnalysis.InitialSystemInfo.Disks) {
                $diskInfoHtml += @"
                <tr>
                    <td>$($disk.DeviceID)</td>
                    <td>$($disk.SizeGB)</td>
                    <td>$($disk.FreeSpaceGB)</td>
                    <td>$($disk.FreePercent)%</td>
                </tr>
"@
            }

            # Build Python versions HTML
            $pythonVersionsHtml = ""
            $uniquePythonVersions = $Context.SystemAnalysis.InitialSystemInfo.PythonVersions.Values | Sort-Object -Unique
            foreach ($version in $uniquePythonVersions) {
                $pythonVersionsHtml += "<li>$version</li>`n"
            }

            # Build scan results HTML
            $scanResultsHtml = ""
            foreach ($categoryResult in $Context.ScanResults) {
                $issuesHtml = ""
                if ($categoryResult.Issues.Count -gt 0) {
                    $issuesHtml = "<h3>Problèmes détectés:</h3><ul class='issues-list'>"
                    foreach ($issue in $categoryResult.Issues) {
                        $issuesHtml += "<li>$issue</li>"
                    }
                    $issuesHtml += "</ul>"
                }

                $metricsHtml = ""
                if ($categoryResult.Metrics.Count -gt 0) {
                    $metricsHtml = "<h3>Métriques:</h3><table class='metrics-table'><thead><tr><th>Nom</th><th>Valeur</th></tr></thead><tbody>"
                    foreach ($metric in $categoryResult.Metrics.GetEnumerator() | Sort-Object Key) {
                        $metricsHtml += "<tr><td>$($metric.Key)</td><td>$($metric.Value)</td></tr>"
                    }
                    $metricsHtml += "</tbody></table>"
                }

                $scanResultsHtml += @"
<div class="section">
    <h2>$($categoryResult.Category)</h2>
    <h3>Statut: <span class="status-$($categoryResult.Status.ToLower())">$($categoryResult.Status)</span></h3>
    $issuesHtml
    $metricsHtml
</div>
"@
            }

            # Build log entries HTML
            $logEntriesHtml = ""
            foreach ($logEntry in $Context.ReportData) {
                $logEntriesHtml += @"
<div class="log-entry">
    <span>$($logEntry.Timestamp)</span> - <span>$($logEntry.Level)</span> - $($logEntry.Module) - $($logEntry.Message)
</div>
"@
            }

            $htmlContent = @"
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Rapport d'Optimisation Système</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; background-color: #f4f4f4; color: #333; }
        h1, h2, h3 { color: #0056b3; }
        .section { margin-bottom: 20px; background-color: #fff; padding: 15px; border-radius: 5px; box-shadow: 0 2px 5px rgba(0,0,0,0.1); }
        .status-healthy { color: green; font-weight: bold; }
        .status-warning { color: orange; font-weight: bold; }
        .status-critical { color: red; font-weight: bold; }
        .status-unknown, .status-error { color: gray; font-weight: bold; }
        .log-entry { border-bottom: 1px solid #eee; padding: 5px 0; font-size: 0.9em; }
        .log-entry span { font-weight: bold; }
        .metrics-table { width: 100%; border-collapse: collapse; margin-top: 10px; }
        .metrics-table th, .metrics-table td { border: 1px solid #ddd; padding: 8px; text-align: left; }
        .metrics-table th { background-color: #f2f2f2; }
        .issues-list{ list-style-type: disc; margin-left: 20px; color: red; }
    </style>
</head>
<body>
    <h1>Rapport d'Optimisation Système</h1>
    <p>Généré le: $($Context.ReportDate.ToString("dd/MM/yyyy HH:mm:ss"))</p>
    <p>Durée du scan: $($Context.ScanDuration.ToString('hh\:mm\:ss'))</p>

    <div class="section">
        <h2>État Général du Système</h2>
        <p>Sécurité: <span class="status-$($Context.SystemHealth.Security.ToLower())">$($Context.SystemHealth.Security)</span></p>
        <p>Performance: <span class="status-$($Context.SystemHealth.Performance.ToLower())">$($Context.SystemHealth.Performance)</span></p>
        <p>Stabilité: <span class="status-$($Context.SystemHealth.Stability.ToLower())">$($Context.SystemHealth.Stability)</span></p>
        <p>Propreté: <span class="status-$($Context.SystemHealth.Cleanliness.ToLower())">$($Context.SystemHealth.Cleanliness)</span></p>
        <p>Réseau: <span class="status-$($Context.SystemHealth.Network.ToLower())">$($Context.SystemHealth.Network)</span></p>
    </div>

    <div class="section">
        <h2>Informations Initiales du Système</h2>
        <p>Système d'exploitation: $($Context.SystemAnalysis.InitialSystemInfo.OS)</p>
        <p>Processeur: $($Context.SystemAnalysis.InitialSystemInfo.CPU)</p>
        <p>Mémoire RAM Totale: $($Context.SystemAnalysis.InitialSystemInfo.RAMTotalGB) GB</p>
        <h3>Informations sur les Disques</h3>
        <table class="metrics-table">
            <thead>
                <tr>
                    <th>Périphérique</th>
                    <th>Taille (GB)</th>
                    <th>Espace Libre (GB)</th>
                    <th>Pourcentage Libre</th>
                </tr>
            </thead>
            <tbody>
                $diskInfoHtml
            </tbody>
        </table>
        <h3>Versions Python Installées</h3>
        <ul>
            $pythonVersionsHtml
        </ul>
    </div>

    $scanResultsHtml

    <div class="section">
        <h2>Journal des Événements</h2>
        $logEntriesHtml
    </div>
</body>
</html>
"@
            try {
                $htmlContent | Out-File $htmlReportPath -Encoding UTF8
                Write-OptimizerLog "Rapport HTML généré avec succès: '$htmlReportPath'" -Level SUCCESS
            } catch {
                Write-Error "Erreur lors de la génération du rapport HTML: $_"
            }
        }

        if ($Format -in ("Text", "All")) {
            $textReportPath = Join-Path $OutputPath "$reportNameBase.txt"
            $textContent = @"
Rapport d'Optimisation Système
=============================
Généré le: $($Context.ReportDate)
Durée du scan: $($Context.ScanDuration)

État Général du Système
-----------------------
Sécurité: $($Context.SystemHealth.Security)
Performance: $($Context.SystemHealth.Performance)
Stabilité: $($Context.SystemHealth.Stability)
Propreté: $($Context.SystemHealth.Cleanliness)
Réseau: $($Context.SystemHealth.Network)

Informations Initiales du Système
---------------------------------
Système d'exploitation: $($Context.SystemAnalysis.InitialSystemInfo.OS)
Processeur: $($Context.SystemAnalysis.InitialSystemInfo.CPU)
Mémoire RAM Totale: $($Context.SystemAnalysis.InitialSystemInfo.RAMTotalGB) GB

Informations sur les Disques:
---------------------------
$($Context.SystemAnalysis.InitialSystemInfo.Disks | Format-Table -AutoSize | Out-String)

Versions Python Installées:
--------------------------
$($Context.SystemAnalysis.InitialSystemInfo.PythonVersions.Values | Sort-Object -Unique | Out-String)

Résultats des Analyses:
-----------------------

"@
            foreach ($categoryResult in $Context.ScanResults) {
                $textContent += @"
Catégorie: $($categoryResult.Category)
Statut: $($categoryResult.Status)

"@
                if ($categoryResult.Issues.Count -gt 0) {
                    $textContent += "Problèmes détectés:`n"
                    foreach ($issue in $categoryResult.Issues) {
                        $textContent += "  - $issue`n"
                    }
                }
                if ($categoryResult.Metrics.Count -gt 0) {
                    $textContent += "Métriques:`n"
                    foreach ($metric in $categoryResult.Metrics.GetEnumerator() | Sort-Object Key) {
                        $textContent += "  $($metric.Key): $($metric.Value)`n"
                    }
                }
                $textContent += "`n"
            }

            $textContent += @"
Journal des Événements:
----------------------
$($Context.ReportData | Format-Table -AutoSize | Out-String)
"@
            try {
                $textContent | Out-File $textReportPath -Encoding UTF8
                Write-OptimizerLog "Rapport Texte généré avec succès: '$textReportPath'" -Level SUCCESS
            } catch {
                Write-Error "Erreur lors de la génération du rapport Texte: $_"
            }
        }

        if ($Format -in ("JSON", "All")) {
            $jsonReportPath = Join-Path $OutputPath "$reportNameBase.json"
            $reportObject = [PSCustomObject] @{
                ReportDate = $Context.ReportDate
                ScanDuration = $Context.ScanDuration.ToString()
                SystemHealth = $Context.SystemHealth
                SystemAnalysis = $Context.SystemAnalysis
                ScanResults = $Context.ScanResults
                LogData = $Context.ReportData
            }
            try {
                $reportObject | ConvertTo-Json -Depth 10 | Out-File $jsonReportPath -Force
                Write-OptimizerLog "Rapport JSON généré avec succès: '$jsonReportPath'" -Level SUCCESS
            } catch {
                Write-Error "Erreur lors de la génération du rapport JSON: $_"
            }
        }

    } catch {
        Write-OptimizerLog "Erreur lors de la génération du rapport: $_" -Level ERROR
    }
}

#endregion

#region Script Principal
try {
    Write-OptimizerLog "Démarrage de l'AISystemOptimizer version 3.0.0" -Level INFO

    # Vérification de l'exécution en tant qu'administrateur
    if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Write-Warning "Le script doit être exécuté en tant qu'administrateur pour fonctionner correctement."
        Write-OptimizerLog "Le script n'est pas exécuté en tant qu'administrateur. Certaines fonctionnalités pourraient être limitées." -Level WARNING
    }

    # Début du chronomètre pour mesurer la durée d'exécution
    $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()

    # Exécution de l'analyse de santé système
    $scanResults = Invoke-SystemHealthCheck -ScanType $global:Config.ScanDepth -AutoRepair:$AutoMode

    # Arrêt du chronomètre
    $stopwatch.Stop()
    $scanDuration = $stopwatch.Elapsed

    # Préparation du contexte pour le rapport
    $reportContext = @{
        ReportDate = Get-Date
        ScanDuration = $scanDuration
        SystemHealth = $global:SystemHealth
        SystemAnalysis = $global:SystemAnalysis
        ScanResults = $scanResults
        ReportData = $global:ReportData
    }

    # Génération du rapport
    if ($global:Config.ReportLevel -ne "None") {
        Generate-Report -Format $global:Config.ReportLevel -Context $reportContext
    } else {
        Write-OptimizerLog "La génération de rapport est désactivée dans la configuration." -Level INFO
    }

    $endTime = Get-Date
    Write-OptimizerLog "Fin de l'AISystemOptimizer. Durée totale d'exécution: $($endTime - $global:StartTime)" -Level INFO

} catch {
    Write-OptimizerLog "Une erreur critique est survenue lors de l'exécution du script: $_" -Level ERROR
    Write-Host "Erreur: $_" -ForegroundColor Red
    exit 1
} finally {
    # Nettoyage des ressources si nécessaire
}
#endregion
