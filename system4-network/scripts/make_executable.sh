#!/bin/bash

###############################################################################
# Make All Scripts Executable
# Run this on Linux machine after transferring files
###############################################################################

echo "Making all scripts executable..."

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

chmod +x "$SCRIPT_DIR/setup.sh"
chmod +x "$SCRIPT_DIR/dhcp_normal.sh"
chmod +x "$SCRIPT_DIR/dhcp_attack.sh"
chmod +x "$SCRIPT_DIR/dns_normal.sh"
chmod +x "$SCRIPT_DIR/dns_attack.sh"
chmod +x "$SCRIPT_DIR/simulate_normal.sh"
chmod +x "$SCRIPT_DIR/simulate_attacks.sh"
chmod +x "$SCRIPT_DIR/demo_flow.sh"

echo "✅ All scripts are now executable"
echo ""
echo "Next step: sudo ./setup.sh"
