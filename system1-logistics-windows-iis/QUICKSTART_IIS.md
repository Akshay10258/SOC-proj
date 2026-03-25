# 🚀 IIS Version - Quick Setup Guide
## Get Running in 15 Minutes

---

## One-Command Setup (Recommended)

```powershell
# Run PowerShell as Administrator, then run:
irm https://aka.ms/install-php-iis | iex

# OR use the manual steps below
```

---

## Manual Setup (15 Minutes)

### Step 1: Enable IIS (2 mins)

```powershell
# Copy and paste this entire block
Enable-WindowsOptionalFeature -Online -FeatureName IIS-WebServerRole, IIS-ManagementConsole, IIS-ASPNET45, IIS-CGI, IIS-HttpLogging -All

Start-Service W3SVC
Set-Service W3SVC -StartupType Automatic
```

✅ Test: Open `http://localhost` (should see IIS page)

### Step 2: Install PHP (5 mins)

```powershell
# Install Chocolatey
Set-ExecutionPolicy Bypass -Scope Process -Force
iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))

# Install PHP
choco install php -y

# Refresh environment
refreshenv
```

### Step 3: Configure IIS for PHP (3 mins)

**Option A: Automatic (Recommended)**
```powershell
# Run this script
$phpPath = (Get-Command php).Source -replace 'php.exe', 'php-cgi.exe'
$appCmd = "$env:windir\system32\inetsrv\appcmd.exe"
& $appCmd set config -section:system.webServer/fastCgi /+"[fullPath='$phpPath']" /commit:apphost
& $appCmd set config -section:system.webServer/handlers /+"[name='PHP',path='*.php',verb='*',modules='FastCgiModule',scriptProcessor='$phpPath',resourceType='Either']" /commit:apphost
```

**Option B: Manual**
1. Open IIS Manager (`inetmgr`)
2. Click server name → Handler Mappings
3. Add Module Mapping:
   - Request path: `*.php`
   - Module: `FastCgiModule`
   - Executable: `C:\tools\php\php-cgi.exe`
   - Name: `PHP`

### Step 4: Create Website (3 mins)

```powershell
# Create directory
New-Item -Path "C:\inetpub\logistics" -ItemType Directory -Force

# Copy all PHP files to C:\inetpub\logistics\
# (index.php, dashboard.php, logout.php)

# Set permissions
icacls "C:\inetpub\logistics" /grant "IIS_IUSRS:(OI)(CI)F" /T
```

**Create IIS Site:**
```powershell
Import-Module WebAdministration
New-WebSite -Name "LogisticsManagement" -Port 8080 -PhysicalPath "C:\inetpub\logistics" -Force
Start-WebSite -Name "LogisticsManagement"
```

### Step 5: Register Event Source (1 min)

```powershell
.\register-event-source.ps1
```

### Step 6: Test (1 min)

```powershell
# Open in browser
Start-Process "http://localhost:8080"

# Login: admin / admin123
```

---

## ✅ Done!

Your IIS logistics system is now running!

**Test it:**
1. Open: `http://localhost:8080`
2. Login: `admin` / `admin123`
3. View dashboard
4. Run attack simulation: `.\simulate-attack.ps1`

---

## 📍 Quick Reference

### Access Website
```
http://localhost:8080
```

### View IIS Logs
```powershell
Get-Content "C:\inetpub\logs\LogFiles\W3SVC1\*.log" -Tail 20
```

### View Application Logs
```powershell
Get-Content "C:\inetpub\logistics\logs\auth.log" -Tail 20
```

### View Windows Events
```powershell
Get-EventLog -LogName Application -Source LogisticsSystem -Newest 10
```

### Restart IIS
```powershell
iisreset
```

### Run Attack Simulation
```powershell
.\simulate-attack.ps1
```

---

## 🔧 Troubleshooting

### "Cannot access site"
```powershell
# Check IIS is running
Get-Service W3SVC

# Start if stopped
Start-Service W3SVC

# Check site status
Get-WebSite -Name "LogisticsManagement"

# Start site
Start-WebSite -Name "LogisticsManagement"
```

### "PHP not working"
```powershell
# Verify PHP installed
php -v

# Reinstall if needed
choco install php -y --force

# Check handler mapping exists
Get-WebConfiguration -Filter "system.webServer/handlers" | Select-Object -ExpandProperty Collection | Where-Object {$_.name -eq "PHP"}
```

### "Access Denied errors"
```powershell
# Fix permissions
icacls "C:\inetpub\logistics" /grant "IIS_IUSRS:(OI)(CI)F" /T
icacls "C:\inetpub\logistics" /grant "IUSR:(OI)(CI)F" /T
```

---

## 📊 File Locations

| Item | Location |
|------|----------|
| Website Files | `C:\inetpub\logistics\` |
| IIS Logs | `C:\inetpub\logs\LogFiles\W3SVC1\` |
| App Logs | `C:\inetpub\logistics\logs\` |
| IIS Config | `C:\Windows\System32\inetsrv\config\applicationHost.config` |
| PHP Config | `C:\tools\php\php.ini` |

---

## 🎯 Test Credentials

| Username | Password |
|----------|----------|
| admin | admin123 |
| logistics_manager | manager456 |
| warehouse_staff | staff789 |

---

## ⏭️ Next: Wazuh Integration

See **README.md** for complete Wazuh configuration.

---

**Total Setup Time: ~15 minutes**
**Difficulty: Easy**
**Requirements: Windows 10/11, Admin access**
