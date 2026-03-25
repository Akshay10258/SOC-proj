# System 1 - Logistics Management System (Windows)

## Overview
Web-based logistics management portal that simulates authentication and generates security logs for SOC monitoring.

## Features
- ✅ Web-based login portal
- ✅ User authentication with password validation
- ✅ Brute force attack detection (5+ failed attempts in 5 minutes)
- ✅ Windows Event Log simulation (Event IDs 4624/4625)
- ✅ IIS-style access logs
- ✅ Logistics dashboard with shipment tracking
- ✅ Session management
- ✅ Comprehensive logging for SIEM integration

## Architecture

```
User → Login Portal (Flask Web App)
  ↓
  Authentication & Logging
  ↓
  Logs Generated:
  - security_events.log (Windows Event Log format)
  - iis_access.log (IIS access log format)
  - logistics_app.log (Application logs)
  ↓
  Wazuh Agent → Wazuh SIEM
```

## Installation

### Prerequisites
- Python 3.8 or higher
- pip (Python package manager)

### Setup Steps

1. **Install Python Dependencies**
   ```bash
   cd soc-project/system1-logistics-windows
   pip install -r requirements.txt
   ```

2. **Run the Application**
   ```bash
   python app.py
   ```

3. **Access the Portal**
   - Open browser: `http://localhost:5000`
   - Login page will be displayed

## Test Credentials

| Username | Password | Role |
|----------|----------|------|
| admin | admin123 | Administrator |
| logistics_manager | manager456 | Manager |
| warehouse_staff | staff789 | Staff |

## Log Files

All logs are stored in the `logs/` directory:

### 1. security_events.log
**Simulates Windows Security Event Logs**
- Event ID 4624: Successful authentication
- Event ID 4625: Failed authentication
- Format: JSON with timestamp, username, IP address

Example:
```
2026-03-25 10:30:15 - Event ID: 4625 - {"EventID": 4625, "Username": "admin", "IPAddress": "127.0.0.1", "Timestamp": "2026-03-25T10:30:15", "Success": false}
```

### 2. iis_access.log
**Simulates IIS Web Server Access Logs**
- HTTP method, path, status code
- Client IP address
- Username (if authenticated)

Example:
```
127.0.0.1 - admin [25/Mar/2026:10:30:15] "POST /login HTTP/1.1" 200
```

### 3. logistics_app.log
**Application-level logs**
- Login attempts
- Brute force detection
- Session events

## Attack Simulation

### Brute Force Attack Demo

1. **Navigate to login page**: `http://localhost:5000`

2. **Enter wrong credentials multiple times** (5+ attempts):
   - Username: `admin`
   - Password: `wrongpassword`

3. **Check logs for detection**:
   ```bash
   # View failed login events
   type logs\security_events.log | findstr "4625"

   # Check for brute force alert
   type logs\logistics_app.log | findstr "BRUTE FORCE"
   ```

4. **Expected Output**:
   - Multiple Event ID 4625 entries
   - CRITICAL log: "BRUTE FORCE DETECTED"
   - Web UI shows: "Account locked due to multiple failed attempts"

## Wazuh Integration

### Configure Wazuh Agent (Windows)

1. **Install Wazuh Agent** on Windows machine

2. **Edit Wazuh Agent Config** (`C:\Program Files (x86)\ossec-agent\ossec.conf`):

```xml
<ossec_config>
  <localfile>
    <log_format>syslog</log_format>
    <location>D:\downloads\socc\soc-project\system1-logistics-windows\logs\security_events.log</location>
  </localfile>

  <localfile>
    <log_format>syslog</log_format>
    <location>D:\downloads\socc\soc-project\system1-logistics-windows\logs\iis_access.log</location>
  </localfile>

  <localfile>
    <log_format>syslog</log_format>
    <location>D:\downloads\socc\soc-project\system1-logistics-windows\logs\logistics_app.log</location>
  </localfile>
</ossec_config>
```

3. **Restart Wazuh Agent**:
   ```powershell
   Restart-Service -Name "Wazuh"
   ```

### Wazuh Rules for Detection

Create custom rules in Wazuh Manager (`/var/ossec/etc/rules/local_rules.xml`):

```xml
<group name="logistics_authentication">
  <!-- Failed Login Detection -->
  <rule id="100001" level="5">
    <decoded_as>json</decoded_as>
    <field name="EventID">4625</field>
    <description>Logistics System - Failed Login Attempt</description>
    <group>authentication_failed</group>
  </rule>

  <!-- Successful Login -->
  <rule id="100002" level="3">
    <decoded_as>json</decoded_as>
    <field name="EventID">4624</field>
    <description>Logistics System - Successful Login</description>
    <group>authentication_success</group>
  </rule>

  <!-- Brute Force Detection -->
  <rule id="100003" level="10" frequency="5" timeframe="300">
    <if_matched_sid>100001</if_matched_sid>
    <same_source_ip />
    <description>Logistics System - Brute Force Attack Detected</description>
    <group>authentication_failures</group>
  </rule>
</group>
```

## Dashboard Monitoring

Once integrated with Wazuh, create a custom dashboard:

**Logistics Security Panel**
- Failed login attempts (Event 4625)
- Successful logins (Event 4624)
- Brute force alerts
- User activity timeline
- Top failed usernames
- Source IP geolocation

## Troubleshooting

### Port Already in Use
```bash
# Change port in app.py
app.run(host='0.0.0.0', port=5001, debug=True)
```

### Logs Not Generated
```bash
# Check if logs directory exists
dir logs

# Run with verbose logging
python app.py
```

### Cannot Access from Other Machines
- Ensure firewall allows port 5000
- Verify `host='0.0.0.0'` in app.py

## Security Notes

⚠️ **This is a simulation for SOC training purposes**
- Passwords are hashed but use weak test credentials
- No HTTPS (use for demo only)
- No actual account lockout mechanism
- Logs stored locally (not production-ready)

## Next Steps

1. ✅ Test the login portal
2. ✅ Simulate brute force attack
3. ✅ Verify logs are generated
4. ⏳ Install and configure Wazuh agent
5. ⏳ Create Wazuh dashboard
6. ⏳ Move to System 2 (Temperature Monitoring - Linux)

## Integration with Other Systems

This system is part of a complete SOC environment:
- **System 1 (Windows)**: Logistics Management ← YOU ARE HERE
- **System 2 (Linux)**: Temperature Monitoring
- **System 3 (Web Server)**: Cloud Dashboard
- **System 4 (Network)**: DHCP/Firewall Logs

## Author
SOC Project - Phase 2 Implementation
Date: March 25, 2026
