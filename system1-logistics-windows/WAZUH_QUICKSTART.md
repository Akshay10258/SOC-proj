# 🚀 Wazuh Integration - Quick Start Card

## 📋 30-Minute Setup Checklist

### Phase 1: Install Wazuh Agent (5 mins)
```powershell
# Download and install
Invoke-WebRequest -Uri "https://packages.wazuh.com/4.x/windows/wazuh-agent-4.9.2-1.msi" -OutFile "$env:TEMP\wazuh-agent.msi"

# Install (REPLACE 192.168.1.100 with YOUR Wazuh Manager IP)
msiexec.exe /i "$env:TEMP\wazuh-agent.msi" /q WAZUH_MANAGER="192.168.1.100" WAZUH_AGENT_NAME="logistics-windows"
```

### Phase 2: Configure Agent (5 mins)
```powershell
# Open config file
notepad "C:\Program Files (x86)\ossec-agent\ossec.conf"
```

**ADD BEFORE `</ossec_config>`:**
```xml
  <localfile>
    <log_format>syslog</log_format>
    <location>D:\downloads\socc\soc-project\system1-logistics-windows\logs\security_events.log</location>
  </localfile>
  <localfile>
    <log_format>apache</log_format>
    <location>D:\downloads\socc\soc-project\system1-logistics-windows\logs\iis_access.log</location>
  </localfile>
  <localfile>
    <log_format>syslog</log_format>
    <location>D:\downloads\socc\soc-project\system1-logistics-windows\logs\logistics_app.log</location>
  </localfile>
```

**Restart Agent:**
```powershell
Restart-Service Wazuh
```

### Phase 3: Add Rules to Wazuh Manager (10 mins)
**SSH to Wazuh Manager:**
```bash
sudo nano /var/ossec/etc/rules/local_rules.xml
```

**ADD:**
```xml
<group name="logistics,authentication">
  <rule id="100010" level="5">
    <decoded_as>json</decoded_as>
    <field name="EventID">4625</field>
    <description>Logistics - Failed Login (4625)</description>
  </rule>

  <rule id="100011" level="3">
    <decoded_as>json</decoded_as>
    <field name="EventID">4624</field>
    <description>Logistics - Successful Login (4624)</description>
  </rule>

  <rule id="100012" level="10" frequency="5" timeframe="300">
    <if_matched_sid>100010</if_matched_sid>
    <same_field>Username</same_field>
    <description>Logistics - BRUTE FORCE ATTACK</description>
  </rule>

  <rule id="100013" level="12">
    <match>BRUTE FORCE DETECTED</match>
    <description>Logistics - Critical Brute Force Alert</description>
  </rule>
</group>
```

**Restart:**
```bash
sudo systemctl restart wazuh-manager
```

### Phase 4: Test (5 mins)
**Run attack simulation:**
```powershell
cd D:\downloads\socc\soc-project\system1-logistics-windows
python simulate_attack.py
```

**Check Wazuh Dashboard:**
- Go to: `https://YOUR_WAZUH_IP`
- Security Events → Filter by agent: `logistics-windows`
- Look for Rule IDs: 100010, 100012, 100013

### Phase 5: Verify (5 mins)
```bash
# On Wazuh Manager
sudo /var/ossec/bin/agent_control -l
# Should show: logistics-windows - Active

# View alerts
sudo tail -f /var/ossec/logs/alerts/alerts.log | grep "Logistics"
```

---

## 🔍 What You'll See in Wazuh

### When You Login Successfully
```
Rule: 100011 - Logistics - Successful Login (4624)
User: admin
IP: 127.0.0.1
Severity: INFO (Level 3)
```

### When Login Fails
```
Rule: 100010 - Logistics - Failed Login (4625)
User: admin
IP: 127.0.0.1
Severity: WARNING (Level 5)
```

### When Brute Force Detected
```
Rule: 100012 - Logistics - BRUTE FORCE ATTACK
User: admin
IP: 127.0.0.1
Attempts: 5+ in 5 minutes
Severity: HIGH (Level 10)
```

```
Rule: 100013 - Logistics - Critical Brute Force Alert
Message: BRUTE FORCE DETECTED: admin from 127.0.0.1
Severity: CRITICAL (Level 12)
```

---

## 🎯 Architecture Flow

```
User Login Attempt
    ↓
Flask App (app.py)
    ↓
Logs Generated:
  - security_events.log (Event 4624/4625)
  - iis_access.log (HTTP logs)
  - logistics_app.log (App logs)
    ↓
Wazuh Agent (Windows)
  - Monitors 3 log files
  - Sends to Wazuh Manager
    ↓
Wazuh Manager (Linux)
  - Applies Rules (100010-100013)
  - Detects brute force
  - Creates alerts
    ↓
Wazuh Dashboard
  - Visualizations
  - Alert management
  - Incident response
    ↓
SOC Analyst
  - Reviews alerts
  - Investigates incidents
  - Takes action
```

---

## 🛠️ Troubleshooting

### Agent Not Connecting?
```powershell
# Check if agent is running
Get-Service Wazuh

# View agent logs
Get-Content "C:\Program Files (x86)\ossec-agent\ossec.log" -Tail 20

# Look for: "Connected to the server"
```

### No Alerts in Wazuh?
```bash
# On Wazuh Manager - check if agent is active
sudo /var/ossec/bin/agent_control -l

# Check if logs are coming in
sudo tail -f /var/ossec/logs/ossec.log | grep "logistics-windows"
```

### Rules Not Triggering?
```bash
# Test rules manually
sudo /var/ossec/bin/wazuh-logtest

# Paste this sample:
2026-03-25 19:25:04,374 - Event ID: 4625 - {"EventID": 4625, "Username": "admin", "IPAddress": "127.0.0.1", "Timestamp": "2026-03-25T19:25:04.374339", "Success": false}

# Should match Rule 100010
```

---

## 📊 Dashboard Queries

### Search for Failed Logins
```
rule.id: 100010
```

### Search for Brute Force
```
rule.id: (100012 OR 100013)
```

### Search by Username
```
data.Username: "admin"
```

### Search by IP
```
data.IPAddress: "127.0.0.1"
```

---

## ✅ Success Indicators

- [ ] Wazuh Agent: **Active**
- [ ] Agent logs show: "Connected to server"
- [ ] Dashboard shows agent: **logistics-windows**
- [ ] Failed login generates Rule 100010
- [ ] 5+ failed attempts trigger Rule 100012
- [ ] BRUTE FORCE log triggers Rule 100013
- [ ] Alerts visible in Security Events

---

## 📞 Quick Commands

**Windows:**
```powershell
# Service status
Get-Service Wazuh

# Restart agent
Restart-Service Wazuh

# View logs
Get-Content "C:\Program Files (x86)\ossec-agent\ossec.log" -Tail 50
```

**Wazuh Manager:**
```bash
# List agents
sudo /var/ossec/bin/agent_control -l

# View alerts
sudo tail -f /var/ossec/logs/alerts/alerts.log

# Restart manager
sudo systemctl restart wazuh-manager
```

---

## 🎓 What This Demonstrates

✅ **Windows Event Log Monitoring** - Event IDs 4624/4625
✅ **Web Server Log Analysis** - IIS access logs
✅ **Application Log Monitoring** - Custom app logs
✅ **Brute Force Detection** - Frequency-based rules
✅ **Real-time Alerting** - SOC dashboard
✅ **Incident Investigation** - Log correlation

---

**For detailed instructions, see:** `WAZUH_WINDOWS_INTEGRATION.md`

**SOC Project - System 1**
**Quick Reference Card**
