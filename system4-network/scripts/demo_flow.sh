#!/bin/bash

###############################################################################
# SYSTEM 4 - Complete Demo Flow
# Purpose: Step-by-step demonstration for project presentation/viva
# Usage: sudo ./demo_flow.sh
###############################################################################

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=================================================="
echo "  SYSTEM 4 - Network Simulation DEMO"
echo "  Warehouse SOC Project"
echo "=================================================="
echo ""

# Function to wait for user
wait_for_user() {
    echo ""
    read -p "Press ENTER to continue..."
    echo ""
}

# Check if running as root for log writing
if [ "$EUID" -ne 0 ]; then
   echo "❌ Please run as root (use sudo)"
   exit 1
fi

echo "This demo will show:"
echo "  1. Normal network behavior (baseline)"
echo "  2. DHCP rogue device attack"
echo "  3. DNS tunneling / data exfiltration attack"
echo "  4. Detection in Wazuh SIEM"
echo ""
wait_for_user

# ============================================================================
# STEP 1 - Normal Behavior
# ============================================================================
echo "=================================================="
echo "  STEP 1 - Establishing Normal Baseline"
echo "=================================================="
echo ""
echo "📊 Showing normal network activity in warehouse..."
echo ""

echo "🔹 Normal DHCP assignments:"
echo ""
echo "DHCP: Assigned IP 10.0.0.5 to MAC AA:BB:CC:DD:EE:01 (warehouse-scanner-01)" | tee -a /var/log/dhcp.log
sleep 1
echo "DHCP: Assigned IP 10.0.0.6 to MAC AA:BB:CC:DD:EE:02 (warehouse-scanner-02)" | tee -a /var/log/dhcp.log
sleep 1
echo "DHCP: Assigned IP 10.0.0.7 to MAC AA:BB:CC:DD:EE:03 (warehouse-iot-sensor-01)" | tee -a /var/log/dhcp.log

echo ""
echo "🔹 Normal DNS queries:"
echo ""
echo "client 10.0.0.5 queried google.com" | tee -a /var/log/dns.log
sleep 1
echo "client 10.0.0.5 queried api.weather.com" | tee -a /var/log/dns.log
sleep 1
echo "client 10.0.0.6 queried warehouse.company.com" | tee -a /var/log/dns.log

echo ""
echo "✅ Normal baseline established"
echo "💡 This represents typical warehouse network traffic"
echo ""
wait_for_user

# ============================================================================
# STEP 2 - DHCP Rogue Device Attack
# ============================================================================
echo "=================================================="
echo "  STEP 2 - DHCP ROGUE DEVICE ATTACK"
echo "=================================================="
echo ""
echo "🚨 ATTACK SCENARIO: Unauthorized device joining network"
echo ""
echo "📝 Explanation:"
echo "   - An unknown device attempts to join warehouse network"
echo "   - MAC address not in authorized device list"
echo "   - Could be attacker's laptop, rogue AP, or compromised device"
echo "   - Network intrusion risk"
echo ""
wait_for_user

echo "🔴 ATTACK IN PROGRESS..."
echo ""
echo "DHCP ALERT: Unknown MAC 66:77:88:99:AA:BB joined network with IP 10.0.0.100 (UNAUTHORIZED)" | tee -a /var/log/dhcp.log
sleep 2
echo "DHCP ALERT: Unknown MAC 11:22:33:44:55:66 joined network with IP 10.0.0.101 (UNAUTHORIZED)" | tee -a /var/log/dhcp.log
sleep 2
echo "DHCP WARNING: Multiple unauthorized connection attempts detected" | tee -a /var/log/dhcp.log

echo ""
echo "🚨 ATTACK DETECTED!"
echo ""
echo "🔍 Detection Logic:"
echo "   ✓ New MAC address detected"
echo "   ✓ MAC not in authorized device database"
echo "   ✓ Alert generated for SOC team"
echo ""
echo "📊 View in Wazuh Dashboard:"
echo "   → Navigate to: Security Events"
echo "   → Filter: 'dhcp OR MAC OR ALERT'"
echo "   → Look for DHCP ALERT entries"
echo ""
wait_for_user

# ============================================================================
# STEP 3 - DNS Tunneling Attack
# ============================================================================
echo "=================================================="
echo "  STEP 3 - DNS TUNNELING / DATA EXFILTRATION"
echo "=================================================="
echo ""
echo "🚨 ATTACK SCENARIO: Data exfiltration via DNS tunneling"
echo ""
echo "📝 Explanation:"
echo "   - Attacker encodes data in DNS queries"
echo "   - Data hidden in subdomain names"
echo "   - Bypasses traditional firewall rules"
echo "   - Exfiltrates sensitive warehouse data"
echo ""
wait_for_user

echo "🔴 ATTACK IN PROGRESS..."
echo ""
echo "Phase 1 - Initial exfiltration attempts:"
echo "client 10.0.0.5 queried a8f7g6h5.exfil.com" | tee -a /var/log/dns.log
sleep 1
echo "client 10.0.0.5 queried x9k2l3m4.exfil.com" | tee -a /var/log/dns.log
sleep 1
echo "client 10.0.0.5 queried p0q1r2s3.exfil.com" | tee -a /var/log/dns.log
sleep 1

echo ""
echo "Phase 2 - High-volume tunneling (encoding data):"
for i in {1..10}; do
    RANDOM_SUBDOMAIN=$(openssl rand -hex 6)
    echo "client 10.0.0.5 queried ${RANDOM_SUBDOMAIN}.exfil.com" | tee -a /var/log/dns.log
    sleep 0.3
done

echo ""
echo "🚨 ATTACK DETECTED!"
echo ""
echo "🔍 Detection Logic:"
echo "   ✓ High frequency DNS queries (10+ in seconds)"
echo "   ✓ Random/encoded subdomain patterns"
echo "   ✓ All queries to same suspicious domain"
echo "   ✓ Matches DNS tunneling signature"
echo ""
echo "📊 View in Wazuh Dashboard:"
echo "   → Navigate to: Security Events"
echo "   → Filter: 'dns OR exfil'"
echo "   → Look for pattern of rapid queries"
echo ""
wait_for_user

# ============================================================================
# STEP 4 - Summary
# ============================================================================
echo "=================================================="
echo "  DEMO COMPLETE - Summary"
echo "=================================================="
echo ""
echo "✅ Demonstrated Threats:"
echo "   1. Network Intrusion (DHCP Rogue Device)"
echo "   2. Data Exfiltration (DNS Tunneling)"
echo ""
echo "✅ SIEM Integration:"
echo "   - Logs collected by Wazuh agent"
echo "   - Real-time monitoring enabled"
echo "   - Alerts visible in dashboard"
echo ""
echo "✅ Detection Capabilities:"
echo "   - Rogue device detection via DHCP monitoring"
echo "   - DNS tunneling detection via pattern analysis"
echo "   - Centralized visibility in Wazuh"
echo ""
echo "📂 Log Locations:"
echo "   - DHCP: /var/log/dhcp.log"
echo "   - DNS: /var/log/dns.log"
echo ""
echo "🎯 Project Alignment:"
echo "   ✓ Network intrusion detection"
echo "   ✓ Data exfiltration prevention"
echo "   ✓ SIEM integration (Wazuh)"
echo "   ✓ Matches Phase 1 & 2 requirements"
echo ""
echo "=================================================="
echo "  🎓 Ready for Viva/Presentation!"
echo "=================================================="
