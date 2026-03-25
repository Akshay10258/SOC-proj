# System 4 - Implementation Guide

## 📝 Complete Step-by-Step Implementation

This guide provides detailed instructions for implementing System 4 (Network Simulation) from scratch.

---

## 🔧 Prerequisites

### Required
- Linux machine (Ubuntu 20.04/22.04 or similar)
- Wazuh agent installed and running
- Root/sudo access
- Basic knowledge of bash scripting

### Optional
- Same machine as IoT system (recommended)
- Network access for testing

---

## 📦 Installation Steps

### Phase 1: Initial Setup

#### 1.1 Transfer Files to Linux Machine

If developing on Windows, transfer the `system4-network` folder to your Linux machine:

```bash
# Option A: Using SCP
scp -r system4-network/ user@linux-machine:/home/user/

# Option B: Using Git
git clone <your-repo>
cd system4-network
```

#### 1.2 Make Scripts Executable

```bash
cd system4-network/scripts
chmod +x *.sh
```

#### 1.3 Run Setup Script

```bash
sudo ./setup.sh
```

**Expected Output**:
```
==================================================
  SYSTEM 4 - Network Simulation Setup
==================================================

📁 STEP 1 - Creating log files...
✅ Log files created at /var/log/dhcp.log and /var/log/dns.log

⚙️  STEP 2 - Configuring Wazuh...
✅ Backed up original ossec.conf
✅ Added DHCP log configuration
✅ Added DNS log configuration

🔄 STEP 3 - Restarting Wazuh agent...
✅ Wazuh agent restarted

📊 STEP 4 - Verifying configuration...
✅ Wazuh agent is running

==================================================
  ✅ System 4 Setup Complete!
==================================================
```

---

### Phase 2: Verification

#### 2.1 Verify Log Files Created

```bash
ls -la /var/log/dhcp.log /var/log/dns.log
```

**Expected Output**:
```
-rw-r--r-- 1 root root 0 Mar 25 10:00 /var/log/dhcp.log
-rw-r--r-- 1 root root 0 Mar 25 10:00 /var/log/dns.log
```

#### 2.2 Verify Wazuh Configuration

```bash
sudo grep -A 3 "dhcp.log\|dns.log" /var/ossec/etc/ossec.conf
```

**Expected Output**:
```xml
<localfile>
  <log_format>syslog</log_format>
  <location>/var/log/dhcp.log</location>
</localfile>
--
<localfile>
  <log_format>syslog</log_format>
  <location>/var/log/dns.log</location>
</localfile>
```

#### 2.3 Verify Wazuh Agent Running

```bash
sudo systemctl status wazuh-agent
```

**Expected Output**:
```
● wazuh-agent.service - Wazuh agent
   Loaded: loaded
   Active: active (running)
```

---

### Phase 3: Testing

#### 3.1 Test Normal Behavior

```bash
sudo ./simulate_normal.sh
```

**What Happens**:
- DHCP logs show normal device assignments
- DNS logs show legitimate queries
- Wazuh collects these logs

#### 3.2 Test Attack Scenarios

```bash
sudo ./simulate_attacks.sh
```

**What Happens**:
- DHCP logs show rogue device attempts
- DNS logs show tunneling patterns
- Wazuh generates alerts

#### 3.3 Verify in Wazuh Dashboard

1. Open browser to Wazuh Dashboard (usually `https://<wazuh-server>:443`)
2. Login with credentials
3. Navigate to: **Security Events** or **Threat Hunting**
4. Search filters:
   - For DHCP: `dhcp OR MAC`
   - For DNS: `dns OR exfil`

---

## 🔍 Detailed Configuration

### Wazuh Agent Configuration

The setup script automatically adds this to `/var/ossec/etc/ossec.conf`:

```xml
<ossec_config>
  <!-- Existing configuration ... -->

  <!-- DHCP Log Monitoring -->
  <localfile>
    <log_format>syslog</log_format>
    <location>/var/log/dhcp.log</location>
  </localfile>

  <!-- DNS Log Monitoring -->
  <localfile>
    <log_format>syslog</log_format>
    <location>/var/log/dns.log</location>
  </localfile>

</ossec_config>
```

**Configuration Options Explained**:
- `<log_format>syslog</log_format>` - Uses syslog parser
- `<location>` - Path to log file to monitor

### Log File Permissions

Both log files need proper permissions:
```bash
-rw-r--r-- (644)
```

This allows:
- Root: Read + Write
- Group: Read
- Others: Read

---

## 🎯 Simulation Details

### DHCP Simulation

#### Normal Behavior
```bash
DHCP: Assigned IP 10.0.0.5 to MAC AA:BB:CC:DD:EE:01 (warehouse-scanner-01)
DHCP: Assigned IP 10.0.0.6 to MAC AA:BB:CC:DD:EE:02 (warehouse-scanner-02)
DHCP: Renewed IP 10.0.0.5 for MAC AA:BB:CC:DD:EE:01 (warehouse-scanner-01)
```

**Purpose**: Establish baseline of authorized devices

#### Attack Behavior
```bash
DHCP ALERT: Unknown MAC 66:77:88:99:AA:BB joined network with IP 10.0.0.100 (UNAUTHORIZED)
DHCP ALERT: Unknown MAC 11:22:33:44:55:66 joined network with IP 10.0.0.101 (UNAUTHORIZED)
```

**Purpose**: Demonstrate rogue device detection

### DNS Simulation

#### Normal Behavior
```bash
client 10.0.0.5 queried google.com
client 10.0.0.5 queried api.weather.com
client 10.0.0.6 queried warehouse.company.com
```

**Purpose**: Show legitimate DNS traffic

#### Attack Behavior
```bash
client 10.0.0.5 queried a8f7g6h5.exfil.com
client 10.0.0.5 queried x9k2l3m4.exfil.com
client 10.0.0.5 queried <20 more random>.exfil.com
```

**Purpose**: Simulate DNS tunneling for data exfiltration

---

## 🔧 Customization Options

### Change Log Locations

Edit `setup.sh` and change:
```bash
DHCP_LOG="/var/log/dhcp.log"  # Change path here
DNS_LOG="/var/log/dns.log"     # Change path here
```

### Modify Attack Patterns

Edit `dhcp_attack.sh` or `dns_attack.sh`:
```bash
# Add more MAC addresses
echo "DHCP ALERT: Unknown MAC XX:XX:XX joined network" | sudo tee -a /var/log/dhcp.log

# Change exfiltration domain
echo "client 10.0.0.5 queried random.malicious-domain.com" | sudo tee -a /var/log/dns.log

# Adjust frequency
for i in {1..50}; do  # Increase from 20 to 50
    ...
done
```

### Add Custom Detection Rules (Optional)

Create custom Wazuh rules in `/var/ossec/etc/rules/local_rules.xml`:

```xml
<!-- DHCP Rogue Device Detection -->
<rule id="100001" level="10">
  <if_sid>1002</if_sid>
  <match>DHCP ALERT</match>
  <description>Rogue device detected on network</description>
  <group>network_intrusion,</group>
</rule>

<!-- DNS Tunneling Detection -->
<rule id="100002" level="12" frequency="10" timeframe="60">
  <if_sid>1002</if_sid>
  <match>exfil.com</match>
  <description>Possible DNS tunneling detected</description>
  <group>data_exfiltration,</group>
</rule>
```

After adding rules, restart Wazuh:
```bash
sudo systemctl restart wazuh-manager  # On Wazuh server
```

---

## 🐛 Troubleshooting Guide

### Issue 1: Logs Not Showing in Wazuh

**Symptoms**: Running scripts but nothing appears in dashboard

**Solutions**:

1. Check agent status:
```bash
sudo systemctl status wazuh-agent
sudo tail -f /var/ossec/logs/ossec.log
```

2. Verify connectivity to Wazuh manager:
```bash
sudo /var/ossec/bin/agent-auth -m <manager-ip>
```

3. Force agent restart:
```bash
sudo systemctl restart wazuh-agent
sudo systemctl status wazuh-agent
```

4. Check if logs are being read:
```bash
sudo /var/ossec/bin/wazuh-logtest
# Paste a log line to test parsing
```

### Issue 2: Permission Denied

**Symptoms**: Cannot write to log files

**Solution**:
```bash
sudo chmod 644 /var/log/dhcp.log /var/log/dns.log
sudo chown root:root /var/log/dhcp.log /var/log/dns.log
```

### Issue 3: Wazuh Configuration Not Applied

**Symptoms**: Configuration added but not working

**Solution**:
```bash
# Verify syntax
sudo /var/ossec/bin/wazuh-control check

# Restart agent
sudo systemctl restart wazuh-agent

# Check for errors
sudo journalctl -u wazuh-agent -n 50
```

### Issue 4: Scripts Not Executable

**Symptoms**: `bash: permission denied`

**Solution**:
```bash
cd system4-network/scripts
chmod +x *.sh
```

---

## 📈 Performance Considerations

### Resource Usage

**Minimal Impact**:
- Log files: ~1-5 KB for demonstrations
- CPU: <1% (only during script execution)
- Memory: Negligible
- Network: Zero (file-based simulation)

### Scaling for Production

If implementing in real environment:
- Use log rotation: Configure `/etc/logrotate.d/` entries
- Monitor disk space
- Consider syslog forwarding for high-volume networks

---

## 🔒 Security Considerations

### Safe for Testing

All simulations:
- Write only to local log files
- No actual network traffic generated
- No external connections made
- Can't cause network disruption

### Production Deployment

For real deployment:
- Use actual DHCP server logs
- Integrate with DNS server (Bind, dnsmasq, etc.)
- Configure firewall rules
- Implement detection rules in Wazuh
- Set up alerting (email, Slack, etc.)

---

## ✅ Validation Checklist

After implementation, verify:

- [ ] Log files created: `/var/log/dhcp.log`, `/var/log/dns.log`
- [ ] Wazuh configuration updated
- [ ] Wazuh agent running
- [ ] Normal simulations generate logs
- [ ] Attack simulations generate alerts
- [ ] Events visible in Wazuh Dashboard
- [ ] Can filter DHCP events
- [ ] Can filter DNS events
- [ ] Demo script runs without errors
- [ ] All scripts executable

---

## 🎬 Pre-Demo Checklist

Before presentation/viva:

1. **System Check**:
   - [ ] Wazuh Dashboard accessible
   - [ ] Agent connected and active
   - [ ] Log files writable

2. **Clean State**:
   ```bash
   sudo truncate -s 0 /var/log/dhcp.log
   sudo truncate -s 0 /var/log/dns.log
   ```

3. **Test Run**:
   - [ ] Run `demo_flow.sh` once
   - [ ] Verify all steps work
   - [ ] Check dashboard displays correctly

4. **Browser Setup**:
   - [ ] Wazuh Dashboard open in browser
   - [ ] Logged in
   - [ ] On Security Events page

---

## 📞 Support Resources

- **Wazuh Documentation**: https://documentation.wazuh.com/
- **DHCP Log Formats**: Standard syslog format
- **DNS Log Formats**: Query log format
- **Troubleshooting**: Check `/var/ossec/logs/ossec.log`

---

## 🎯 Next Steps

After successful implementation:

1. **Customize**: Modify scripts for your specific scenario
2. **Enhance**: Add custom Wazuh detection rules
3. **Integrate**: Combine with other SOC systems
4. **Document**: Update for your report
5. **Practice**: Run demo multiple times before presentation

---

*Implementation Guide - System 4: Network Simulation*
*Version 1.0 - March 2026*
