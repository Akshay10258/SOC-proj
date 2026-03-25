#!/bin/bash
#
# Wazuh Configuration Installation Script
# System 2 - Temperature Monitoring
#

set -e

echo "========================================"
echo "Wazuh Configuration Installer"
echo "Temperature Monitoring System"
echo "========================================"
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo "❌ Error: This script must be run as root (use sudo)"
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WAZUH_DIR="/var/ossec"

# Check if Wazuh is installed
if [ ! -d "$WAZUH_DIR" ]; then
    echo "❌ Error: Wazuh agent not found at $WAZUH_DIR"
    echo ""
    echo "Please install Wazuh agent first."
    echo "Visit: https://documentation.wazuh.com/current/installation-guide/wazuh-agent/index.html"
    exit 1
fi

echo "✓ Wazuh agent found"
echo ""

# Backup existing configuration
echo "1️⃣  Backing up existing configuration..."
if [ -f "${WAZUH_DIR}/etc/ossec.conf" ]; then
    cp "${WAZUH_DIR}/etc/ossec.conf" "${WAZUH_DIR}/etc/ossec.conf.backup.$(date +%Y%m%d_%H%M%S)"
    echo "   ✓ Backup created"
fi

# Add temperature monitoring configuration to ossec.conf
echo "2️⃣  Adding temperature monitoring configuration..."

# Check if configuration already exists
if grep -q "temperature-monitor" "${WAZUH_DIR}/etc/ossec.conf"; then
    echo "   ⚠️  Configuration already exists - Skipping"
else
    # Append our configuration before </ossec_config>
    sed -i '/<\/ossec_config>/i\  <!-- System 2: Temperature Monitoring Configuration -->' "${WAZUH_DIR}/etc/ossec.conf"
    cat "$SCRIPT_DIR/agent_ossec.conf" | grep -v "<?xml" | grep -v "<ossec_config>" | grep -v "</ossec_config>" >> "${WAZUH_DIR}/etc/ossec.conf.tmp"
    cat "${WAZUH_DIR}/etc/ossec.conf" "${WAZUH_DIR}/etc/ossec.conf.tmp" > "${WAZUH_DIR}/etc/ossec.conf.new"
    mv "${WAZUH_DIR}/etc/ossec.conf.new" "${WAZUH_DIR}/etc/ossec.conf"
    rm "${WAZUH_DIR}/etc/ossec.conf.tmp"
    echo "   ✓ Configuration added"
fi

# Install active response script
echo "3️⃣  Installing active response script..."
cp "$SCRIPT_DIR/restart-temperature-monitor.sh" "${WAZUH_DIR}/active-response/bin/restart-temperature-monitor"
chmod 750 "${WAZUH_DIR}/active-response/bin/restart-temperature-monitor"
chown root:wazuh "${WAZUH_DIR}/active-response/bin/restart-temperature-monitor"
echo "   ✓ Active response script installed"

# Create temperature monitor log file
echo "4️⃣  Creating log file..."
touch /var/log/temperature_monitor.log
chmod 644 /var/log/temperature_monitor.log
echo "   ✓ Log file created"

# Restart Wazuh agent
echo "5️⃣  Restarting Wazuh agent..."
systemctl restart wazuh-agent

echo ""
echo "✅ Wazuh configuration installed successfully!"
echo ""
echo "📋 Next Steps:"
echo "   1. Install custom rules on Wazuh Manager:"
echo "      - Copy custom_rules.xml to /var/ossec/etc/rules/local_rules.xml on manager"
echo "      - Restart Wazuh manager: systemctl restart wazuh-manager"
echo ""
echo "   2. Verify agent connection:"
echo "      /var/ossec/bin/agent_control -l"
echo ""
echo "   3. Check agent logs:"
echo "      tail -f /var/ossec/logs/ossec.log"
echo ""
echo "   4. Test by running attack simulations"
echo ""
