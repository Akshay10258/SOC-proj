#!/bin/bash

###############################################################################
# Combined Attack Simulation
# Purpose: Run all attack simulations
###############################################################################

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=================================================="
echo "  Running Network Attack Simulation"
echo "=================================================="
echo ""

echo "[1/2] Running DHCP rogue device attack..."
bash "$SCRIPT_DIR/dhcp_attack.sh"
echo ""
echo "⏸️  Pausing 3 seconds..."
sleep 3
echo ""

echo "[2/2] Running DNS tunneling attack..."
bash "$SCRIPT_DIR/dns_attack.sh"
echo ""

echo "=================================================="
echo "  ✅ All Attack Simulations Complete"
echo "=================================================="
echo ""
echo "📊 Check Wazuh Dashboard for alerts!"
