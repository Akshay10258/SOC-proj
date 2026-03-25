#!/bin/bash

###############################################################################
# DNS Tunneling / Data Exfiltration Attack Simulation
# Purpose: Simulate data exfiltration via DNS tunneling
# Threat: Sensitive data being leaked through DNS queries
###############################################################################

echo "🚨 Simulating DNS TUNNELING / DATA EXFILTRATION ATTACK..."
echo ""

echo "⚠️  Attack Scenario: Data exfiltration via DNS tunneling"
echo ""

# Basic exfiltration attempts
echo "client 10.0.0.5 queried a8f7g6h5.exfil.com" | sudo tee -a /var/log/dns.log
sleep 1

echo "client 10.0.0.5 queried x9k2l3m4.exfil.com" | sudo tee -a /var/log/dns.log
sleep 1

echo "client 10.0.0.5 queried p0q1r2s3.exfil.com" | sudo tee -a /var/log/dns.log
sleep 1

# Advanced exfiltration - multiple rapid queries (HIGH SEVERITY)
echo ""
echo "🔥 Generating high-volume DNS tunneling traffic..."
for i in {1..20}; do
    RANDOM_SUBDOMAIN=$(openssl rand -hex 6)
    echo "client 10.0.0.5 queried ${RANDOM_SUBDOMAIN}.exfil.com" | sudo tee -a /var/log/dns.log
    sleep 0.2
done

echo ""
echo "🚨 ATTACK SIMULATION COMPLETE"
echo ""
echo "🔍 What happened:"
echo "   - Client 10.0.0.5 made numerous DNS queries"
echo "   - Random subdomain patterns detected"
echo "   - All queries to suspicious domain (exfil.com)"
echo "   - High frequency of requests (20+ queries in seconds)"
echo ""
echo "🧠 Why this is suspicious:"
echo "   ✓ Many queries in short time"
echo "   ✓ Random/encoded subdomains"
echo "   ✓ Same domain pattern"
echo "   ✓ Matches DNS tunneling behavior"
echo ""
echo "📊 View in Wazuh Dashboard:"
echo "   Filter: 'dns OR exfil'"
echo ""
