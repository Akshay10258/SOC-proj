#!/bin/bash

# Test Access Script
# Generates various types of access patterns to test dashboard security monitoring

# Color codes for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo "========================================="
echo "  Dashboard Security Test - System 3     "
echo "========================================="
echo ""

# Configuration
DASHBOARD_URL="http://localhost"
TEST_DELAY=0.5
USER_AGENTS=(
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36"
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36"
    "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36"
    "sqlmap/1.4.7#stable"
    "nikto/2.1.6"
    "Nmap Scripting Engine"
)

# Test patterns
declare -A TEST_PATTERNS=(
    ["normal"]="Normal user browsing pattern"
    ["high_frequency"]="High frequency access (potential DoS)"
    ["scanning"]="Directory/file scanning attempts"
    ["suspicious_agents"]="Requests with suspicious user agents"
    ["multiple_ips"]="Simulate access from multiple IPs (via X-Forwarded-For)"
    ["failed_requests"]="Generate 404 errors and failed requests"
    ["all"]="Run all test patterns"
)

# Function to check if Apache is running
check_apache() {
    if ! systemctl is-active --quiet apache2; then
        echo -e "${RED}✗ Apache web server is not running${NC}"
        echo "Start Apache with: sudo systemctl start apache2"
        exit 1
    fi
}

# Function to check dashboard accessibility
check_dashboard() {
    if ! curl -s "$DASHBOARD_URL" > /dev/null; then
        echo -e "${RED}✗ Dashboard not accessible at $DASHBOARD_URL${NC}"
        echo "Check Apache configuration and firewall settings"
        exit 1
    fi
}

# Function to wait with countdown
wait_with_countdown() {
    local seconds=$1
    local message=${2:-"Waiting"}

    for ((i=$seconds; i>=1; i--)); do
        printf "\r$message... %ds " $i
        sleep 1
    done
    printf "\r$message... Done!   \n"
}

# Test 1: Normal browsing pattern
test_normal() {
    echo -e "${BLUE}📱 Test 1: Normal User Browsing${NC}"
    echo "Simulating regular dashboard usage..."
    echo ""

    local urls=("/" "/index.html" "/data.log" "/index-advanced.html")

    for i in {1..10}; do
        url=${urls[$((RANDOM % ${#urls[@]}))]}
        echo "  👤 Request $i: GET $url"

        curl -s -w "Status: %{http_code} | Time: %{time_total}s\n" \
             -H "User-Agent: ${USER_AGENTS[0]}" \
             -H "Referer: $DASHBOARD_URL" \
             "$DASHBOARD_URL$url" > /dev/null

        sleep $(echo "$TEST_DELAY + $RANDOM * 2.0 / 32767" | bc -l)
    done

    echo -e "${GREEN}✓ Normal browsing test completed${NC}"
    echo ""
}

# Test 2: High frequency access (DoS simulation)
test_high_frequency() {
    echo -e "${BLUE}🚨 Test 2: High Frequency Access (DoS Simulation)${NC}"
    echo "Generating rapid requests to trigger DoS detection..."
    echo ""

    echo "⚠️  This will generate 20 rapid requests in 30 seconds"
    wait_with_countdown 3 "Starting DoS simulation"

    for i in {1..20}; do
        printf "  🔄 DoS Request %2d/20: " $i

        response=$(curl -s -w "%{http_code}" \
                       -H "User-Agent: ${USER_AGENTS[0]}" \
                       "$DASHBOARD_URL/index.html")

        echo "Status $response"
        sleep 0.1  # Very rapid requests
    done

    echo ""
    echo -e "${YELLOW}⚠️ DoS simulation completed - Check Wazuh for alerts${NC}"
    echo "Expected alert: Rule 100070 (High frequency access)"
    echo ""
}

# Test 3: Directory/file scanning
test_scanning() {
    echo -e "${BLUE}🔍 Test 3: Directory Scanning Simulation${NC}"
    echo "Attempting to access common files/directories..."
    echo ""

    local scan_paths=(
        "/.env"
        "/config"
        "/admin"
        "/wp-admin"
        "/phpmyadmin"
        "/config.php"
        "/backup"
        "/.git"
        "/database.sql"
        "/secrets.txt"
        "/passwords.txt"
        "/users.csv"
    )

    for path in "${scan_paths[@]}"; do
        echo "  🎯 Scanning: $path"

        curl -s -w "Status: %{http_code}\n" \
             -H "User-Agent: scanner-bot/1.0" \
             "$DASHBOARD_URL$path" > /dev/null

        sleep $TEST_DELAY
    done

    echo ""
    echo -e "${YELLOW}⚠️ Scanning simulation completed - Check Wazuh for alerts${NC}"
    echo "Expected alert: Rule 100072 (Scanning pattern detected)"
    echo ""
}

# Test 4: Suspicious user agents
test_suspicious_agents() {
    echo -e "${BLUE}🕵️ Test 4: Suspicious User Agents${NC}"
    echo "Using potentially malicious user agents..."
    echo ""

    local suspicious_agents=(
        "sqlmap/1.4.7#stable (http://sqlmap.org)"
        "nikto/2.1.6 (Evasions:None) (Test:All)"
        "Nmap Scripting Engine; https://nmap.org/book/nse.html"
        "masscan/1.0 (https://github.com/robertdavidgraham/masscan)"
        "OWASP ZAP 2.10.0"
    )

    for agent in "${suspicious_agents[@]}"; do
        echo "  🤖 User-Agent: ${agent:0:40}..."

        curl -s -w "Status: %{http_code}\n" \
             -H "User-Agent: $agent" \
             "$DASHBOARD_URL/index.html" > /dev/null

        sleep $TEST_DELAY
    done

    echo ""
    echo -e "${YELLOW}⚠️ Suspicious user agent test completed - Check Wazuh for alerts${NC}"
    echo "Expected alert: Rule 100073 (Suspicious user agent detected)"
    echo ""
}

# Test 5: Multiple IP simulation
test_multiple_ips() {
    echo -e "${BLUE}🌐 Test 5: Multiple IP Addresses${NC}"
    echo "Simulating access from different IP addresses..."
    echo ""

    local fake_ips=(
        "192.168.1.100"
        "10.0.0.50"
        "172.16.1.200"
        "203.0.113.45"
        "198.51.100.75"
        "192.0.2.123"
    )

    for ip in "${fake_ips[@]}"; do
        echo "  🌍 Simulated IP: $ip"

        curl -s -w "Status: %{http_code}\n" \
             -H "X-Forwarded-For: $ip" \
             -H "X-Real-IP: $ip" \
             -H "User-Agent: ${USER_AGENTS[$((RANDOM % 3))]}" \
             "$DASHBOARD_URL/index.html" > /dev/null

        sleep $TEST_DELAY
    done

    echo ""
    echo -e "${GREEN}✓ Multiple IP test completed${NC}"
    echo "Note: X-Forwarded-For headers logged in Apache access logs"
    echo ""
}

# Test 6: Failed requests (404 errors)
test_failed_requests() {
    echo -e "${BLUE}❌ Test 6: Failed Request Patterns${NC}"
    echo "Generating 404 errors and failed requests..."
    echo ""

    local bad_paths=(
        "/nonexistent.php"
        "/missing-file.html"
        "/old-dashboard.asp"
        "/temp/backup.sql"
        "/hidden/secrets"
        "/test/test.txt"
        "/images/logo.png"
        "/css/styles.css"
        "/js/app.js"
        "/api/v1/users"
    )

    for path in "${bad_paths[@]}"; do
        echo "  💥 Bad request: $path"

        curl -s -w "Status: %{http_code}\n" \
             -H "User-Agent: ${USER_AGENTS[0]}" \
             "$DASHBOARD_URL$path" > /dev/null

        sleep $TEST_DELAY
    done

    echo ""
    echo -e "${YELLOW}⚠️ Failed request test completed - Check Wazuh for 404 patterns${NC}"
    echo "Expected alert: Rule 100071 (Multiple failed access attempts)"
    echo ""
}

# Function to show real-time logs
show_logs() {
    echo -e "${BLUE}📜 Monitoring Access Logs${NC}"
    echo "Showing real-time Apache access logs..."
    echo "Press Ctrl+C to stop monitoring"
    echo ""
    echo "Log format: IP - - [timestamp] \"method path protocol\" status size"
    echo "----------------------------------------"

    if [ -f "/var/log/apache2/access.log" ]; then
        tail -f /var/log/apache2/access.log
    else
        echo -e "${RED}✗ Apache access log not found${NC}"
        echo "Check Apache configuration and permissions"
    fi
}

# Function to show Wazuh alerts
show_wazuh_alerts() {
    echo -e "${BLUE}🛡️ Monitoring Wazuh Alerts${NC}"
    echo "Showing real-time Wazuh alerts for dashboard..."
    echo "Press Ctrl+C to stop monitoring"
    echo ""

    if [ -f "/var/ossec/logs/alerts/alerts.log" ]; then
        tail -f /var/ossec/logs/alerts/alerts.log | grep -E "(apache|dashboard|100070|100071|100072|100073)"
    else
        echo -e "${RED}✗ Wazuh alerts log not found${NC}"
        echo "Check Wazuh agent installation and configuration"
    fi
}

# Function to run all tests
run_all_tests() {
    echo -e "${BLUE}🎯 Running Complete Test Suite${NC}"
    echo "This will run all security tests in sequence..."
    echo ""

    wait_with_countdown 3 "Preparing test suite"

    test_normal
    sleep 2

    test_high_frequency
    sleep 5  # Wait for potential rate limiting

    test_scanning
    sleep 2

    test_suspicious_agents
    sleep 2

    test_multiple_ips
    sleep 2

    test_failed_requests

    echo ""
    echo -e "${GREEN}🎉 Complete test suite finished!${NC}"
    echo ""
    echo "📊 Summary:"
    echo "  ✅ Normal browsing (10 requests)"
    echo "  🚨 DoS simulation (20 rapid requests)"
    echo "  🔍 Directory scanning (12 paths)"
    echo "  🕵️ Suspicious user agents (5 agents)"
    echo "  🌐 Multiple IPs (6 addresses)"
    echo "  ❌ Failed requests (10 404s)"
    echo ""
    echo "🔍 Next steps:"
    echo "  1. Check Apache logs: tail -f /var/log/apache2/access.log"
    echo "  2. Check Wazuh alerts: tail -f /var/ossec/logs/alerts/alerts.log"
    echo "  3. View Wazuh dashboard for real-time alerts"
    echo ""
}

# Function to show help
show_help() {
    echo "Usage: $0 [TEST_TYPE] [OPTIONS]"
    echo ""
    echo "Test Types:"
    for test in "${!TEST_PATTERNS[@]}"; do
        printf "  %-15s %s\n" "$test" "${TEST_PATTERNS[$test]}"
    done
    echo ""
    echo "Monitoring Options:"
    echo "  logs            Show real-time Apache access logs"
    echo "  alerts          Show real-time Wazuh alerts"
    echo ""
    echo "Other Options:"
    echo "  --delay SECONDS Set delay between requests (default: 0.5)"
    echo "  --url URL       Set dashboard URL (default: http://localhost)"
    echo "  --help, -h      Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0                          # Interactive menu"
    echo "  $0 normal                   # Run normal browsing test"
    echo "  $0 high_frequency           # DoS simulation"
    echo "  $0 all                      # Run all tests"
    echo "  $0 logs                     # Monitor access logs"
    echo "  $0 scanning --delay 1       # Slow scanning test"
    echo ""
}

# Parse command line options
while [[ $# -gt 0 ]]; do
    case $1 in
        --delay)
            TEST_DELAY="$2"
            shift 2
            ;;
        --url)
            DASHBOARD_URL="$2"
            shift 2
            ;;
        --help|-h)
            show_help
            exit 0
            ;;
        *)
            TEST_TYPE="$1"
            shift
            ;;
    esac
done

# Check prerequisites
check_apache
check_dashboard

echo -e "${GREEN}✓ Prerequisites checked${NC}"
echo "  🌐 Apache: Running"
echo "  📱 Dashboard: Accessible at $DASHBOARD_URL"
echo ""

# Interactive menu if no test type specified
if [ -z "$TEST_TYPE" ]; then
    echo "🧪 Available Security Tests:"
    echo ""

    PS3="Select test to run (1-9): "
    options=(
        "Normal User Browsing"
        "High Frequency Access (DoS)"
        "Directory Scanning"
        "Suspicious User Agents"
        "Multiple IP Addresses"
        "Failed Request Patterns"
        "Run All Tests"
        "Monitor Access Logs"
        "Monitor Wazuh Alerts"
    )

    select opt in "${options[@]}"; do
        case $REPLY in
            1) test_normal; break;;
            2) test_high_frequency; break;;
            3) test_scanning; break;;
            4) test_suspicious_agents; break;;
            5) test_multiple_ips; break;;
            6) test_failed_requests; break;;
            7) run_all_tests; break;;
            8) show_logs; break;;
            9) show_wazuh_alerts; break;;
            *) echo "Invalid selection. Please choose 1-9."; continue;;
        esac
    done
else
    # Run specific test
    case "$TEST_TYPE" in
        "normal")
            test_normal
            ;;
        "high_frequency")
            test_high_frequency
            ;;
        "scanning")
            test_scanning
            ;;
        "suspicious_agents")
            test_suspicious_agents
            ;;
        "multiple_ips")
            test_multiple_ips
            ;;
        "failed_requests")
            test_failed_requests
            ;;
        "all")
            run_all_tests
            ;;
        "logs")
            show_logs
            ;;
        "alerts")
            show_wazuh_alerts
            ;;
        *)
            echo -e "${RED}Unknown test type: $TEST_TYPE${NC}"
            echo "Use '$0 --help' for available options"
            exit 1
            ;;
    esac
fi

echo ""
echo -e "${BLUE}💡 Tips for analyzing results:${NC}"
echo ""
echo "📊 Apache Access Log Analysis:"
echo "  sudo tail -50 /var/log/apache2/access.log | grep -E '(40[0-9]|50[0-9])'"
echo "  sudo grep -c \"$(date '+%d/%b/%Y')\" /var/log/apache2/access.log"
echo ""
echo "🛡️ Wazuh Alert Analysis:"
echo "  sudo tail -20 /var/ossec/logs/alerts/alerts.log"
echo "  sudo grep -E 'Rule.*100(070|071|072|073)' /var/ossec/logs/alerts/alerts.log"
echo ""
echo "🎯 Expected Wazuh Rules Triggered:"
echo "  Rule 100070: High frequency access (DoS detection)"
echo "  Rule 100071: Multiple failed access attempts"
echo "  Rule 100072: Scanning pattern detection"
echo "  Rule 100073: Suspicious user agent detection"
echo ""

echo -e "${GREEN}Test completed! 🎉${NC}"