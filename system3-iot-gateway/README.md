# IoT Gateway Security Monitoring System

## 🎯 Overview

This IoT gateway simulation demonstrates security monitoring for cold chain temperature sensors using Wazuh SIEM. The system detects:

- ❄️ **Temperature integrity breaches** (safe range: 2-8°C)
- 🚨 **Data tampering** (flatline/repeated values)
- 💔 **Device offline** detection (missing heartbeats)
- 🦠 **Firmware attacks** (unauthorized updates)
- 🌊 **DoS attacks** (sensor flooding)
- 🎭 **Sensor spoofing** (unauthorized devices)

---

## 🧱 Architecture

```
┌─────────────┐      ┌──────────────┐      ┌─────────────┐
│  Temperature│      │  IoT Gateway │      │   Wazuh     │
│   Sensors   │ ───► │   (Linux)    │ ───► │    SIEM     │
└─────────────┘      └──────────────┘      └─────────────┘
   TRK01-03           Log File               Alert/Monitor
                      /var/log/
                      iot_gateway.log
```

---

## 📁 Directory Structure

```
system3-iot-gateway/
├── config/
│   ├── ossec-iot.conf          # Wazuh agent configuration
│   └── local_iot_rules.xml     # Custom detection rules
├── logs/
│   ├── iot_gateway_normal.log  # Sample normal logs
│   └── iot_gateway_attacks.log # Sample attack scenarios
├── scripts/
│   ├── iot_simulator_live.sh   # Live data generator
│   ├── inject_attack.sh        # Attack injection tool
│   └── setup.sh                # Automated setup script
├── docs/
│   ├── DEMO_GUIDE.md           # Demo walkthrough
│   └── ATTACK_SCENARIOS.md     # Attack documentation
└── README.md                   # This file
```

---

## ⚙️ Installation & Setup

### Step 1: Create IoT Log File

```bash
sudo touch /var/log/iot_gateway.log
sudo chmod 644 /var/log/iot_gateway.log
```

### Step 2: Configure Wazuh Agent

Edit Wazuh configuration:

```bash
sudo nano /var/ossec/etc/ossec.conf
```

Add this block:

```xml
<localfile>
  <log_format>syslog</log_format>
  <location>/var/log/iot_gateway.log</location>
</localfile>
```

### Step 3: Add Custom Detection Rules

```bash
sudo nano /var/ossec/etc/rules/local_iot_rules.xml
```

Copy content from `config/local_iot_rules.xml`

### Step 4: Restart Wazuh Agent

```bash
sudo systemctl restart wazuh-agent
sudo systemctl status wazuh-agent
```

### Step 5: Verify Setup

```bash
sudo /var/ossec/bin/wazuh-control info
```

You should see `/var/log/iot_gateway.log` in monitored files.

---

## 🚀 Usage

### Option 1: Use Sample Logs

Copy pre-generated logs:

```bash
# Normal operations
sudo cp logs/iot_gateway_normal.log /var/log/iot_gateway.log

# Attack scenarios
sudo cat logs/iot_gateway_attacks.log >> /var/log/iot_gateway.log
```

### Option 2: Live Simulation

Run the live simulator:

```bash
chmod +x scripts/iot_simulator_live.sh
sudo ./scripts/iot_simulator_live.sh
```

This generates real-time sensor data every 5 seconds.

### Option 3: Manual Attack Injection

```bash
# Temperature breach
echo "$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK01 TEMP=15.5 STATUS=CRITICAL" | sudo tee -a /var/log/iot_gateway.log

# Data tampering
for i in {1..5}; do
  echo "$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK02 TEMP=5.0 STATUS=OK" | sudo tee -a /var/log/iot_gateway.log
done

# Firmware attack
echo "$(date '+%Y-%m-%d %H:%M:%S') GATEWAY ALERT: Unauthorized firmware update detected" | sudo tee -a /var/log/iot_gateway.log
```

### Option 4: Automated Attack Injection

```bash
chmod +x scripts/inject_attack.sh
sudo ./scripts/inject_attack.sh
```

Interactive menu to inject specific attacks.

---

## 🎬 Demo Flow

### 1. Show Normal Operations

```bash
# Start live simulator
sudo ./scripts/iot_simulator_live.sh
```

**Wazuh Filter:** `iot OR SENSOR OR TEMP`

**Expected:** Green/info level events, normal temperature readings (2-8°C)

### 2. Inject Attack

```bash
# In another terminal
echo "$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK01 TEMP=15.5 STATUS=CRITICAL" | sudo tee -a /var/log/iot_gateway.log
```

### 3. Show Alert in Wazuh

**Navigate to:** Security Events → Search: `CRITICAL`

**Expected Alert:**
- **Rule:** 100010 - Critical temperature breach
- **Level:** 10 (High)
- **Data:** TEMP=15.5 STATUS=CRITICAL

### 4. Demonstrate All Attacks

```bash
sudo ./scripts/inject_attack.sh
# Select option 7 (All Attacks)
```

---

## 🛡️ Detection Rules Summary

| Rule ID | Alert Type | Severity | Description |
|---------|-----------|----------|-------------|
| 100010 | Temperature Breach | High | TEMP > 8°C |
| 100020 | Data Tampering | High | 5 identical values in 30s |
| 100030 | Heartbeat Missing | Medium | Device offline |
| 100040 | Firmware Attack | Critical | Unauthorized update |
| 100050 | DoS Attack | High | Sensor flood |
| 100060 | Sensor Spoofing | High | Unknown device |

---

## 📊 Wazuh Dashboard Setup

### Create Custom Dashboard

1. **Navigate:** Wazuh → Dashboards
2. **Create:** "Temperature Integrity Monitoring"
3. **Add Panels:**
   - Temperature readings over time
   - Critical alert counter
   - Heartbeat status
   - Attack type distribution

### Recommended Visualizations

```
Filter: rule.groups:temperature_breach OR rule.groups:data_tampering
Fields: data.SENSOR_ID, data.TEMP, rule.description
Time Range: Last 24 hours
```

---

## 🔍 Attack Scenarios Explained

### 1. Temperature Data Manipulation

**Attack:** Attacker sends fake readings showing "safe" temperatures while actual temp rises.

**Detection:**
- TEMP > 8°C triggers Rule 100010
- Gateway alert triggers Rule 100011

**Risk:** Vaccine/medicine spoilage

### 2. Data Flatline (Tampering)

**Attack:** Sensor compromised to send identical values.

**Detection:**
- 5 identical TEMP values in 30s triggers Rule 100020

**Risk:** Monitoring blind spot

### 3. Heartbeat Missing

**Attack:** Device powered off or network disconnected.

**Detection:**
- Missing "HEARTBEAT=ACTIVE" triggers Rule 100030

**Risk:** Device compromise or failure

### 4. Firmware Attack

**Attack:** Malware injection via fake firmware update.

**Detection:**
- "Unauthorized firmware" triggers Rule 100040
- Signature failure triggers Rule 100041

**Risk:** Gateway takeover

### 5. Sensor Flood (DoS)

**Attack:** Overwhelming gateway with fake data.

**Detection:**
- High data rate triggers Rule 100050

**Risk:** Legitimate data loss

### 6. Sensor Spoofing

**Attack:** Fake sensor attempting connection.

**Detection:**
- Unknown SENSOR_ID triggers Rule 100060
- Auth failure triggers Rule 100061

**Risk:** Data injection

---

## 🧪 Testing

### Test Individual Rules

```bash
# Test temperature breach detection
echo "SENSOR_ID=TRK01 TEMP=15.5 STATUS=CRITICAL" | sudo /var/ossec/bin/wazuh-logtest

# Test firmware attack detection
echo "GATEWAY ALERT: Unauthorized firmware update detected" | sudo /var/ossec/bin/wazuh-logtest
```

### View Real-time Logs

```bash
# Watch log file
tail -f /var/log/iot_gateway.log

# Watch Wazuh alerts
tail -f /var/ossec/logs/alerts/alerts.log
```

---

## 📝 Integration with Phase 1 Report

This implementation demonstrates **Risk 1: Temperature Data Manipulation** from your SOC project.

**Key Points to Highlight:**

1. **Threat:** Attackers manipulate IoT sensor data
2. **Impact:** Cold chain integrity compromise
3. **Detection:** Wazuh SIEM with custom rules
4. **Response:** Real-time alerts + automated blocking

**Demo Script:**

> "Our IoT gateway monitors cold chain sensors. Under normal conditions, temperature stays between 2-8°C. Watch what happens when an attacker tries to manipulate the data..."
>
> [Inject attack]
>
> "Wazuh immediately detects the breach and generates a critical alert. This prevents vaccine spoilage and maintains supply chain integrity."

---

## 🐛 Troubleshooting

### Logs Not Appearing in Wazuh

```bash
# Check agent status
sudo systemctl status wazuh-agent

# Verify log file permissions
ls -l /var/log/iot_gateway.log

# Check Wazuh configuration
sudo /var/ossec/bin/wazuh-control info

# Restart agent
sudo systemctl restart wazuh-agent
```

### Rules Not Triggering

```bash
# Test rule with wazuh-logtest
echo "SENSOR_ID=TRK01 TEMP=15.5 STATUS=CRITICAL" | sudo /var/ossec/bin/wazuh-logtest

# Check rule syntax
sudo /var/ossec/bin/wazuh-analysisd -d

# View alerts
tail -f /var/ossec/logs/alerts/alerts.log
```

---

## 📚 Additional Resources

- **Wazuh Documentation:** https://documentation.wazuh.com/
- **IoT Security Best Practices:** OWASP IoT Top 10
- **Cold Chain Monitoring:** WHO Temperature Monitoring Guidelines

---

## 🎓 Learning Outcomes

After completing this lab, you will understand:

- ✅ IoT gateway architecture and data flow
- ✅ SIEM integration for IoT security monitoring
- ✅ Custom rule creation for anomaly detection
- ✅ Attack simulation and incident response
- ✅ Cold chain integrity protection

---

## 📧 Support

For issues or questions:
- Check troubleshooting section
- Review attack scenario documentation
- Test with wazuh-logtest utility

---

**Version:** 1.0
**Last Updated:** 2026-03-25
**Project:** SOC Implementation - Phase 1
