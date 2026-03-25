#!/bin/bash

# Attack Injection Script
# Simulates various IoT security threats for testing

LOG_FILE="/var/log/iot_gateway.log"
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

echo "========================================="
echo "IoT Attack Injection Tool"
echo "========================================="
echo ""
echo "Select attack type:"
echo "1) Temperature Breach (TEMP > 8°C)"
echo "2) Data Flatline (Tampering)"
echo "3) Heartbeat Missing (Device Offline)"
echo "4) Firmware Attack"
echo "5) Sensor Flood (DoS)"
echo "6) Sensor Spoofing"
echo "7) All Attacks (Demo Mode)"
echo ""
read -p "Enter choice [1-7]: " CHOICE

case $CHOICE in
    1)
        echo ""
        echo "🚨 Injecting TEMPERATURE BREACH attack..."
        echo "$TIMESTAMP SENSOR_ID=TRK01 TEMP=15.5 STATUS=CRITICAL" | sudo tee -a "$LOG_FILE"
        echo "$TIMESTAMP GATEWAY ALERT: Temperature breach detected - TRK01" | sudo tee -a "$LOG_FILE"
        echo "✓ Attack injected: High temperature alert"
        ;;

    2)
        echo ""
        echo "🚨 Injecting DATA FLATLINE attack..."
        for i in {1..5}; do
            echo "$TIMESTAMP SENSOR_ID=TRK02 TEMP=5.0 STATUS=OK" | sudo tee -a "$LOG_FILE"
            sleep 1
        done
        echo "$TIMESTAMP GATEWAY ALERT: Data tampering detected - TRK02 showing flatline" | sudo tee -a "$LOG_FILE"
        echo "✓ Attack injected: Flatline tampering"
        ;;

    3)
        echo ""
        echo "🚨 Injecting HEARTBEAT MISSING attack..."
        echo "$TIMESTAMP SENSOR_ID=TRK03 TEMP=6.2 STATUS=OK" | sudo tee -a "$LOG_FILE"
        echo "$TIMESTAMP GATEWAY ALERT: Heartbeat missing for TRK03 - device may be compromised" | sudo tee -a "$LOG_FILE"
        echo "✓ Attack injected: Missing heartbeat"
        ;;

    4)
        echo ""
        echo "🚨 Injecting FIRMWARE ATTACK..."
        echo "$TIMESTAMP GATEWAY ALERT: Unauthorized firmware update detected" | sudo tee -a "$LOG_FILE"
        echo "$TIMESTAMP GATEWAY SECURITY: Firmware signature verification FAILED" | sudo tee -a "$LOG_FILE"
        echo "$TIMESTAMP GATEWAY SECURITY: Potential malware detected in firmware package" | sudo tee -a "$LOG_FILE"
        echo "✓ Attack injected: Unauthorized firmware"
        ;;

    5)
        echo ""
        echo "🚨 Injecting SENSOR FLOOD attack..."
        for i in {1..10}; do
            echo "$TIMESTAMP SENSOR_ID=TRK99 TEMP=$((RANDOM%6+2)).0 STATUS=OK" | sudo tee -a "$LOG_FILE"
        done
        echo "$TIMESTAMP GATEWAY ALERT: Abnormal data rate from TRK99 - possible DoS attack" | sudo tee -a "$LOG_FILE"
        echo "✓ Attack injected: Sensor flood"
        ;;

    6)
        echo ""
        echo "🚨 Injecting SENSOR SPOOFING attack..."
        echo "$TIMESTAMP SENSOR_ID=TRK_UNKNOWN TEMP=-99.9 STATUS=ERROR" | sudo tee -a "$LOG_FILE"
        echo "$TIMESTAMP GATEWAY ALERT: Unknown sensor detected - TRK_UNKNOWN" | sudo tee -a "$LOG_FILE"
        echo "$TIMESTAMP GATEWAY SECURITY: Sensor authentication failed" | sudo tee -a "$LOG_FILE"
        echo "✓ Attack injected: Sensor spoofing"
        ;;

    7)
        echo ""
        echo "🚨 Running FULL ATTACK DEMO..."
        echo ""

        echo "▶ Attack 1/6: Temperature Breach"
        echo "$TIMESTAMP SENSOR_ID=TRK01 TEMP=15.5 STATUS=CRITICAL" | sudo tee -a "$LOG_FILE"
        echo "$TIMESTAMP GATEWAY ALERT: Temperature breach detected - TRK01" | sudo tee -a "$LOG_FILE"
        sleep 2

        echo "▶ Attack 2/6: Data Flatline"
        for i in {1..5}; do
            echo "$TIMESTAMP SENSOR_ID=TRK02 TEMP=5.0 STATUS=OK" | sudo tee -a "$LOG_FILE"
        done
        echo "$TIMESTAMP GATEWAY ALERT: Data tampering detected - TRK02" | sudo tee -a "$LOG_FILE"
        sleep 2

        echo "▶ Attack 3/6: Heartbeat Missing"
        echo "$TIMESTAMP GATEWAY ALERT: Heartbeat missing for TRK03" | sudo tee -a "$LOG_FILE"
        sleep 2

        echo "▶ Attack 4/6: Firmware Attack"
        echo "$TIMESTAMP GATEWAY ALERT: Unauthorized firmware update detected" | sudo tee -a "$LOG_FILE"
        echo "$TIMESTAMP GATEWAY SECURITY: Firmware signature verification FAILED" | sudo tee -a "$LOG_FILE"
        sleep 2

        echo "▶ Attack 5/6: Sensor Flood"
        for i in {1..10}; do
            echo "$TIMESTAMP SENSOR_ID=TRK99 TEMP=$((RANDOM%6+2)).0 STATUS=OK" | sudo tee -a "$LOG_FILE"
        done
        echo "$TIMESTAMP GATEWAY ALERT: Abnormal data rate detected" | sudo tee -a "$LOG_FILE"
        sleep 2

        echo "▶ Attack 6/6: Sensor Spoofing"
        echo "$TIMESTAMP SENSOR_ID=TRK_UNKNOWN TEMP=-99.9 STATUS=ERROR" | sudo tee -a "$LOG_FILE"
        echo "$TIMESTAMP GATEWAY ALERT: Unknown sensor detected" | sudo tee -a "$LOG_FILE"

        echo ""
        echo "✓ All attacks injected successfully"
        ;;

    *)
        echo "Invalid choice"
        exit 1
        ;;
esac

echo ""
echo "========================================="
echo "View logs with:"
echo "  tail -f $LOG_FILE"
echo "========================================="
