#!/bin/bash
#
# Attack Simulation 1: Service Tampering (Service Kill)
# SOC Detection Scenario: Unauthorized stopping of critical monitoring service
#

echo "========================================"
echo "🔴 ATTACK SIMULATION 1: Service Tampering"
echo "========================================"
echo ""
echo "Scenario: Malicious actor attempts to disable temperature monitoring"
echo "Detection: Service stopped unexpectedly, logs show termination"
echo ""

# Check if service is running
if systemctl is-active --quiet temperature-monitor; then
    echo "✓ Temperature monitoring service is currently running"
    echo ""

    # Show current status
    echo "📊 Current Service Status:"
    systemctl status temperature-monitor --no-pager | head -n 10
    echo ""

    # Simulate attack
    echo "⚠️  Simulating attack: Stopping temperature monitoring service..."
    echo ""

    read -p "Press ENTER to execute attack..."

    sudo systemctl stop temperature-monitor

    echo ""
    echo "🔴 ATTACK EXECUTED: Service has been stopped"
    echo ""

    # Show impact
    echo "📊 Service Status After Attack:"
    systemctl status temperature-monitor --no-pager | head -n 10
    echo ""

    # Show logs
    echo "📋 Recent System Logs (last 10 lines):"
    sudo journalctl -u temperature-monitor -n 10 --no-pager
    echo ""

    # Check for Wazuh alerts
    echo "🔍 Expected Wazuh Detections:"
    echo "   - Service stopped unexpectedly"
    echo "   - Temperature monitoring disruption"
    echo "   - Critical infrastructure tampering alert"
    echo ""

    echo "💡 To restore service, run:"
    echo "   sudo systemctl start temperature-monitor"
    echo ""

else
    echo "❌ Service is not running. Start it first with:"
    echo "   sudo systemctl start temperature-monitor"
    echo ""
fi
