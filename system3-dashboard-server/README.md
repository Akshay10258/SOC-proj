# 📊 Dashboard Server - System 3

**Pharmaceutical Temperature Monitoring Dashboard**

A lightweight web-based dashboard that displays IoT sensor data and monitors access patterns for security threats.

---

## 🎯 Purpose

This dashboard server:
- ✅ Displays real-time temperature sensor data from IoT Gateway
- ✅ Provides visual monitoring interface for staff
- ✅ Generates Apache access logs
- ✅ Sends logs to Wazuh SIEM for security monitoring
- ✅ Detects suspicious access patterns

---

## 🧱 Architecture

```
IoT Gateway (Linux-1)
   └── /var/log/iot_gateway.log
            ↓ (copy/sync)

Dashboard Server (Linux-2)
   ├── /var/www/html/index.html  ← Web UI
   ├── /var/www/html/data.log    ← Sensor data
   └── /var/log/apache2/access.log → Wazuh SIEM
```

---

## ⚙️ Components

### 1. **Web Dashboard** (`/var/www/html/index.html`)
   - Simple, clean UI
   - Displays temperature readings
   - Shows sensor status (SAFE/CRITICAL)
   - Auto-refreshes every 3 seconds

### 2. **Data File** (`/var/www/html/data.log`)
   - Contains sensor readings from IoT Gateway
   - Updated via copy/sync from gateway
   - Read by dashboard UI

### 3. **Apache Web Server**
   - Serves dashboard interface
   - Generates access logs
   - Logs sent to Wazuh for analysis

### 4. **Wazuh Integration**
   - Monitors Apache access logs
   - Detects suspicious patterns:
     - Excessive refreshes (potential DoS)
     - Multiple IPs accessing dashboard
     - Unusual access times
     - Scanning attempts

---

## 🚀 Quick Start

### Prerequisites
- Ubuntu/Debian Linux system
- Root/sudo access
- Internet connection

### Installation (5 minutes)

```bash
# 1. Navigate to scripts folder
cd system3-dashboard-server/scripts

# 2. Run automated setup
sudo ./setup.sh

# 3. Copy data from IoT Gateway (manual or automated)
# Option A - Manual copy
sudo cp /path/to/iot_gateway.log /var/www/html/data.log

# Option B - Use sync script
sudo ./sync_data.sh

# 4. Access dashboard
# Open browser: http://localhost
# Or: http://<server-ip>
```

---

## 📁 File Structure

```
system3-dashboard-server/
│
├── README.md                    ← You are here
├── INSTALLATION.md              ← Detailed setup guide
│
├── scripts/
│   ├── setup.sh                 ← Automated installation
│   ├── sync_data.sh             ← Data synchronization
│   └── test_access.sh           ← Generate test traffic
│
├── web/
│   ├── index.html               ← Dashboard UI (simple)
│   ├── index-advanced.html      ← Dashboard UI (with auto-refresh)
│   └── sample-data.log          ← Sample sensor data
│
├── config/
│   ├── apache-wazuh.conf        ← Wazuh config snippet
│   └── local_dashboard_rules.xml ← Custom detection rules
│
├── docs/
│   ├── DEMO_GUIDE.md            ← Demo walkthrough
│   └── MONITORING.md            ← Security monitoring guide
│
└── logs/
    └── sample-access.log        ← Example Apache logs
```

---

## 🎬 Demo Flow

### 1. **Initial State** (Normal Operations)
- Dashboard shows safe temperature (5.2°C)
- Status: SAFE
- Normal access logs

### 2. **Simulate Temperature Alert**
```bash
# Update data file with critical temperature
echo "$(date) SENSOR_ID=TRK01 TEMP=15.5 STATUS=CRITICAL" | sudo tee -a /var/www/html/data.log
```
- Dashboard updates to show 15.5°C
- Status changes to CRITICAL
- Red alert indicator

### 3. **Simulate Suspicious Access**
```bash
# Run test script to generate multiple requests
./scripts/test_access.sh
```
- Generates rapid access pattern
- Wazuh detects excessive requests
- Alert triggered for potential DoS

### 4. **View in Wazuh**
- Navigate to Wazuh dashboard
- Filter: `apache OR dashboard OR access`
- See access pattern alerts

---

## 🛡️ Security Monitoring

### What is Monitored:

1. **Access Frequency**
   - Multiple requests from same IP
   - Potential DoS attacks

2. **Unusual Access Patterns**
   - Access from unexpected IPs
   - Off-hours access
   - Scanning attempts

3. **Data Changes**
   - Correlation with IoT alerts
   - Dashboard showing critical temps

### Detection Rules:

- **Rule 100070**: High frequency access (>10 req/min)
- **Rule 100071**: Multiple failed access attempts
- **Rule 100072**: Scanning pattern detected
- **Rule 100073**: Unusual user agent

---

## 📊 Dashboard Features

### Simple Version (`index.html`)
- Static display
- Manual refresh required
- Lightweight and fast
- Best for: Low-resource systems

### Advanced Version (`index-advanced.html`)
- Auto-refresh every 3 seconds
- Real-time updates
- Shows last update time
- Best for: Live demonstrations

---

## 🔧 Configuration

### Apache Configuration
```apache
# Document root
DocumentRoot /var/www/html

# Access log
CustomLog /var/log/apache2/access.log combined

# Error log
ErrorLog /var/log/apache2/error.log
```

### Wazuh Configuration
```xml
<localfile>
  <log_format>apache</log_format>
  <location>/var/log/apache2/access.log</location>
</localfile>
```

---

## 🧪 Testing

### 1. Verify Apache is Running
```bash
sudo systemctl status apache2
```

### 2. Check Dashboard Access
```bash
curl http://localhost
```

### 3. View Access Logs
```bash
sudo tail -f /var/log/apache2/access.log
```

### 4. Test Wazuh Integration
```bash
sudo tail -f /var/ossec/logs/alerts/alerts.log | grep apache
```

### 5. Generate Test Traffic
```bash
./scripts/test_access.sh
```

---

## 📈 Sample Logs

### Normal Access:
```
192.168.1.100 - - [25/Mar/2026:14:30:01 +0000] "GET /index.html HTTP/1.1" 200 1024
192.168.1.100 - - [25/Mar/2026:14:30:15 +0000] "GET /data.log HTTP/1.1" 200 512
```

### Suspicious Pattern:
```
192.168.1.200 - - [25/Mar/2026:14:35:01 +0000] "GET /index.html HTTP/1.1" 200 1024
192.168.1.200 - - [25/Mar/2026:14:35:02 +0000] "GET /index.html HTTP/1.1" 200 1024
192.168.1.200 - - [25/Mar/2026:14:35:03 +0000] "GET /index.html HTTP/1.1" 200 1024
... (10+ requests in 1 minute)
```

---

## 🔍 Troubleshooting

### Dashboard not loading?
```bash
# Check Apache status
sudo systemctl status apache2

# Check if port 80 is open
sudo netstat -tlnp | grep :80

# Check permissions
ls -la /var/www/html/
```

### Data not updating?
```bash
# Check if data.log exists
ls -la /var/www/html/data.log

# Check file permissions
sudo chmod 644 /var/www/html/data.log

# Manually update
sudo cp /var/log/iot_gateway.log /var/www/html/data.log
```

### Wazuh not receiving logs?
```bash
# Check Wazuh agent status
sudo systemctl status wazuh-agent

# Check configuration
sudo cat /var/ossec/etc/ossec.conf | grep apache

# Check if log file exists
ls -la /var/log/apache2/access.log

# Restart Wazuh agent
sudo systemctl restart wazuh-agent
```

### Browser showing cached data?
```bash
# Clear browser cache or use:
Ctrl + Shift + R (hard refresh)

# Or disable cache in developer tools
```

---

## 💡 Tips for Demo

1. **Open two browser tabs:**
   - Tab 1: Dashboard (auto-refreshing)
   - Tab 2: Wazuh (showing alerts)

2. **Use separate terminal windows:**
   - Terminal 1: Tail access logs
   - Terminal 2: Inject test traffic
   - Terminal 3: Update data file

3. **Prepare statements:**
   - "This dashboard shows real-time sensor data..."
   - "Notice the access logs being generated..."
   - "Wazuh detects the suspicious pattern..."

4. **Keep it smooth:**
   - Pre-populate data.log with sample data
   - Test all scripts before demo
   - Have backup commands ready

---

## 📝 Integration with IoT Gateway

### Manual Sync (Simple)
```bash
# On IoT Gateway system
sudo cp /var/log/iot_gateway.log /path/to/dashboard/data.log

# Or via SCP if different machines
scp /var/log/iot_gateway.log user@dashboard:/var/www/html/data.log
```

### Automated Sync (Production)
```bash
# Use provided script
./scripts/sync_data.sh

# Or create cron job
*/5 * * * * cp /var/log/iot_gateway.log /var/www/html/data.log
```

---

## 🎯 Expected Results

### ✅ Success Indicators:
- Dashboard loads in browser
- Temperature data displays correctly
- Auto-refresh works (advanced version)
- Apache access logs generated
- Wazuh receives and processes logs
- Alerts triggered for suspicious patterns

### 📊 Metrics:
- Page load time: < 1 second
- Data refresh rate: 3 seconds
- Log transmission: Real-time
- Alert detection: < 10 seconds

---

## 🔗 Related Systems

- **System 1**: Windows Domain Controller (AD monitoring)
- **System 2**: IoT Gateway (temperature sensors)
- **System 3**: Dashboard Server (this system)

---

## 📞 Support

For issues or questions:
1. Check INSTALLATION.md for detailed setup
2. Review MONITORING.md for security rules
3. See DEMO_GUIDE.md for walkthrough

---

## ✅ Status

- **Version**: 1.0
- **Status**: Production Ready
- **Last Updated**: 2026-03-25
- **Tested On**: Ubuntu 20.04/22.04, Debian 11

---

**Ready to deploy!** 🚀

Start with: `scripts/setup.sh`
