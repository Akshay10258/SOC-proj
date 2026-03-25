# System 1 - Logistics Management System with REAL IIS
## Windows Server with IIS Implementation

---

## Overview

This version uses **actual Windows IIS (Internet Information Services)** instead of Flask, providing:
- ✅ Real IIS web server
- ✅ Authentic IIS logs (W3C format)
- ✅ Windows authentication integration
- ✅ PHP-based application
- ✅ Real Windows Event Logs

---

## STEP 1: Enable IIS on Windows

### For Windows 10/11

1. **Open PowerShell as Administrator**

2. **Enable IIS Features**:
```powershell
# Enable IIS
Enable-WindowsOptionalFeature -Online -FeatureName IIS-WebServerRole

# Enable IIS Management Console
Enable-WindowsOptionalFeature -Online -FeatureName IIS-ManagementConsole

# Enable ASP.NET (for dynamic content)
Enable-WindowsOptionalFeature -Online -FeatureName IIS-ASPNET45

# Enable CGI (for PHP)
Enable-WindowsOptionalFeature -Online -FeatureName IIS-CGI

# Enable HTTP Logging
Enable-WindowsOptionalFeature -Online -FeatureName IIS-HttpLogging

# Enable Request Monitor
Enable-WindowsOptionalFeature -Online -FeatureName IIS-RequestMonitor
```

3. **Verify IIS is running**:
```powershell
# Check IIS service
Get-Service W3SVC

# Start IIS if not running
Start-Service W3SVC

# Set to start automatically
Set-Service W3SVC -StartupType Automatic
```

4. **Test IIS**:
   - Open browser: `http://localhost`
   - You should see the IIS default page

---

## STEP 2: Install PHP on IIS

### Download and Install PHP

1. **Download PHP**:
```powershell
# Create PHP directory
New-Item -Path "C:\PHP" -ItemType Directory -Force

# Download PHP (using Chocolatey - easier)
# First install Chocolatey if you don't have it
Set-ExecutionPolicy Bypass -Scope Process -Force
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))

# Install PHP via Chocolatey
choco install php -y

# Or download manually from: https://windows.php.net/download/
```

2. **Configure PHP for IIS**:
```powershell
# Add PHP to PATH
$env:Path += ";C:\PHP"
[Environment]::SetEnvironmentVariable("Path", $env:Path, [EnvironmentVariableTarget]::Machine)

# Copy php.ini
Copy-Item "C:\PHP\php.ini-production" -Destination "C:\PHP\php.ini"
```

3. **Configure IIS to use PHP**:

Open **IIS Manager** → Click on server name → **Handler Mappings** → **Add Module Mapping**:
```
Request path: *.php
Module: FastCgiModule
Executable: C:\PHP\php-cgi.exe
Name: PHP_via_FastCGI
```

---

## STEP 3: Create Logistics Portal Website

### Create Website Directory

```powershell
# Create website root
New-Item -Path "C:\inetpub\logistics" -ItemType Directory -Force

# Set permissions
icacls "C:\inetpub\logistics" /grant "IIS_IUSRS:(OI)(CI)F" /T
```

### Configure IIS Site

1. **Open IIS Manager** (`inetmgr`)
2. **Right-click Sites** → **Add Website**
   - Site name: `LogisticsManagement`
   - Physical path: `C:\inetpub\logistics`
   - Port: `8080` (or any available port)
3. **Click OK**

---

## STEP 4: Create PHP Login Application

Save the following files to `C:\inetpub\logistics\`:

### File: index.php

See the PHP files below in the www/ directory.

---

## STEP 5: Configure IIS Logging

### Enable W3C Logging

1. **Open IIS Manager**
2. **Select your site** (LogisticsManagement)
3. **Double-click "Logging"**
4. **Configure**:
   - Format: **W3C**
   - Directory: `C:\inetpub\logs\LogFiles`
   - Log file rollover: **Daily**

5. **Select Fields** (click "Select Fields"):
   - ✅ Date
   - ✅ Time
   - ✅ Client IP Address
   - ✅ User Name
   - ✅ Method
   - ✅ URI Stem
   - ✅ URI Query
   - ✅ Protocol Status
   - ✅ Protocol Substatus
   - ✅ Win32 Status
   - ✅ Time Taken
   - ✅ User Agent

6. **Click Apply**

### Configure Failed Request Tracing (Optional)

1. **In IIS Manager** → select site
2. **Failed Request Tracing** → **Enable**
3. **Add** → **All content** → **Status codes**: `401-999`

---

## STEP 6: Configure Windows Event Logging

### Enable Audit Logging

```powershell
# Enable audit policy for logon events
auditpol /set /subcategory:"Logon" /success:enable /failure:enable

# Enable audit for account logon
auditpol /set /subcategory:"Account Logon" /success:enable /failure:enable

# Verify settings
auditpol /get /category:"Logon/Logoff"
```

---

## STEP 7: IIS Log Locations

### Default IIS Log Location:
```
C:\inetpub\logs\LogFiles\W3SVC1\
```

Log files named: `u_exYYMMDD.log` (e.g., `u_ex260325.log`)

### Windows Security Event Log:
```powershell
# View security logs
Get-EventLog -LogName Security -Newest 50 | Where-Object {$_.EventID -eq 4624 -or $_.EventID -eq 4625}
```

---

## STEP 8: Configure Wazuh for IIS Logs

### Edit Wazuh Agent Config

```powershell
notepad "C:\Program Files (x86)\ossec-agent\ossec.conf"
```

**Add**:
```xml
<ossec_config>
  <!-- IIS Access Logs -->
  <localfile>
    <log_format>iis</log_format>
    <location>C:\inetpub\logs\LogFiles\W3SVC1\*.log</location>
  </localfile>

  <!-- Windows Security Event Log -->
  <localfile>
    <location>Security</location>
    <log_format>eventchannel</log_format>
    <query>Event/System[EventID=4624 or EventID=4625 or EventID=4648]</query>
  </localfile>

  <!-- Custom Application Log (if using our PHP logging) -->
  <localfile>
    <log_format>syslog</log_format>
    <location>C:\inetpub\logistics\logs\auth.log</location>
  </localfile>
</ossec_config>
```

**Restart Wazuh**:
```powershell
Restart-Service Wazuh
```

---

## STEP 9: Testing

### Test the Website

1. **Open browser**: `http://localhost:8080`
2. **Login with test credentials**:
   - Username: `admin`
   - Password: `admin123`

3. **Simulate brute force**:
   - Try wrong password 5+ times

### Verify IIS Logs

```powershell
# View IIS logs
Get-Content "C:\inetpub\logs\LogFiles\W3SVC1\*.log" -Tail 20

# View Windows Security logs
Get-EventLog -LogName Security -Newest 10 | Where-Object {$_.EventID -eq 4625}
```

---

## Advantages of Real IIS

✅ **Authentic Windows environment**
✅ **Real IIS W3C logs**
✅ **Native Windows Event Log integration**
✅ **Standard Windows authentication**
✅ **Production-like setup**
✅ **Better for SOC demonstration**

---

## Next Steps

1. ✅ Enable IIS features
2. ✅ Install PHP
3. ✅ Create logistics website
4. ✅ Configure logging
5. ✅ Test authentication
6. ✅ Configure Wazuh agent
7. ✅ Verify log collection

---

**See individual PHP files for the complete application code.**

**SOC Project - System 1 (IIS Version)**
**Last Updated: March 25, 2026**
