# 🚀 Installation & Setup Guide

## System Requirements

### Hardware
- **CPU:** 1+ core
- **RAM:** 512MB+ available
- **Disk:** 2GB+ free space
- **Network:** Internet connection (for Wazuh communication)

### Software
- **OS:** Linux (Ubuntu 20.04+, Debian 10+, RHEL 8+)
- **Wazuh Agent:** Version 4.x
- **Shell:** Bash
- **Permissions:** sudo/root access

---

## ⚙️ PRE-INSTALLATION CHECKLIST

Before running the IoT gateway setup:

### ✅ Step 1: Install Wazuh Agent

**Ubuntu/Debian:**
```bash
# Download Wazuh GPG key
curl -s https://packages.wazuh.com/key/GPG-KEY-WAZUH | sudo gpg --no-default-keyring --keyring gnupg-ring:/usr/share/keyrings/wazuh.gpg --import && sudo chmod 644 /usr/share/keyrings/wazuh.gpg

# Add repository
echo "deb [signed-by=/usr/share/keyrings/wazuh.gpg] https://packages.wazuh.com/4.x/apt/ stable main" | sudo tee -a /etc/apt/sources.list.d/wazuh.list

# Update and install
sudo apt update
sudo WAZUH_MANAGER='<WAZUH_MANAGER_IP>' apt install wazuh-agent

# Replace <WAZUH_MANAGER_IP> with your Wazuh manager IP address
```

**RHEL/CentOS:**
```bash
# Import GPG key
sudo rpm --import https://packages.wazuh.com/key/GPG-KEY-WAZUH

# Add repository
cat > /etc/yum.repos.d/wazuh.repo << EOF
[wazuh]
gpgcheck=1
gpgkey=https://packages.wazuh.com/key/GPG-KEY-WAZUH
enabled=1
name=EL-\$releasever - Wazuh
baseurl=https://packages.wazuh.com/4.x/yum/
protect=1
EOF

# Install
sudo WAZUH_MANAGER='<WAZUH_MANAGER_IP>' yum install wazuh-agent
```

### ✅ Step 2: Start Wazuh Agent

```bash
# Enable service
sudo systemctl daemon-reload
sudo systemctl enable wazuh-agent

# Start service
sudo systemctl start wazuh-agent

# Check status
sudo systemctl status wazuh-agent
```

**Expected output:**
```
● wazuh-agent.service - Wazuh agent
   Loaded: loaded (/lib/systemd/system/wazuh-agent.service; enabled)
   Active: active (running) since ...
```

### ✅ Step 3: Verify Wazuh Installation

```bash
# Check Wazuh control
sudo /var/ossec/bin/wazuh-control info

# Expected output shows:
# - WAZUH_HOME=/var/ossec
# - WAZUH_VERSION=4.x.x
# - Connected to manager
```

---

## 🎯 IOT GATEWAY INSTALLATION

### Option A: Automated Setup (Recommended)

**1. Navigate to project directory:**
```bash
cd /path/to/system3-iot-gateway/scripts
```

**2. Make scripts executable:**
```bash
chmod +x *.sh
```

**3. Run setup script:**
```bash
sudo ./setup.sh
```

**What the script does:**
```
✓ Creates /var/log/iot_gateway.log
✓ Backs up existing Wazuh config
✓ Adds IoT log monitoring to ossec.conf
✓ Installs custom detection rules
✓ Makes scripts executable
✓ Tests configuration
✓ Restarts Wazuh agent
✓ Generates initial log entries
✓ Verifies monitoring active
```

**Expected duration:** 30-60 seconds

**Expected output:**
```
=========================================
          SETUP COMPLETE!
=========================================

Next Steps:
1. Start live simulation:
   sudo /path/to/scripts/iot_simulator_live.sh

2. Or inject test attack:
   sudo /path/to/scripts/inject_attack.sh
...
```

---

### Option B: Manual Setup

If automated setup fails or you prefer manual installation:

#### Step 1: Create Log File
```bash
sudo touch /var/log/iot_gateway.log
sudo chmod 644 /var/log/iot_gateway.log
sudo chown root:root /var/log/iot_gateway.log
```

#### Step 2: Backup Wazuh Config
```bash
sudo cp /var/ossec/etc/ossec.conf /var/ossec/etc/ossec.conf.backup.$(date +%Y%m%d)
```

#### Step 3: Edit Wazuh Configuration
```bash
sudo nano /var/ossec/etc/ossec.conf
```

Find the `<ossec_config>` section and add before the closing `</ossec_config>` tag:

```xml
  <!-- IoT Gateway Log Monitoring -->
  <localfile>
    <log_format>syslog</log_format>
    <location>/var/log/iot_gateway.log</location>
  </localfile>
```

**Save:** Ctrl+O, Enter, Ctrl+X

#### Step 4: Install Detection Rules
```bash
# Create rules directory if needed
sudo mkdir -p /var/ossec/etc/rules

# Copy rules file
sudo cp /path/to/system3-iot-gateway/config/local_iot_rules.xml /var/ossec/etc/rules/

# Set permissions
sudo chmod 640 /var/ossec/etc/rules/local_iot_rules.xml
sudo chown root:ossec /var/ossec/etc/rules/local_iot_rules.xml
```

#### Step 5: Test Configuration
```bash
sudo /var/ossec/bin/wazuh-control info

# Should show:
# Log files monitored:
#   - /var/log/iot_gateway.log (syslog)
```

#### Step 6: Restart Wazuh Agent
```bash
sudo systemctl restart wazuh-agent
sudo systemctl status wazuh-agent
```

#### Step 7: Generate Test Logs
```bash
echo "$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK01 TEMP=5.2 STATUS=OK" | sudo tee -a /var/log/iot_gateway.log
echo "$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK01 HEARTBEAT=ACTIVE" | sudo tee -a /var/log/iot_gateway.log
```

---

## 🧪 POST-INSTALLATION VERIFICATION

### Test 1: Log File Monitoring

**Command:**
```bash
sudo /var/ossec/bin/wazuh-control info | grep iot_gateway
```

**Expected output:**
```
   - /var/log/iot_gateway.log (syslog)
```

✅ **PASS:** Log file is monitored
❌ **FAIL:** Re-run setup or check ossec.conf

---

### Test 2: Rule Detection

**Command:**
```bash
echo "SENSOR_ID=TRK01 TEMP=15.5 STATUS=CRITICAL" | sudo /var/ossec/bin/wazuh-logtest
```

**Expected output:**
```
**Phase 1: Completed decoding.
        decoder: 'syslog'

**Phase 2: Completed filtering (rules).
        Rule id: '100010'
        Level: '10'
        Description: 'IoT ALERT: Critical temperature breach detected'
```

✅ **PASS:** Rules are working
❌ **FAIL:** Check rule file installation

---

### Test 3: Live Alert Generation

**Command:**
```bash
# Inject test event
echo "$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK01 TEMP=15.5 STATUS=CRITICAL" | sudo tee -a /var/log/iot_gateway.log

# Wait 5 seconds
sleep 5

# Check Wazuh alerts
sudo tail -20 /var/ossec/logs/alerts/alerts.log
```

**Expected output:**
```
** Alert ...
Rule: 100010 (level 10) -> 'IoT ALERT: Critical temperature breach detected'
SENSOR_ID=TRK01 TEMP=15.5 STATUS=CRITICAL
```

✅ **PASS:** End-to-end working
❌ **FAIL:** Check agent status

---

## 🎬 RUNNING YOUR FIRST DEMO

### Quick Demo (5 Minutes)

**1. Start live simulator:**
```bash
sudo /path/to/system3-iot-gateway/scripts/iot_simulator_live.sh
```

**2. Open Wazuh dashboard in browser**
- Navigate to: Security Events
- Filter: `iot OR SENSOR OR TEMP`
- View real-time events

**3. In a new terminal, inject attack:**
```bash
echo "$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK01 TEMP=15.5 STATUS=CRITICAL" | sudo tee -a /var/log/iot_gateway.log
```

**4. Watch alert appear in Wazuh**
- Red alert with Level 10
- Rule ID: 100010
- Description: "Critical temperature breach"

**5. Stop simulator:**
- Press Ctrl+C in simulator terminal

---

### Full Demo (15 Minutes)

Use the interactive attack injector:

```bash
sudo /path/to/system3-iot-gateway/scripts/inject_attack.sh
```

**Menu options:**
```
1) Temperature Breach (TEMP > 8°C)
2) Data Flatline (Tampering)
3) Heartbeat Missing (Device Offline)
4) Firmware Attack
5) Sensor Flood (DoS)
6) Sensor Spoofing
7) All Attacks (Demo Mode)
```

Select **7** for complete demo with all attack types.

---

## 🛠️ TROUBLESHOOTING

### Problem: Wazuh agent not starting

**Symptoms:**
- `systemctl status wazuh-agent` shows "failed"
- Service won't start

**Solutions:**

1. Check configuration syntax:
```bash
sudo /var/ossec/bin/wazuh-control start
# Look for error messages
```

2. Check logs:
```bash
sudo tail -50 /var/ossec/logs/ossec.log
```

3. Verify manager connection:
```bash
sudo cat /var/ossec/etc/ossec.conf | grep "<address>"
# Should show your Wazuh manager IP
```

4. Test connectivity:
```bash
ping <WAZUH_MANAGER_IP>
telnet <WAZUH_MANAGER_IP> 1514
```

---

### Problem: Rules not triggering

**Symptoms:**
- Events appear in logs
- No alerts in Wazuh dashboard

**Solutions:**

1. Test rule with wazuh-logtest:
```bash
echo "SENSOR_ID=TRK01 TEMP=15.5 STATUS=CRITICAL" | sudo /var/ossec/bin/wazuh-logtest
```

2. Check rule file syntax:
```bash
sudo /var/ossec/bin/wazuh-analysisd -d
```

3. Verify rule file is loaded:
```bash
ls -l /var/ossec/etc/rules/local_iot_rules.xml
sudo cat /var/ossec/etc/rules/local_iot_rules.xml | grep "rule id"
```

4. Restart agent:
```bash
sudo systemctl restart wazuh-agent
```

---

### Problem: Log file not monitored

**Symptoms:**
- wazuh-control info doesn't show iot_gateway.log
- No events reaching Wazuh

**Solutions:**

1. Check ossec.conf:
```bash
sudo cat /var/ossec/etc/ossec.conf | grep -A2 iot_gateway
```

2. Verify file exists and permissions:
```bash
ls -l /var/log/iot_gateway.log
# Should show: -rw-r--r-- root root
```

3. Manually add to config:
```bash
sudo nano /var/ossec/etc/ossec.conf
# Add the <localfile> block shown in Step 3
```

4. Restart agent:
```bash
sudo systemctl restart wazuh-agent
```

---

### Problem: Permission denied errors

**Symptoms:**
- Can't write to log file
- Scripts won't execute

**Solutions:**

1. Fix log file permissions:
```bash
sudo chmod 644 /var/log/iot_gateway.log
sudo chown root:root /var/log/iot_gateway.log
```

2. Make scripts executable:
```bash
cd /path/to/system3-iot-gateway/scripts
chmod +x *.sh
```

3. Run with sudo:
```bash
sudo ./setup.sh
sudo ./iot_simulator_live.sh
```

---

### Problem: No events in Wazuh dashboard

**Symptoms:**
- Logs are being written
- Agent is running
- Rules test OK
- Dashboard shows no events

**Solutions:**

1. Check time filter in dashboard:
- Set to "Last 15 minutes"
- Ensure timezone matches

2. Verify agent is forwarding:
```bash
sudo tail -f /var/ossec/logs/ossec.log | grep -i send
```

3. Check manager connectivity:
```bash
sudo /var/ossec/bin/agent-auth -m <WAZUH_MANAGER_IP>
```

4. Force log reading:
```bash
sudo systemctl restart wazuh-agent
echo "$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TEST TEMP=99 STATUS=CRITICAL" | sudo tee -a /var/log/iot_gateway.log
```

---

## 📊 SYSTEM VERIFICATION CHECKLIST

Use this checklist to confirm successful installation:

```
Installation Checklist:
-----------------------
[ ] Wazuh agent installed (version 4.x)
[ ] Wazuh agent running (systemctl status wazuh-agent)
[ ] Log file created (/var/log/iot_gateway.log)
[ ] Log file has correct permissions (644)
[ ] ossec.conf updated with localfile block
[ ] Custom rules installed (local_iot_rules.xml)
[ ] Rules file has correct permissions (640)
[ ] Wazuh config test passes (wazuh-control info)
[ ] Scripts are executable (chmod +x *.sh)
[ ] Test log passes (wazuh-logtest)
[ ] Live alert generated successfully
[ ] Wazuh dashboard shows events
[ ] All 6 attack types detectable

Configuration Verification:
--------------------------
[ ] /var/ossec/etc/ossec.conf contains <localfile> for iot_gateway.log
[ ] /var/ossec/etc/rules/local_iot_rules.xml exists
[ ] /var/log/iot_gateway.log exists and writable
[ ] Wazuh agent connected to manager
[ ] Dashboard filter works: "iot OR SENSOR OR TEMP"

Testing Verification:
--------------------
[ ] Normal logs generate Level 0 events
[ ] Temperature breach triggers Rule 100010
[ ] Data tampering triggers Rule 100020
[ ] Missing heartbeat triggers Rule 100030
[ ] Firmware attack triggers Rules 100040-42
[ ] Sensor flood triggers Rule 100050
[ ] Sensor spoofing triggers Rules 100060-61
```

---

## 🎓 NEXT STEPS AFTER INSTALLATION

### 1. Customize for Your Environment

**Adjust temperature thresholds:**
```bash
# Edit rules file
sudo nano /var/ossec/etc/rules/local_iot_rules.xml

# Modify detection logic as needed
# Example: Change temp threshold from 8°C to 10°C
```

### 2. Add More Sensors

**Edit simulator to add sensors:**
```bash
nano scripts/iot_simulator_live.sh

# Change line:
SENSOR_IDS=("TRK01" "TRK02" "TRK03")

# To:
SENSOR_IDS=("TRK01" "TRK02" "TRK03" "TRK04" "TRK05")
```

### 3. Set Up Alerting

**Configure email alerts (ossec.conf):**
```xml
<global>
  <email_notification>yes</email_notification>
  <email_to>soc@example.com</email_to>
  <smtp_server>smtp.example.com</smtp_server>
  <email_from>wazuh@example.com</email_from>
</global>
```

### 4. Create Custom Dashboard

**Wazuh Dashboard → Visualize:**
- Temperature trend line chart
- Alert severity pie chart
- Sensor status table
- Attack type bar chart

### 5. Integrate with SOAR

Connect Wazuh to automation platforms:
- Shuffle
- TheHive
- Cortex
- Custom webhooks

---

## 📞 GETTING HELP

### Resources
- **Wazuh Documentation:** https://documentation.wazuh.com/
- **IoT Gateway Docs:** See README.md in project root
- **Attack Scenarios:** See docs/ATTACK_SCENARIOS.md
- **Demo Guide:** See docs/DEMO_GUIDE.md

### Common Commands Reference
```bash
# View logs
tail -f /var/log/iot_gateway.log

# View alerts
tail -f /var/ossec/logs/alerts/alerts.log

# Test rules
echo "TEST_LOG" | sudo /var/ossec/bin/wazuh-logtest

# Check agent status
sudo systemctl status wazuh-agent

# Restart agent
sudo systemctl restart wazuh-agent

# View Wazuh info
sudo /var/ossec/bin/wazuh-control info
```

---

## ✅ INSTALLATION COMPLETE

If all verification tests pass, your IoT Gateway Security Monitoring System is ready!

**You can now:**
- ✅ Monitor IoT sensor data in real-time
- ✅ Detect 6 types of attacks automatically
- ✅ Generate alerts in Wazuh dashboard
- ✅ Run live demonstrations
- ✅ Integrate with existing SOC workflows

**Start your first demo:**
```bash
sudo /path/to/scripts/iot_simulator_live.sh
```

---

**Installation Guide Version:** 1.0
**Last Updated:** 2026-03-25
**Support:** See README.md for troubleshooting
