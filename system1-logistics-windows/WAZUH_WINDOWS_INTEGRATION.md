# Wazuh Integration - Windows Agent Setup
## Complete Step-by-Step Guide for System 1

---

## Prerequisites

Before starting, ensure you have:
- ✅ Wazuh Manager installed and running (Linux VM)
- ✅ Wazuh Manager IP address
- ✅ Logistics Management System running and generating logs
- ✅ Windows machine with Administrator access

---

## STEP 1: Install Wazuh Agent on Windows

### Option A: Download and Install (Recommended)

1. **Download Wazuh Windows Agent**
   - Visit: https://packages.wazuh.com/4.x/windows/
   - Download: `wazuh-agent-4.x.x-1.msi`

2. **Install with GUI**
   - Run the MSI installer
   - Enter your Wazuh Manager IP address
   - Agent name: `logistics-windows-system1`
   - Click Install

### Option B: Command Line Installation

Open **PowerShell as Administrator**:

```powershell
# Download Wazuh Agent
Invoke-WebRequest -Uri "https://packages.wazuh.com/4.x/windows/wazuh-agent-4.9.2-1.msi" -OutFile "$env:TEMP\wazuh-agent.msi"

# Install (Replace YOUR_MANAGER_IP)
msiexec.exe /i "$env:TEMP\wazuh-agent.msi" /q WAZUH_MANAGER="YOUR_MANAGER_IP" WAZUH_AGENT_NAME="logistics-windows" WAZUH_REGISTRATION_SERVER="YOUR_MANAGER_IP"
```

**Example:**
```powershell
# If Wazuh Manager IP is 192.168.1.100
msiexec.exe /i "$env:TEMP\wazuh-agent.msi" /q WAZUH_MANAGER="192.168.1.100" WAZUH_AGENT_NAME="logistics-windows" WAZUH_REGISTRATION_SERVER="192.168.1.100"
```

---

## STEP 2: Configure Wazuh Agent to Monitor Logistics Logs

### Edit Wazuh Agent Configuration

1. **Open Configuration File**
   ```powershell
   notepad "C:\Program Files (x86)\ossec-agent\ossec.conf"
   ```

2. **Add Logistics Log Monitoring**

Find the `<ossec_config>` section and add these lines **BEFORE** the closing `</ossec_config>`:

```xml
  <!-- Logistics Management System - Security Events -->
  <localfile>
    <log_format>syslog</log_format>
    <location>D:\downloads\socc\soc-project\system1-logistics-windows\logs\security_events.log</location>
  </localfile>

  <!-- Logistics Management System - IIS Access Log -->
  <localfile>
    <log_format>apache</log_format>
    <location>D:\downloads\socc\soc-project\system1-logistics-windows\logs\iis_access.log</location>
  </localfile>

  <!-- Logistics Management System - Application Log -->
  <localfile>
    <log_format>syslog</log_format>
    <location>D:\downloads\socc\soc-project\system1-logistics-windows\logs\logistics_app.log</location>
  </localfile>
```

**⚠️ Important:** Adjust the file paths to match YOUR installation directory!

3. **Save and Close** the file

---

## STEP 3: Restart Wazuh Agent

```powershell
# PowerShell (Run as Administrator)
Restart-Service -Name "Wazuh"

# Verify service is running
Get-Service -Name "Wazuh"
```

Expected output:
```
Status   Name               DisplayName
------   ----               -----------
Running  Wazuh              Wazuh Agent
```

---

## STEP 4: Verify Agent Connection

### On Windows (Wazuh Agent)

```powershell
# Check agent status
Get-Service Wazuh

# View agent log (last 20 lines)
Get-Content "C:\Program Files (x86)\ossec-agent\ossec.log" -Tail 20
```

Look for:
```
ossec-agent: INFO: Connected to the server (192.168.x.x:1514/tcp)
```

### On Wazuh Manager (Linux)

SSH into your Wazuh Manager:

```bash
# List all agents
sudo /var/ossec/bin/agent_control -l

# You should see:
# ID: 001, Name: logistics-windows, IP: xxx.xxx.xxx.xxx, Status: Active
```

---

## STEP 5: Configure Wazuh Manager Rules

### Create Custom Detection Rules

1. **SSH to Wazuh Manager**
2. **Edit local rules**:
   ```bash
   sudo nano /var/ossec/etc/rules/local_rules.xml
   ```

3. **Add these rules**:

```xml
<!-- Logistics Management System Rules -->
<group name="logistics,authentication,windows">

  <!-- Failed Login - Event ID 4625 -->
  <rule id="100010" level="5">
    <decoded_as>json</decoded_as>
    <field name="EventID">4625</field>
    <description>Logistics System - Failed Login Attempt (Event 4625)</description>
    <group>authentication_failed,pci_dss_10.2.4,pci_dss_10.2.5,gpg13_7.8,gdpr_IV_35.7.d,gdpr_IV_32.2,hipaa_164.312.b,nist_800_53_AU.14,nist_800_53_AC.7,tsc_CC6.1,tsc_CC6.8,tsc_CC7.2,tsc_CC7.3</group>
  </rule>

  <!-- Successful Login - Event ID 4624 -->
  <rule id="100011" level="3">
    <decoded_as>json</decoded_as>
    <field name="EventID">4624</field>
    <description>Logistics System - Successful Login (Event 4624)</description>
    <group>authentication_success,pci_dss_10.2.5,gpg13_7.1,gpg13_7.2,gdpr_IV_32.2,hipaa_164.312.b,nist_800_53_AU.14,nist_800_53_AC.7,tsc_CC6.8,tsc_CC7.2,tsc_CC7.3</group>
  </rule>

  <!-- Brute Force - Multiple Failed Attempts -->
  <rule id="100012" level="10" frequency="5" timeframe="300">
    <if_matched_sid>100010</if_matched_sid>
    <same_field>Username</same_field>
    <description>Logistics System - Possible Brute Force Attack (5 failed attempts in 5 minutes)</description>
    <mitre>
      <id>T1110</id>
    </mitre>
    <group>authentication_failures,attack,pci_dss_11.4,pci_dss_10.2.4,pci_dss_10.2.5,gdpr_IV_35.7.d,gdpr_IV_32.2,hipaa_164.312.b,nist_800_53_SI.4,nist_800_53_AU.14,nist_800_53_AC.7,tsc_CC6.1,tsc_CC6.8,tsc_CC7.2,tsc_CC7.3</group>
  </rule>

  <!-- Critical Brute Force Alert from Application -->
  <rule id="100013" level="12">
    <match>BRUTE FORCE DETECTED</match>
    <description>Logistics System - Brute Force Attack Detected by Application</description>
    <mitre>
      <id>T1110</id>
    </mitre>
    <group>attack,authentication_failures</group>
  </rule>

  <!-- User Logout Event -->
  <rule id="100014" level="3">
    <match>User logout</match>
    <description>Logistics System - User Logout</description>
    <group>authentication</group>
  </rule>

  <!-- Failed Login from IIS Log -->
  <rule id="100015" level="5">
    <match>POST /login</match>
    <description>Logistics System - Login Attempt via IIS</description>
    <group>web,authentication</group>
  </rule>

</group>
```

4. **Save and exit** (Ctrl+X, Y, Enter)

5. **Restart Wazuh Manager**:
   ```bash
   sudo systemctl restart wazuh-manager
   ```

6. **Verify rules loaded**:
   ```bash
   sudo /var/ossec/bin/wazuh-logtest
   # Paste a sample log entry to test
   ```

---

## STEP 6: Test the Integration

### Test 1: Generate Test Logs

1. **On Windows, run the attack simulation**:
   ```powershell
   cd D:\downloads\socc\soc-project\system1-logistics-windows
   python simulate_attack.py
   ```

2. **Check if Wazuh Agent is sending logs**:
   ```powershell
   # View agent log
   Get-Content "C:\Program Files (x86)\ossec-agent\ossec.log" -Tail 50
   ```

### Test 2: Verify Logs in Wazuh Manager

SSH to Wazuh Manager:

```bash
# Real-time alert monitoring
sudo tail -f /var/ossec/logs/alerts/alerts.log

# Search for logistics alerts
sudo grep "Logistics System" /var/ossec/logs/alerts/alerts.log

# Search for brute force
sudo grep "100012\|100013" /var/ossec/logs/alerts/alerts.log
```

### Test 3: Check Wazuh Dashboard

1. **Open Wazuh Dashboard**: `https://YOUR_MANAGER_IP`
2. **Login** with credentials
3. **Go to**: Security Events → Events
4. **Filter by agent**: `logistics-windows`
5. **You should see**:
   - Rule 100010: Failed login attempts
   - Rule 100011: Successful logins
   - Rule 100012: Brute force alerts
   - Rule 100013: Critical brute force

---

## STEP 7: Create Wazuh Dashboard

### Access Wazuh Dashboards

1. Open browser: `https://YOUR_WAZUH_IP`
2. Login (default: admin / admin)
3. Go to **Dashboards** → **Create New Dashboard**

### Create Visualizations

#### 1. Failed Login Timeline
- Type: **Line Chart**
- Index: `wazuh-alerts-*`
- Filter: `rule.id: 100010`
- X-axis: `@timestamp`
- Y-axis: Count

#### 2. Brute Force Alerts Table
- Type: **Data Table**
- Index: `wazuh-alerts-*`
- Filter: `rule.id: (100012 OR 100013)`
- Columns:
  - `@timestamp`
  - `data.Username`
  - `data.IPAddress`
  - `rule.description`

#### 3. User Activity Counter
- Type: **Metric**
- Index: `wazuh-alerts-*`
- Filter: `agent.name: logistics-windows`
- Metric: Count

#### 4. Top Failed Usernames
- Type: **Pie Chart**
- Index: `wazuh-alerts-*`
- Filter: `rule.id: 100010`
- Split: `data.Username.keyword`

#### 5. Source IP Geo Map
- Type: **Maps**
- Index: `wazuh-alerts-*`
- Filter: `rule.groups: authentication`
- Geolocation: `GeoLocation.location`

---

## STEP 8: Configure Email Alerts (Optional)

### On Wazuh Manager

1. Edit configuration:
   ```bash
   sudo nano /var/ossec/etc/ossec.conf
   ```

2. Add email settings:
   ```xml
   <global>
     <email_notification>yes</email_notification>
     <smtp_server>smtp.gmail.com</smtp_server>
     <email_from>wazuh-alerts@yourdomain.com</email_from>
     <email_to>soc-team@yourdomain.com</email_to>
   </global>

   <email_alerts>
     <email_to>soc-team@yourdomain.com</email_to>
     <rule_id>100012,100013</rule_id>
     <do_not_delay/>
   </email_alerts>
   ```

3. Restart:
   ```bash
   sudo systemctl restart wazuh-manager
   ```

---

## TROUBLESHOOTING

### Agent Not Connecting

**Check firewall on Wazuh Manager:**
```bash
sudo firewall-cmd --permanent --add-port=1514/tcp
sudo firewall-cmd --permanent --add-port=1515/tcp
sudo firewall-cmd --reload
```

**Check agent configuration:**
```powershell
Get-Content "C:\Program Files (x86)\ossec-agent\ossec.conf" | Select-String "address"
```

### Logs Not Appearing in Wazuh

**Verify file paths exist:**
```powershell
Test-Path "D:\downloads\socc\soc-project\system1-logistics-windows\logs\*.log"
```

**Check if logs are being generated:**
```powershell
Get-Content "D:\downloads\socc\soc-project\system1-logistics-windows\logs\security_events.log" -Tail 5
```

**Verify Wazuh is reading files:**
```powershell
Get-Content "C:\Program Files (x86)\ossec-agent\ossec.log" | Select-String "Monitoring"
```

### Rules Not Triggering

**Test rules on Wazuh Manager:**
```bash
sudo /var/ossec/bin/wazuh-logtest
```

Paste sample log:
```
2026-03-25 19:25:04,374 - Event ID: 4625 - {"EventID": 4625, "Username": "admin", "IPAddress": "127.0.0.1", "Timestamp": "2026-03-25T19:25:04.374339", "Success": false}
```

Expected output should show which rule matches.

---

## VERIFICATION CHECKLIST

Use this to verify everything is working:

- [ ] Wazuh Agent installed on Windows
- [ ] Agent status: **Active**
- [ ] Configuration file updated with log paths
- [ ] Agent service restarted
- [ ] Agent connected to manager (check agent_control -l)
- [ ] Custom rules added to Wazuh Manager
- [ ] Wazuh Manager restarted
- [ ] Logs visible in Wazuh Dashboard
- [ ] Rule 100010 triggered (failed login)
- [ ] Rule 100012 triggered (brute force)
- [ ] Dashboard created with visualizations
- [ ] Email alerts configured (optional)

---

## EXPECTED RESULTS

After proper configuration, you should see:

✅ **Agent Status**: Active in Wazuh Manager
✅ **Logs Flowing**: All 3 log files monitored
✅ **Failed Logins**: Rule 100010 alerts
✅ **Successful Logins**: Rule 100011 logs
✅ **Brute Force**: Rule 100012/100013 triggered after 5 attempts
✅ **Dashboard**: Real-time visualization
✅ **Alerts**: Email notifications (if configured)

---

## Quick Command Reference

### Windows (PowerShell as Admin)

```powershell
# Check Wazuh service
Get-Service Wazuh

# Restart Wazuh
Restart-Service Wazuh

# View Wazuh logs
Get-Content "C:\Program Files (x86)\ossec-agent\ossec.log" -Tail 50

# Test log files exist
Test-Path "D:\downloads\socc\soc-project\system1-logistics-windows\logs\*.log"

# View generated logs
Get-Content "D:\downloads\socc\soc-project\system1-logistics-windows\logs\security_events.log" -Tail 10
```

### Wazuh Manager (Linux)

```bash
# List agents
sudo /var/ossec/bin/agent_control -l

# View alerts
sudo tail -f /var/ossec/logs/alerts/alerts.log

# Search for logistics alerts
sudo grep "Logistics" /var/ossec/logs/alerts/alerts.log

# Test rules
sudo /var/ossec/bin/wazuh-logtest

# Restart manager
sudo systemctl restart wazuh-manager

# Check manager status
sudo systemctl status wazuh-manager
```

---

## Next Steps

1. ✅ Install Wazuh Agent
2. ✅ Configure log monitoring
3. ✅ Add custom rules
4. ✅ Test with attack simulation
5. ✅ Create dashboard
6. ⏳ Move to System 2 (Temperature Monitoring - Linux)

---

**Created for SOC Project - Phase 2**
**System 1: Logistics Management System (Windows)**
**Last Updated: March 25, 2026**
