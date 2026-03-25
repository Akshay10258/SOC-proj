# 🎬 IoT Gateway Security Demo Guide

## Complete Live Demonstration Walkthrough

---

## 🎯 Demo Objective

Demonstrate real-world IoT security threats in cold chain monitoring and how Wazuh SIEM detects and responds to attacks.

**Time Required:** 10-15 minutes
**Audience:** Technical stakeholders, security teams, management

---

## 📋 Pre-Demo Checklist

### ✅ Setup Verification

```bash
# 1. Verify Wazuh agent is running
sudo systemctl status wazuh-agent

# 2. Check log file exists
ls -l /var/log/iot_gateway.log

# 3. Test rule configuration
echo "SENSOR_ID=TRK01 TEMP=15.5 STATUS=CRITICAL" | sudo /var/ossec/bin/wazuh-logtest

# 4. Clear old logs (fresh start)
sudo truncate -s 0 /var/log/iot_gateway.log
```

### 🖥️ Browser Setup

1. Open Wazuh dashboard
2. Navigate to **Security Events**
3. Set time range: **Last 15 minutes**
4. Clear any existing filters
5. Have two terminal windows ready

---

## 🎬 PART 1: Introduction (2 minutes)

### Talking Points

> "Today we're demonstrating IoT security monitoring for cold chain logistics. Our system monitors vaccine storage temperatures that must remain between 2-8°C.
>
> We have three temperature sensors (TRK01, TRK02, TRK03) reporting to an IoT gateway. This gateway forwards data to our Wazuh SIEM for security monitoring.
>
> I'll show you normal operations, then demonstrate six different attack scenarios that threaten data integrity."

### Visual Aid

Show architecture diagram:

```
Sensors (TRK01-03) → IoT Gateway → Wazuh SIEM
```

---

## 🎬 PART 2: Normal Operations (3 minutes)

### Step 1: Start Live Simulator

**Terminal 1:**

```bash
cd system3-iot-gateway/scripts
sudo ./iot_simulator_live.sh
```

**Expected Output:**

```
=========================================
IoT Gateway Live Simulator
=========================================
Log file: /var/log/iot_gateway.log
Sensors: TRK01 TRK02 TRK03
Update interval: 5s
Safe temperature range: 2-8°C
=========================================

[10:30:01] TRK01: 5.2°C [OK]
[10:30:01] TRK02: 4.8°C [OK]
[10:30:01] TRK03: 6.1°C [OK]
---
[10:30:06] TRK01: 5.5°C [OK]
...
```

### Step 2: Show Wazuh Dashboard

**Browser:**

1. Go to **Security Events**
2. Add filter: `iot OR SENSOR`
3. Show incoming events (green/info level)
4. Point out normal temperature readings

**Talking Points:**

> "As you can see, sensors are reporting every 5 seconds. Temperatures are within safe range (2-8°C). All devices show active heartbeats. This is normal, secure operation."

### Step 3: Explain What You're Monitoring

**Terminal 2:**

```bash
tail -f /var/log/iot_gateway.log
```

**Show:**
- Timestamp format
- SENSOR_ID field
- TEMP values
- STATUS field
- HEARTBEAT entries

---

## 🎬 PART 3: Attack Demonstrations (8 minutes)

### 🚨 Attack 1: Temperature Breach (1 min)

**Scenario:** Attacker manipulates sensor to show safe temp while storage overheats.

**Terminal 2:**

```bash
echo "$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK01 TEMP=15.5 STATUS=CRITICAL" | sudo tee -a /var/log/iot_gateway.log

echo "$(date '+%Y-%m-%d %H:%M:%S') GATEWAY ALERT: Temperature breach detected - TRK01" | sudo tee -a /var/log/iot_gateway.log
```

**Wazuh Dashboard:**

1. Search: `CRITICAL`
2. Show red alert (Level 10)
3. Expand alert details:
   - **Rule ID:** 100010
   - **Description:** Critical temperature breach
   - **Data:** TEMP=15.5

**Talking Points:**

> "We just detected a temperature spike to 15.5°C - nearly double the safe limit. Wazuh immediately flagged this as a Level 10 critical alert. This could indicate:
> - Refrigeration failure
> - Sensor manipulation
> - Attack attempting to hide spoilage"

---

### 🚨 Attack 2: Data Flatline (1 min)

**Scenario:** Sensor compromised to send identical values (man-in-the-middle attack).

**Terminal 2:**

```bash
for i in {1..6}; do
  echo "$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK02 TEMP=5.0 STATUS=OK" | sudo tee -a /var/log/iot_gateway.log
  sleep 1
done

echo "$(date '+%Y-%m-%d %H:%M:%S') GATEWAY ALERT: Data tampering detected - TRK02 showing flatline" | sudo tee -a /var/log/iot_gateway.log
```

**Wazuh Dashboard:**

1. Search: `tampering`
2. Show alert (Rule 100020/100021)
3. Highlight: "5 identical values in 30 seconds"

**Talking Points:**

> "Notice TRK02 is sending the exact same value repeatedly: 5.0°C. Real sensors show natural variation. This flatline pattern indicates:
> - Sensor malfunction
> - Replay attack
> - Compromised device sending fake data
>
> Our correlation rule caught this by detecting 5 identical readings within 30 seconds."

---

### 🚨 Attack 3: Heartbeat Missing (1 min)

**Scenario:** Device goes offline (denial of service or physical tampering).

**Terminal 1:**

```bash
# Stop the live simulator (Ctrl+C)
```

**Terminal 2:**

```bash
echo "$(date '+%Y-%m-%d %H:%M:%S') GATEWAY ALERT: Heartbeat missing for TRK03 - device may be compromised" | sudo tee -a /var/log/iot_gateway.log

echo "$(date '+%Y-%m-%d %H:%M:%S') GATEWAY ALERT: TRK03 offline for 2 minutes" | sudo tee -a /var/log/iot_gateway.log
```

**Wazuh Dashboard:**

1. Search: `heartbeat OR offline`
2. Show warning alert (Level 8-10)

**Talking Points:**

> "TRK03 stopped sending heartbeats. This is a serious indicator - the device might be:
> - Powered off by an attacker
> - Disconnected from network
> - Physically removed
>
> Loss of monitoring creates a blind spot that attackers can exploit."

---

### 🚨 Attack 4: Firmware Attack (2 min)

**Scenario:** Attacker attempts to install malicious firmware (IoT malware).

**Terminal 2:**

```bash
echo "$(date '+%Y-%m-%d %H:%M:%S') GATEWAY ALERT: Unauthorized firmware update detected" | sudo tee -a /var/log/iot_gateway.log

sleep 1

echo "$(date '+%Y-%m-%d %H:%M:%S') GATEWAY SECURITY: Firmware signature verification FAILED" | sudo tee -a /var/log/iot_gateway.log

sleep 1

echo "$(date '+%Y-%m-%d %H:%M:%S') GATEWAY SECURITY: Potential malware detected in firmware package" | sudo tee -a /var/log/iot_gateway.log

sleep 1

echo "$(date '+%Y-%m-%d %H:%M:%S') GATEWAY ACTION: Firmware update blocked - reverting to safe version" | sudo tee -a /var/log/iot_gateway.log
```

**Wazuh Dashboard:**

1. Search: `firmware`
2. Show multiple critical alerts (Level 12-14)
3. Highlight rule cascade:
   - Rule 100040: Unauthorized update
   - Rule 100041: Signature failure
   - Rule 100042: Malware detection

**Talking Points:**

> "This is a sophisticated attack - someone tried to install malicious firmware. Watch the alert sequence:
>
> 1. **Unauthorized update detected** - unexpected firmware push
> 2. **Signature verification failed** - package not from trusted source
> 3. **Malware detected** - malicious code identified
> 4. **Update blocked** - gateway protected itself
>
> This could be:
> - Botnet recruitment (Mirai-style)
> - Backdoor installation
> - Ransomware targeting IoT
>
> Without this detection, the gateway would be compromised."

---

### 🚨 Attack 5: Sensor Flood (DoS) (1 min)

**Scenario:** Attacker floods gateway with fake data to overwhelm logging.

**Terminal 2:**

```bash
for i in {1..15}; do
  echo "$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK99 TEMP=$((RANDOM%6+2)).0 STATUS=OK" | sudo tee -a /var/log/iot_gateway.log
done

echo "$(date '+%Y-%m-%d %H:%M:%S') GATEWAY ALERT: Abnormal data rate from TRK99 - possible DoS attack" | sudo tee -a /var/log/iot_gateway.log
```

**Wazuh Dashboard:**

1. Search: `TRK99`
2. Show burst of events
3. Show DoS alert (Rule 100050)

**Talking Points:**

> "TRK99 just sent 15 readings in rapid succession - way above normal rate. This is a denial of service attack designed to:
> - Overwhelm storage
> - Hide legitimate alerts in noise
> - Crash logging systems
>
> Our system detected the abnormal data rate and can trigger rate limiting."

---

### 🚨 Attack 6: Sensor Spoofing (1 min)

**Scenario:** Fake sensor attempts to join network.

**Terminal 2:**

```bash
echo "$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK_UNKNOWN TEMP=-99.9 STATUS=ERROR" | sudo tee -a /var/log/iot_gateway.log

echo "$(date '+%Y-%m-%d %H:%M:%S') GATEWAY ALERT: Unknown sensor detected - TRK_UNKNOWN" | sudo tee -a /var/log/iot_gateway.log

echo "$(date '+%Y-%m-%d %H:%M:%S') GATEWAY SECURITY: Sensor authentication failed" | sudo tee -a /var/log/iot_gateway.log

echo "$(date '+%Y-%m-%d %H:%M:%S') GATEWAY ACTION: Blocking unauthorized sensor TRK_UNKNOWN" | sudo tee -a /var/log/iot_gateway.log
```

**Wazuh Dashboard:**

1. Search: `TRK_UNKNOWN`
2. Show authentication failure alerts

**Talking Points:**

> "An unknown device 'TRK_UNKNOWN' tried to connect. Notice:
> - Invalid sensor ID
> - Suspicious temperature (-99.9°C - impossible)
> - Authentication failure
>
> This could be:
> - Attacker's rogue sensor
> - Man-in-the-middle device
> - Reconnaissance attempt
>
> The gateway blocked it automatically."

---

## 🎬 PART 4: Dashboard Overview (2 minutes)

### Create Live Dashboard

**Wazuh:**

1. **Navigate:** Dashboards → Create New
2. **Name:** "Temperature Integrity Monitoring"
3. **Add Panels:**

**Panel 1: Alert Severity Distribution**
```
Visualization: Pie chart
Filter: rule.groups:iot
Field: rule.level
```

**Panel 2: Attack Types**
```
Visualization: Bar chart
Filter: rule.level:>7
Field: rule.description
```

**Panel 3: Sensor Status**
```
Visualization: Table
Filter: SENSOR_ID
Fields: data.SENSOR_ID, data.TEMP, rule.description
```

**Panel 4: Timeline**
```
Visualization: Line chart
Y-axis: Event count
X-axis: Time
Group by: rule.groups
```

### Talking Points

> "This dashboard gives us real-time security visibility:
> - Alert severity breakdown
> - Most common attack types
> - Individual sensor health
> - Attack timeline
>
> Security teams can monitor 24/7 and respond to threats immediately."

---

## 🎬 PART 5: Conclusion & Q&A (2 minutes)

### Summary

**Key Points:**

1. ✅ **6 attack types demonstrated**
   - Temperature manipulation
   - Data tampering
   - Device offline
   - Firmware attacks
   - DoS flooding
   - Sensor spoofing

2. ✅ **Real-time detection**
   - Wazuh rules triggered immediately
   - Severity-based alerting
   - Automated response capabilities

3. ✅ **Business impact**
   - Prevents vaccine spoilage
   - Maintains cold chain integrity
   - Compliance with monitoring requirements
   - Reduces financial losses

### Questions to Anticipate

**Q: What happens after an alert is triggered?**
> "Alerts can trigger automated responses: block sensor, send email, create ticket, isolate gateway. For critical alerts (firmware attack), we can automatically shut down the compromised device."

**Q: How many false positives do you get?**
> "Very few. Rules are tuned for IoT behavior patterns. Temperature thresholds are based on actual cold chain requirements. Flatline detection requires 5+ identical values, which legitimate sensors never produce."

**Q: Can attackers bypass this monitoring?**
> "Sophisticated attackers might try, but they'd need to:
> 1. Compromise the gateway itself (hard - secured OS)
> 2. Manipulate data in transit (prevented by encryption)
> 3. Fake Wazuh credentials (MFA + access controls)
>
> Defense in depth makes it extremely difficult."

**Q: What's the cost to implement this?**
> "Wazuh is open source - zero licensing cost. Main costs are:
> - Hardware (Linux gateway - $200-500)
> - Implementation time (2-3 days)
> - Ongoing monitoring (SOC team)
>
> ROI is immediate - one prevented vaccine spoilage incident pays for years of monitoring."

---

## 🧹 Post-Demo Cleanup

```bash
# Stop live simulator (if running)
# Ctrl+C in Terminal 1

# Clear logs
sudo truncate -s 0 /var/log/iot_gateway.log

# Restart Wazuh agent
sudo systemctl restart wazuh-agent

# Archive demo data
cp /var/log/iot_gateway.log ~/demo-backup-$(date +%Y%m%d).log
```

---

## 📊 Demo Success Metrics

✅ **Demonstrated:**
- All 6 attack scenarios
- Real-time detection
- Alert severity levels
- Dashboard visualization
- Business value

✅ **Audience Engagement:**
- Visual alerts (red/critical)
- Live log streaming
- Interactive dashboard
- Clear business impact

✅ **Technical Credibility:**
- Realistic attack scenarios
- Production-ready configuration
- Industry-standard SIEM
- Compliance-aligned monitoring

---

## 🎓 Additional Demo Variations

### For Technical Audience

- Show Wazuh rule syntax
- Demonstrate rule testing with wazuh-logtest
- Explain correlation logic
- Deep dive into log parsing

### For Management

- Focus on business impact
- Show cost of data breaches
- Highlight ROI
- Emphasize compliance benefits

### For Security Teams

- Show MITRE ATT&CK mapping
- Explain threat hunting queries
- Demonstrate incident response workflow
- Cover integration with SOAR platforms

---

**Demo Version:** 1.0
**Duration:** 10-15 minutes
**Difficulty:** Intermediate
**Prerequisites:** Wazuh installed, IoT system configured
