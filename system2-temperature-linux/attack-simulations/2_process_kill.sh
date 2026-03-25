#!/bin/bash
#
# Attack Simulation 2: Process Kill (Direct Kill)
# SOC Detection Scenario: Unauthorized termination of monitoring process
#

echo "========================================"
echo "🔴 ATTACK SIMULATION 2: Process Kill Attack"
echo "========================================"
echo ""
echo "Scenario: Attacker kills monitoring process directly using kill command"
echo "Detection: Process terminated, service restart triggered"
echo ""

# Find the temperature monitor process
PID=$(pgrep -f "temperature_monitor.py")

if [ -n "$PID" ]; then
    echo "✓ Temperature monitoring process found (PID: $PID)"
    echo ""

    # Show process info
    echo "📊 Process Information:"
    ps aux | grep -E "PID|temperature_monitor.py" | grep -v grep
    echo ""

    # Simulate attack
    echo "⚠️  Simulating attack: Killing monitoring process..."
    echo ""

    read -p "Press ENTER to execute attack..."

    sudo kill -9 $PID

    echo ""
    echo "🔴 ATTACK EXECUTED: Process killed (SIGKILL)"
    echo ""

    # Wait a moment
    sleep 2

    # Check if systemd restarted it
    echo "📊 Service Status (systemd should auto-restart):"
    systemctl status temperature-monitor --no-pager | head -n 10
    echo ""

    # Show logs
    echo "📋 Recent System Logs (last 15 lines):"
    sudo journalctl -u temperature-monitor -n 15 --no-pager
    echo ""

    echo "🔍 Expected Wazuh Detections:"
    echo "   - Process terminated unexpectedly"
    echo "   - Service restart (if auto-restart enabled)"
    echo "   - Potential attack on critical monitoring infrastructure"
    echo ""

else
    echo "❌ Temperature monitoring process not found"
    echo ""
    echo "Start the service with:"
    echo "   sudo systemctl start temperature-monitor"
    echo ""
fi
