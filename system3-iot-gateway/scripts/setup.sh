#!/bin/bash

# IoT Gateway Security Monitoring - Automated Setup Script
# This script automates the complete installation and configuration

set -e  # Exit on error

echo "========================================="
echo " IoT Gateway Security Monitoring Setup  "
echo "========================================="
echo ""

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if running as root
if [ "$EUID" -ne 0 ]; then
   echo -e "${RED}Error: Please run as root (use sudo)${NC}"
   exit 1
fi

echo -e "${GREEN}✓ Running with root privileges${NC}"
echo ""

# Step 1: Create log file
echo "Step 1: Creating IoT gateway log file..."
touch /var/log/iot_gateway.log
chmod 644 /var/log/iot_gateway.log
chown root:root /var/log/iot_gateway.log
echo -e "${GREEN}✓ Log file created: /var/log/iot_gateway.log${NC}"
echo ""

# Step 2: Check if Wazuh agent is installed
echo "Step 2: Checking Wazuh agent installation..."
if [ ! -d "/var/ossec" ]; then
    echo -e "${RED}✗ Wazuh agent not found!${NC}"
    echo ""
    echo "Please install Wazuh agent first:"
    echo "  wget https://packages.wazuh.com/4.x/apt/pool/main/w/wazuh-agent/wazuh-agent_4.x_amd64.deb"
    echo "  sudo dpkg -i wazuh-agent_4.x_amd64.deb"
    echo ""
    echo "Then run this script again."
    exit 1
fi
echo -e "${GREEN}✓ Wazuh agent found${NC}"
echo ""

# Step 3: Backup existing Wazuh config
echo "Step 3: Backing up Wazuh configuration..."
if [ -f "/var/ossec/etc/ossec.conf" ]; then
    cp /var/ossec/etc/ossec.conf /var/ossec/etc/ossec.conf.backup.$(date +%Y%m%d_%H%M%S)
    echo -e "${GREEN}✓ Backup created${NC}"
else
    echo -e "${YELLOW}⚠ No existing config found (fresh install)${NC}"
fi
echo ""

# Step 4: Add localfile configuration to Wazuh
echo "Step 4: Configuring Wazuh to monitor IoT gateway log..."

# Check if already configured
if grep -q "/var/log/iot_gateway.log" /var/ossec/etc/ossec.conf; then
    echo -e "${YELLOW}⚠ IoT log file already configured in Wazuh${NC}"
else
    # Find the closing </ossec_config> tag and insert before it
    sed -i '/<\/ossec_config>/i \
  <!-- IoT Gateway Log Monitoring -->\
  <localfile>\
    <log_format>syslog</log_format>\
    <location>/var/log/iot_gateway.log</location>\
  </localfile>\
' /var/ossec/etc/ossec.conf

    echo -e "${GREEN}✓ Wazuh configuration updated${NC}"
fi
echo ""

# Step 5: Create custom rules directory if needed
echo "Step 5: Setting up custom rules..."
if [ ! -d "/var/ossec/etc/rules" ]; then
    mkdir -p /var/ossec/etc/rules
fi

# Step 6: Install custom IoT rules
echo "Step 6: Installing IoT detection rules..."

# Get the directory where this script is located
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

if [ -f "$PROJECT_ROOT/config/local_iot_rules.xml" ]; then
    cp "$PROJECT_ROOT/config/local_iot_rules.xml" /var/ossec/etc/rules/local_iot_rules.xml
    chmod 640 /var/ossec/etc/rules/local_iot_rules.xml
    chown root:ossec /var/ossec/etc/rules/local_iot_rules.xml
    echo -e "${GREEN}✓ IoT rules installed${NC}"
else
    echo -e "${YELLOW}⚠ Rules file not found, please copy manually${NC}"
    echo "   cp config/local_iot_rules.xml /var/ossec/etc/rules/"
fi
echo ""

# Step 7: Make scripts executable
echo "Step 7: Making scripts executable..."
chmod +x "$SCRIPT_DIR"/*.sh
echo -e "${GREEN}✓ Scripts made executable${NC}"
echo ""

# Step 8: Test configuration
echo "Step 8: Testing Wazuh configuration..."
if /var/ossec/bin/wazuh-control info > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Wazuh configuration valid${NC}"
else
    echo -e "${RED}✗ Wazuh configuration test failed${NC}"
    echo "Please check /var/ossec/etc/ossec.conf for errors"
    exit 1
fi
echo ""

# Step 9: Restart Wazuh agent
echo "Step 9: Restarting Wazuh agent..."
systemctl restart wazuh-agent

# Wait for service to start
sleep 3

if systemctl is-active --quiet wazuh-agent; then
    echo -e "${GREEN}✓ Wazuh agent restarted successfully${NC}"
else
    echo -e "${RED}✗ Wazuh agent failed to start${NC}"
    echo "Check logs: journalctl -u wazuh-agent -n 50"
    exit 1
fi
echo ""

# Step 10: Populate initial log entries
echo "Step 10: Generating initial log entries..."
cat >> /var/log/iot_gateway.log <<EOF
$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK01 TEMP=5.2 STATUS=OK
$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK01 HEARTBEAT=ACTIVE
$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK02 TEMP=4.8 STATUS=OK
$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK02 HEARTBEAT=ACTIVE
$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK03 TEMP=6.1 STATUS=OK
$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK03 HEARTBEAT=ACTIVE
EOF
echo -e "${GREEN}✓ Initial logs generated${NC}"
echo ""

# Step 11: Verify Wazuh is monitoring the file
echo "Step 11: Verifying Wazuh monitoring..."
sleep 2

if /var/ossec/bin/wazuh-control info | grep -q "/var/log/iot_gateway.log"; then
    echo -e "${GREEN}✓ Wazuh is monitoring IoT gateway log${NC}"
else
    echo -e "${YELLOW}⚠ Could not verify monitoring (may be OK)${NC}"
fi
echo ""

# Setup complete
echo "========================================="
echo -e "${GREEN}          SETUP COMPLETE!              ${NC}"
echo "========================================="
echo ""
echo "Next Steps:"
echo ""
echo "1. Start live simulation:"
echo "   sudo $SCRIPT_DIR/iot_simulator_live.sh"
echo ""
echo "2. Or inject test attack:"
echo "   sudo $SCRIPT_DIR/inject_attack.sh"
echo ""
echo "3. View logs:"
echo "   tail -f /var/log/iot_gateway.log"
echo ""
echo "4. View Wazuh alerts:"
echo "   tail -f /var/ossec/logs/alerts/alerts.log"
echo ""
echo "5. Test rule detection:"
echo "   echo 'SENSOR_ID=TRK01 TEMP=15.5 STATUS=CRITICAL' | /var/ossec/bin/wazuh-logtest"
echo ""
echo "6. Check Wazuh dashboard:"
echo "   - Navigate to Security Events"
echo "   - Filter: iot OR SENSOR OR TEMP"
echo "   - Look for Rule IDs: 100010, 100020, 100030, 100040, 100050, 100060"
echo ""
echo "========================================="
echo "Configuration files:"
echo "  Wazuh config: /var/ossec/etc/ossec.conf"
echo "  IoT rules:    /var/ossec/etc/rules/local_iot_rules.xml"
echo "  IoT log:      /var/log/iot_gateway.log"
echo "========================================="
echo ""

# Final system check
echo "System Status:"
echo "  Wazuh Agent:  $(systemctl is-active wazuh-agent)"
echo "  Log File:     $([ -f /var/log/iot_gateway.log ] && echo 'Exists' || echo 'Missing')"
echo "  Rules File:   $([ -f /var/ossec/etc/rules/local_iot_rules.xml ] && echo 'Installed' || echo 'Missing')"
echo ""
echo -e "${GREEN}Setup completed successfully!${NC}"
