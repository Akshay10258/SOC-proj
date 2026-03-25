#!/bin/bash
#
# Attack Simulation 5: Service Configuration Tampering
# SOC Detection Scenario: Modification of service configuration files
#

echo "========================================"
echo "🔴 ATTACK SIMULATION 5: Configuration Tampering"
echo "========================================"
echo ""
echo "Scenario: Attacker modifies service configuration to disable monitoring"
echo "Detection: Service file modification, unauthorized changes"
echo ""

SERVICE_FILE="/etc/systemd/system/temperature-monitor.service"

if [ -f "$SERVICE_FILE" ]; then
    echo "✓ Service configuration file found"
    echo ""

    # Show current config
    echo "📊 Current Service Configuration:"
    cat "$SERVICE_FILE"
    echo ""
    echo ""

    # Backup
    sudo cp "$SERVICE_FILE" "${SERVICE_FILE}.backup"

    echo "⚠️  Simulating attack: Modifying service configuration..."
    echo "   - Disabling auto-restart"
    echo "   - Adding malicious parameters"
    echo ""

    read -p "Press ENTER to execute attack..."

    # Modify the service file (disable restart)
    sudo sed -i 's/Restart=always/Restart=no/' "$SERVICE_FILE"

    # Log the modification
    logger -t "CONFIG_ATTACK" "Temperature monitor service configuration modified by unauthorized user"

    echo ""
    echo "🔴 ATTACK EXECUTED: Service configuration modified"
    echo ""

    # Show modified config
    echo "📊 Modified Configuration (Restart disabled):"
    grep -A 2 -B 2 "Restart=" "$SERVICE_FILE"
    echo ""

    # Show file metadata
    echo "📋 File Metadata (note the modification time):"
    ls -la "$SERVICE_FILE"
    echo ""

    echo "🔍 Expected Wazuh Detections:"
    echo "   - Critical system file modification"
    echo "   - Service configuration tampering"
    echo "   - Unauthorized access to /etc/systemd/system/"
    echo "   - Integrity check violation"
    echo ""

    echo "💡 To restore original configuration:"
    echo "   sudo cp ${SERVICE_FILE}.backup $SERVICE_FILE"
    echo "   sudo systemctl daemon-reload"
    echo "   sudo systemctl restart temperature-monitor"
    echo ""

else
    echo "❌ Service file not found at $SERVICE_FILE"
    echo ""
    echo "Install the service first using install_service.sh"
    echo ""
fi
