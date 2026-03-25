# System 4 - Viva/Presentation Preparation Guide

## 🎓 Perfect Explanation Script

**"We simulate network-level threats using DHCP and DNS logs. DHCP logs help detect rogue devices joining the warehouse network, while DNS logs help identify data exfiltration through tunneling techniques using abnormal query patterns."**

---

## 📋 Key Talking Points

### 1. System Overview (30 seconds)

**What to Say**:
> "System 4 focuses on network-level threat detection in our warehouse environment. We monitor two critical network components: DHCP for detecting unauthorized devices, and DNS for identifying data exfiltration attempts. Both log sources feed into our Wazuh SIEM for centralized monitoring and alerting."

**Why It Matters**:
- Network layer is first line of defense
- Detects threats before they reach endpoints
- Aligns with Phase 1 & 2 requirements

---

### 2. Threat 1: Rogue Device Detection (1-2 minutes)

#### The Problem

**What to Say**:
> "In a warehouse environment, unauthorized devices can pose significant security risks. An attacker might bring in their laptop, connect to the network, and gain access to sensitive systems like inventory databases or security cameras."

#### How We Detect It

**What to Say**:
> "We monitor DHCP logs for any new MAC addresses requesting IP assignments. Our system maintains a whitelist of authorized devices. When an unknown MAC address appears, we generate an alert for the SOC team to investigate."

#### Detection Logic

```
IF new_mac_address NOT IN authorized_devices_list THEN
    ALERT: "Rogue device detected"
    LOG: IP address, MAC address, timestamp
    NOTIFY: SOC team for immediate investigation
END IF
```

#### Demo Points

**Show**:
1. Normal DHCP: "Here's warehouse-scanner-01 getting its normal IP assignment"
2. Attack: "Now watch what happens when an unknown device tries to join"
3. Detection: "Wazuh immediately flags this as suspicious activity"

**Expected Questions & Answers**:

Q: *"How do you maintain the authorized device list?"*
A: "In production, this would be maintained in a database or configuration file. For this demo, we detect any MAC addresses that don't match our known warehouse devices (AA:BB:CC:DD pattern)."

Q: *"What if a legitimate new device is added?"*
A: "The SOC team would investigate, verify it's authorized, and add it to the whitelist. This is part of our change management process."

Q: *"Can't an attacker spoof a MAC address?"*
A: "Yes, that's possible. This is why we use defense-in-depth with multiple detection layers including our IoT anomaly detection system."

---

### 3. Threat 2: DNS Tunneling / Data Exfiltration (1-2 minutes)

#### The Problem

**What to Say**:
> "DNS tunneling is a sophisticated attack where adversaries encode sensitive data into DNS queries to bypass traditional security controls. Since DNS traffic is rarely blocked, attackers use it as a covert channel to exfiltrate data like customer records, inventory data, or credentials."

#### How We Detect It

**What to Say**:
> "We analyze DNS query patterns for suspicious behavior. Normal DNS queries are to well-known domains like google.com or our internal systems. DNS tunneling shows distinct patterns: high query frequency, random subdomain names, and all queries going to the same suspicious domain."

#### Detection Logic

```
IF (query_frequency > 10 per minute) AND
   (random_subdomain_pattern detected) AND
   (all_queries_to_same_domain) THEN
    ALERT: "Possible DNS tunneling detected"
    LOG: Source IP, domain pattern, query count, timestamps
    SEVERITY: High
    NOTIFY: SOC team immediately
END IF
```

#### Indicators of DNS Tunneling

**What to Say**:
> "We look for four key indicators:
> 1. **High frequency**: Many queries in a short time (we see 20+ in seconds)
> 2. **Random patterns**: Subdomains like 'a8f7g6h5' or 'x9k2l3m4'
> 3. **Same domain**: All queries to 'exfil.com' or similar suspicious domains
> 4. **Unusual length**: Long, encoded subdomain names"

#### Demo Points

**Show**:
1. Normal DNS: "Here's our warehouse systems querying legitimate services"
2. Attack Start: "Now an attacker begins exfiltrating data via DNS"
3. Pattern: "Notice the rapid-fire queries with random subdomains"
4. Detection: "Wazuh identifies this pattern as DNS tunneling"

**Expected Questions & Answers**:

Q: *"How is data encoded in DNS queries?"*
A: "Attackers encode data (often base64 or hex) into the subdomain portion. For example, 'a8f7g6h5.exfil.com' where 'a8f7g6h5' contains encoded data."

Q: *"Why not just block suspicious domains?"*
A: "Attackers can use dynamic domains or legitimate-looking names. Pattern analysis is more effective than simple blocklists."

Q: *"What's the impact if this goes undetected?"*
A: "Complete data breach. Attackers could exfiltrate customer data, inventory information, or credentials over days or weeks."

Q: *"How do you prevent false positives from legitimate high-volume DNS?"*
A: "We combine multiple indicators - frequency alone isn't enough. It's the combination of high frequency + random patterns + suspicious domains that triggers alerts. We can also whitelist known high-volume services."

---

### 4. SIEM Integration Architecture (1 minute)

#### System Flow

**What to Say**:
> "Our architecture follows a standard SOC model:
>
> 1. **Log Generation**: DHCP and DNS services write to dedicated log files
> 2. **Log Collection**: Wazuh agent monitors these files in real-time
> 3. **Analysis**: Logs are parsed, normalized, and analyzed
> 4. **Detection**: Pattern matching and rule engines identify threats
> 5. **Alerting**: Events are sent to Wazuh Dashboard for SOC review
> 6. **Response**: SOC team investigates and takes action"

#### Why Wazuh?

**What to Say**:
> "Wazuh provides several advantages:
> - Free and open-source (cost-effective for warehouse)
> - Real-time log analysis
> - Centralized dashboard for all systems
> - Integrates with our existing IoT monitoring
> - Supports custom detection rules
> - Industry-standard SIEM capabilities"

---

### 5. Alignment with Project Requirements

**What to Say**:
> "System 4 directly addresses requirements from our Phase 1 and 2 reports:
>
> **Phase 1 Requirements**:
> ✓ Network intrusion detection
> ✓ Data exfiltration prevention
> ✓ Real-time monitoring capabilities
>
> **Phase 2 Requirements**:
> ✓ SIEM integration (Wazuh)
> ✓ Centralized log management
> ✓ Automated threat detection
> ✓ SOC analyst dashboard
>
> **Implementation**:
> ✓ DHCP monitoring for rogue devices
> ✓ DNS analysis for data exfiltration
> ✓ Real-time alerting
> ✓ Comprehensive logging"

---

## 🎬 Demo Flow Script

### Introduction (30 seconds)

**Script**:
> "I'll now demonstrate System 4 - Network Simulation. This demo shows how we detect two critical threats: rogue devices via DHCP monitoring, and data exfiltration via DNS analysis."

### Step 1: Normal Baseline (1 minute)

**Script**:
> "First, let me show you normal network behavior in our warehouse."
>
> *[Run normal simulations]*
>
> "You can see authorized devices like warehouse-scanner-01 and warehouse-iot-sensor-01 getting their IP addresses through DHCP. The DNS queries are to legitimate services - google.com, weather APIs, and our internal warehouse systems. This establishes our baseline."
>
> *[Show in Wazuh Dashboard]*
>
> "All these events are being collected by Wazuh in real-time."

### Step 2: DHCP Rogue Device Attack (2 minutes)

**Script**:
> "Now I'll simulate an attack scenario. An unauthorized device - perhaps an attacker's laptop or a compromised IoT device - attempts to join our network."
>
> *[Run DHCP attack script]*
>
> "Notice the alerts: 'Unknown MAC 66:77:88:99:AA:BB joined network with IP 10.0.0.100 - UNAUTHORIZED'. This MAC address is not in our authorized device list."
>
> *[Switch to Wazuh Dashboard]*
>
> "In Wazuh, we can filter for 'dhcp OR ALERT' and immediately see these security events. The SOC team would now investigate:
> - Is this a new legitimate device that wasn't registered?
> - Is this an attacker's device?
> - Is this a compromised IoT sensor?
>
> Based on the investigation, they would either authorize the device or isolate it from the network."

### Step 3: DNS Tunneling Attack (2 minutes)

**Script**:
> "Next, a more sophisticated attack - DNS tunneling for data exfiltration. An attacker on the network, perhaps from that rogue device, is now trying to steal sensitive data."
>
> *[Run DNS attack script]*
>
> "Watch the query patterns:
> - First, a few test queries to confirm the channel works
> - Then rapid-fire queries start - 20 queries in just a few seconds
> - Each query has a random, encoded subdomain: a8f7g6h5, x9k2l3m4
> - All going to the same suspicious domain: exfil.com
>
> This is classic DNS tunneling behavior."
>
> *[Switch to Wazuh Dashboard]*
>
> "Filtering for 'dns OR exfil' in Wazuh, we immediately see this suspicious pattern. The system flags it because:
> 1. High query frequency - abnormal for a warehouse device
> 2. Random subdomain patterns - unusual length and characters
> 3. Suspicious domain - exfil.com is not a legitimate service
>
> This would trigger an immediate high-priority alert for the SOC team to investigate potential data breach."

### Conclusion (1 minute)

**Script**:
> "In summary, System 4 provides critical network-level threat detection:
>
> **Detection Capabilities**:
> ✓ Rogue device identification via DHCP monitoring
> ✓ Data exfiltration detection via DNS pattern analysis
> ✓ Real-time alerting through Wazuh SIEM
> ✓ Centralized visibility for SOC team
>
> **Project Integration**:
> ✓ Complements our IoT anomaly detection system
> ✓ Provides network-layer defense
> ✓ Meets Phase 1 & 2 requirements
> ✓ Production-ready architecture
>
> Are there any questions?"

---

## ❓ Difficult Questions & Expert Answers

### Q1: "This is just simulation. How would you implement this in a real warehouse?"

**Answer**:
> "Excellent question. In production, we'd integrate with actual network infrastructure:
>
> **For DHCP**:
> - Configure the DHCP server (likely Cisco, pfSense, or ISC DHCP) to log to syslog
> - Forward syslog to Wazuh via syslog protocol (UDP 514 or TCP 6514)
> - Maintain authorized device database in CMDB or network management system
> - Integrate with NAC (Network Access Control) for automatic quarantine
>
> **For DNS**:
> - Enable query logging on DNS server (BIND, dnsmasq, Windows DNS)
> - Configure log forwarding to Wazuh
> - Set up DNS sinkhole for known malicious domains
> - Implement DNS firewall rules
>
> **The simulation demonstrates the detection logic and SIEM integration, which would be identical in production - we'd just be reading from actual network devices instead of simulated log files.**"

### Q2: "What about encrypted DNS (DoH/DoT) bypassing your detection?"

**Answer**:
> "Great security awareness! DNS over HTTPS (DoH) and DNS over TLS (DoT) can indeed bypass traditional DNS monitoring. Our multi-layer approach addresses this:
>
> **Network Level**:
> - Block DoH/DoT at firewall except to approved resolvers
> - Monitor for connections to known DoH providers (Cloudflare 1.1.1.1, Google 8.8.8.8)
> - Use TLS inspection on egress traffic (with privacy considerations)
>
> **Endpoint Level**:
> - Force DNS settings via DHCP with policy enforcement
> - Disable DoH in browser configurations via Group Policy
> - Monitor process behavior for suspicious DNS resolver processes
>
> **Complementary Controls**:
> - Our IoT anomaly detection (other systems) would catch unusual network patterns
> - Data loss prevention (DLP) monitors file access
> - Network traffic analysis for encrypted tunnel detection
>
> **Defense in depth means even if DNS monitoring is bypassed, we have other detection layers.**"

### Q3: "How do you handle false positives?"

**Answer**:
> "False positive management is critical for SOC efficiency. Our approach:
>
> **Tuning**:
> - Adjust detection thresholds based on environment (e.g., warehouse might have different patterns than office)
> - Whitelist known legitimate high-volume DNS services
> - Maintain accurate authorized device database
>
> **Context**:
> - Correlate with other indicators (time of day, user behavior, geolocation)
> - Check if device owner is on-site
> - Cross-reference with change management tickets
>
> **Process**:
> 1. First occurrence → Full investigation
> 2. Confirmed false positive → Document and create exception rule
> 3. Confirmed threat → Incident response playbook
>
> **Metrics**:
> - Track false positive rate (target: <5%)
> - Measure time to triage
> - Continuously refine rules based on feedback
>
> **In this demo, we intentionally use obvious indicators (ALERT keyword, exfil.com domain) to demonstrate detection capability.**"

### Q4: "What's the incident response process when these alerts fire?"

**Answer**:
> "We follow a structured incident response playbook:
>
> **DHCP Rogue Device Alert**:
> 1. **Identify**: Note MAC, IP, connection time, switch port (from DHCP log)
> 2. **Verify**: Check CMDB - is this an authorized device pending registration?
> 3. **Locate**: Use IP to identify network switch/port
> 4. **Assess**: Physical security - camera footage, access logs
> 5. **Contain**: If unauthorized - VLAN quarantine or port shutdown
> 6. **Investigate**: Analyze traffic captures, what did device access?
> 7. **Remediate**: Remove device, reset credentials if needed, patch vulnerabilities
> 8. **Document**: Incident report, lessons learned
>
> **DNS Tunneling Alert**:
> 1. **Identify**: Source IP, domain, data volume, duration
> 2. **Verify**: Confirm it's not legitimate CDN/cloud service with subdomain pattern
> 3. **Isolate**: Block domain at DNS/firewall, quarantine infected system
> 4. **Analyze**: What data was accessed? File access logs, database queries
> 5. **Contain**: Terminate malicious process, disconnect from network
> 6. **Investigate**: Forensic analysis - how did attacker gain access?
> 7. **Remediate**: Remove malware, reset credentials, patch entry point
> 8. **Report**: Notify management, legal (if regulated data), update defenses
>
> **Response times**:
> - Initial triage: <15 minutes
> - Containment: <1 hour
> - Full investigation: 24-48 hours
> - Post-incident review: Within 1 week"

### Q5: "How does this integrate with your IoT system from other components?"

**Answer**:
> "Excellent question about our holistic SOC architecture. System 4 (Network) and our IoT systems work together:
>
> **Correlation Scenarios**:
>
> 1. **Rogue Device + IoT Anomaly**:
>    - Network detects unknown MAC joining
>    - IoT system detects unusual sensor behavior from same IP
>    - Combined = High confidence compromise
>
> 2. **Data Exfiltration Chain**:
>    - IoT system detects unauthorized file access
>    - Network system sees DNS tunneling from same device
>    - Combined = Active data breach in progress
>
> **Technical Integration**:
> - Both systems feed logs to Wazuh SIEM
> - Wazuh correlation rules link events by IP address, timestamp, device ID
> - Single pane of glass dashboard for SOC team
> - Automated playbooks trigger when multiple systems alert on same device
>
> **Example Playbook**:
> ```
> IF (DHCP rogue device on IP X) AND
>    (IoT detects anomaly from IP X) AND
>    (DNS exfiltration from IP X)
> THEN
>    Severity = Critical
>    Action = Immediate network isolation
>    Notify = SOC manager + Security team
> ```
>
> **This defense-in-depth approach means attackers must bypass multiple detection layers to succeed.**"

---

## 📊 Visual Aids for Presentation

### Network Architecture Diagram

```
┌─────────────────────────────────────────────────────────┐
│                 Warehouse Network                       │
├─────────────────────────────────────────────────────────┤
│                                                         │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐ │
│  │ IoT Sensors  │  │   Scanners   │  │  Computers   │ │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘ │
│         │                  │                  │         │
│         └──────────────────┼──────────────────┘         │
│                            │                            │
│                    ┌───────▼────────┐                   │
│                    │ Network Switch │                   │
│                    │  + DHCP Server │                   │
│                    │  + DNS Server  │                   │
│                    └───────┬────────┘                   │
└────────────────────────────┼──────────────────────────-─┘
                             │
                      ┌──────▼────────┐
                      │  Wazuh Agent  │
                      │ (Log Collector)│
                      └──────┬────────┘
                             │
                      ┌──────▼────────┐
                      │ Wazuh Manager │
                      │     (SIEM)    │
                      └──────┬────────┘
                             │
                      ┌──────▼────────┐
                      │   Dashboard   │
                      │  (SOC View)   │
                      └───────────────┘
```

### Detection Flow

```
Log Event → Pattern Match → Alert Generation → SOC Response

DHCP Log:
┌─────────────────────────────────────────────────────┐
│ Unknown MAC 66:77:88:99 joins network              │
└────────────┬────────────────────────────────────────┘
             │
             ▼
      ┌──────────────┐          ┌────────────────┐
      │Check Allowed │   NO     │ Generate ALERT │
      │ Device List  ├─────────►│  High Priority │
      └──────────────┘          └────────┬───────┘
                                         │
                                         ▼
                                  ┌──────────────┐
                                  │   SOC Team   │
                                  │ Investigates │
                                  └──────────────┘

DNS Log:
┌─────────────────────────────────────────────────────┐
│ 20 queries to random.exfil.com in 10 seconds       │
└────────────┬────────────────────────────────────────┘
             │
             ▼
   ┌─────────────────────┐      ┌─────────────────┐
   │ Pattern Analysis:   │ YES  │  Generate ALERT │
   │ • High frequency?   ├─────►│Critical Priority│
   │ • Random subdomains?│      └────────┬────────┘
   │ • Suspicious domain?│               │
   └─────────────────────┘               ▼
                                  ┌──────────────┐
                                  │   SOC Team   │
                                  │ Investigates │
                                  └──────────────┘
```

---

## ✅ Pre-Viva Checklist

### Technical Preparation
- [ ] Run demo at least 3 times successfully
- [ ] Verify Wazuh Dashboard is accessible
- [ ] Clear old logs for clean demo
- [ ] Test all scripts work without errors
- [ ] Prepare backup plan if live demo fails (screenshots/video)

### Knowledge Preparation
- [ ] Memorize system overview explanation
- [ ] Understand detection algorithms thoroughly
- [ ] Be ready to explain real-world implementation
- [ ] Know how to handle difficult questions
- [ ] Understand integration with other systems

### Presentation Preparation
- [ ] Practice demo timing (aim for <10 minutes)
- [ ] Prepare slides/visuals
- [ ] Have architecture diagram ready
- [ ] Know project report page numbers for reference
- [ ] Be ready to navigate to any section quickly

---

## 💡 Pro Tips for Viva

1. **Start Strong**: Open with the perfect explanation script - sets professional tone

2. **Show Confidence**: "This system detects..." not "This system tries to detect..."

3. **Use Specific Examples**: Reference actual warehouse scenarios, not generic "networks"

4. **Connect to Reality**: Always relate demo back to real-world warehouse security

5. **Know Limitations**: If asked about weaknesses, acknowledge them and explain mitigations

6. **Defense in Depth**: Always emphasize this is ONE layer of multiple security controls

7. **Metrics Matter**: Be ready with numbers (query frequency, detection thresholds, response times)

8. **Business Value**: Mention cost, efficiency, and risk reduction - not just technical features

---

## 🎯 Scoring Maximum Marks

What evaluators look for:

✅ **Clear Understanding**: Can explain not just what but WHY
✅ **Real-world Thinking**: Relates demo to actual production scenarios
✅ **Problem-Solving**: Shows how to handle edge cases and challenges
✅ **Integration Knowledge**: Understands how components work together
✅ **Security Mindset**: Thinks like both attacker and defender
✅ **Professionalism**: Confident, prepared, handles questions well

---

*Viva Preparation Guide - System 4: Network Simulation*
*"We simulate network-level threats using DHCP and DNS logs..."*
*Good luck! 🍀*
