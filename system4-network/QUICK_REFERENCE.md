# System 4 - Quick Reference Card

## 🚀 Quick Commands

### Initial Setup (Run Once)
```bash
cd system4-network/scripts
sudo ./setup.sh
```

### Run Demonstrations

| Command | Purpose | Duration |
|---------|---------|----------|
| `sudo ./demo_flow.sh` | Full interactive demo | ~10 min |
| `sudo ./simulate_normal.sh` | Normal behavior only | ~1 min |
| `sudo ./simulate_attacks.sh` | Attack scenarios only | ~2 min |
| `sudo ./dhcp_normal.sh` | DHCP normal traffic | ~30 sec |
| `sudo ./dhcp_attack.sh` | DHCP rogue device | ~30 sec |
| `sudo ./dns_normal.sh` | DNS normal queries | ~30 sec |
| `sudo ./dns_attack.sh` | DNS tunneling | ~30 sec |

### View Logs
```bash
# Direct log view
tail -f /var/log/dhcp.log
tail -f /var/log/dns.log

# Clear logs (clean slate for demo)
sudo truncate -s 0 /var/log/dhcp.log
sudo truncate -s 0 /var/log/dns.log
```

### Wazuh Control
```bash
# Check status
sudo systemctl status wazuh-agent

# Restart agent
sudo systemctl restart wazuh-agent

# View Wazuh logs
sudo tail -f /var/ossec/logs/ossec.log
```

---

## 🔍 Wazuh Dashboard Filters

### DHCP Events
```
dhcp OR MAC OR ALERT
```

### DNS Events
```
dns OR exfil
```

### All System 4 Events
```
dhcp OR dns
```

---

## 🎯 Detection Indicators

### Rogue Device (DHCP)
- ✓ Unknown MAC address
- ✓ MAC not in authorized database
- ✓ "ALERT" keyword in logs
- ✓ "UNAUTHORIZED" tag

### DNS Tunneling
- ✓ High query frequency (>10/min)
- ✓ Random subdomain patterns
- ✓ Suspicious domain (exfil.com)
- ✓ Unusual character sequences

---

## 📝 Perfect Explanation (30 seconds)

"We simulate network-level threats using DHCP and DNS logs. DHCP logs help detect rogue devices joining the warehouse network, while DNS logs help identify data exfiltration through tunneling techniques using abnormal query patterns."

---

## 🐛 Quick Troubleshooting

### Logs not in Wazuh?
```bash
sudo systemctl restart wazuh-agent
sudo tail -f /var/ossec/logs/ossec.log
```

### Permission denied?
```bash
sudo chmod 644 /var/log/dhcp.log /var/log/dns.log
```

### Scripts not executable?
```bash
chmod +x *.sh
```

### Want to verify configuration?
```bash
sudo grep -A 3 "dhcp.log\|dns.log" /var/ossec/etc/ossec.conf
```

---

## 📊 File Locations

| File | Purpose |
|------|---------|
| `/var/log/dhcp.log` | DHCP log file |
| `/var/log/dns.log` | DNS log file |
| `/var/ossec/etc/ossec.conf` | Wazuh config |
| `/var/ossec/logs/ossec.log` | Wazuh agent logs |

---

## 🎬 Demo Flow (3-step)

1. **Normal Baseline**: Run `simulate_normal.sh` → Show in Wazuh
2. **DHCP Attack**: Run `dhcp_attack.sh` → Filter: `dhcp OR ALERT`
3. **DNS Attack**: Run `dns_attack.sh` → Filter: `dns OR exfil`

---

## ✅ Pre-Demo Checklist

- [ ] Wazuh Dashboard open and logged in
- [ ] Agent status: `sudo systemctl status wazuh-agent`
- [ ] Clean logs: `sudo truncate -s 0 /var/log/{dhcp,dns}.log`
- [ ] Test run: `sudo ./demo_flow.sh`
- [ ] All scripts executable: `chmod +x *.sh`

---

## 🎓 Key Talking Points

**System 4 = Network-Level Detection**

1. **DHCP Monitoring** = Rogue device detection
2. **DNS Analysis** = Data exfiltration detection
3. **Wazuh SIEM** = Centralized monitoring
4. **Real-time** = Immediate threat visibility
5. **Defense-in-Depth** = Layer in SOC architecture

---

## 📞 Support

- Implementation: See `docs/IMPLEMENTATION_GUIDE.md`
- Viva Prep: See `docs/VIVA_PREPARATION.md`
- Full Docs: See `docs/README.md`

---

*Quick Reference - Print This Page!*
