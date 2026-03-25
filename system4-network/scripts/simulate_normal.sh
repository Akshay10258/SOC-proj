#!/bin/bash

###############################################################################
# Combined Normal Activity Simulation
# Purpose: Run all normal behavior simulations
###############################################################################

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=================================================="
echo "  Running Normal Network Activity Simulation"
echo "=================================================="
echo ""

echo "[1/2] Running DHCP normal simulation..."
bash "$SCRIPT_DIR/dhcp_normal.sh"
echo ""

echo "[2/2] Running DNS normal simulation..."
bash "$SCRIPT_DIR/dns_normal.sh"
echo ""

echo "=================================================="
echo "  ✅ All Normal Simulations Complete"
echo "=================================================="
