# 🚀 Dashboard Server Installation Guide

**Complete step-by-step setup for the Pharmaceutical Temperature Dashboard**

---

## ⚡ Quick Install (5 Minutes)

```bash
# Navigate to scripts folder
cd system3-dashboard-server/scripts

# Run automated setup
sudo ./setup.sh

# Access dashboard
Open browser: http://localhost
```

**That's it!** The automated script handles everything.

---

## 📋 Manual Installation (If Needed)

### Prerequisites

- Ubuntu 20.04/22.04 or Debian 11+
- Root/sudo access
- Internet connection for package installation

### Step 1: Install Apache Web Server

```bash
# Update package list
sudo apt update

# Install Apache
sudo apt install apache2 -y

# Start and enable Apache
sudo systemctl start apache2
sudo systemctl enable apache2

# Verify installation
sudo systemctl status apache2
```

**✅ Test:** Open browser to `http://localhost` - should see Apache default page

### Step 2: Install Wazuh Agent (if not already installed)

```bash
# Download Wazuh repository key
curl -s https://packages.wazuh.com/key/GPG-KEY-WAZUH | gpg --no-default-keyring --keyring gnupg-ring:/usr/share/keyrings/wazuh.gpg --import && chmod 644 /usr/share/keyrings/wazuh.gpg

# Add Wazuh repository
echo "deb [signed-by=/usr/share/keyrings/wazuh.gpg] https://packages.wazuh.com/4.x/apt/ stable main" | sudo tee -a /etc/apt/sources.list.d/wazuh.list

# Update package list
sudo apt update

# Install Wazuh agent
sudo apt install wazuh-agent -y
```

### Step 3: Create Dashboard Files

```bash
# Copy dashboard HTML files
sudo cp web/index.html /var/www/html/
sudo cp web/index-advanced.html /var/www/html/

# Set proper permissions
sudo chown www-data:www-data /var/www/html/*.html
sudo chmod 644 /var/www/html/*.html

# Create data file
sudo touch /var/www/html/data.log
sudo chown www-data:www-data /var/www/html/data.log
sudo chmod 644 /var/www/html/data.log
```

### Step 4: Configure Wazuh for Apache Monitoring

```bash
# Backup existing configuration
sudo cp /var/ossec/etc/ossec.conf /var/ossec/etc/ossec.conf.backup.$(date +%Y%m%d_%H%M%S)

# Add Apache monitoring configuration
sudo tee -a /var/ossec/etc/ossec.conf > /dev/null <<'EOF'

  <!-- Dashboard Server Apache Monitoring -->
  <localfile>
    <log_format>apache</log_format>
    <location>/var/log/apache2/access.log</location>
  </localfile>

  <localfile>
    <log_format>apache</log_format>
    <location>/var/log/apache2/error.log</location>
  </localfile>

EOF
```

### Step 5: Install Custom Detection Rules

```bash
# Copy custom rules
sudo cp config/local_dashboard_rules.xml /var/ossec/etc/rules/

# Set proper permissions
sudo chown root:ossec /var/ossec/etc/rules/local_dashboard_rules.xml
sudo chmod 640 /var/ossec/etc/rules/local_dashboard_rules.xml
```

### Step 6: Configure and Start Services

```bash
# Test Wazuh configuration
sudo /var/ossec/bin/wazuh-control info

# Start Wazuh agent
sudo systemctl start wazuh-agent
sudo systemctl enable wazuh-agent

# Restart Apache to ensure clean logs
sudo systemctl restart apache2

# Verify services are running
sudo systemctl status apache2
sudo systemctl status wazuh-agent
```

### Step 7: Populate Initial Data

```bash
# Add sample sensor data
sudo tee /var/www/html/data.log > /dev/null <<'EOF'
2026-03-25 14:30:01 SENSOR_ID=TRK01 TEMP=5.2 STATUS=OK
2026-03-25 14:30:01 SENSOR_ID=TRK01 HEARTBEAT=ACTIVE
2026-03-25 14:30:01 SENSOR_ID=TRK02 TEMP=4.8 STATUS=OK
2026-03-25 14:30:01 SENSOR_ID=TRK02 HEARTBEAT=ACTIVE
2026-03-25 14:30:01 SENSOR_ID=TRK03 TEMP=6.1 STATUS=OK
2026-03-25 14:30:01 SENSOR_ID=TRK03 HEARTBEAT=ACTIVE
EOF

# Set proper permissions
sudo chown www-data:www-data /var/www/html/data.log
```

---

## 🧪 Verification Tests

### Test 1: Apache Web Server

```bash
# Check if Apache is running
sudo systemctl status apache2

# Test HTTP response
curl -I http://localhost

# Expected output: HTTP/1.1 200 OK
```

### Test 2: Dashboard Access

```bash
# Test dashboard loads
curl http://localhost/index.html

# Should return HTML content
```

### Test 3: Data File Access

```bash
# Check data file exists and is readable
ls -la /var/www/html/data.log

# Test web access to data
curl http://localhost/data.log

# Should return sensor data
```

### Test 4: Wazuh Integration

```bash
# Check Wazuh agent status
sudo systemctl status wazuh-agent

# Generate test access
curl http://localhost/index.html

# Check if access was logged
sudo tail -1 /var/log/apache2/access.log

# Check if Wazuh processed the log
sudo tail -5 /var/ossec/logs/ossec.log | grep apache
```

### Test 5: Custom Rules

```bash
# Test rule with wazuh-logtest
echo '192.168.1.100 - - [25/Mar/2026:14:30:01 +0000] "GET /index.html HTTP/1.1" 200 1024' | sudo /var/ossec/bin/wazuh-logtest

# Should show rule processing
```

---

## 🔧 Configuration Details

### Apache Configuration Location

```bash
# Main configuration
/etc/apache2/apache2.conf

# Document root (contains dashboard files)
/var/www/html/

# Access logs
/var/log/apache2/access.log

# Error logs
/var/log/apache2/error.log
```

### Wazuh Configuration

```bash
# Main configuration
/var/ossec/etc/ossec.conf

# Custom rules
/var/ossec/etc/rules/local_dashboard_rules.xml

# Agent logs
/var/ossec/logs/ossec.log

# Alerts
/var/ossec/logs/alerts/alerts.log
```

### Dashboard Files

```bash
# Simple dashboard (manual refresh)
/var/www/html/index.html

# Advanced dashboard (auto-refresh)
/var/www/html/index-advanced.html

# Sensor data file
/var/www/html/data.log
```

---

## 🛠️ Customization Options

### Change Dashboard Refresh Rate

Edit `/var/www/html/index-advanced.html`:

```javascript
// Change from 3000ms (3 seconds) to desired interval
setInterval(() => {
  // ... refresh code ...
}, 5000); // 5 seconds
```

### Add More Sensors

Edit data format in `/var/www/html/data.log`:

```
2026-03-25 14:30:01 SENSOR_ID=TRK04 TEMP=7.1 STATUS=OK
2026-03-25 14:30:01 SENSOR_ID=TRK05 TEMP=3.9 STATUS=OK
```

Update dashboard HTML to display additional sensors.

### Custom Alert Thresholds

Edit `/var/ossec/etc/rules/local_dashboard_rules.xml`:

```xml
<!-- Change frequency threshold from 10 to 5 requests per minute -->
<rule id="100070" level="8">
  <if_sid>30301</if_sid>
  <same_source_ip />
  <description>High frequency access to dashboard (potential DoS)</description>
  <frequency>5</frequency>
  <timeframe>60</timeframe>
</rule>
```

---

## 🔍 Troubleshooting

### Problem: Apache won't start

**Symptoms:**
- `systemctl status apache2` shows failed
- Cannot access http://localhost

**Solutions:**
```bash
# Check if port 80 is already in use
sudo netstat -tlnp | grep :80

# Check Apache error logs
sudo tail -20 /var/log/apache2/error.log

# Check configuration syntax
sudo apache2ctl configtest

# If port conflict, change Apache port
sudo nano /etc/apache2/ports.conf
# Change: Listen 80 → Listen 8080
```

### Problem: Dashboard shows blank/error

**Symptoms:**
- Page loads but no content
- JavaScript errors in browser console

**Solutions:**
```bash
# Check file permissions
ls -la /var/www/html/

# Fix permissions if needed
sudo chown -R www-data:www-data /var/www/html/
sudo chmod -R 644 /var/www/html/*

# Check if data.log exists
ls -la /var/www/html/data.log

# Create if missing
sudo touch /var/www/html/data.log
sudo chown www-data:www-data /var/www/html/data.log
```

### Problem: Wazuh not receiving logs

**Symptoms:**
- No alerts in Wazuh dashboard
- Access logs not being processed

**Solutions:**
```bash
# Check Wazuh agent status
sudo systemctl status wazuh-agent

# Check if log files exist
ls -la /var/log/apache2/access.log

# Check Wazuh configuration
sudo grep -A 5 apache /var/ossec/etc/ossec.conf

# Restart Wazuh agent
sudo systemctl restart wazuh-agent

# Check Wazuh logs for errors
sudo tail -20 /var/ossec/logs/ossec.log
```

### Problem: Data not updating

**Symptoms:**
- Dashboard shows old/static data
- Data.log file is empty or outdated

**Solutions:**
```bash
# Check if sync is working
./scripts/sync_data.sh

# Manual data update
echo "$(date) SENSOR_ID=TRK01 TEMP=5.2 STATUS=OK" | sudo tee -a /var/www/html/data.log

# Check file permissions
ls -la /var/www/html/data.log

# Fix permissions if needed
sudo chown www-data:www-data /var/www/html/data.log
sudo chmod 644 /var/www/html/data.log
```

### Problem: Browser shows cached content

**Symptoms:**
- Changes not visible in browser
- Old data still displaying

**Solutions:**
```bash
# Hard refresh browser
Ctrl + Shift + R (Chrome/Firefox)
Cmd + Shift + R (Mac)

# Or clear browser cache
# Or use incognito/private mode
# Or add cache-busting headers in HTML:
<meta http-equiv="Cache-Control" content="no-cache, no-store, must-revalidate">
```

---

## 📊 Performance Tuning

### For High-Traffic Environments

```bash
# Increase Apache worker limits
sudo nano /etc/apache2/mods-available/mpm_prefork.conf

# Adjust values:
<IfModule mpm_prefork_module>
    StartServers             4
    MinSpareServers          5
    MaxSpareServers         10
    MaxRequestWorkers      150
    MaxConnectionsPerChild   0
</IfModule>

# Enable mod_deflate for compression
sudo a2enmod deflate
sudo systemctl reload apache2
```

### For Low-Resource Systems

```bash
# Use simple dashboard (no auto-refresh)
sudo cp web/index.html /var/www/html/index.html

# Reduce log verbosity
sudo nano /var/ossec/etc/ossec.conf

# Add:
<global>
  <logall>no</logall>
  <logall_json>no</logall_json>
</global>
```

---

## 🔐 Security Hardening

### Basic Hardening

```bash
# Hide Apache version
echo "ServerTokens Prod" | sudo tee -a /etc/apache2/conf-available/security.conf
echo "ServerSignature Off" | sudo tee -a /etc/apache2/conf-available/security.conf
sudo a2enconf security
sudo systemctl reload apache2

# Disable directory browsing
sudo nano /etc/apache2/apache2.conf
# Add: Options -Indexes

# Set proper file permissions
sudo find /var/www/html -type f -exec chmod 644 {} \;
sudo find /var/www/html -type d -exec chmod 755 {} \;
```

### Advanced Hardening

```bash
# Install and configure fail2ban
sudo apt install fail2ban -y

# Create Apache jail
sudo tee /etc/fail2ban/jail.local > /dev/null <<'EOF'
[apache-auth]
enabled = true
port = http,https
filter = apache-auth
logpath = /var/log/apache2/error.log
maxretry = 3
findtime = 600
bantime = 3600

[apache-badbots]
enabled = true
port = http,https
filter = apache-badbots
logpath = /var/log/apache2/access.log
maxretry = 2
findtime = 600
bantime = 86400
EOF

sudo systemctl start fail2ban
sudo systemctl enable fail2ban
```

---

## 📈 Monitoring and Maintenance

### Regular Maintenance Tasks

```bash
# Rotate logs (automated, but can be done manually)
sudo logrotate /etc/logrotate.d/apache2

# Clean old Wazuh logs
sudo find /var/ossec/logs -name "*.log.*" -mtime +30 -delete

# Update system packages
sudo apt update && sudo apt upgrade -y

# Check disk space
df -h /var/log /var/www
```

### Health Check Script

```bash
#!/bin/bash
# Save as: health_check.sh

echo "=== Dashboard Server Health Check ==="

# Check Apache
if systemctl is-active --quiet apache2; then
    echo "✅ Apache: Running"
else
    echo "❌ Apache: Not running"
fi

# Check Wazuh
if systemctl is-active --quiet wazuh-agent; then
    echo "✅ Wazuh Agent: Running"
else
    echo "❌ Wazuh Agent: Not running"
fi

# Check dashboard accessibility
if curl -s http://localhost > /dev/null; then
    echo "✅ Dashboard: Accessible"
else
    echo "❌ Dashboard: Not accessible"
fi

# Check data file
if [ -f /var/www/html/data.log ]; then
    echo "✅ Data file: Exists"
else
    echo "❌ Data file: Missing"
fi

# Check log sizes
echo "📊 Log Sizes:"
ls -lh /var/log/apache2/access.log /var/log/apache2/error.log 2>/dev/null | awk '{print $9": "$5}'
```

---

## 🎯 Success Criteria

After installation, you should have:

1. ✅ **Apache running** on port 80
2. ✅ **Dashboard accessible** via web browser
3. ✅ **Data file readable** by web server
4. ✅ **Wazuh agent monitoring** Apache logs
5. ✅ **Custom rules loaded** for detection
6. ✅ **Test traffic generating** alerts

### Verification Checklist

- [ ] `systemctl status apache2` shows active (running)
- [ ] `systemctl status wazuh-agent` shows active (running)
- [ ] `curl http://localhost` returns HTML content
- [ ] `/var/www/html/data.log` exists and is readable
- [ ] Access logs appear in `/var/log/apache2/access.log`
- [ ] Wazuh processes logs (check `/var/ossec/logs/ossec.log`)
- [ ] Test traffic triggers custom rules

---

## 🆘 Emergency Procedures

### Quick Reset

```bash
# Reset to clean state
sudo systemctl stop apache2 wazuh-agent

# Clean logs
sudo truncate -s 0 /var/log/apache2/access.log
sudo truncate -s 0 /var/log/apache2/error.log

# Reset data
sudo cp web/sample-data.log /var/www/html/data.log
sudo chown www-data:www-data /var/www/html/data.log

# Restart services
sudo systemctl start apache2 wazuh-agent
```

### Backup Configuration

```bash
# Create backup
sudo tar -czf dashboard-backup-$(date +%Y%m%d).tar.gz \
  /etc/apache2/ \
  /var/ossec/etc/ossec.conf \
  /var/ossec/etc/rules/local_dashboard_rules.xml \
  /var/www/html/

# Restore (if needed)
# sudo tar -xzf dashboard-backup-YYYYMMDD.tar.gz -C /
```

---

**Installation complete!** 🎉

Next step: Run `scripts/test_access.sh` to generate test traffic and verify monitoring is working.