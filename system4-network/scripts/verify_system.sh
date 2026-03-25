#!/bin/bash

###############################################################################
# System 4 - Verification & Testing Script
# Run this to verify your implementation is complete and working
###############################################################################

echo "=================================================="
echo "  SYSTEM 4 - Verification & Testing"
echo "=================================================="
echo ""

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

PASS=0
FAIL=0

# Function to check status
check_status() {
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ PASS${NC}"
        ((PASS++))
        return 0
    else
        echo -e "${RED}❌ FAIL${NC}"
        ((FAIL++))
        return 1
    fi
}

echo "📋 PREREQUISITES CHECK"
echo "─────────────────────────────────────────────────"

# Check if running on Linux
echo -n "1. Linux environment: "
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    check_status
else
    echo -e "${YELLOW}⚠️  Not Linux (detected: $OSTYPE)${NC}"
    echo "   This system requires Linux. Current OS may not support all features."
fi

# Check if Wazuh agent is installed
echo -n "2. Wazuh agent installed: "
if command -v /var/ossec/bin/wazuh-control &> /dev/null; then
    check_status
else
    echo -e "${RED}❌ FAIL - Wazuh agent not found${NC}"
    echo "   Install Wazuh agent before proceeding"
    ((FAIL++))
fi

# Check if running as root for certain tests
echo -n "3. Root/sudo access: "
if [ "$EUID" -eq 0 ]; then
    check_status
    IS_ROOT=1
else
    echo -e "${YELLOW}⚠️  Not running as root${NC}"
    echo "   Some checks will be skipped. Run with 'sudo' for full verification."
    IS_ROOT=0
fi

echo ""
echo "📁 FILE STRUCTURE CHECK"
echo "─────────────────────────────────────────────────"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(dirname "$SCRIPT_DIR")"

# Check scripts
echo -n "4. Setup script exists: "
[ -f "$SCRIPT_DIR/setup.sh" ] && check_status || check_status

echo -n "5. Demo script exists: "
[ -f "$SCRIPT_DIR/demo_flow.sh" ] && check_status || check_status

echo -n "6. DHCP scripts exist: "
[ -f "$SCRIPT_DIR/dhcp_normal.sh" ] && [ -f "$SCRIPT_DIR/dhcp_attack.sh" ] && check_status || check_status

echo -n "7. DNS scripts exist: "
[ -f "$SCRIPT_DIR/dns_normal.sh" ] && [ -f "$SCRIPT_DIR/dns_attack.sh" ] && check_status || check_status

# Check documentation
echo -n "8. Documentation exists: "
[ -f "$BASE_DIR/README.md" ] && [ -f "$BASE_DIR/docs/IMPLEMENTATION_GUIDE.md" ] && [ -f "$BASE_DIR/docs/VIVA_PREPARATION.md" ] && check_status || check_status

# Check configuration
echo -n "9. Wazuh config template exists: "
[ -f "$BASE_DIR/config/wazuh_config.xml" ] && check_status || check_status

echo ""
echo "🔧 SCRIPT PERMISSIONS CHECK"
echo "─────────────────────────────────────────────────"

echo -n "10. Scripts are executable: "
ALL_EXEC=1
for script in setup.sh demo_flow.sh dhcp_normal.sh dhcp_attack.sh dns_normal.sh dns_attack.sh simulate_normal.sh simulate_attacks.sh; do
    if [ ! -x "$SCRIPT_DIR/$script" ]; then
        ALL_EXEC=0
        break
    fi
done
if [ $ALL_EXEC -eq 1 ]; then
    check_status
else
    echo -e "${RED}❌ FAIL - Some scripts not executable${NC}"
    echo "   Run: cd scripts && bash make_executable.sh"
    ((FAIL++))
fi

if [ $IS_ROOT -eq 1 ]; then
    echo ""
    echo "⚙️  SYSTEM CONFIGURATION CHECK"
    echo "─────────────────────────────────────────────────"

    echo -n "11. Log files exist: "
    [ -f /var/log/dhcp.log ] && [ -f /var/log/dns.log ] && check_status || {
        echo -e "${YELLOW}⚠️  Not found - Run setup.sh first${NC}"
    }

    echo -n "12. Wazuh configuration updated: "
    if grep -q "dhcp.log" /var/ossec/etc/ossec.conf && grep -q "dns.log" /var/ossec/etc/ossec.conf; then
        check_status
    else
        echo -e "${YELLOW}⚠️  Not configured - Run setup.sh first${NC}"
    fi

    echo -n "13. Wazuh agent running: "
    if systemctl is-active --quiet wazuh-agent 2>/dev/null; then
        check_status
    else
        echo -e "${RED}❌ FAIL - Wazuh agent not running${NC}"
        echo "   Start with: sudo systemctl start wazuh-agent"
        ((FAIL++))
    fi

    echo ""
    echo "🧪 FUNCTIONAL TESTS"
    echo "─────────────────────────────────────────────────"

    echo -n "14. Can write to DHCP log: "
    if echo "TEST" >> /var/log/dhcp.log 2>/dev/null; then
        check_status
        # Clean up test
        sed -i '/^TEST$/d' /var/log/dhcp.log 2>/dev/null
    else
        check_status
    fi

    echo -n "15. Can write to DNS log: "
    if echo "TEST" >> /var/log/dns.log 2>/dev/null; then
        check_status
        # Clean up test
        sed -i '/^TEST$/d' /var/log/dns.log 2>/dev/null
    else
        check_status
    fi
fi

echo ""
echo "=================================================="
echo "  VERIFICATION SUMMARY"
echo "=================================================="
echo ""
echo -e "${GREEN}Passed: $PASS${NC}"
echo -e "${RED}Failed: $FAIL${NC}"
echo ""

if [ $FAIL -eq 0 ]; then
    echo -e "${GREEN}🎉 ALL CHECKS PASSED!${NC}"
    echo ""
    echo "✅ System 4 is properly installed and configured"
    echo ""
    echo "📝 Next steps:"
    echo "   1. Run demo: sudo ./demo_flow.sh"
    echo "   2. Check Wazuh Dashboard for events"
    echo "   3. Practice presentation using docs/VIVA_PREPARATION.md"
    echo ""
else
    echo -e "${YELLOW}⚠️  SOME CHECKS FAILED${NC}"
    echo ""
    echo "📝 Recommended actions:"
    if [ $IS_ROOT -eq 0 ]; then
        echo "   - Run this script with sudo for full verification"
    fi
    echo "   - Review failed checks above"
    echo "   - See docs/IMPLEMENTATION_GUIDE.md → Troubleshooting"
    echo "   - Ensure setup.sh was run successfully"
    echo ""
fi

echo "=================================================="

exit $FAIL
