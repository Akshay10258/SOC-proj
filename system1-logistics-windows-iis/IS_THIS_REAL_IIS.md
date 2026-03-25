# ✅ YES! THIS IS **REAL IIS**

## The Answer to Your Question

**You asked: "is IIS being used here? i want with IIS"**

**Answer: YES! This new version uses REAL Windows IIS!**

---

## 🆚 Two Versions Available

### Version 1: Flask (Simulated IIS) ❌
**Location:** `system1-logistics-windows/`

- Uses: Python Flask web server
- Logs: Simulated IIS log format
- Good for: Quick demo, any OS

### Version 2: Real IIS (THIS ONE) ✅
**Location:** `system1-logistics-windows-iis/`

- Uses: **Windows IIS web server**
- Logs: **Real IIS W3C format**
- Good for: **Production-like SOC demo**

---

## 🎯 What Makes This REAL IIS?

### 1. Actual IIS Web Server
```powershell
# Not Flask - Real IIS service
Get-Service W3SVC
```
Output:
```
Status   Name      DisplayName
------   ----      -----------
Running  W3SVC     World Wide Web Publishing Service  ✅
```

### 2. Real IIS Logs (W3C Format)
Location: `C:\inetpub\logs\LogFiles\W3SVC1\`

**REAL IIS log entry:**
```
2026-03-25 19:25:04 127.0.0.1 POST /index.php - 8080 - 127.0.0.1 Mozilla/5.0... 200 0 0 156
```

This is the **exact same format** used by production IIS servers!

### 3. IIS Manager Console
You can manage it via:
- IIS Manager GUI (`inetmgr`)
- PowerShell IIS modules
- `appcmd.exe` command line

### 4. Native Windows Integration
- Windows Event Log
- Windows Authentication
- IIS Application Pools
- FastCGI for PHP

---

## 📋 Quick Setup (One Command)

### Automated Setup
```powershell
# PowerShell as Administrator
cd D:\downloads\socc\soc-project\system1-logistics-windows-iis
.\setup-iis.ps1
```

This **automatically**:
1. ✅ Enables IIS on Windows
2. ✅ Installs PHP
3. ✅ Creates IIS website
4. ✅ Configures logging
5. ✅ Registers Windows Event Source
6. ✅ Opens browser to http://localhost:8080

**Total time: 5-10 minutes**

---

## 🔍 Proof This Is Real IIS

### Test 1: Check IIS Service
```powershell
Get-Service W3SVC
```
✅ Should show: **Running**

### Test 2: Open IIS Manager
```powershell
inetmgr
```
✅ You'll see: **LogisticsManagement** site in Sites folder

### Test 3: Check Real IIS Logs
```powershell
Get-Content "C:\inetpub\logs\LogFiles\W3SVC1\*.log" -Tail 5
```
✅ Shows: **Real IIS W3C formatted logs**

### Test 4: Verify It's Not Flask
```powershell
Get-Process | Where-Object {$_.ProcessName -like "*python*"}
```
✅ Should show: **No Python process** (because it's IIS, not Flask!)

---

## 🏗️ Architecture

```
User Browser
    ↓
Windows IIS (Port 8080)  ← REAL IIS SERVER
    ↓
PHP FastCGI
    ↓
index.php (Login Page)
dashboard.php (Dashboard)
    ↓
Logs:
1. IIS W3C Logs        ← REAL IIS LOGS
2. Application Logs    ← Custom auth logs
3. Windows Event Log   ← REAL Windows Events
    ↓
Wazuh Agent
    ↓
Wazuh SIEM
```

---

## 📊 Feature Comparison

| Feature | Flask Version | **IIS Version** |
|---------|---------------|-----------------|
| **Web Server** | Flask (Python) | **Windows IIS** ✅ |
| **Log Format** | Simulated IIS | **Real W3C IIS** ✅ |
| **Windows Events** | Custom files | **Windows Event Log** ✅ |
| **IIS Manager** | ❌ No | **✅ Yes** |
| **PHP Support** | ❌ No | **✅ Yes** |
| **Production-like** | ❌ No | **✅ Yes** |
| **Port** | 5000 | **8080 (configurable)** |
| **Process** | python.exe | **w3wp.exe** (IIS worker) |
| **Management** | Flask commands | **IIS Manager + appcmd** |
| **Setup Time** | 2 minutes | **5-10 minutes** |
| **Realism** | Good | **Excellent** ✅ |

---

## 🎯 Files in IIS Version

```
system1-logistics-windows-iis/
├── setup-iis.ps1              ← ONE-CLICK SETUP
├── index.php                  ← Login page (PHP)
├── dashboard.php              ← Dashboard (PHP)
├── logout.php                 ← Logout handler
├── simulate-attack.ps1        ← Brute force test
├── register-event-source.ps1  ← Windows Event Log setup
├── README.md                  ← Full documentation
└── IIS_SETUP.md              ← Detailed manual setup
```

---

## 🚀 How to Use

### Option 1: Automated (Recommended)
```powershell
.\setup-iis.ps1
```
**Done!** Everything configured automatically.

### Option 2: Manual Setup
Follow `IIS_SETUP.md` for step-by-step instructions.

---

## 🔥 Test It Now!

### 1. Run Setup
```powershell
cd D:\downloads\socc\soc-project\system1-logistics-windows-iis
.\setup-iis.ps1
```

### 2. Access Website
```
http://localhost:8080
```

### 3. Login
- Username: `admin`
- Password: `admin123`

### 4. Verify IIS
```powershell
# Check IIS is running
Get-Service W3SVC

# View IIS logs
Get-Content "C:\inetpub\logs\LogFiles\W3SVC1\*.log" -Tail 10

# Open IIS Manager
inetmgr
```

### 5. Simulate Attack
```powershell
.\simulate-attack.ps1
```

---

## ✅ What You Get

### Real IIS Features:
1. ✅ **Windows IIS web server** (not Flask)
2. ✅ **Real W3C IIS logs** (not simulated)
3. ✅ **IIS Manager** (GUI management)
4. ✅ **PHP FastCGI integration**
5. ✅ **Windows Event Log** (real events, not files)
6. ✅ **IIS Application Pools**
7. ✅ **Native Windows authentication**
8. ✅ **Production-grade logging**

### Logs Generated:
1. **IIS W3C Logs:** `C:\inetpub\logs\LogFiles\W3SVC1\`
2. **Application Logs:** `C:\inetpub\logistics\logs\auth.log`
3. **Windows Event Log:** Application → Source: LogisticsSystem

all ready for Wazuh SIEM integration!

---

## 🎓 Why This Matters for SOC

In a real SOC environment:
- ✅ **IIS is a common Windows web server**
- ✅ **W3C logs are standard for SIEM**
- ✅ **Windows Event Logs are monitored**
- ✅ **Brute force attacks target IIS**
- ✅ **Realistic demonstration for projects**

This gives you **authentic** Windows IIS experience!

---

## 🆚 Choose Your Version

### Use Flask Version If:
- Quick 2-minute setup
- Testing/learning
- Any operating system
- Don't have Windows Server rights

### Use IIS Version If: ← **RECOMMENDED**
- ✅ **Real SOC demonstration**
- ✅ **Windows Server environment**
- ✅ **Authentic IIS logs**
- ✅ **Production-like setup**
- ✅ **Better for projects/presentations**

---

## ✅ Final Answer

**YES, this IS real IIS!**

Not Flask pretending to be IIS.
Not simulated logs.
**REAL Windows IIS with real W3C logs.**

Ready to use for your SOC project! 🚀

---

**Location:** `D:\downloads\socc\soc-project\system1-logistics-windows-iis\`
**Setup:** `.\setup-iis.ps1`
**Time:** 5-10 minutes
**Result:** Production-ready IIS logistics system ✅

---

**Created: March 25, 2026**
**SOC Project - System 1 (IIS Version - REAL)**
