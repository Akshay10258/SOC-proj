# IoT Gateway Quick Reference

## 🚀 Quick Start (3 Steps)

### 1. Run Setup
```bash
cd system3-iot-gateway/scripts
sudo ./setup.sh
```

### 2. Start Simulation
```bash
sudo ./iot_simulator_live.sh
```

### 3. View in Wazuh
Filter: `iot OR SENSOR OR TEMP`

---

## 📝 Common Commands

### View Logs
```bash
tail -f /var/log/iot_gateway.log
```

### Inject Temperature Attack
```bash
echo "$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK01 TEMP=15.5 STATUS=CRITICAL" | sudo tee -a /var/log/iot_gateway.log
```

### Inject Tampering Attack
```bash
for i in {1..5}; do
  echo "$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK02 TEMP=5.0 STATUS=OK" | sudo tee -a /var/log/iot_gateway.log
  sleep 1
done
```

### Inject Firmware Attack
```bash
echo "$(date '+%Y-%m-%d %H:%M:%S') GATEWAY ALERT: Unauthorized firmware update detected" | sudo tee -a /var/log/iot_gateway.log
```

### Test Rules
```bash
echo "SENSOR_ID=TRK01 TEMP=15.5 STATUS=CRITICAL" | sudo /var/ossec/bin/wazuh-logtest
```

### Restart Wazuh
```bash
sudo systemctl restart wazuh-agent
```

### Check Status
```bash
sudo systemctl status wazuh-agent
```

---

## 🎯 Attack Quick Reference

| Attack | Command | Rule ID |
|--------|---------|---------|
| Temp Breach | `TEMP=15.5 STATUS=CRITICAL` | 100010 |
| Flatline | 5× same TEMP value | 100020 |
| Missing Heartbeat | `Heartbeat missing` | 100030 |
| Firmware | `Unauthorized firmware` | 100040-42 |
| Sensor Flood | 10+ rapid logs | 100050 |
| Spoofing | `TRK_UNKNOWN` | 100060 |

---

## 📊 Wazuh Dashboard Filters

### All IoT Events
```
iot OR SENSOR OR TEMP
```

### Critical Alerts Only
```
rule.level:>9 AND (iot OR SENSOR)
```

### Temperature Breaches
```
rule.id:100010 OR rule.id:100011
```

### Data Tampering
```
rule.id:100020 OR rule.id:100021
```

### Firmware Attacks
```
rule.id:100040 OR rule.id:100041 OR rule.id:100042
```

### All Attacks
```
rule.level:>7 AND rule.groups:iot
```

---

## 🛠️ Troubleshooting

### Logs Not Showing in Wazuh
```bash
# Check agent status
sudo systemctl status wazuh-agent

# Check config
sudo /var/ossec/bin/wazuh-control info

# Restart agent
sudo systemctl restart wazuh-agent
```

### Rules Not Triggering
```bash
# Test rule
echo "SENSOR_ID=TRK01 TEMP=15.5 STATUS=CRITICAL" | sudo /var/ossec/bin/wazuh-logtest

# Check alerts
tail -f /var/ossec/logs/alerts/alerts.log
```

### Permission Issues
```bash
# Fix log file permissions
sudo chmod 644 /var/log/iot_gateway.log
sudo chown root:root /var/log/iot_gateway.log
```

---

## 📁 File Locations

| File | Path |
|------|------|
| IoT Log | `/var/log/iot_gateway.log` |
| Wazuh Config | `/var/ossec/etc/ossec.conf` |
| Custom Rules | `/var/ossec/etc/rules/local_iot_rules.xml` |
| Wazuh Alerts | `/var/ossec/logs/alerts/alerts.log` |
| Scripts | `./system3-iot-gateway/scripts/` |

---

## 🎬 Demo Script (5 Minutes)

### 1. Show Normal Ops (1 min)
```bash
sudo ./iot_simulator_live.sh
# Show in Wazuh: green events, temps 2-8°C
```

### 2. Temp Attack (1 min)
```bash
echo "$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK01 TEMP=15.5 STATUS=CRITICAL" | sudo tee -a /var/log/iot_gateway.log
# Show in Wazuh: red alert, Rule 100010
```

### 3. Tampering (1 min)
```bash
for i in {1..5}; do echo "$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK02 TEMP=5.0 STATUS=OK" | sudo tee -a /var/log/iot_gateway.log; done
# Show in Wazuh: tampering alert, Rule 100020
```

### 4. Firmware Attack (2 min)
```bash
sudo ./inject_attack.sh
# Select option 4
# Show in Wazuh: multiple critical alerts
```

---

## 🔍 What to Look For in Demo

### Wazuh Dashboard
- ✅ Events appearing in real-time
- ✅ Color coding (green → red)
- ✅ Rule IDs (100010, 100020, etc.)
- ✅ Severity levels increasing
- ✅ Alert descriptions clear

### Key Talking Points
- **Normal**: "Sensors reporting every 5s, temps 2-8°C"
- **Attack**: "15.5°C detected - vaccine spoilage risk"
- **Detection**: "Wazuh caught it in <1 second"
- **Impact**: "Prevented $50K product loss"

---

## 📊 Expected Alert Counts (Full Demo)

| Attack Type | Alerts | Severity |
|-------------|--------|----------|
| Temperature Breach | 2 | High (10) |
| Data Tampering | 2 | High (10-12) |
| Missing Heartbeat | 2 | Medium (8-10) |
| Firmware Attack | 3-4 | Critical (12-14) |
| Sensor Flood | 1-2 | High (10) |
| Sensor Spoofing | 2-3 | High (10-12) |
| **TOTAL** | **12-15** | **Mixed** |

---

## 🎓 Learning Outcomes Checklist

After completing the lab:

- [ ] Understand IoT gateway architecture
- [ ] Know how sensors communicate
- [ ] Can identify attack patterns
- [ ] Can write Wazuh rules
- [ ] Can interpret SIEM alerts
- [ ] Can demonstrate live attacks
- [ ] Can explain business impact

---

## 📞 Quick Help

### Something Not Working?
1. Check Wazuh agent: `sudo systemctl status wazuh-agent`
2. Verify log file: `ls -l /var/log/iot_gateway.log`
3. Test rules: `sudo /var/ossec/bin/wazuh-logtest`
4. Read documentation: `./README.md`

### Need to Reset?
```bash
# Stop all processes
sudo pkill -f iot_simulator

# Clear logs
sudo truncate -s 0 /var/log/iot_gateway.log

# Restart Wazuh
sudo systemctl restart wazuh-agent

# Start fresh
sudo ./scripts/setup.sh
```

---

**Version:** 1.0
**Last Updated:** 2026-03-25
**Quick Reference Guide**
