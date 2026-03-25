# System 1 - Logistics Management System (IIS Version)
## Real Windows IIS Implementation

---

## 🎯 Overview

This is the **REAL IIS version** of the Logistics Management System, using:
- ✅ Windows IIS (Internet Information Services)
- ✅ PHP for dynamic content
- ✅ Real IIS W3C logs
- ✅ Windows Event Log integration
- ✅ Authentic Windows environment

**Previous Version:** Flask-based (simulated IIS logs)
**This Version:** Real IIS server (actual IIS logs)

---

## 📁 Files Included

```
system1-logistics-windows-iis/
├── index.php                      # Login page
├── dashboard.php                  # Logistics dashboard
├── logout.php                     # Logout handler
├── register-event-source.ps1      # Windows Event Log setup
├── simulate-attack.ps1            # Brute force attack simulator
├── IIS_SETUP.md                   # Detailed setup guide
├── README.md                      # This file
└── logs/                          # Generated logs (auto-created)
    ├── auth.log                   # Application authentication log
    └── security_events.log        # Windows Event Log format
```

---

## 🚀 Quick Start (30 Minutes)

### Prerequisites
- Windows 10/11 or Windows Server
- Administrator access
- PowerShell

### Step 1: Enable IIS (5 mins)

```powershell
# Run PowerShell as Administrator

# Enable IIS
Enable-WindowsOptionalFeature -Online -FeatureName IIS-WebServerRole
Enable-WindowsOptionalFeature -Online -FeatureName IIS-ManagementConsole
Enable-WindowsOptionalFeature -Online -FeatureName IIS-ASPNET45
Enable-WindowsOptionalFeature -Online -FeatureName IIS-CGI
Enable-WindowsOptionalFeature -Online -FeatureName IIS-HttpLogging

# Start IIS
Start-Service W3SVC
Set-Service W3SVC -StartupType Automatic

# Verify
Get-Service W3SVC
```

Test: Open `http://localhost` - you should see IIS default page

### Step 2: Install PHP (10 mins)

```powershell
# Install Chocolatey (if not already installed)
Set-ExecutionPolicy Bypass -Scope Process -Force
iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))

# Install PHP
choco install php -y

# Refresh environment
refreshenv
```

**Configure IIS for PHP:**
1. Open **IIS Manager** (`inetmgr`)
2. Click server name → **Handler Mappings**
3. **Add Module Mapping**:
   - Request path: `*.php`
   - Module: `FastCgiModule`
   - Executable: `C:\tools\php\php-cgi.exe`
   - Name: `PHP_via_FastCGI`

### Step 3: Create IIS Website (5 mins)

```powershell
# Create website directory
New-Item -Path "C:\inetpub\logistics" -ItemType Directory -Force

# Copy files
Copy-Item "index.php" -Destination "C:\inetpub\logistics\"
Copy-Item "dashboard.php" -Destination "C:\inetpub\logistics\"
Copy-Item "logout.php" -Destination "C:\inetpub\logistics\"

# Set permissions
icacls "C:\inetpub\logistics" /grant "IIS_IUSRS:(OI)(CI)F" /T
```

**Create IIS Site:**
1. Open **IIS Manager**
2. Right-click **Sites** → **Add Website**
3. Configure:
   - Site name: `LogisticsManagement`
   - Physical path: `C:\inetpub\logistics`
   - Port: `8080`
4. Click **OK**

### Step 4: Configure Logging (5 mins)

**In IIS Manager:**
1. Select **LogisticsManagement** site
2. Double-click **Logging**
3. Configure:
   - Format: **W3C**
   - Directory: `C:\inetpub\logs\LogFiles`
4. Click **Select Fields**:
   - Check: Date, Time, Client IP, User Name, Method, URI Stem, Status, Time Taken
5. Click **Apply**

### Step 5: Register Event Source (2 mins)

```powershell
# Run as Administrator
.\register-event-source.ps1
```

### Step 6: Test the System (3 mins)

1. **Access the site**: `http://localhost:8080`
2. **Login**: admin / admin123
3. **View dashboard**
4. **Logout**

---

## 🎯 Test Credentials

| Username | Password | Role |
|----------|----------|------|
| admin | admin123 | Administrator |
| logistics_manager | manager456 | Manager |
| warehouse_staff | staff789 | Staff |

---

## 🔍 Log Locations

### 1. IIS Access Logs (Real IIS W3C Logs)
```
C:\inetpub\logs\LogFiles\W3SVC1\u_exYYMMDD.log
```

**Example:**
```
2026-03-25 19:25:04 127.0.0.1 POST /index.php - 8080 - 127.0.0.1 Mozilla/5.0 - 200 0 0 156
```

View:
```powershell
Get-Content "C:\inetpub\logs\LogFiles\W3SVC1\*.log" -Tail 20
```

### 2. Application Authentication Log
```
C:\inetpub\logistics\logs\auth.log
```

**Example:**
```
[2026-03-25 19:25:04] WARNING - Failed login attempt: admin from 127.0.0.1
[2026-03-25 19:25:16] CRITICAL - BRUTE FORCE DETECTED: admin from 127.0.0.1 - 5 attempts
```

View:
```powershell
Get-Content "C:\inetpub\logistics\logs\auth.log" -Tail 20
```

### 3. Security Events Log (Windows Event Log Format)
```
C:\inetpub\logistics\logs\security_events.log
```

**Example:**
```
[2026-03-25 19:25:04] Event ID: 4625 - {"EventID":4625,"Username":"admin","IPAddress":"127.0.0.1","Timestamp":"2026-03-25T19:25:04+00:00","Success":false}
```

View:
```powershell
Get-Content "C:\inetpub\logistics\logs\security_events.log" -Tail 20
```

### 4. Windows Event Log
```
Application Log → Source: LogisticsSystem
```

View:
```powershell
# View recent events
Get-EventLog -LogName Application -Source LogisticsSystem -Newest 10

# View failed logins
Get-EventLog -LogName Application -Source LogisticsSystem | Where-Object {$_.EventID -eq 4625}
```

Or use **Event Viewer** (`eventvwr.msc`):
1. Windows Logs → Application
2. Filter by Source: **LogisticsSystem**

---

## 🔥 Brute Force Attack Simulation

```powershell
# Run the attack simulator
.\simulate-attack.ps1

# Custom parameters
.\simulate-attack.ps1 -Url "http://localhost:8080/index.php" -Username "admin" -Attempts 10 -DelaySeconds 2
```

**What happens:**
1. 10 failed login attempts
2. After 5 attempts: "BRUTE FORCE DETECTED" logged
3. IIS logs all HTTP requests
4. Windows Event Log entries created
5. Application logs track attempts

---

## 📊 Wazuh Integration

### Configure Wazuh Agent

Edit: `C:\Program Files (x86)\ossec-agent\ossec.conf`

```xml
<ossec_config>
  <!-- IIS Access Logs -->
  <localfile>
    <log_format>iis</log_format>
    <location>C:\inetpub\logs\LogFiles\W3SVC1\*.log</location>
  </localfile>

  <!-- Application Authentication Log -->
  <localfile>
    <log_format>syslog</log_format>
    <location>C:\inetpub\logistics\logs\auth.log</location>
  </localfile>

  <!-- Security Events Log -->
  <localfile>
    <log_format>syslog</log_format>
    <location>C:\inetpub\logistics\logs\security_events.log</location>
  </localfile>

  <!-- Windows Event Log (Application) -->
  <localfile>
    <location>Application</location>
    <log_format>eventchannel</log_format>
    <query>Event[System[Provider[@Name='LogisticsSystem']]]</query>
  </localfile>
</ossec_config>
```

Restart Wazuh:
```powershell
Restart-Service Wazuh
```

### Wazuh Rules (on Manager)

Add to `/var/ossec/etc/rules/local_rules.xml`:

```xml
<group name="logistics,iis,windows">
  <!-- IIS Failed Authentication -->
  <rule id="100020" level="5">
    <if_sid>31101</if_sid>
    <url>/index.php</url>
    <description>IIS Logistics - Failed Authentication</description>
  </rule>

  <!-- Brute Force Detection -->
  <rule id="100021" level="10" frequency="5" timeframe="300">
    <if_matched_sid>100020</if_matched_sid>
    <same_source_ip />
    <description>IIS Logistics - BRUTE FORCE ATTACK</description>
  </rule>

  <!-- Critical Brute Force from Application -->
  <rule id="100022" level="12">
    <match>BRUTE FORCE DETECTED</match>
    <description>IIS Logistics - Critical Attack Alert</description>
  </rule>

  <!-- Failed Login Event 4625 -->
  <rule id="100023" level="5">
    <decoded_as>json</decoded_as>
    <field name="EventID">4625</field>
    <description>IIS Logistics - Failed Login (Event 4625)</description>
  </rule>

  <!-- Successful Login Event 4624 -->
  <rule id="100024" level="3">
    <decoded_as>json</decoded_as>
    <field name="EventID">4624</field>
    <description>IIS Logistics - Successful Login (Event 4624)</description>
  </rule>
</group>
```

Restart:
```bash
sudo systemctl restart wazuh-manager
```

---

## ✅ Advantages of IIS Version

Compared to Flask version:

| Feature | Flask Version | IIS Version |
|---------|---------------|-------------|
| Web Server | Flask (Python) | Windows IIS |
| Logs | Simulated IIS format | **Real IIS W3C logs** |
| Windows Events | Custom logging | **Real Windows Event Log** |
| Authentication | Custom code | PHP + Windows integration |
| Realism | Good for demo | **Production-like** |
| Windows Environment | Python app | **Native Windows** |
| SOC Demo | ✅ Good | ✅ **Better** |

---

## 🔧 Troubleshooting

### PHP not working in IIS
```powershell
# Verify PHP installation
php -v

# Check IIS handler mapping
# IIS Manager → Server → Handler Mappings → Look for PHP_via_FastCGI
```

### Site not accessible
```powershell
# Check if IIS is running
Get-Service W3SVC

# Check if site is started
# IIS Manager → Sites → LogisticsManagement → Start
```

### Logs not being created
```powershell
# Check directory permissions
icacls "C:\inetpub\logistics\logs"

# Grant IIS write permissions
icacls "C:\inetpub\logistics\logs" /grant "IIS_IUSRS:(OI)(CI)F" /T
```

### Windows Event Log errors
```powershell
# Re-register event source (as Admin)
.\register-event-source.ps1

# Verify event source
[System.Diagnostics.EventLog]::SourceExists("LogisticsSystem")
```

---

## 📋 Verification Checklist

- [ ] IIS installed and running
- [ ] PHP installed and working
- [ ] LogisticsManagement site created (port 8080)
- [ ] Website accessible at http://localhost:8080
- [ ] Successfully logged in with admin/admin123
- [ ] IIS logs being generated (C:\inetpub\logs\LogFiles\)
- [ ] Application logs created (C:\inetpub\logistics\logs\)
- [ ] Windows Event Source registered (LogisticsSystem)
- [ ] Brute force detection working
- [ ] Wazuh agent configured (if using SIEM)

---

## 🎓 What This Demonstrates

✅ **Real Windows IIS web server**
✅ **Authentic IIS W3C logging**
✅ **Windows Event Log integration**
✅ **Authentication and session management**
✅ **Brute force attack detection**
✅ **Multi-layer logging** (IIS + App + Windows Events)
✅ **Production-like Windows environment**
✅ **SIEM-ready log formats**

---

## 📚 Additional Documentation

- **IIS_SETUP.md** - Detailed step-by-step setup
- **IIS Documentation**: https://docs.microsoft.com/en-us/iis/
- **PHP on IIS**: https://www.php.net/manual/en/install.windows.iis.php

---

## 🔄 Comparison: Flask vs IIS

**When to use Flask version:**
- Quick demo without IIS setup
- Testing on non-Windows systems
- Development environment

**When to use IIS version (THIS ONE):**
- ✅ Real Windows SOC environment
- ✅ Production-like demonstration
- ✅ Authentic Windows Event Logs
- ✅ Real IIS integration
- ✅ Better for presentations/projects

---

## 🚀 Next Steps

1. ✅ Set up IIS and PHP
2. ✅ Deploy logistics application
3. ✅ Test authentication
4. ✅ Simulate brute force attack
5. ✅ Verify all logs are generated
6. ⏳ Configure Wazuh agent
7. ⏳ Create Wazuh dashboard
8. ⏳ Move to System 2 (Temperature Monitoring - Linux)

---

**SOC Project - System 1 (IIS Version)**
**Created: March 25, 2026**
**Status: Production Ready ✅**
