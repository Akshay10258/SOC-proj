#!/bin/bash

###############################################################################
# DHCP Normal Behavior Simulation
# Purpose: Simulate legitimate DHCP assignments in warehouse network
###############################################################################

echo "📡 Simulating normal DHCP activity..."
echo ""

# Normal DHCP assignments for warehouse devices
echo "DHCP: Assigned IP 10.0.0.5 to MAC AA:BB:CC:DD:EE:01 (warehouse-scanner-01)" | sudo tee -a /var/log/dhcp.log
sleep 1

echo "DHCP: Assigned IP 10.0.0.6 to MAC AA:BB:CC:DD:EE:02 (warehouse-scanner-02)" | sudo tee -a /var/log/dhcp.log
sleep 1

echo "DHCP: Assigned IP 10.0.0.7 to MAC AA:BB:CC:DD:EE:03 (warehouse-iot-sensor-01)" | sudo tee -a /var/log/dhcp.log
sleep 1

echo "DHCP: Assigned IP 10.0.0.8 to MAC AA:BB:CC:DD:EE:04 (warehouse-iot-sensor-02)" | sudo tee -a /var/log/dhcp.log
sleep 1

echo "DHCP: Renewed IP 10.0.0.5 for MAC AA:BB:CC:DD:EE:01 (warehouse-scanner-01)" | sudo tee -a /var/log/dhcp.log

echo ""
echo "✅ Normal DHCP logs generated"
echo "📊 View logs: tail -f /var/log/dhcp.log"
