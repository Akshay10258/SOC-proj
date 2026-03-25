# Wazuh Integration Guide - System 1 (Logistics Management)

## Overview
This guide configures Wazuh agent to collect logs from the Logistics Management System and send them to the Wazuh SIEM for monitoring.

## Prerequisites
- Wazuh Manager installed and running
- Wazuh Agent installed on Windows system
- Logistics Management System running and generating logs

## Step 1: Install Wazuh Agent (Windows)

### Download and Install
1. Download Wazuh Agent from official website
2. Run installer: `wazuh-agent-4.x.x-1.msi`
3. During installation, provide:
   - Wazuh Manager IP: `<your-wazuh-manager-ip>`
   - Agent name: `logistics-windows`

### Alternative: Command Line Installation
```powershell
# Download
Invoke-WebRequest -Uri https://packages.wazuh.com/4.x/windows/wazuh-agent-4.x.x-1.msi -OutFile wazuh-agent.msi

# Install
msiexec.exe /i wazuh-agent.msi /q WAZUH_MANAGER='<manager-ip>' WAZUH_AGENT_NAME='logistics-windows'
```

## Step 2: Configure Wazuh Agent

### Edit Configuration File
Location: `C:\Program Files (x86)\ossec-agent\ossec.conf`

Add the following inside `<ossec_config>` section:

```xml
<ossec_config>
  <!-- Logistics System - Security Events Log -->
  <localfile>
    <log_format>syslog</log_format>
    <location>D:\downloads\socc\soc-project\system1-logistics-windows\logs\security_events.log</location>
  </localfile>

  <!-- Logistics System - IIS Access Log -->
  <localfile>
    <log_format>apache</log_format>
    <location>D:\downloads\socc\soc-project\system1-logistics-windows\logs\iis_access.log</location>
  </localfile>

  <!-- Logistics System - Application Log -->
  <localfile>
    <log_format>syslog</log_format>
    <location>D:\downloads\socc\soc-project\system1-logistics-windows\logs\logistics_app.log</location>
  </localfile>

  <!-- Windows Event Logs (Standard) -->
  <localfile>
    <location>Security</location>
    <log_format>eventchannel</log_format>
    <query>Event/System[EventID=4624 or EventID=4625]</query>
  </localfile>
</ossec_config>
```

**Note:** Adjust the log file paths based on your installation directory.

### Restart Wazuh Agent
```powershell
# PowerShell (Run as Administrator)
Restart-Service -Name "Wazuh"

# Or Command Prompt
net stop Wazuh
net start Wazuh
```

## Step 3: Configure Wazuh Manager Rules

### Create Custom Rules for Logistics System

SSH into Wazuh Manager and edit local rules:
```bash
sudo nano /var/ossec/etc/rules/local_rules.xml
```

Add the following rules:

```xml
<group name="logistics,authentication">
  <!-- Logistics System: Failed Login -->
  <rule id="100010" level="5">
    <decoded_as>json</decoded_as>
    <field name="EventID">4625</field>
    <description>Logistics System - Failed Login Attempt</description>
    <group>authentication_failed,pci_dss_10.2.4,pci_dss_10.2.5,</group>
  </rule>

  <!-- Logistics System: Successful Login -->
  <rule id="100011" level="3">
    <decoded_as>json</decoded_as>
    <field name="EventID">4624</field>
    <description>Logistics System - Successful Login</description>
    <group>authentication_success,pci_dss_10.2.5,</group>
  </rule>

  <!-- Logistics System: Brute Force Detection -->
  <rule id="100012" level="10" frequency="5" timeframe="300">
    <if_matched_sid>100010</if_matched_sid>
    <same_field>Username</same_field>
    <description>Logistics System - Multiple Failed Login Attempts (Brute Force)</description>
    <group>authentication_failures,attack,</group>
  </rule>

  <!-- Logistics System: Critical Brute Force Alert -->
  <rule id="100013" level="12">
    <match>BRUTE FORCE DETECTED</match>
    <description>Logistics System - Brute Force Attack Detected by Application</description>
    <group>attack,authentication_failures,</group>
  </rule>

  <!-- Logistics System: User Logout -->
  <rule id="100014" level="3">
    <match>User logout</match>
    <description>Logistics System - User Logout</description>
    <group>authentication,</group>
  </rule>
</group>
```

### Restart Wazuh Manager
```bash
sudo systemctl restart wazuh-manager
```

## Step 4: Create Wazuh Dashboard

### Access Wazuh Dashboard
1. Open browser: `https://<wazuh-manager-ip>`
2. Login with credentials
3. Navigate to **Dashboards** → **Create New Dashboard**

### Dashboard Configuration: Logistics Security Panel

#### Visualizations to Create:

1. **Failed Login Attempts (Time Series)**
   - Type: Line Chart
   - Index: wazuh-alerts-*
   - Filter: rule.id: 100010
   - X-axis: @timestamp
   - Y-axis: Count

2. **Successful Logins (Counter)**
   - Type: Metric
   - Index: wazuh-alerts-*
   - Filter: rule.id: 100011
   - Metric: Count

3. **Brute Force Alerts (Table)**
   - Type: Data Table
   - Index: wazuh-alerts-*
   - Filter: rule.id: 100012 OR rule.id: 100013
   - Columns: @timestamp, data.Username, data.IPAddress

4. **Top Failed Usernames (Pie Chart)**
   - Type: Pie Chart
   - Index: wazuh-alerts-*
   - Filter: rule.id: 100010
   - Split slices: data.Username

5. **Source IP Geolocation (Map)**
   - Type: Coordinate Map
   - Index: wazuh-alerts-*
   - Filter: rule.id: 100010 OR rule.id: 100011
   - Geohash: GeoIP.location

6. **User Activity Timeline (Timeline)**
   - Type: Timeline
   - Index: wazuh-alerts-*
   - Filter: rule.groups: authentication
   - Time field: @timestamp

## Step 5: Testing Integration

### Test 1: Verify Agent Connection
```powershell
# On Windows (Agent)
Get-Service Wazuh

# Check agent status
& "C:\Program Files (x86)\ossec-agent\agent-auth.exe" -m <manager-ip>
```

On Wazuh Manager:
```bash
sudo /var/ossec/bin/agent_control -l
# Should show 'logistics-windows' as Active
```

### Test 2: Verify Log Collection

1. **Generate test login**:
   - Open `http://localhost:5000`
   - Enter wrong credentials

2. **Check logs on Windows**:
   ```powershell
   Get-Content "D:\downloads\socc\soc-project\system1-logistics-windows\logs\security_events.log" -Tail 10
   ```

3. **Check on Wazuh Manager**:
   ```bash
   tail -f /var/ossec/logs/alerts/alerts.log | grep logistics
   ```

### Test 3: Brute Force Detection

1. **Run attack simulation**:
   ```powershell
   cd soc-project\system1-logistics-windows
   python simulate_attack.py
   ```

2. **Check Wazuh Dashboard**:
   - Navigate to **Security Events**
   - Filter by agent: "logistics-windows"
   - Look for Rule ID: 100012 or 100013
   - Should see brute force alert

## Step 6: Configure Email Alerts (Optional)

### Edit Wazuh Manager Configuration
```bash
sudo nano /var/ossec/etc/ossec.conf
```

Add email notification:
```xml
<global>
  <email_notification>yes</email_notification>
  <smtp_server>smtp.gmail.com</smtp_server>
  <email_from>wazuh@yourdomain.com</email_from>
  <email_to>soc@yourdomain.com</email_to>
</global>

<email_alerts>
  <email_to>soc@yourdomain.com</email_to>
  <rule_id>100012,100013</rule_id>
  <do_not_delay/>
</email_alerts>
```

## Troubleshooting

### Agent Not Connecting
```powershell
# Check agent log
Get-Content "C:\Program Files (x86)\ossec-agent\ossec.log" -Tail 50

# Verify manager IP in ossec.conf
Get-Content "C:\Program Files (x86)\ossec-agent\ossec.conf" | Select-String "address"
```

### Logs Not Showing in Wazuh
1. Verify file paths in `ossec.conf`
2. Check file permissions
3. Ensure logs are being generated:
   ```powershell
   Test-Path "D:\downloads\socc\soc-project\system1-logistics-windows\logs\*.log"
   ```

### Rules Not Triggering
```bash
# Test rules on Wazuh Manager
/var/ossec/bin/wazuh-logtest

# Paste sample log entry and check if rule matches
```

## Expected Results

After proper configuration:

✅ **Agent Status**: Active and connected
✅ **Logs Flowing**: Security, IIS, Application logs visible in Wazuh
✅ **Failed Logins**: Detected and alerted (Rule 100010)
✅ **Successful Logins**: Logged and monitored (Rule 100011)
✅ **Brute Force**: Triggered after 5 failed attempts (Rule 100012)
✅ **Dashboard**: Shows real-time authentication events

## Next Steps

1. ✅ Complete System 1 integration
2. ⏳ Move to System 2: Temperature Monitoring (Linux)
3. ⏳ Configure Linux agent for temperature logs
4. ⏳ Create unified SOC dashboard

## References

- Wazuh Documentation: https://documentation.wazuh.com
- Rule Configuration: https://documentation.wazuh.com/current/user-manual/ruleset/
- Custom Decoders: https://documentation.wazuh.com/current/user-manual/ruleset/custom.html

---

**SOC Project - Phase 2 Implementation**
System 1: Logistics Management System (Windows)
Last Updated: March 25, 2026
