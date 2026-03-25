#!/bin/bash
#
# Attack Simulation 4: Unauthorized SSH Access
# SOC Detection Scenario: Suspicious SSH login attempts
#

echo "========================================"
echo "🔴 ATTACK SIMULATION 4: Unauthorized SSH Access"
echo "========================================"
echo ""
echo "Scenario: Multiple failed SSH login attempts (brute force)"
echo "Detection: Failed authentication attempts in auth.log"
echo ""

# Function to simulate failed SSH attempt
simulate_failed_ssh() {
    local username=$1
    logger -p auth.warning -t sshd "Failed password for $username from 192.168.1.100 port 22 ssh2"
    echo "   ❌ Failed login attempt: $username"
}

# Function to simulate successful SSH after brute force
simulate_successful_ssh() {
    local username=$1
    logger -p auth.info -t sshd "Accepted password for $username from 192.168.1.100 port 22 ssh2"
    echo "   ✓ Successful login: $username"
}

echo "⚠️  Simulating brute force SSH attack..."
echo ""
echo "Attempting to login as various users..."
echo ""

read -p "Press ENTER to execute attack..."

# Simulate multiple failed attempts
simulate_failed_ssh "admin"
sleep 0.5
simulate_failed_ssh "root"
sleep 0.5
simulate_failed_ssh "administrator"
sleep 0.5
simulate_failed_ssh "tempmonitor"
sleep 0.5
simulate_failed_ssh "vaccine"
sleep 0.5
simulate_failed_ssh "pharma"
sleep 0.5
simulate_failed_ssh "monitor"
sleep 0.5

# Simulate eventual success (worst case scenario)
simulate_successful_ssh "tempmonitor"

echo ""
echo "🔴 ATTACK EXECUTED: Multiple SSH authentication attempts logged"
echo ""

# Show recent auth logs
echo "📋 Recent Authentication Logs:"
if [ -f "/var/log/auth.log" ]; then
    sudo tail -n 20 /var/log/auth.log | grep -E "sshd|Failed|Accepted" || echo "Check syslog instead"
else
    echo "Checking system journal for auth events..."
    sudo journalctl -u ssh -n 20 --no-pager 2>/dev/null || journalctl -t sshd -n 20 --no-pager
fi
echo ""

echo "🔍 Expected Wazuh Detections:"
echo "   - Multiple failed SSH authentication attempts"
echo "   - Brute force attack pattern"
echo "   - SSH access from unusual IP (192.168.1.100)"
echo "   - Successful login after multiple failures (compromise indicator)"
echo ""

echo "💡 Review authentication logs:"
echo "   sudo tail -f /var/log/auth.log"
echo "   Or: sudo journalctl -f -u ssh"
echo ""
