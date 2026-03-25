#!/bin/bash

# Data Synchronization Script
# Copies sensor data from IoT Gateway to Dashboard Server

# Color codes for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo "========================================="
echo "  Dashboard Data Sync - System 3        "
echo "========================================="
echo ""

# Configuration
IOT_LOG_PATH="/var/log/iot_gateway.log"
DASHBOARD_DATA="/var/www/html/data.log"
BACKUP_DIR="/var/www/html/backups"

# Check if running as root
if [ "$EUID" -ne 0 ]; then
   echo -e "${RED}Error: Please run as root (use sudo)${NC}"
   exit 1
fi

# Function to sync data
sync_data() {
    echo "🔄 Syncing sensor data..."

    # Check if IoT log exists
    if [ ! -f "$IOT_LOG_PATH" ]; then
        echo -e "${YELLOW}⚠ IoT Gateway log not found: $IOT_LOG_PATH${NC}"
        echo ""
        echo "Options:"
        echo "1. Create sample data (for demo)"
        echo "2. Specify custom path"
        echo "3. Exit"
        echo ""
        read -p "Choose option (1-3): " choice

        case $choice in
            1)
                echo "📝 Creating sample sensor data..."
                create_sample_data
                return 0
                ;;
            2)
                read -p "Enter path to IoT log file: " custom_path
                if [ -f "$custom_path" ]; then
                    IOT_LOG_PATH="$custom_path"
                    echo -e "${GREEN}✓ Using custom path: $custom_path${NC}"
                else
                    echo -e "${RED}✗ File not found: $custom_path${NC}"
                    exit 1
                fi
                ;;
            3)
                echo "Exiting..."
                exit 0
                ;;
            *)
                echo -e "${RED}Invalid option${NC}"
                exit 1
                ;;
        esac
    fi

    # Create backup directory if it doesn't exist
    mkdir -p "$BACKUP_DIR"

    # Backup existing data if it exists
    if [ -f "$DASHBOARD_DATA" ] && [ -s "$DASHBOARD_DATA" ]; then
        backup_file="$BACKUP_DIR/data-$(date +%Y%m%d_%H%M%S).log"
        cp "$DASHBOARD_DATA" "$backup_file"
        echo -e "${GREEN}✓ Backup created: $backup_file${NC}"
    fi

    # Copy data
    if cp "$IOT_LOG_PATH" "$DASHBOARD_DATA"; then
        # Set proper permissions
        chown www-data:www-data "$DASHBOARD_DATA"
        chmod 644 "$DASHBOARD_DATA"

        # Get file size and line count
        file_size=$(du -h "$DASHBOARD_DATA" | cut -f1)
        line_count=$(wc -l < "$DASHBOARD_DATA")

        echo -e "${GREEN}✓ Data synchronized successfully${NC}"
        echo "  📁 Source: $IOT_LOG_PATH"
        echo "  📊 Target: $DASHBOARD_DATA"
        echo "  📏 Size: $file_size"
        echo "  📝 Lines: $line_count"
        echo ""

        # Show last 3 entries
        echo "📋 Latest entries:"
        tail -3 "$DASHBOARD_DATA" | sed 's/^/  /'
        echo ""

        return 0
    else
        echo -e "${RED}✗ Failed to copy data${NC}"
        return 1
    fi
}

# Function to create sample data for demo
create_sample_data() {
    echo "🧪 Generating sample sensor data..."

    cat > "$DASHBOARD_DATA" <<EOF
$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK01 TEMP=5.2 STATUS=OK
$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK01 HEARTBEAT=ACTIVE
$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK02 TEMP=4.8 STATUS=OK
$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK02 HEARTBEAT=ACTIVE
$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK03 TEMP=6.1 STATUS=OK
$(date '+%Y-%m-%d %H:%M:%S') SENSOR_ID=TRK03 HEARTBEAT=ACTIVE
EOF

    # Add some historical data (last 2 hours)
    for i in {120..1}; do
        timestamp=$(date -d "$i minutes ago" '+%Y-%m-%d %H:%M:%S')
        temp1=$(awk -v min=4.5 -v max=6.5 'BEGIN{srand(); print min+rand()*(max-min)}')
        temp2=$(awk -v min=4.2 -v max=6.8 'BEGIN{srand(); print min+rand()*(max-min)}')
        temp3=$(awk -v min=5.8 -v max=7.2 'BEGIN{srand(); print min+rand()*(max-min)}')

        if (( i % 30 == 0 )); then  # Heartbeat every 30 minutes
            echo "$timestamp SENSOR_ID=TRK01 HEARTBEAT=ACTIVE" >> "$DASHBOARD_DATA"
            echo "$timestamp SENSOR_ID=TRK02 HEARTBEAT=ACTIVE" >> "$DASHBOARD_DATA"
            echo "$timestamp SENSOR_ID=TRK03 HEARTBEAT=ACTIVE" >> "$DASHBOARD_DATA"
        fi

        printf "$timestamp SENSOR_ID=TRK01 TEMP=%.1f STATUS=OK\n" $temp1 >> "$DASHBOARD_DATA"
        printf "$timestamp SENSOR_ID=TRK02 TEMP=%.1f STATUS=OK\n" $temp2 >> "$DASHBOARD_DATA"
        printf "$timestamp SENSOR_ID=TRK03 TEMP=%.1f STATUS=OK\n" $temp3 >> "$DASHBOARD_DATA"
    done

    # Set proper permissions
    chown www-data:www-data "$DASHBOARD_DATA"
    chmod 644 "$DASHBOARD_DATA"

    echo -e "${GREEN}✓ Sample data created with 2 hours of history${NC}"
}

# Function to setup continuous sync
setup_continuous_sync() {
    echo "⏰ Setting up continuous synchronization..."

    # Check if crontab entry exists
    if crontab -l 2>/dev/null | grep -q "sync_data.sh"; then
        echo -e "${YELLOW}⚠ Continuous sync already configured${NC}"
        return 0
    fi

    # Add cron job for every 5 minutes
    (crontab -l 2>/dev/null; echo "*/5 * * * * $(realpath $0) --auto") | crontab -

    echo -e "${GREEN}✓ Continuous sync configured (every 5 minutes)${NC}"
    echo "  📅 Cron job added for automatic synchronization"
    echo ""

    # Show current cron jobs
    echo "📋 Current cron schedule:"
    crontab -l | grep sync_data.sh | sed 's/^/  /'
    echo ""
}

# Function to remove continuous sync
remove_continuous_sync() {
    echo "🗑️ Removing continuous synchronization..."

    # Remove cron job
    crontab -l 2>/dev/null | grep -v "sync_data.sh" | crontab -

    echo -e "${GREEN}✓ Continuous sync removed${NC}"
}

# Function to monitor sync in real-time
monitor_sync() {
    echo "👁️ Monitoring data file in real-time..."
    echo "Press Ctrl+C to stop monitoring"
    echo ""

    if [ ! -f "$DASHBOARD_DATA" ]; then
        echo -e "${RED}✗ Data file not found: $DASHBOARD_DATA${NC}"
        exit 1
    fi

    # Show current file info
    echo "📊 File: $DASHBOARD_DATA"
    echo "📏 Size: $(du -h "$DASHBOARD_DATA" | cut -f1)"
    echo "📝 Lines: $(wc -l < "$DASHBOARD_DATA")"
    echo ""
    echo "📋 Live updates (newest first):"
    echo "----------------------------------------"

    # Monitor file changes
    tail -f "$DASHBOARD_DATA" | while read line; do
        echo "$(date '+%H:%M:%S') | $line"
    done
}

# Function to show sync status
show_status() {
    echo "📊 Synchronization Status:"
    echo ""

    # Check if files exist
    if [ -f "$IOT_LOG_PATH" ]; then
        echo -e "  🗂️ IoT Log:        ${GREEN}Found${NC} ($IOT_LOG_PATH)"
        echo "     📏 Size:        $(du -h "$IOT_LOG_PATH" | cut -f1)"
        echo "     🕐 Modified:    $(date -r "$IOT_LOG_PATH" '+%Y-%m-%d %H:%M:%S')"
    else
        echo -e "  🗂️ IoT Log:        ${RED}Not Found${NC} ($IOT_LOG_PATH)"
    fi

    if [ -f "$DASHBOARD_DATA" ]; then
        echo -e "  📊 Dashboard Data: ${GREEN}Found${NC} ($DASHBOARD_DATA)"
        echo "     📏 Size:        $(du -h "$DASHBOARD_DATA" | cut -f1)"
        echo "     🕐 Modified:    $(date -r "$DASHBOARD_DATA" '+%Y-%m-%d %H:%M:%S')"
        echo "     📝 Lines:       $(wc -l < "$DASHBOARD_DATA")"
    else
        echo -e "  📊 Dashboard Data: ${RED}Not Found${NC} ($DASHBOARD_DATA)"
    fi

    # Check if continuous sync is enabled
    if crontab -l 2>/dev/null | grep -q "sync_data.sh"; then
        echo -e "  ⏰ Auto Sync:      ${GREEN}Enabled${NC}"
        echo "     📅 Schedule:    Every 5 minutes"
    else
        echo -e "  ⏰ Auto Sync:      ${YELLOW}Disabled${NC}"
    fi

    # Check web server access
    if systemctl is-active --quiet apache2; then
        echo -e "  🌐 Web Server:     ${GREEN}Running${NC}"
        if curl -s http://localhost/data.log > /dev/null; then
            echo -e "  🔗 Data URL:       ${GREEN}Accessible${NC} (http://localhost/data.log)"
        else
            echo -e "  🔗 Data URL:       ${RED}Error${NC}"
        fi
    else
        echo -e "  🌐 Web Server:     ${RED}Not Running${NC}"
    fi

    echo ""

    # Show recent entries if file exists
    if [ -f "$DASHBOARD_DATA" ] && [ -s "$DASHBOARD_DATA" ]; then
        echo "📋 Recent entries (last 3):"
        tail -3 "$DASHBOARD_DATA" | sed 's/^/  /'
        echo ""
    fi
}

# Function to clean old backups
clean_backups() {
    echo "🧹 Cleaning old backup files..."

    if [ ! -d "$BACKUP_DIR" ]; then
        echo -e "${YELLOW}⚠ No backup directory found${NC}"
        return 0
    fi

    # Find and delete backups older than 7 days
    find "$BACKUP_DIR" -name "data-*.log" -mtime +7 -type f

    backup_count=$(find "$BACKUP_DIR" -name "data-*.log" -mtime +7 -type f | wc -l)

    if [ "$backup_count" -gt 0 ]; then
        echo "Found $backup_count old backup files"
        read -p "Delete files older than 7 days? (y/N): " confirm

        if [[ "$confirm" =~ ^[Yy]$ ]]; then
            find "$BACKUP_DIR" -name "data-*.log" -mtime +7 -type f -delete
            echo -e "${GREEN}✓ Old backups deleted${NC}"
        else
            echo "Cleanup cancelled"
        fi
    else
        echo -e "${GREEN}✓ No old backups to clean${NC}"
    fi

    # Show current backup stats
    current_backups=$(find "$BACKUP_DIR" -name "data-*.log" 2>/dev/null | wc -l)
    if [ "$current_backups" -gt 0 ]; then
        backup_size=$(du -sh "$BACKUP_DIR" 2>/dev/null | cut -f1)
        echo "📊 Current backups: $current_backups files ($backup_size)"
    fi
}

# Main script logic
case "${1:-sync}" in
    "sync"|"--sync")
        sync_data
        ;;
    "auto"|"--auto")
        # Automated sync (called from cron)
        if sync_data > /dev/null 2>&1; then
            # Log success (optional)
            echo "$(date '+%Y-%m-%d %H:%M:%S') - Auto sync completed" >> /var/log/dashboard-sync.log
        else
            # Log error
            echo "$(date '+%Y-%m-%d %H:%M:%S') - Auto sync failed" >> /var/log/dashboard-sync.log
        fi
        ;;
    "setup"|"--setup")
        setup_continuous_sync
        ;;
    "remove"|"--remove")
        remove_continuous_sync
        ;;
    "monitor"|"--monitor")
        monitor_sync
        ;;
    "status"|"--status")
        show_status
        ;;
    "clean"|"--clean")
        clean_backups
        ;;
    "help"|"--help"|"-h")
        echo "Usage: $0 [COMMAND]"
        echo ""
        echo "Commands:"
        echo "  sync       Synchronize data from IoT Gateway (default)"
        echo "  setup      Setup continuous sync (every 5 minutes)"
        echo "  remove     Remove continuous sync"
        echo "  monitor    Monitor data file in real-time"
        echo "  status     Show synchronization status"
        echo "  clean      Clean old backup files"
        echo "  help       Show this help message"
        echo ""
        echo "Examples:"
        echo "  $0                  # Sync data once"
        echo "  $0 setup            # Enable automatic sync"
        echo "  $0 monitor          # Watch live updates"
        echo "  $0 status           # Check current status"
        echo ""
        ;;
    *)
        echo -e "${RED}Unknown command: $1${NC}"
        echo "Use '$0 help' for usage information"
        exit 1
        ;;
esac