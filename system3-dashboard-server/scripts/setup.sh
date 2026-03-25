#!/bin/bash

# Dashboard Server - Automated Setup Script
# Pharmaceutical Temperature Monitoring Dashboard

set -e  # Exit on error

echo "========================================="
echo "  Dashboard Server Setup - System 3     "
echo "========================================="
echo ""

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Check if running as root
if [ "$EUID" -ne 0 ]; then
   echo -e "${RED}Error: Please run as root (use sudo)${NC}"
   exit 1
fi

echo -e "${GREEN}✓ Running with root privileges${NC}"
echo ""

# Get the directory where this script is located
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

echo -e "${BLUE}📁 Project root: $PROJECT_ROOT${NC}"
echo ""

# Step 1: Update system packages
echo "Step 1: Updating system packages..."
apt update > /dev/null 2>&1
echo -e "${GREEN}✓ System packages updated${NC}"
echo ""

# Step 2: Install Apache Web Server
echo "Step 2: Installing Apache web server..."
if command -v apache2 > /dev/null 2>&1; then
    echo -e "${YELLOW}⚠ Apache already installed${NC}"
else
    apt install apache2 -y > /dev/null 2>&1
    echo -e "${GREEN}✓ Apache installed${NC}"
fi

# Start and enable Apache
systemctl start apache2
systemctl enable apache2 > /dev/null 2>&1

if systemctl is-active --quiet apache2; then
    echo -e "${GREEN}✓ Apache started and enabled${NC}"
else
    echo -e "${RED}✗ Apache failed to start${NC}"
    exit 1
fi
echo ""

# Step 3: Check Wazuh agent installation
echo "Step 3: Checking Wazuh agent..."
if [ ! -d "/var/ossec" ]; then
    echo -e "${RED}⚠ Wazuh agent not found${NC}"
    echo ""
    echo "Installing Wazuh agent..."

    # Download and install Wazuh agent
    wget -q https://packages.wazuh.com/key/GPG-KEY-WAZUH -O - | gpg --no-default-keyring --keyring gnupg-ring:/usr/share/keyrings/wazuh.gpg --import > /dev/null 2>&1
    chmod 644 /usr/share/keyrings/wazuh.gpg 2>/dev/null || true

    echo "deb [signed-by=/usr/share/keyrings/wazuh.gpg] https://packages.wazuh.com/4.x/apt/ stable main" > /etc/apt/sources.list.d/wazuh.list

    apt update > /dev/null 2>&1
    apt install wazuh-agent -y > /dev/null 2>&1

    echo -e "${GREEN}✓ Wazuh agent installed${NC}"
else
    echo -e "${GREEN}✓ Wazuh agent found${NC}"
fi
echo ""

# Step 4: Backup existing configurations
echo "Step 4: Backing up configurations..."
if [ -f "/var/ossec/etc/ossec.conf" ]; then
    cp /var/ossec/etc/ossec.conf "/var/ossec/etc/ossec.conf.backup.$(date +%Y%m%d_%H%M%S)"
    echo -e "${GREEN}✓ Wazuh config backed up${NC}"
fi
echo ""

# Step 5: Create dashboard files
echo "Step 5: Installing dashboard files..."

# Remove Apache default index
if [ -f "/var/www/html/index.html" ]; then
    mv /var/www/html/index.html /var/www/html/index.html.bak 2>/dev/null || true
fi

# Copy dashboard files
if [ -f "$PROJECT_ROOT/web/index.html" ]; then
    cp "$PROJECT_ROOT/web/index.html" /var/www/html/
    echo -e "${GREEN}✓ Simple dashboard installed${NC}"
else
    echo -e "${YELLOW}⚠ Creating default dashboard${NC}"
    cat > /var/www/html/index.html <<'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Pharmaceutical Temperature Dashboard</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 40px; background: #f5f5f5; }
        .container { background: white; padding: 30px; border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        h2 { color: #2c3e50; border-bottom: 2px solid #3498db; padding-bottom: 10px; }
        .sensor { margin: 20px 0; padding: 15px; background: #ecf0f1; border-radius: 5px; }
        .temp { font-size: 24px; font-weight: bold; color: #27ae60; }
        .critical { color: #e74c3c; }
        .status { padding: 5px 10px; border-radius: 3px; color: white; font-weight: bold; }
        .safe { background: #27ae60; }
        .warning { background: #f39c12; }
        .critical-status { background: #e74c3c; }
    </style>
</head>
<body>
    <div class="container">
        <h2>🌡️ Pharmaceutical Temperature Dashboard</h2>

        <div class="sensor">
            <p><b>Sensor TRK01:</b> <span class="temp" id="temp1">5.2°C</span></p>
            <p><b>Status:</b> <span class="status safe" id="status1">SAFE</span></p>
        </div>

        <div class="sensor">
            <p><b>Sensor TRK02:</b> <span class="temp" id="temp2">4.8°C</span></p>
            <p><b>Status:</b> <span class="status safe" id="status2">SAFE</span></p>
        </div>

        <div class="sensor">
            <p><b>Sensor TRK03:</b> <span class="temp" id="temp3">6.1°C</span></p>
            <p><b>Status:</b> <span class="status safe" id="status3">SAFE</span></p>
        </div>

        <p><b>Last Updated:</b> <span id="time">$(date)</span></p>

        <p><small>Safe Range: 2°C - 8°C | Critical: Outside range</small></p>

        <button onclick="location.reload()">🔄 Refresh</button>
    </div>
</body>
</html>
EOF
fi

# Copy advanced dashboard if available
if [ -f "$PROJECT_ROOT/web/index-advanced.html" ]; then
    cp "$PROJECT_ROOT/web/index-advanced.html" /var/www/html/
    echo -e "${GREEN}✓ Advanced dashboard installed${NC}"
fi

# Create data.log file
touch /var/www/html/data.log
chown www-data:www-data /var/www/html/data.log
chmod 644 /var/www/html/data.log

# Set proper permissions
chown -R www-data:www-data /var/www/html/
chmod -R 644 /var/www/html/*

echo -e "${GREEN}✓ Dashboard files configured${NC}"
echo ""

# Step 6: Configure Wazuh for Apache monitoring
echo "Step 6: Configuring Wazuh for Apache monitoring..."

# Check if already configured
if grep -q "/var/log/apache2/access.log" /var/ossec/etc/ossec.conf; then
    echo -e "${YELLOW}⚠ Apache monitoring already configured${NC}"
else
    # Add Apache monitoring before closing tag
    sed -i '/<\/ossec_config>/i \
  <!-- Dashboard Server Apache Monitoring -->\
  <localfile>\
    <log_format>apache</log_format>\
    <location>/var/log/apache2/access.log</location>\
  </localfile>\
\
  <localfile>\
    <log_format>apache</log_format>\
    <location>/var/log/apache2/error.log</location>\
  </localfile>\
' /var/ossec/etc/ossec.conf

    echo -e "${GREEN}✓ Apache monitoring configured${NC}"
fi
echo ""

# Step 7: Install custom detection rules
echo "Step 7: Installing custom detection rules..."
if [ -f "$PROJECT_ROOT/config/local_dashboard_rules.xml" ]; then
    cp "$PROJECT_ROOT/config/local_dashboard_rules.xml" /var/ossec/etc/rules/
    chown root:ossec /var/ossec/etc/rules/local_dashboard_rules.xml
    chmod 640 /var/ossec/etc/rules/local_dashboard_rules.xml
    echo -e "${GREEN}✓ Custom rules installed${NC}"
else
    echo -e "${YELLOW}⚠ Creating default rules${NC}"

    cat > /var/ossec/etc/rules/local_dashboard_rules.xml <<'EOF'
<!-- Local rules for Dashboard Server monitoring -->

<group name="dashboard,apache,">

  <!-- Rule 100070: High frequency access (potential DoS) -->
  <rule id="100070" level="8">
    <if_sid>30301</if_sid>
    <same_source_ip />
    <description>High frequency access to dashboard (potential DoS)</description>
    <frequency>10</frequency>
    <timeframe>60</timeframe>
  </rule>

  <!-- Rule 100071: Multiple failed access attempts -->
  <rule id="100071" level="10">
    <if_sid>30404</if_sid>
    <same_source_ip />
    <description>Multiple failed access attempts to dashboard</description>
    <frequency>5</frequency>
    <timeframe>300</timeframe>
  </rule>

  <!-- Rule 100072: Scanning pattern detected -->
  <rule id="100072" level="8">
    <if_sid>30301</if_sid>
    <url>/.env|/config|/admin|/wp-|/phpmyadmin</url>
    <description>Potential scanning attempt on dashboard server</description>
  </rule>

  <!-- Rule 100073: Unusual user agent -->
  <rule id="100073" level="6">
    <if_sid>30301</if_sid>
    <match>sqlmap|nikto|nmap|masscan|zap</match>
    <description>Suspicious user agent detected</description>
  </rule>

</group>
EOF

    chown root:ossec /var/ossec/etc/rules/local_dashboard_rules.xml
    chmod 640 /var/ossec/etc/rules/local_dashboard_rules.xml
    echo -e "${GREEN}✓ Default rules created${NC}"
fi
echo ""

# Step 8: Initialize sample data
echo "Step 8: Creating sample sensor data..."
cat > /var/www/html/data.log <<EOF
$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK01 TEMP=5.2 STATUS=OK
$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK01 HEARTBEAT=ACTIVE
$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK02 TEMP=4.8 STATUS=OK
$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK02 HEARTBEAT=ACTIVE
$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK03 TEMP=6.1 STATUS=OK
$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK03 HEARTBEAT=ACTIVE
EOF

chown www-data:www-data /var/www/html/data.log
echo -e "${GREEN}✓ Sample data created${NC}"
echo ""

# Step 9: Test Wazuh configuration
echo "Step 9: Testing Wazuh configuration..."
if /var/ossec/bin/wazuh-control info > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Wazuh configuration valid${NC}"
else
    echo -e "${RED}✗ Wazuh configuration test failed${NC}"
    echo "Check /var/ossec/etc/ossec.conf for errors"
    exit 1
fi
echo ""

# Step 10: Start services
echo "Step 10: Starting services..."

# Start Wazuh agent
systemctl start wazuh-agent
systemctl enable wazuh-agent > /dev/null 2>&1

# Wait for services to start
sleep 3

# Check service status
if systemctl is-active --quiet apache2; then
    echo -e "${GREEN}✓ Apache running${NC}"
else
    echo -e "${RED}✗ Apache failed${NC}"
fi

if systemctl is-active --quiet wazuh-agent; then
    echo -e "${GREEN}✓ Wazuh agent running${NC}"
else
    echo -e "${RED}✗ Wazuh agent failed${NC}"
fi
echo ""

# Step 11: Test dashboard access
echo "Step 11: Testing dashboard access..."

# Generate test access
curl -s http://localhost > /dev/null 2>&1
sleep 1

if [ -f "/var/log/apache2/access.log" ] && [ -s "/var/log/apache2/access.log" ]; then
    echo -e "${GREEN}✓ Dashboard accessible and logging${NC}"
else
    echo -e "${YELLOW}⚠ Dashboard accessible but logs may need time${NC}"
fi
echo ""

# Final status check
echo "========================================="
echo -e "${GREEN}       INSTALLATION COMPLETE!           ${NC}"
echo "========================================="
echo ""

# Display system status
echo "📊 System Status:"
echo ""
echo "  🌐 Apache Web Server:  $(systemctl is-active apache2)"
echo "  🛡️  Wazuh Agent:        $(systemctl is-active wazuh-agent)"
echo "  📄 Dashboard File:     $([ -f /var/www/html/index.html ] && echo 'Installed' || echo 'Missing')"
echo "  📊 Data File:          $([ -f /var/www/html/data.log ] && echo 'Created' || echo 'Missing')"
echo "  📜 Custom Rules:       $([ -f /var/ossec/etc/rules/local_dashboard_rules.xml ] && echo 'Loaded' || echo 'Missing')"
echo ""

# Display access information
echo "🔗 Access Information:"
echo ""
echo "  📱 Dashboard URL:      http://localhost"
echo "                        http://$(hostname -I | awk '{print $1}' 2>/dev/null || echo 'YOUR_IP')"
echo ""
echo "  📊 Data File:         http://localhost/data.log"
echo "  🔧 Advanced Dashboard: http://localhost/index-advanced.html"
echo ""

echo "📁 Important Files:"
echo ""
echo "  🌐 Web Dashboard:     /var/www/html/index.html"
echo "  📊 Sensor Data:       /var/www/html/data.log"
echo "  📜 Access Logs:       /var/log/apache2/access.log"
echo "  🛡️  Wazuh Config:      /var/ossec/etc/ossec.conf"
echo "  📋 Custom Rules:      /var/ossec/etc/rules/local_dashboard_rules.xml"
echo ""

echo "🚀 Next Steps:"
echo ""
echo "1. 📱 Access dashboard:  Open browser to http://localhost"
echo ""
echo "2. 📊 View data file:    curl http://localhost/data.log"
echo ""
echo "3. 🔄 Sync IoT data:     $SCRIPT_DIR/sync_data.sh"
echo ""
echo "4. 🧪 Generate test traffic: $SCRIPT_DIR/test_access.sh"
echo ""
echo "5. 📈 Monitor logs:      tail -f /var/log/apache2/access.log"
echo ""
echo "6. 🛡️  View Wazuh alerts: tail -f /var/ossec/logs/alerts/alerts.log"
echo ""

echo "🎯 Demo Command:"
echo ""
echo "  # Open dashboard, then run:"
echo "  for i in {1..15}; do curl -s http://localhost > /dev/null; sleep 0.5; done"
echo ""
echo "  # This will trigger high-frequency access alert in Wazuh"
echo ""

echo "🔍 Troubleshooting:"
echo ""
echo "  📊 Check services:    systemctl status apache2 wazuh-agent"
echo "  📜 Check Apache logs: tail -20 /var/log/apache2/error.log"
echo "  🛡️  Check Wazuh logs:  tail -20 /var/ossec/logs/ossec.log"
echo "  🌐 Test connectivity: curl -I http://localhost"
echo ""

echo "========================================="
echo -e "${GREEN}Dashboard Server Ready! 🎉${NC}"
echo ""
echo -e "${BLUE}💡 Tip: Run 'scripts/test_access.sh' to verify monitoring${NC}"
echo "========================================="
echo ""

# Make other scripts executable
chmod +x "$SCRIPT_DIR"/*.sh 2>/dev/null || true

# Final verification
if systemctl is-active --quiet apache2 && systemctl is-active --quiet wazuh-agent; then
    echo -e "${GREEN}✅ ALL SYSTEMS OPERATIONAL${NC}"
    exit 0
else
    echo -e "${YELLOW}⚠ Some services may need manual attention${NC}"
    exit 1
fi