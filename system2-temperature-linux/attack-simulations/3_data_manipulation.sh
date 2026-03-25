#!/bin/bash
#
# Attack Simulation 3: Data Manipulation
# SOC Detection Scenario: Tampering with temperature data file
#

echo "========================================"
echo "🔴 ATTACK SIMULATION 3: Data Manipulation"
echo "========================================"
echo ""
echo "Scenario: Attacker modifies temperature data to hide cold chain breach"
echo "Detection: Suspicious data file modifications, integrity violation"
echo ""

DATA_FILE="/tmp/temperature_data.json"

if [ -f "$DATA_FILE" ]; then
    echo "✓ Temperature data file found"
    echo ""

    # Show current data
    echo "📊 Current Temperature Data:"
    cat "$DATA_FILE"
    echo ""
    echo ""

    # Backup original
    cp "$DATA_FILE" "${DATA_FILE}.backup"

    # Simulate attack
    echo "⚠️  Simulating attack: Manipulating temperature data..."
    echo "   - Changing actual temperature to fake safe value"
    echo "   - Hiding evidence of cold chain breach"
    echo ""

    read -p "Press ENTER to execute attack..."

    # Create fake data showing safe temperature even if it's critical
    cat > "$DATA_FILE" << EOF
{
  "temperature": 5.0,
  "status": "SAFE",
  "timestamp": "$(date '+%Y-%m-%d %H:%M:%S')",
  "sensor_id": "TEMP-SENSOR-001",
  "location": "Warehouse Cold Storage",
  "manipulated": true
}
EOF

    # Also log the manipulation to syslog (attacker mistake)
    logger -t "TEMP_ATTACK" "Temperature data file modified by unauthorized user"

    echo ""
    echo "🔴 ATTACK EXECUTED: Data file manipulated"
    echo ""

    # Show modified data
    echo "📊 Modified Temperature Data:"
    cat "$DATA_FILE"
    echo ""
    echo ""

    # Show file metadata changes
    echo "📋 File Metadata:"
    ls -la "$DATA_FILE"
    echo ""

    echo "🔍 Expected Wazuh Detections:"
    echo "   - Unauthorized file modification"
    echo "   - Data integrity violation"
    echo "   - Suspicious access to critical data files"
    echo "   - File timestamp anomaly"
    echo ""

    echo "💡 To restore original data:"
    echo "   cp ${DATA_FILE}.backup $DATA_FILE"
    echo "   Or restart the monitoring service:"
    echo "   sudo systemctl restart temperature-monitor"
    echo ""

else
    echo "❌ Temperature data file not found at $DATA_FILE"
    echo ""
    echo "Make sure the monitoring service is running:"
    echo "   sudo systemctl start temperature-monitor"
    echo ""
fi
