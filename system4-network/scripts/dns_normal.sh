#!/bin/bash

###############################################################################
# DNS Normal Behavior Simulation
# Purpose: Simulate legitimate DNS queries from warehouse systems
###############################################################################

echo "🌐 Simulating normal DNS activity..."
echo ""

# Normal DNS queries for legitimate services
echo "client 10.0.0.5 queried google.com" | sudo tee -a /var/log/dns.log
sleep 1

echo "client 10.0.0.5 queried api.weather.com" | sudo tee -a /var/log/dns.log
sleep 1

echo "client 10.0.0.6 queried update.microsoft.com" | sudo tee -a /var/log/dns.log
sleep 1

echo "client 10.0.0.7 queried inventory.company.com" | sudo tee -a /var/log/dns.log
sleep 1

echo "client 10.0.0.8 queried ntp.ubuntu.com" | sudo tee -a /var/log/dns.log
sleep 1

echo "client 10.0.0.5 queried warehouse.company.com" | sudo tee -a /var/log/dns.log
sleep 1

echo "client 10.0.0.6 queried api.company.com" | sudo tee -a /var/log/dns.log

echo ""
echo "✅ Normal DNS logs generated"
echo "📊 View logs: tail -f /var/log/dns.log"
