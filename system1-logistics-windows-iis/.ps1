# Complete IIS Setup Script for Logistics Management System
# Run as Administrator

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "SOC PROJECT - IIS LOGISTICS SYSTEM SETUP" -ForegroundColor Cyan
Write-Host "System 1 (Windows) - Automated Installation" -ForegroundColor Cyan
Write-Host "============================================================`n" -ForegroundColor Cyan

# Check if running as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "ERROR: This script must be run as Administrator!" -ForegroundColor Red
    Write-Host "Right-click PowerShell and select 'Run as Administrator'" -ForegroundColor Yellow
    pause
    exit 1
}

Write-Host "[1/7] Checking prerequisites..." -ForegroundColor Green

# STEP 1: Enable IIS Features
Write-Host "`n[2/7] Enabling IIS features..." -ForegroundColor Green

$iisFeatures = @(
    "IIS-WebServerRole",
    "IIS-WebServer",
    "IIS-CommonHttpFeatures",
    "IIS-HttpErrors",
    "IIS-HttpRedirect",
    "IIS-ApplicationDevelopment",
    "IIS-Security",
    "IIS-RequestFiltering",
    "IIS-NetFxExtensibility45",
    "IIS-HealthAndDiagnostics",
    "IIS-HttpLogging",
    "IIS-LoggingLibraries",
    "IIS-RequestMonitor",
    "IIS-HttpTracing",
    "IIS-StaticContent",
    "IIS-DefaultDocument",
    "IIS-DirectoryBrowsing",
    "IIS-WebSockets",
    "IIS-ApplicationInit",
    "IIS-ASPNET45",
    "IIS-ISAPIExtensions",
    "IIS-ISAPIFilter",
    "IIS-ServerSideIncludes",
    "IIS-CGI",
    "IIS-ManagementConsole",
    "IIS-ManagementService"
)

foreach ($feature in $iisFeatures) {
    Write-Host "  Installing $feature..." -NoNewline
    try {
        Enable-WindowsOptionalFeature -Online -FeatureName $feature -All -NoRestart -ErrorAction SilentlyContinue | Out-Null
        Write-Host " OK" -ForegroundColor Green
    } catch {
        Write-Host " SKIP (may already be installed)" -ForegroundColor Yellow
    }
}

# STEP 2: Install PHP
Write-Host "`n[3/7] Installing PHP..." -ForegroundColor Green

# Check if PHP already installed
if (Test-Path "C:\PHP\php.exe") {
    Write-Host "  PHP already installed at C:\PHP" -ForegroundColor Yellow
} else {
    # Install Chocolatey if not present
    if (-not (Get-Command choco -ErrorAction SilentlyContinue)) {
        Write-Host "  Installing Chocolatey package manager..." -ForegroundColor Cyan
        Set-ExecutionPolicy Bypass -Scope Process -Force
        [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
        iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))

        # Reload PATH
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
    }

    Write-Host "  Installing PHP via Chocolatey..." -ForegroundColor Cyan
    choco install php -y

    # Add PHP to PATH
    $phpPath = "C:\tools\php83"  # Chocolatey default path
    if (Test-Path $phpPath) {
        $env:Path += ";$phpPath"
        [Environment]::SetEnvironmentVariable("Path", $env:Path, [EnvironmentVariableTarget]::Machine)
        Write-Host "  PHP installed successfully!" -ForegroundColor Green
    }
}

# STEP 3: Configure PHP for IIS
Write-Host "`n[4/7] Configuring PHP for IIS..." -ForegroundColor Green

# Find PHP installation
$phpPath = $null
$possiblePaths = @("C:\PHP", "C:\tools\php83", "C:\tools\php82", "C:\tools\php81")
foreach ($path in $possiblePaths) {
    if (Test-Path "$path\php-cgi.exe") {
        $phpPath = $path
        break
    }
}

if ($phpPath) {
    Write-Host "  PHP found at: $phpPath" -ForegroundColor Cyan

    # Configure IIS to use PHP
    Import-Module WebAdministration

    # Add FastCGI module mapping
    $fastCgiPath = "$phpPath\php-cgi.exe"

    # Check if handler already exists
    $handler = Get-WebHandler -Name "PHP_via_FastCGI" -ErrorAction SilentlyContinue
    if (-not $handler) {
        New-WebHandler -Name "PHP_via_FastCGI" -Path "*.php" -Verb "*" -Modules "FastCgiModule" -ScriptProcessor $fastCgiPath -ResourceType File
        Write-Host "  PHP handler registered with IIS" -ForegroundColor Green
    } else {
        Write-Host "  PHP handler already exists" -ForegroundColor Yellow
    }
} else {
    Write-Host "  WARNING: PHP installation not found!" -ForegroundColor Red
    Write-Host "  Please install PHP manually from https://windows.php.net/download/" -ForegroundColor Yellow
}

# STEP 4: Create Website Directory
Write-Host "`n[5/7] Creating website directory..." -ForegroundColor Green

$websitePath = "C:\inetpub\logistics"
if (-not (Test-Path $websitePath)) {
    New-Item -Path $websitePath -ItemType Directory -Force | Out-Null
    Write-Host "  Created directory: $websitePath" -ForegroundColor Green
} else {
    Write-Host "  Directory already exists: $websitePath" -ForegroundColor Yellow
}

# Create logs directory
$logsPath = "$websitePath\logs"
if (-not (Test-Path $logsPath)) {
    New-Item -Path $logsPath -ItemType Directory -Force | Out-Null
    Write-Host "  Created logs directory" -ForegroundColor Green
}

# Set permissions
Write-Host "  Setting permissions..." -ForegroundColor Cyan
icacls $websitePath /grant "IIS_IUSRS:(OI)(CI)F" /T | Out-Null
icacls $logsPath /grant "IIS_IUSRS:(OI)(CI)F" /T | Out-Null

# Copy PHP files
Write-Host "  Copying application files..." -ForegroundColor Cyan
$sourceDir = $PSScriptRoot
Copy-Item "$sourceDir\index.php" -Destination $websitePath -Force
Copy-Item "$sourceDir\dashboard.php" -Destination $websitePath -Force
Copy-Item "$sourceDir\logout.php" -Destination $websitePath -Force
Write-Host "  Application files copied" -ForegroundColor Green

# STEP 5: Create IIS Website
Write-Host "`n[6/7] Creating IIS website..." -ForegroundColor Green

Import-Module WebAdministration

# Check if site already exists
$siteName = "LogisticsManagement"
$site = Get-Website -Name $siteName -ErrorAction SilentlyContinue

if ($site) {
    Write-Host "  Website '$siteName' already exists" -ForegroundColor Yellow
    Write-Host "  Removing old site..." -ForegroundColor Cyan
    Remove-Website -Name $siteName
}

# Create new website
$port = 8080
New-Website -Name $siteName -PhysicalPath $websitePath -Port $port -Force
Write-Host "  Website created: $siteName" -ForegroundColor Green
Write-Host "  Port: $port" -ForegroundColor Cyan
Write-Host "  Path: $websitePath" -ForegroundColor Cyan

# Start the website
Start-Website -Name $siteName
Write-Host "  Website started" -ForegroundColor Green

# Configure IIS Logging
Write-Host "  Configuring IIS logging..." -ForegroundColor Cyan
Set-WebConfigurationProperty -Filter "system.applicationHost/sites/site[@name='$siteName']/logFile" -Name "logFormat" -Value "W3C"
Set-WebConfigurationProperty -Filter "system.applicationHost/sites/site[@name='$siteName']/logFile" -Name "enabled" -Value $true

# STEP 6: Register Event Source
Write-Host "`n[7/7] Registering Windows Event Source..." -ForegroundColor Green

$sourceName = "LogisticsSystem"
if ([System.Diagnostics.EventLog]::SourceExists($sourceName)) {
    Write-Host "  Event source already exists" -ForegroundColor Yellow
} else {
    New-EventLog -LogName "Application" -Source $sourceName
    Write-Host "  Event source created: $sourceName" -ForegroundColor Green
}

# Enable Security Audit Logging
Write-Host "  Enabling security audit logging..." -ForegroundColor Cyan
auditpol /set /subcategory:"Logon" /success:enable /failure:enable | Out-Null
auditpol /set /subcategory:"Account Logon" /success:enable /failure:enable | Out-Null

# STEP 7: Configure Firewall
Write-Host "`nConfiguring Windows Firewall..." -ForegroundColor Green
$ruleName = "IIS Logistics System"
$existingRule = Get-NetFirewallRule -DisplayName $ruleName -ErrorAction SilentlyContinue
if (-not $existingRule) {
    New-NetFirewallRule -DisplayName $ruleName -Direction Inbound -LocalPort $port -Protocol TCP -Action Allow | Out-Null
    Write-Host "  Firewall rule created for port $port" -ForegroundColor Green
} else {
    Write-Host "  Firewall rule already exists" -ForegroundColor Yellow
}

# Summary
Write-Host "`n============================================================" -ForegroundColor Cyan
Write-Host "INSTALLATION COMPLETE!" -ForegroundColor Green
Write-Host "============================================================`n" -ForegroundColor Cyan

Write-Host "Access your Logistics Management System at:" -ForegroundColor White
Write-Host "  http://localhost:$port" -ForegroundColor Cyan
Write-Host "  http://$env:COMPUTERNAME`:$port" -ForegroundColor Cyan
Write-Host "`nTest Credentials:" -ForegroundColor White
Write-Host "  Username: admin          Password: admin123" -ForegroundColor Yellow
Write-Host "  Username: logistics_manager   Password: manager456" -ForegroundColor Yellow
Write-Host "  Username: warehouse_staff     Password: staff789" -ForegroundColor Yellow

Write-Host "`nLog Locations:" -ForegroundColor White
Write-Host "  IIS Logs: C:\inetpub\logs\LogFiles\W3SVC*\" -ForegroundColor Cyan
Write-Host "  App Logs: $logsPath" -ForegroundColor Cyan
Write-Host "  Windows Events: Application -> Source: LogisticsSystem" -ForegroundColor Cyan

Write-Host "`nNext Steps:" -ForegroundColor White
Write-Host "  1. Open browser and test login" -ForegroundColor Gray
Write-Host "  2. Run brute force simulation" -ForegroundColor Gray
Write-Host "  3. Check IIS logs and Windows Event Log" -ForegroundColor Gray
Write-Host "  4. Configure Wazuh agent to monitor logs" -ForegroundColor Gray

Write-Host "`n============================================================`n" -ForegroundColor Cyan

# Open browser
Write-Host "Opening browser..." -ForegroundColor Green
Start-Process "http://localhost:$port"

Write-Host "`nPress any key to exit..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
