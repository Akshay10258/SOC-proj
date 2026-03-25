#!/bin/bash
#
# Master Attack Simulation Runner
# Runs all attack scenarios in sequence for SOC demonstration
#

echo "=========================================="
echo "🎯 Temperature Monitoring System"
echo "   Complete Attack Simulation Suite"
echo "=========================================="
echo ""
echo "This script will run all 5 attack scenarios:"
echo "  1. Service Tampering (systemctl stop)"
echo "  2. Process Kill (kill -9)"
echo "  3. Data Manipulation (file tampering)"
echo "  4. Unauthorized SSH Access (brute force)"
echo "  5. Configuration Tampering (service file modification)"
echo ""
echo "⚠️  WARNING: These simulations will:"
echo "   - Stop/restart the monitoring service"
echo "   - Modify system files (with backups)"
echo "   - Generate security alerts in Wazuh"
echo ""

read -p "Do you want to continue? (yes/no): " confirm

if [ "$confirm" != "yes" ]; then
    echo "Aborted."
    exit 0
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo ""
echo "Starting attack simulation sequence..."
echo ""

# Attack 1
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Running Attack 1 of 5..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
bash "$SCRIPT_DIR/1_service_tampering.sh"

echo ""
echo "Press ENTER to continue to next attack..."
read

# Restart service before next attack
sudo systemctl start temperature-monitor
sleep 3

# Attack 2
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Running Attack 2 of 5..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
bash "$SCRIPT_DIR/2_process_kill.sh"

echo ""
echo "Press ENTER to continue to next attack..."
read

sleep 3

# Attack 3
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Running Attack 3 of 5..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
bash "$SCRIPT_DIR/3_data_manipulation.sh"

echo ""
echo "Press ENTER to continue to next attack..."
read

# Attack 4
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Running Attack 4 of 5..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
bash "$SCRIPT_DIR/4_unauthorized_ssh.sh"

echo ""
echo "Press ENTER to continue to final attack..."
read

# Attack 5
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Running Attack 5 of 5..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
bash "$SCRIPT_DIR/5_config_tampering.sh"

echo ""
echo "=========================================="
echo "✅ All attack simulations completed!"
echo "=========================================="
echo ""
echo "📊 Check Wazuh Dashboard for alerts:"
echo "   - Navigate to Security Events"
echo "   - Filter by 'temperature-monitor' or 'Linux Server'"
echo "   - Review triggered rules and alerts"
echo ""
echo "💡 Restore system to normal state:"
echo "   sudo systemctl start temperature-monitor"
echo "   sudo systemctl status temperature-monitor"
echo ""
