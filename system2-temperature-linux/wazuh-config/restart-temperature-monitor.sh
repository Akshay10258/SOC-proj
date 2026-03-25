#!/bin/bash
#
# Wazuh Active Response Script
# Auto-restart temperature monitoring service when tampering detected
# Install location: /var/ossec/active-response/bin/restart-temperature-monitor
#

LOCAL=`dirname $0`
cd $LOCAL
cd ../
PWD=`pwd`

# Logging
LOG_FILE="${PWD}/../logs/active-responses.log"

# Get alert data from stdin
read INPUT_JSON

# Extract alert information
ALERT_ID=$(echo $INPUT_JSON | jq -r '.rule.id')
ALERT_LEVEL=$(echo $INPUT_JSON | jq -r '.rule.level')

# Log function
log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - temperature-monitor-restart: $1" >> ${LOG_FILE}
}

# Main execution
log "Active response triggered - Alert ID: ${ALERT_ID}, Level: ${ALERT_LEVEL}"

# Check if service is running
if ! systemctl is-active --quiet temperature-monitor; then
    log "Temperature monitoring service is down - attempting restart"

    # Attempt to restart service
    systemctl start temperature-monitor

    if systemctl is-active --quiet temperature-monitor; then
        log "SUCCESS: Temperature monitoring service restarted successfully"

        # Send notification to syslog
        logger -t wazuh-ar "Temperature monitoring service automatically restarted by Wazuh active response"
    else
        log "FAILED: Could not restart temperature monitoring service - Manual intervention required"

        # Send critical alert
        logger -p crit -t wazuh-ar "CRITICAL: Failed to auto-restart temperature monitoring service"
    fi
else
    log "Temperature monitoring service is running - No action needed"
fi

exit 0
