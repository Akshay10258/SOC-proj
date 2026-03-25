#!/bin/bash

# IoT Gateway Live Data Simulator
# Simulates real-time temperature sensor readings
# Safe range: 2-8°C for cold chain monitoring

LOG_FILE="/var/log/iot_gateway.log"
SENSOR_IDS=("TRK01" "TRK02" "TRK03")
INTERVAL=5  # seconds between readings

echo "========================================="
echo "IoT Gateway Live Simulator"
echo "========================================="
echo "Log file: $LOG_FILE"
echo "Sensors: ${SENSOR_IDS[@]}"
echo "Update interval: ${INTERVAL}s"
echo "Safe temperature range: 2-8°C"
echo "========================================="
echo "Press Ctrl+C to stop"
echo ""

# Create log file if it doesn't exist
sudo touch "$LOG_FILE"
sudo chmod 644 "$LOG_FILE"

# Main simulation loop
while true; do
    TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

    for SENSOR in "${SENSOR_IDS[@]}"; do
        # Generate random temperature between 2-8°C (safe range)
        TEMP=$(awk -v min=2.0 -v max=8.0 'BEGIN{srand(); printf "%.1f", min+rand()*(max-min)}')

        # Write temperature reading
        echo "$TIMESTAMP SENSOR_ID=$SENSOR TEMP=$TEMP STATUS=OK" | sudo tee -a "$LOG_FILE" > /dev/null

        # Write heartbeat
        echo "$TIMESTAMP SENSOR_ID=$SENSOR HEARTBEAT=ACTIVE" | sudo tee -a "$LOG_FILE" > /dev/null

        echo "[$(date '+%H:%M:%S')] $SENSOR: ${TEMP}°C [OK]"
    done

    echo "---"
    sleep $INTERVAL
done
