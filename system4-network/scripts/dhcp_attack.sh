#!/bin/bash

###############################################################################
# DHCP Rogue Device Attack Simulation
# Purpose: Simulate unauthorized devices joining the warehouse network
# Threat: Network intrusion via rogue device
###############################################################################

echo "🚨 Simulating DHCP ROGUE DEVICE ATTACK..."
echo ""

echo "⚠️  Attack Scenario: Unknown device attempting to join warehouse network"
echo ""

# Simulate rogue device attempts
echo "DHCP ALERT: Unknown MAC 66:77:88:99:AA:BB joined network with IP 10.0.0.100 (UNAUTHORIZED)" | sudo tee -a /var/log/dhcp.log
sleep 2

echo "DHCP ALERT: Unknown MAC 11:22:33:44:55:66 joined network with IP 10.0.0.101 (UNAUTHORIZED)" | sudo tee -a /var/log/dhcp.log
sleep 2

echo "DHCP ALERT: Suspicious MAC FF:EE:DD:CC:BB:AA requesting IP (BLOCKED)" | sudo tee -a /var/log/dhcp.log
sleep 1

echo "DHCP WARNING: Multiple unauthorized connection attempts detected from unknown devices" | sudo tee -a /var/log/dhcp.log

echo ""
echo "🚨 ATTACK SIMULATION COMPLETE"
echo ""
echo "🔍 What happened:"
echo "   - Unknown MAC addresses attempted to join network"
echo "   - Devices not in authorized device list"
echo "   - Potential network intrusion attempt"
echo ""
echo "📊 View in Wazuh Dashboard:"
echo "   Filter: 'dhcp OR MAC OR ALERT'"
echo ""
