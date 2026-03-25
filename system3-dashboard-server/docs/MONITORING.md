# 🛡️ Dashboard Server Monitoring Guide

**Security Monitoring and Threat Detection for Pharmaceutical Temperature Dashboard**

This guide covers security monitoring, rule configuration, and threat detection for the dashboard server.

---

## 🎯 Monitoring Overview

### What We Monitor

**Web Server Security:**
- Access patterns and frequency
- Directory scanning attempts
- Suspicious user agents
- Failed authentication attempts
- Error patterns and anomalies

**Application Security:**
- Temperature data access
- Dashboard functionality
- Data modification attempts
- Cross-origin requests

**Infrastructure Security:**
- Service availability
- Resource usage
- File integrity
- Configuration changes

---

## 📊 Detection Rules Reference

### Rule Categories

#### **High Priority Rules (Level 10-15)**

| Rule ID | Level | Description | Trigger Condition |
|---------|-------|-------------|------------------|
| 100070  | 10    | DoS Detection | 10+ requests/min from same IP |
| 100074  | 12    | Data Tampering | POST/PUT/DELETE to data.log |
| 100077  | 10    | Rapid Scanning | 8+ 404 errors in 30 seconds |
| 100083  | 10    | Vuln Scanner | Known scanner user agents |
| 100084  | 12    | SQL Injection | SQL keywords in URL |
| 100085  | 12    | XSS Attempt | Script tags in URL |
| 100090  | 14    | Critical Event | Multiple critical indicators |
| 100091  | 12    | Coordinated Attack | Multiple attack types from same IP |
| 100092  | 13    | Data Compromise | Successful data modification |

#### **Medium Priority Rules (Level 6-9)**

| Rule ID | Level | Description | Trigger Condition |
|---------|-------|-------------|------------------|
| 100071  | 8     | Failed Access | 5+ 404 errors in 5 minutes |
| 100072  | 8     | Directory Scan | Access to sensitive paths |
| 100073  | 6     | Suspicious Agent | Automated tool signatures |
| 100075  | 8     | Data Exfiltration | Large response sizes |
| 100076  | 6     | Off-hours Access | Access during 10PM-6AM |
| 100080  | 7     | Bot Detection | Multiple user agents from IP |
| 100081  | 6     | Cross-origin | CORS/CSRF indicators |
| 100082  | 8     | App Enumeration | Web app file probing |

#### **Informational Rules (Level 2-5)**

| Rule ID | Level | Description | Purpose |
|---------|-------|-------------|---------|
| 100078  | 4     | Data Access | Normal data.log access |
| 100079  | 2     | Dashboard Access | Normal page views |

---

## 🚨 Alert Response Procedures

### **Level 13-15: CRITICAL (Emergency Response)**

**Immediate Actions (< 5 minutes):**
1. **Verify the alert** - Check if it's a legitimate security event
2. **Isolate if confirmed** - Block source IP if attack is ongoing
3. **Assess damage** - Check if data was modified or stolen
4. **Notify stakeholders** - Alert security team and management
5. **Document everything** - Preserve logs and evidence

**Example:** Rule 100092 (Data Compromise)
```bash
# Check what data was accessed/modified
sudo grep "POST\|PUT\|DELETE" /var/log/apache2/access.log | grep data.log

# Verify data integrity
sudo ls -la /var/www/html/data.log
sudo tail -20 /var/www/html/data.log

# Block attacker IP temporarily
sudo iptables -A INPUT -s ATTACKER_IP -j DROP

# Restore from backup if needed
sudo cp /var/www/html/backups/data-TIMESTAMP.log /var/www/html/data.log
```

### **Level 10-12: HIGH (Priority Response)**

**Response Time:** < 15 minutes

**Actions:**
1. **Analyze the attack pattern** - Understand what they're trying to do
2. **Implement temporary protection** - Rate limiting, IP blocking
3. **Monitor for escalation** - Watch for additional attack vectors
4. **Update security rules** - Tune detection if needed

**Example:** Rule 100070 (DoS Attack)
```bash
# Identify attack source
sudo grep -E "$(date '+%d/%b/%Y:%H:')" /var/log/apache2/access.log | \
    awk '{print $1}' | sort | uniq -c | sort -nr | head -10

# Implement rate limiting (Apache mod_rpaf)
echo "Rate limiting: 10 requests per minute per IP"

# Monitor system resources
top -p $(pgrep apache2)
```

### **Level 6-9: MEDIUM (Standard Response)**

**Response Time:** < 1 hour

**Actions:**
1. **Log and track** - Document the event for trends
2. **Check for patterns** - Look for related activity
3. **Consider rule adjustment** - Fine-tune if too many false positives

**Example:** Rule 100072 (Directory Scanning)
```bash
# Analyze scanning pattern
sudo grep -E "(admin|config|\.env|phpmyadmin)" /var/log/apache2/access.log | \
    tail -20

# Check if it's automated
sudo grep "scanner\|bot" /var/log/apache2/access.log | tail -10

# No immediate action needed unless pattern escalates
```

### **Level 2-5: LOW (Informational)**

**Response Time:** Daily review

**Actions:**
1. **Daily summary** - Include in security reports
2. **Trend analysis** - Look for usage patterns
3. **Capacity planning** - Monitor resource usage

---

## 🔍 Threat Hunting Queries

### Common Investigation Queries

#### 1. **Identify Attack Sources**
```bash
# Top attacking IPs in last hour
sudo grep "$(date '+%d/%b/%Y:%H:' -d '1 hour ago')" /var/log/apache2/access.log | \
    awk '{print $1}' | sort | uniq -c | sort -nr | head -10

# Failed requests by IP
sudo grep " 404 " /var/log/apache2/access.log | \
    awk '{print $1}' | sort | uniq -c | sort -nr | head -20
```

#### 2. **Analyze Attack Patterns**
```bash
# Scanning attempts
sudo grep -E "(admin|config|\.env|backup|phpmyadmin|wp-)" /var/log/apache2/access.log | \
    awk '{print $1, $7}' | sort

# Suspicious user agents
sudo grep -E "(sqlmap|nikto|nmap|scanner|bot)" /var/log/apache2/access.log | \
    cut -d'"' -f6 | sort | uniq -c | sort -nr
```

#### 3. **Data Access Analysis**
```bash
# Who accessed sensor data
sudo grep "data.log" /var/log/apache2/access.log | \
    awk '{print $1, $4, $7}' | tail -20

# Large data transfers
sudo grep " 200 " /var/log/apache2/access.log | \
    awk '$10 > 10000 {print $1, $7, $10}' | sort -k3 -nr
```

#### 4. **Timeline Analysis**
```bash
# Activity during specific time
sudo grep "25/Mar/2026:14:" /var/log/apache2/access.log | \
    awk '{print $4, $1, $7}' | sort

# Off-hours access (10PM - 6AM)
sudo grep -E "2[2-3]:|0[0-5]:" /var/log/apache2/access.log | \
    awk '{print $4, $1, $7}'
```

### Wazuh Query Examples

#### **Search Wazuh Alerts**
```bash
# All dashboard-related alerts today
sudo grep "$(date '+%Y %b %d')" /var/ossec/logs/alerts/alerts.log | \
    grep -E "dashboard|apache"

# High-severity alerts (Level 10+)
sudo grep -E "Rule.*level.*1[0-5]" /var/ossec/logs/alerts/alerts.log | \
    grep -E "dashboard|apache" | tail -10

# Specific rule alerts
sudo grep "Rule: 100070" /var/ossec/logs/alerts/alerts.log | tail -5
```

#### **Alert Correlation**
```bash
# Find related alerts from same IP
IP="192.168.1.100"
sudo grep "$IP" /var/ossec/logs/alerts/alerts.log | \
    grep -E "dashboard|apache" | tail -10

# Timeline of alerts
sudo grep "$(date '+%Y %b %d')" /var/ossec/logs/alerts/alerts.log | \
    grep -E "Rule: 100[0-9]{3}" | \
    awk '{print $1, $2, $3, $NF}' | sort
```

---

## 📈 Monitoring Dashboards

### Key Metrics to Track

#### **Security Metrics**
- Alert volume by severity
- Top attacking IPs
- Most triggered rules
- Attack success/failure ratio
- Response time to incidents

#### **Operational Metrics**
- Dashboard usage patterns
- Data access frequency
- System availability
- Response times
- Resource utilization

### Dashboard Queries (Wazuh/Elastic)

#### **Kibana/Wazuh Dashboard Queries**

```json
{
  "query": {
    "bool": {
      "filter": [
        {
          "range": {
            "timestamp": {
              "gte": "now-24h"
            }
          }
        },
        {
          "terms": {
            "rule.id": ["100070", "100071", "100072", "100073"]
          }
        }
      ]
    }
  }
}
```

#### **Custom Visualizations**

1. **Attack Timeline**
   - X-axis: Time (hourly)
   - Y-axis: Alert count
   - Group by: Rule ID, Severity

2. **Geographic Distribution**
   - Map visualization
   - Source IPs by country
   - Color by threat level

3. **Top Attack Types**
   - Pie chart
   - Rule categories
   - Count by rule ID

---

## 🛠️ Rule Tuning and Customization

### Adjusting Sensitivity

#### **Reduce False Positives**

**Problem:** Rule 100070 triggers on legitimate traffic
**Solution:** Increase threshold
```xml
<rule id="100070" level="10" frequency="20" timeframe="60">
  <!-- Changed from 10 to 20 requests per minute -->
```

**Problem:** Rule 100076 alerts on legitimate off-hours access
**Solution:** Change time range or add exceptions
```xml
<rule id="100076" level="6">
  <if_sid>30301</if_sid>
  <time>23:00-05:00</time>  <!-- Changed from 22:00-06:00 -->
  <not_user>admin</not_user>  <!-- Exception for admin user -->
```

#### **Increase Sensitivity**

**Problem:** Missing sophisticated attacks
**Solution:** Lower thresholds
```xml
<rule id="100071" level="8" frequency="3" timeframe="300">
  <!-- Changed from 5 to 3 failed attempts -->
```

### Adding Custom Rules

#### **Rule for Specific Applications**

```xml
<!-- Monitor temperature alert dashboard access -->
<rule id="100100" level="6">
  <if_sid>30301</if_sid>
  <url>/alert-dashboard.html</url>
  <time>00:00-06:00</time>
  <description>Dashboard Alert: Emergency dashboard accessed during off-hours</description>
  <group>dashboard_emergency</group>
</rule>
```

#### **Rule for Data Export**

```xml
<!-- Detect bulk data export -->
<rule id="100101" level="10">
  <if_sid>30301</if_sid>
  <url>/export|/download</url>
  <regex>GET.*export.*data</regex>
  <description>Dashboard Alert: Bulk data export detected</description>
  <group>data_exfiltration</group>
</rule>
```

### White-listing Legitimate Traffic

#### **Exclude Known Good IPs**

```xml
<!-- Don't alert on admin access from office -->
<rule id="100999" level="0">
  <if_sid>100070,100072,100073</if_said>
  <srcip>192.168.1.0/24</srcip>  <!-- Office network -->
  <description>Whitelist: Office network traffic</description>
</rule>
```

#### **Exclude Monitoring Tools**

```xml
<!-- Don't alert on monitoring system -->
<rule id="100998" level="0">
  <if_sid>100070</if_sid>
  <user_agent>Nagios|Zabbix|PRTG</user_agent>
  <description>Whitelist: Monitoring system checks</description>
</rule>
```

---

## 🔧 Troubleshooting Common Issues

### High Alert Volume

**Problem:** Too many alerts, alert fatigue
**Solutions:**
1. **Tune thresholds** - Increase frequency requirements
2. **Add exceptions** - Whitelist known good sources
3. **Combine rules** - Use composite rules for related events
4. **Time-based rules** - Different thresholds for business vs off hours

### Missing Attacks

**Problem:** Known attacks not triggering alerts
**Solutions:**
1. **Check log format** - Ensure Wazuh can parse Apache logs
2. **Verify rule syntax** - Test rules with wazuh-logtest
3. **Lower thresholds** - More sensitive detection
4. **Add new signatures** - Update rules for new attack patterns

### Performance Issues

**Problem:** Wazuh agent consuming too many resources
**Solutions:**
1. **Optimize rules** - Remove inefficient regex patterns
2. **Add filters** - Ignore non-security events
3. **Batch processing** - Adjust log processing frequency
4. **Resource limits** - Set memory and CPU limits

### False Positives

**Problem:** Legitimate activity triggering alerts
**Solutions:**
1. **User training** - Educate users about expected behavior
2. **Rule refinement** - Add more specific conditions
3. **Exception lists** - Whitelist known patterns
4. **Baseline establishment** - Learn normal behavior patterns

---

## 📋 Maintenance Tasks

### Daily Tasks

```bash
# Check alert volume
sudo tail -100 /var/ossec/logs/alerts/alerts.log | grep -c "Rule:"

# Review high-severity alerts
sudo grep -E "Level.*1[0-5]" /var/ossec/logs/alerts/alerts.log | tail -10

# Check system health
sudo systemctl status apache2 wazuh-agent

# Verify dashboard accessibility
curl -I http://localhost/index.html
```

### Weekly Tasks

```bash
# Analyze top attacking IPs
sudo grep "$(date -d '7 days ago' '+%Y %b')" /var/ossec/logs/alerts/alerts.log | \
    grep -oE "srcip.*[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+" | sort | uniq -c | sort -nr | head -10

# Review rule effectiveness
sudo grep -E "Rule: 100[0-9]{3}" /var/ossec/logs/alerts/alerts.log | \
    awk '{print $NF}' | sort | uniq -c | sort -nr

# Clean old logs
find /var/log/apache2/ -name "*.log.*" -mtime +30 -delete
find /var/ossec/logs/alerts/ -name "*.log.*" -mtime +30 -delete
```

### Monthly Tasks

```bash
# Performance review
sudo du -sh /var/ossec/
sudo du -sh /var/log/apache2/

# Rule tuning analysis
# Generate report of most frequent alerts
# Identify potential false positives
# Review and update rule thresholds

# Security assessment
# Review new attack patterns
# Update rule signatures
# Test incident response procedures
```

---

## 📞 Incident Response Contacts

### Escalation Matrix

| Severity | Contact | Response Time | Actions |
|----------|---------|---------------|---------|
| Level 13-15 | Security Team + CISO | 5 minutes | All hands response |
| Level 10-12 | Security Team | 15 minutes | Priority investigation |
| Level 6-9 | SOC Analyst | 1 hour | Standard response |
| Level 2-5 | Daily review | 24 hours | Log and trend |

### Communication Templates

#### **Critical Alert (Level 13-15)**
```
SUBJECT: CRITICAL - Dashboard Security Incident

SEVERITY: Critical
SYSTEM: Pharmaceutical Dashboard Server
TIME: {timestamp}
RULE: {rule_id} - {rule_description}
SOURCE: {source_ip}
DETAILS: {alert_details}

IMMEDIATE ACTIONS TAKEN:
- [ ] Source IP blocked
- [ ] System isolated
- [ ] Data integrity verified
- [ ] Stakeholders notified

NEXT STEPS:
- Full incident investigation
- Forensic analysis
- Impact assessment
- Recovery planning

LEAD INVESTIGATOR: {name}
INCIDENT ID: {ticket_number}
```

---

## 🎯 Success Metrics

### Security Effectiveness

- **Detection Rate**: 99%+ of known attack patterns
- **False Positive Rate**: <5% of total alerts
- **Mean Detection Time**: <10 seconds
- **Mean Response Time**: <15 minutes for critical alerts

### Operational Efficiency

- **System Uptime**: >99.5%
- **Dashboard Availability**: >99.9%
- **Alert Processing Time**: <5 seconds
- **Resource Utilization**: <20% CPU, <1GB RAM

### Compliance Metrics

- **Log Retention**: 90+ days
- **Alert Documentation**: 100% of critical alerts
- **Response SLA**: 95%+ within target times
- **Audit Trail**: Complete and tamper-evident

---

**Monitoring Status:** ✅ **ACTIVE AND EFFECTIVE**

*Last Updated: 2026-03-25*
*Next Review: Monthly*
*Document Owner: Security Team*