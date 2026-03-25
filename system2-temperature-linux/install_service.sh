#!/bin/bash
#
# Service Installation Script
# Temperature Monitoring System - SOC Project
#

set -e

echo "========================================"
echo "Temperature Monitoring Service Installer"
echo "========================================"
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo "❌ Error: This script must be run as root (use sudo)"
    exit 1
fi

# Variables
INSTALL_DIR="/opt/temperature-monitor"
SERVICE_FILE="temperature-monitor.service"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "📁 Installation directory: $INSTALL_DIR"
echo "📂 Source directory: $SCRIPT_DIR"
echo ""

# Create installation directory
echo "1️⃣  Creating installation directory..."
mkdir -p "$INSTALL_DIR"

# Copy files
echo "2️⃣  Copying monitoring script..."
cp "$SCRIPT_DIR/temperature_monitor.py" "$INSTALL_DIR/"
chmod +x "$INSTALL_DIR/temperature_monitor.py"

# Install systemd service
echo "3️⃣  Installing systemd service..."
cp "$SCRIPT_DIR/$SERVICE_FILE" /etc/systemd/system/
chmod 644 /etc/systemd/system/$SERVICE_FILE

# Reload systemd
echo "4️⃣  Reloading systemd daemon..."
systemctl daemon-reload

# Enable service
echo "5️⃣  Enabling service to start on boot..."
systemctl enable temperature-monitor.service

echo ""
echo "✅ Installation complete!"
echo ""
echo "📋 Service Management Commands:"
echo "   Start service:   sudo systemctl start temperature-monitor"
echo "   Stop service:    sudo systemctl stop temperature-monitor"
echo "   Restart service: sudo systemctl restart temperature-monitor"
echo "   Check status:    sudo systemctl status temperature-monitor"
echo "   View logs:       sudo journalctl -u temperature-monitor -f"
echo ""
echo "🌡️  To start the service now, run:"
echo "   sudo systemctl start temperature-monitor"
echo ""
