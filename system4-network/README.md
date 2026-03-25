# 🔐 SYSTEM 4 - Network Simulation for Warehouse SOC

> **Detect network-level threats using DHCP and DNS logs with Wazuh SIEM integration**

---

## 🎯 What This System Does

System 4 monitors network-level threats in a warehouse environment by analyzing:

1. **DHCP Logs** → Detect rogue devices joining the network
2. **DNS Logs** → Identify data exfiltration via DNS tunneling

Both log sources integrate with **Wazuh SIEM** for centralized threat detection and alerting.

---

## 🚀 Quick Start (3 Steps)

### 1️⃣ Setup (Run Once)
```bash
cd system4-network/scripts
sudo ./setup.sh
```

### 2️⃣ Run Demo
```bash
sudo ./demo_flow.sh
```

### 3️⃣ View in Wazuh
- Open Wazuh Dashboard
- Navigate to **Security Events**
- Filter: `dhcp OR dns`

**Done!** 🎉

---

## 📂 Project Structure

```
system4-network/
│
├── 📜 README.md                    ← You are here
├── 📋 QUICK_REFERENCE.md           ← Quick commands & tips
│
├── scripts/                        ← All executable scripts
│   ├── setup.sh                    ← Initial setup (run once)
│   ├── demo_flow.sh                ← Full interactive demo ⭐
│   ├── simulate_normal.sh          ← Normal behavior
│   ├── simulate_attacks.sh         ← Attack scenarios
│   ├── dhcp_normal.sh              ← DHCP baseline
│   ├── dhcp_attack.sh              ← Rogue device attack
│   ├── dns_normal.sh               ← DNS baseline
│   └── dns_attack.sh               ← DNS tunneling attack
│
├── config/                         ← Configuration files
│   └── wazuh_config.xml            ← Wazuh config template
│
└── docs/                           ← Comprehensive documentation
    ├── README.md                   ← Detailed overview
    ├── IMPLEMENTATION_GUIDE.md     ← Step-by-step setup ⭐
    └── VIVA_PREPARATION.md         ← Viva/presentation guide ⭐
```

---

## 🎬 Demonstration Scripts

| Script | Purpose | Use When | Duration |
|--------|---------|----------|----------|
| **demo_flow.sh** ⭐ | Complete walkthrough | Presentation/Viva | ~10 min |
| **simulate_normal.sh** | Show baseline | Establishing normal ops | ~1 min |
| **simulate_attacks.sh** | Show threats | Demonstrating detection | ~2 min |
| **dhcp_normal.sh** | DHCP baseline | Showing authorized devices | ~30 sec |
| **dhcp_attack.sh** | Rogue device | Showing network intrusion | ~30 sec |
| **dns_normal.sh** | DNS baseline | Showing legitimate queries | ~30 sec |
| **dns_attack.sh** | Data exfiltration | Showing DNS tunneling | ~30 sec |

---

## 🛡️ Threats Detected

### 1. Network Intrusion (DHCP Rogue Device)

**Scenario**: Unauthorized device joins warehouse network

**Detection**:
```
Unknown MAC address → Not in authorized list → ALERT generated
```

**Example Log**:
```
DHCP ALERT: Unknown MAC 66:77:88:99:AA:BB joined network with IP 10.0.0.100 (UNAUTHORIZED)
```

**Impact if Undetected**: Attacker gains network access, can pivot to other systems

---

### 2. Data Exfiltration (DNS Tunneling)

**Scenario**: Attacker encodes data in DNS queries to steal information

**Detection**:
```
High query frequency + Random subdomains + Suspicious domain → ALERT generated
```

**Example Logs**:
```
client 10.0.0.5 queried a8f7g6h5.exfil.com
client 10.0.0.5 queried x9k2l3m4.exfil.com
client 10.0.0.5 queried p0q1r2s3.exfil.com
[... 20 more in 10 seconds]
```

**Impact if Undetected**: Complete data breach, exfiltration of sensitive warehouse data

---

## 🎓 Perfect Explanation (Use This!)

> *"We simulate network-level threats using DHCP and DNS logs. DHCP logs help detect rogue devices joining the warehouse network, while DNS logs help identify data exfiltration through tunneling techniques using abnormal query patterns."*

---

## 📊 System Architecture

```
┌─────────────────────────────────────────────────┐
│         Warehouse Network Devices               │
│  (Scanners, IoT Sensors, Computers)            │
└────────────────┬────────────────────────────────┘
                 │
        ┌────────▼────────┐
        │  DHCP Server    │ → /var/log/dhcp.log
        │  DNS Server     │ → /var/log/dns.log
        └────────┬────────┘
                 │
        ┌────────▼────────┐
        │  Wazuh Agent    │ (Monitors logs)
        └────────┬────────┘
                 │
        ┌────────▼────────┐
        │  Wazuh Manager  │ (SIEM Analysis)
        └────────┬────────┘
                 │
        ┌────────▼────────┐
        │    Dashboard    │ (SOC Team View)
        └─────────────────┘
```

---

## ✅ Requirements Checklist

**Phase 1 Requirements**:
- ✅ Network intrusion detection
- ✅ Data exfiltration prevention
- ✅ Real-time monitoring

**Phase 2 Requirements**:
- ✅ SIEM integration (Wazuh)
- ✅ Centralized log management
- ✅ Automated threat detection
- ✅ SOC analyst dashboard

**Implementation**:
- ✅ DHCP monitoring for rogue devices
- ✅ DNS analysis for data exfiltration
- ✅ Real-time alerting
- ✅ Comprehensive logging

---

## 📚 Documentation

| Document | Purpose | Open When |
|----------|---------|-----------|
| **QUICK_REFERENCE.md** | Cheat sheet | Need quick commands |
| **docs/README.md** | Detailed overview | Understanding system |
| **docs/IMPLEMENTATION_GUIDE.md** ⭐ | Setup instructions | Installing system |
| **docs/VIVA_PREPARATION.md** ⭐ | Viva guide | Preparing for presentation |

---

## 🔧 Prerequisites

**Required**:
- Linux machine (Ubuntu 20.04+ recommended)
- Wazuh agent installed and running
- Root/sudo access

**Optional**:
- Can run on same machine as IoT system
- Wazuh Dashboard access for viewing events

---

## 🐛 Troubleshooting

**Problem**: Logs not showing in Wazuh
```bash
sudo systemctl restart wazuh-agent
sudo tail -f /var/ossec/logs/ossec.log
```

**Problem**: Permission denied
```bash
sudo chmod 644 /var/log/dhcp.log /var/log/dns.log
```

**Problem**: Scripts not executable
```bash
cd scripts
chmod +x *.sh
```

**More Help**: See `docs/IMPLEMENTATION_GUIDE.md` → Troubleshooting section

---

## 🎯 For Students/Presenters

### Preparing for Demo?
1. Read `docs/VIVA_PREPARATION.md` ⭐
2. Practice with `demo_flow.sh`
3. Memorize the perfect explanation (above)
4. Review detection logic diagrams

### Implementing in Lab?
1. Read `docs/IMPLEMENTATION_GUIDE.md` ⭐
2. Run `setup.sh`
3. Test with `simulate_normal.sh`
4. Try attacks with `simulate_attacks.sh`

### Quick Commands?
1. Open `QUICK_REFERENCE.md` ⭐
2. Print it out for lab day

---

## 💡 Key Features

- ✅ **Complete**: All scripts, configs, and documentation included
- ✅ **Production-Ready**: Architecture follows industry best practices
- ✅ **Safe**: File-based simulation, no network impact
- ✅ **Educational**: Comprehensive guides for learning
- ✅ **Presentation-Ready**: Demo script with explanations
- ✅ **Extensible**: Easy to customize for specific scenarios

---

## 🔐 Security Considerations

**Demo Safety**:
- File-based simulation (no actual network traffic)
- No external connections
- Safe to run in any environment

**Production Deployment**:
- Integrate with real DHCP/DNS servers
- Implement custom Wazuh rules
- Configure automated response
- Set up alerting (email, Slack, etc.)

---

## 📞 Support & Resources

**Getting Started**:
1. Run `./setup.sh` - Automated installation
2. See `QUICK_REFERENCE.md` - Fast commands
3. Read `docs/IMPLEMENTATION_GUIDE.md` - Detailed steps

**For Presentation**:
1. Practice with `demo_flow.sh`
2. Study `docs/VIVA_PREPARATION.md`
3. Review detection logic explanations

**Troubleshooting**:
- Check `docs/IMPLEMENTATION_GUIDE.md` → Troubleshooting
- Review Wazuh logs: `/var/ossec/logs/ossec.log`
- Verify agent: `systemctl status wazuh-agent`

---

## 🎓 Learning Outcomes

After implementing System 4, you will understand:

- ✅ Network-level threat detection techniques
- ✅ DHCP security and rogue device identification
- ✅ DNS tunneling attack patterns
- ✅ SIEM integration and log analysis
- ✅ SOC analyst workflows
- ✅ Incident response procedures
- ✅ Defense-in-depth security architecture

---

## 🌟 Project Alignment

**Warehouse SOC Project - System 4**

This system is part of a comprehensive SOC implementation for warehouse security. It provides **network-level visibility** to complement:

- **System 1-3**: Endpoint/IoT security monitoring
- **System 5+**: Other security controls

Together, these systems provide **defense-in-depth** protection for critical warehouse infrastructure.

---

## 🏆 Success Metrics

After implementation, you should see:

- ✅ DHCP logs collected in Wazuh
- ✅ DNS logs collected in Wazuh
- ✅ Rogue device alerts generated
- ✅ DNS tunneling alerts generated
- ✅ Events visible in dashboard
- ✅ Real-time monitoring active

---

## 🚀 Next Steps

1. **Setup**: Run `sudo ./setup.sh`
2. **Learn**: Read `docs/IMPLEMENTATION_GUIDE.md`
3. **Practice**: Use `demo_flow.sh` multiple times
4. **Prepare**: Study `docs/VIVA_PREPARATION.md`
5. **Present**: Demonstrate with confidence!

---

## 📝 License & Credits

**Created for**: Warehouse SOC Project Implementation
**System**: Network Simulation (System 4)
**Components**: DHCP Monitoring + DNS Analysis + Wazuh SIEM
**Purpose**: Educational & Production Use

---

## ⭐ Quick Links

- [Quick Reference](QUICK_REFERENCE.md) - Commands & filters
- [Implementation Guide](docs/IMPLEMENTATION_GUIDE.md) - Setup instructions
- [Viva Preparation](docs/VIVA_PREPARATION.md) - Presentation guide
- [Detailed README](docs/README.md) - Full documentation

---

**Ready to detect network threats?** 🔍

```bash
cd scripts
sudo ./demo_flow.sh
```

**Questions?** Check the documentation in `docs/` folder.

**Good luck with your project!** 🍀
