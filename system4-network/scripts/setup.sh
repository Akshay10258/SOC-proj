#!/bin/bash

###############################################################################
# SYSTEM 4 - Network Simulation Setup Script
# Purpose: Setup DHCP and DNS log files with Wazuh integration
# Usage: sudo ./setup.sh
###############################################################################

set -e

echo "=================================================="
echo "  SYSTEM 4 - Network Simulation Setup"
echo "=================================================="
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then
   echo "❌ Please run as root (use sudo)"
   exit 1
fi

echo "📁 STEP 1 - Creating log files..."
touch /var/log/dhcp.log
touch /var/log/dns.log
chmod 644 /var/log/dhcp.log
chmod 644 /var/log/dns.log
echo "✅ Log files created at /var/log/dhcp.log and /var/log/dns.log"
echo ""

echo "⚙️  STEP 2 - Configuring Wazuh..."

# Backup original config
cp /var/ossec/etc/ossec.conf /var/ossec/etc/ossec.conf.backup.$(date +%Y%m%d_%H%M%S)
echo "✅ Backed up original ossec.conf"

# Check if configuration already exists
if grep -q "/var/log/dhcp.log" /var/ossec/etc/ossec.conf; then
    echo "⚠️  DHCP log configuration already exists, skipping..."
else
    # Add DHCP log configuration before closing </ossec_config>
    sed -i '/<\/ossec_config>/i \
  <localfile>\
    <log_format>syslog</log_format>\
    <location>/var/log/dhcp.log</location>\
  </localfile>' /var/ossec/etc/ossec.conf
    echo "✅ Added DHCP log configuration"
fi

if grep -q "/var/log/dns.log" /var/ossec/etc/ossec.conf; then
    echo "⚠️  DNS log configuration already exists, skipping..."
else
    # Add DNS log configuration before closing </ossec_config>
    sed -i '/<\/ossec_config>/i \
  <localfile>\
    <log_format>syslog</log_format>\
    <location>/var/log/dns.log</location>\
  </localfile>' /var/ossec/etc/ossec.conf
    echo "✅ Added DNS log configuration"
fi

echo ""
echo "🔄 STEP 3 - Restarting Wazuh agent..."
systemctl restart wazuh-agent
echo "✅ Wazuh agent restarted"
echo ""

echo "📊 STEP 4 - Verifying configuration..."
if systemctl is-active --quiet wazuh-agent; then
    echo "✅ Wazuh agent is running"
else
    echo "❌ Wazuh agent is not running! Check logs with: journalctl -u wazuh-agent -n 50"
    exit 1
fi

echo ""
echo "=================================================="
echo "  ✅ System 4 Setup Complete!"
echo "=================================================="
echo ""
echo "📝 Next steps:"
echo "   1. Run normal simulations: ./simulate_normal.sh"
echo "   2. Run attack simulations: ./simulate_attacks.sh"
echo "   3. Run full demo: ./demo_flow.sh"
echo "   4. View in Wazuh Dashboard → Security Events"
echo ""
echo "🔍 Filter by:"
echo "   - DHCP logs: search 'dhcp OR MAC'"
echo "   - DNS logs: search 'dns OR exfil'"
echo ""
