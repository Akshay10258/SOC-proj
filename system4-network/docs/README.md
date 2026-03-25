# SYSTEM 4 - Network Simulation

## 🎯 Overview

**Purpose**: Detect network-level threats in warehouse environment using DHCP and DNS log analysis with Wazuh SIEM integration.

**Threats Covered**:
- **Network Intrusion** → DHCP Rogue Device Detection
- **Data Exfiltration** → DNS Tunneling Detection

---

## 📋 Project Structure

```
system4-network/
├── scripts/
│   ├── setup.sh                 # Initial setup (run once)
│   ├── dhcp_normal.sh           # Normal DHCP behavior
│   ├── dhcp_attack.sh           # Rogue device attack
│   ├── dns_normal.sh            # Normal DNS queries
│   ├── dns_attack.sh            # DNS tunneling attack
│   ├── simulate_normal.sh       # Run all normal simulations
│   ├── simulate_attacks.sh      # Run all attack simulations
│   └── demo_flow.sh             # Complete demo for presentation
├── config/
│   └── wazuh_config.xml         # Wazuh configuration template
└── docs/
    ├── README.md                # This file
    ├── IMPLEMENTATION_GUIDE.md  # Detailed setup instructions
    └── VIVA_PREPARATION.md      # Viva/presentation notes
```

---

## 🚀 Quick Start

### Step 1: Initial Setup (Run Once)

```bash
cd system4-network/scripts
sudo ./setup.sh
```

This will:
- Create `/var/log/dhcp.log` and `/var/log/dns.log`
- Configure Wazuh to monitor these logs
- Restart Wazuh agent

### Step 2: Run Simulations

**Option A - Normal Behavior**:
```bash
sudo ./simulate_normal.sh
```

**Option B - Attack Scenarios**:
```bash
sudo ./simulate_attacks.sh
```

**Option C - Full Demo** (Recommended for presentation):
```bash
sudo ./demo_flow.sh
```

### Step 3: View in Wazuh

1. Open Wazuh Dashboard
2. Navigate to **Security Events**
3. Use filters:
   - DHCP: `dhcp OR MAC OR ALERT`
   - DNS: `dns OR exfil`

---

## 🔍 What Each Script Does

### Setup Script (`setup.sh`)
- Creates log files with correct permissions
- Backs up and modifies `/var/ossec/etc/ossec.conf`
- Adds DHCP and DNS log monitoring
- Restarts Wazuh agent
- Verifies configuration

### DHCP Simulations

**Normal (`dhcp_normal.sh`)**:
- Authorized devices getting IP addresses
- MAC addresses in allowed list
- Normal lease renewals

**Attack (`dhcp_attack.sh`)**:
- Unknown MAC addresses joining network
- Multiple unauthorized connection attempts
- Simulates rogue device/attacker laptop

### DNS Simulations

**Normal (`dns_normal.sh`)**:
- Legitimate DNS queries (google.com, weather.com, etc.)
- Company internal services
- Standard warehouse system queries

**Attack (`dns_attack.sh`)**:
- Random encoded subdomains
- High-frequency queries to suspicious domain
- Pattern matching DNS tunneling behavior
- Simulates data exfiltration attempt

---

## 🎓 Detection Logic

### Rogue Device Detection (DHCP)
```
IF new_mac_address NOT IN authorized_devices THEN
    ALERT: "Rogue device detected"
    LOG: IP, MAC, timestamp
    NOTIFY: SOC team
END IF
```

### DNS Tunneling Detection
```
IF (high_query_frequency AND random_subdomains AND same_domain) THEN
    ALERT: "DNS tunneling suspected"
    LOG: Client IP, domain pattern, query count
    NOTIFY: SOC team
END IF
```

**Indicators**:
- ✓ Many queries in short time (>10 in few seconds)
- ✓ Random/encoded subdomain patterns
- ✓ All queries to same suspicious domain
- ✓ Unusual domain names (e.g., exfil.com)

---

## 📊 Expected Results

### Wazuh Dashboard - DHCP Events
```
DHCP ALERT: Unknown MAC 66:77:88:99:AA:BB joined network with IP 10.0.0.100 (UNAUTHORIZED)
DHCP WARNING: Multiple unauthorized connection attempts detected
```

### Wazuh Dashboard - DNS Events
```
client 10.0.0.5 queried a8f7g6h5.exfil.com
client 10.0.0.5 queried x9k2l3m4.exfil.com
client 10.0.0.5 queried p0q1r2s3.exfil.com
[... 20 more similar entries]
```

---

## 🔧 Troubleshooting

### Logs Not Appearing in Wazuh

1. Check if Wazuh agent is running:
```bash
sudo systemctl status wazuh-agent
```

2. Verify configuration:
```bash
sudo grep -A 3 "dhcp.log\|dns.log" /var/ossec/etc/ossec.conf
```

3. Check Wazuh logs for errors:
```bash
sudo tail -f /var/ossec/logs/ossec.log
```

4. Restart agent:
```bash
sudo systemctl restart wazuh-agent
```

### Permission Denied Errors

Ensure log files have correct permissions:
```bash
sudo chmod 644 /var/log/dhcp.log /var/log/dns.log
```

### Scripts Not Executable

Make scripts executable:
```bash
cd scripts
chmod +x *.sh
```

---

## 🎯 Project Requirements Checklist

- ✅ **Network Intrusion Detection** (DHCP rogue device)
- ✅ **Data Exfiltration Detection** (DNS tunneling)
- ✅ **SIEM Integration** (Wazuh)
- ✅ **Real-time Monitoring**
- ✅ **Log Collection & Analysis**
- ✅ **Alert Generation**
- ✅ **Matches Phase 1 & 2 Reports**

---

## 📚 Additional Resources

- **Implementation Guide**: See `docs/IMPLEMENTATION_GUIDE.md`
- **Viva Preparation**: See `docs/VIVA_PREPARATION.md`
- **Wazuh Config**: See `config/wazuh_config.xml`

---

## 🤝 Support

For issues or questions:
1. Check troubleshooting section above
2. Verify all prerequisites are met
3. Review Wazuh logs for errors
4. Ensure proper permissions on log files

---

## 📝 Notes

- **Environment**: Can run on same Linux machine as IoT system
- **Prerequisites**: Wazuh agent installed and configured
- **Demo Time**: ~10 minutes for full demo_flow.sh
- **Safe**: All simulations are file-based, no network impact
