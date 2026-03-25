# System 4 - Visual Architecture & Workflow Guide

## 🏗️ Complete System Architecture

```
┌────────────────────────────────────────────────────────────────────────┐
│                     WAREHOUSE NETWORK ENVIRONMENT                      │
├────────────────────────────────────────────────────────────────────────┤
│                                                                        │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌───────────┐ │
│  │ IoT Sensor   │  │ IoT Sensor   │  │   Scanner    │  │ Workstation│
│  │ 10.0.0.7     │  │ 10.0.0.8     │  │ 10.0.0.5     │  │ 10.0.0.6   │
│  │ AA:BB:CC:03  │  │ AA:BB:CC:04  │  │ AA:BB:CC:01  │  │ AA:BB:CC:02│
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘  └─────┬──────┘
│         │                  │                  │                │        │
│         └──────────────────┼──────────────────┼────────────────┘        │
│                            │                  │                         │
│                     ┌──────▼──────────────────▼───────┐                │
│                     │     Network Infrastructure      │                │
│                     │  ┌────────────────────────────┐ │                │
│                     │  │     DHCP Server            │ │                │
│                     │  │  - Assigns IP addresses    │ │                │
│                     │  │  - Tracks MAC addresses    │ │                │
│                     │  │  - Logs: /var/log/dhcp.log│ │                │
│                     │  └────────────────────────────┘ │                │
│                     │  ┌────────────────────────────┐ │                │
│                     │  │     DNS Server             │ │                │
│                     │  │  - Resolves domain names   │ │                │
│                     │  │  - Logs all queries        │ │                │
│                     │  │  - Logs: /var/log/dns.log │ │                │
│                     │  └────────────────────────────┘ │                │
│                     └──────┬─────────────────────────┘                 │
└────────────────────────────┼───────────────────────────────────────────┘
                             │
                             │ (Log Files)
                             │
                    ┌────────▼─────────┐
                    │  Wazuh Agent     │
                    │  ┌─────────────┐ │
                    │  │ Log Reader  │ │ ← Monitors log files
                    │  ├─────────────┤ │
                    │  │ Parser      │ │ ← Parses log format
                    │  ├─────────────┤ │
                    │  │ Forwarder   │ │ ← Sends to manager
                    │  └─────────────┘ │
                    └────────┬─────────┘
                             │
                             │ (Encrypted channel)
                             │
                    ┌────────▼─────────┐
                    │  Wazuh Manager   │
                    │  ┌─────────────┐ │
                    │  │ Log Store   │ │ ← Stores all logs
                    │  ├─────────────┤ │
                    │  │ Analyzer    │ │ ← Pattern matching
                    │  ├─────────────┤ │
                    │  │ Detection   │ │ ← Runs detection rules
                    │  ├─────────────┤ │
                    │  │ Alerting    │ │ ← Generates alerts
                    │  └─────────────┘ │
                    └────────┬─────────┘
                             │
                             │ (Web API)
                             │
                    ┌────────▼─────────┐
                    │ Wazuh Dashboard  │
                    │  ┌─────────────┐ │
                    │  │ Event View  │ │ ← Security events
                    │  ├─────────────┤ │
                    │  │ Filters     │ │ ← Search/filter
                    │  ├─────────────┤ │
                    │  │ Alerts      │ │ ← Active threats
                    │  ├─────────────┤ │
                    │  │ Analytics   │ │ ← Patterns/trends
                    │  └─────────────┘ │
                    └──────────────────┘
                             │
                             │ (Human Interface)
                             │
                    ┌────────▼─────────┐
                    │    SOC Analyst   │
                    │  - Monitors      │
                    │  - Investigates  │
                    │  - Responds      │
                    └──────────────────┘
```

---

## 🔍 Detection Flow Diagrams

### DHCP Rogue Device Detection

```
                    ┌─────────────────────┐
                    │  Device joins       │
                    │  network via DHCP   │
                    └──────────┬──────────┘
                               │
                               ▼
                ┌──────────────────────────────┐
                │ DHCP Server logs assignment  │
                │ IP: 10.0.0.100               │
                │ MAC: 66:77:88:99:AA:BB       │
                └──────────────┬───────────────┘
                               │
                               ▼
                ┌──────────────────────────────┐
                │ Log written to dhcp.log      │
                │ "DHCP: Assigned IP to MAC..."│
                └──────────────┬───────────────┘
                               │
                               ▼
                ┌──────────────────────────────┐
                │ Wazuh Agent reads log        │
                │ Forwards to Manager          │
                └──────────────┬───────────────┘
                               │
                               ▼
                ┌──────────────────────────────┐
                │ Wazuh Analyzer checks MAC    │
                │ against authorized list      │
                └──────────────┬───────────────┘
                               │
                    ┌──────────┴──────────┐
                    │                     │
                    ▼                     ▼
        ┌─────────────────────┐  ┌────────────────────┐
        │ MAC in allowed list │  │ MAC NOT in list    │
        │ ✅ NORMAL          │  │ 🚨 ROGUE DEVICE!   │
        └─────────────────────┘  └─────────┬──────────┘
                                            │
                                            ▼
                              ┌──────────────────────────┐
                              │ Generate HIGH alert      │
                              │ Level: 10/15             │
                              │ Type: Network Intrusion  │
                              └─────────┬────────────────┘
                                        │
                                        ▼
                              ┌──────────────────────────┐
                              │ Alert in Dashboard       │
                              │ Notify SOC team          │
                              └─────────┬────────────────┘
                                        │
                                        ▼
                              ┌──────────────────────────┐
                              │ SOC Analyst investigates │
                              │ - Physical location?     │
                              │ - Authorized device?     │
                              │ - Potential attacker?    │
                              └─────────┬────────────────┘
                                        │
                         ┌──────────────┴─────────────┐
                         │                            │
                         ▼                            ▼
            ┌──────────────────────┐      ┌──────────────────────┐
            │ Legitimate device    │      │ Confirmed threat     │
            │ → Add to whitelist   │      │ → Quarantine device  │
            │ → Update CMDB        │      │ → Block at switch    │
            │ → Close ticket       │      │ → Investigate        │
            └──────────────────────┘      └──────────────────────┘
```

### DNS Tunneling Detection

```
                    ┌─────────────────────┐
                    │ Client makes DNS    │
                    │ query for domain    │
                    └──────────┬──────────┘
                               │
                               ▼
                ┌──────────────────────────────┐
                │ DNS Server resolves query    │
                │ Logs: client, domain, time   │
                └──────────────┬───────────────┘
                               │
                               ▼
                ┌──────────────────────────────┐
                │ Log written to dns.log       │
                │ "client 10.0.0.5 queried..." │
                └──────────────┬───────────────┘
                               │
                               ▼
                ┌──────────────────────────────┐
                │ Wazuh Agent reads log        │
                │ Forwards to Manager          │
                └──────────────┬───────────────┘
                               │
                               ▼
                ┌──────────────────────────────┐
                │ Wazuh Analyzer examines:     │
                │ 1. Query frequency           │
                │ 2. Subdomain pattern         │
                │ 3. Domain reputation         │
                │ 4. Historical behavior       │
                └──────────────┬───────────────┘
                               │
                    ┌──────────┴──────────┐
                    │                     │
                    ▼                     ▼
        ┌─────────────────────┐  ┌────────────────────┐
        │ Normal pattern:     │  │ Suspicious pattern:│
        │ - Low frequency     │  │ - High frequency   │
        │ - Known domains     │  │ - Random subdomains│
        │ - Standard length   │  │ - Unknown domain   │
        │ ✅ LEGITIMATE       │  │ 🚨 TUNNELING!      │
        └─────────────────────┘  └─────────┬──────────┘
                                            │
                                            ▼
                              ┌──────────────────────────┐
                              │ Calculate confidence     │
                              │ Score based on:          │
                              │ • Frequency: 20 queries  │
                              │ • Pattern: Random hex    │
                              │ • Domain: exfil.com      │
                              │ • Time: 10 seconds       │
                              │ CONFIDENCE: 95%          │
                              └─────────┬────────────────┘
                                        │
                                        ▼
                              ┌──────────────────────────┐
                              │ Generate CRITICAL alert  │
                              │ Level: 12/15             │
                              │ Type: Data Exfiltration  │
                              └─────────┬────────────────┘
                                        │
                                        ▼
                              ┌──────────────────────────┐
                              │ Alert in Dashboard       │
                              │ IMMEDIATE notification   │
                              └─────────┬────────────────┘
                                        │
                                        ▼
                              ┌──────────────────────────┐
                              │ SOC Analyst responds     │
                              │ 1. Identify source IP    │
                              │ 2. Block domain at FW    │
                              │ 3. Quarantine device     │
                              │ 4. Check file access     │
                              │ 5. Forensic analysis     │
                              └─────────┬────────────────┘
                                        │
                                        ▼
                              ┌──────────────────────────┐
                              │ Incident Response        │
                              │ - Contain threat         │
                              │ - Assess damage          │
                              │ - Remove malware         │
                              │ - Reset credentials      │
                              │ - Document incident      │
                              └──────────────────────────┘
```

---

## 📊 Detection Logic Flowcharts

### DHCP Detection Algorithm

```
START
  │
  ├─→ Read DHCP log entry
  │
  ├─→ Parse: IP, MAC, hostname, timestamp
  │
  ├─→ Query authorized device database
  │
  ├─→ Is MAC in authorized list?
      │
      ├─ YES → Log as normal event
      │        └─→ Update last seen time
      │             └─→ END (No alert)
      │
      └─ NO  → Check exceptions
               │
               ├─→ Is MAC in whitelist? (temp approvals)
               │   │
               │   ├─ YES → Log as approved
               │   │        └─→ END (No alert)
               │   │
               │   └─ NO  → ROGUE DEVICE DETECTED!
               │            │
               │            ├─→ Generate alert
               │            │   - Severity: HIGH
               │            │   - Type: Network intrusion
               │            │   - Details: IP, MAC, time
               │            │
               │            ├─→ Enrich with context
               │            │   - Switch/port info
               │            │   - Physical location
               │            │   - Recent activity
               │            │
               │            ├─→ Send to dashboard
               │            │
               │            ├─→ Notify SOC team
               │            │
               │            └─→ Log to incident DB
               │                 └─→ END (Alert sent)
```

### DNS Tunneling Detection Algorithm

```
START
  │
  ├─→ Read DNS log entry
  │
  ├─→ Parse: client_ip, domain, timestamp
  │
  ├─→ Add to sliding window buffer (60 seconds)
  │
  ├─→ Analyze current query
      │
      ├─→ 1. Frequency Analysis
      │   │
      │   ├─→ Count queries from this client in last 60s
      │   │
      │   └─→ Frequency > 10 queries/min?
      │       ├─ NO  → Score: 0
      │       └─ YES → Score: +30
      │
      ├─→ 2. Subdomain Pattern Analysis
      │   │
      │   ├─→ Extract subdomain from query
      │   │
      │   ├─→ Check for randomness:
      │   │   - High entropy?
      │   │   - Hex/Base64 pattern?
      │   │   - Unusual length (>15 chars)?
      │   │   - Numeric ratios?
      │   │
      │   └─→ Pattern is random?
      │       ├─ NO  → Score: +0
      │       └─ YES → Score: +40
      │
      ├─→ 3. Domain Reputation Check
      │   │
      │   ├─→ Query domain reputation DB
      │   │
      │   ├─→ Domain is:
      │   │   ├─ Known good  → Score: -20
      │   │   ├─ Unknown     → Score: +15
      │   │   └─ Suspicious  → Score: +30
      │   │
      │   └─→ TLD analysis:
      │       ├─ Common (.com, .org) → Score: +0
      │       └─ Rare (.xyz, .tk)    → Score: +10
      │
      └─→ 4. Calculate Total Score
          │
          ├─→ Total = Frequency + Pattern + Reputation
          │
          ├─→ Score threshold check:
              │
              ├─ Score < 50  → Normal traffic
              │                └─→ END (No alert)
              │
              ├─ Score 50-70 → Medium confidence
              │                ├─→ Generate INFO alert
              │                └─→ END (Low priority)
              │
              └─ Score > 70  → High confidence
                               │
                               ├─→ DNS TUNNELING DETECTED!
                               │   │
                               │   ├─→ Generate CRITICAL alert
                               │   │   - Severity: CRITICAL
                               │   │   - Confidence: (Score-50)/50
                               │   │   - Type: Data exfiltration
                               │   │
                               │   ├─→ Include evidence:
                               │   │   - Query samples (last 10)
                               │   │   - Frequency graph
                               │   │   - Pattern analysis
                               │   │   - Timeline
                               │   │
                               │   ├─→ Correlate with:
                               │   │   - Recent file access
                               │   │   - User login events
                               │   │   - Other alerts from IP
                               │   │
                               │   ├─→ Send to dashboard
                               │   │
                               │   ├─→ URGENT notify SOC
                               │   │
                               │   └─→ Auto-response (optional):
                               │       - Block domain at DNS
                               │       - Quarantine client IP
                               │       └─→ END (Alert + Action)
```

---

## 🎬 Demo Workflow Visualization

```
┌──────────────────────────────────────────────────────────────┐
│                    DEMO FLOW TIMELINE                        │
├──────────────────────────────────────────────────────────────┤
│                                                              │
│  T=0:00  │ Introduction & System Overview                   │
│          │ "System 4 detects network-level threats..."      │
│          │                                                   │
│  T=0:30  │ ┌────────────────────────────────────┐           │
│          │ │ PHASE 1: NORMAL BASELINE           │           │
│          │ ├────────────────────────────────────┤           │
│          │ │ Run: ./simulate_normal.sh          │           │
│          │ │                                    │           │
│  T=1:00  │ │ Show: DHCP assignments             │           │
│          │ │ - warehouse-scanner-01: 10.0.0.5   │           │
│          │ │ - warehouse-iot-01: 10.0.0.7       │           │
│          │ │                                    │           │
│  T=1:30  │ │ Show: DNS queries                  │           │
│          │ │ - google.com                       │           │
│          │ │ - warehouse.company.com            │           │
│          │ │                                    │           │
│  T=2:00  │ │ Navigate to Wazuh Dashboard        │           │
│          │ │ Filter: "dhcp OR dns"              │           │
│          │ │ Result: Normal events logged ✅    │           │
│          │ └────────────────────────────────────┘           │
│          │                                                   │
│  T=2:30  │ ┌────────────────────────────────────┐           │
│          │ │ PHASE 2: DHCP ROGUE DEVICE         │           │
│          │ ├────────────────────────────────────┤           │
│          │ │ Explain attack scenario            │           │
│          │ │ "Unauthorized device joining..."   │           │
│          │ │                                    │           │
│  T=3:00  │ │ Run: ./dhcp_attack.sh              │           │
│          │ │                                    │           │
│  T=3:30  │ │ Show logs:                         │           │
│          │ │ "DHCP ALERT: Unknown MAC           │           │
│          │ │  66:77:88:99 joined network"       │           │
│          │ │                                    │           │
│  T=4:00  │ │ Switch to Wazuh Dashboard          │           │
│          │ │ Filter: "dhcp AND ALERT"           │           │
│          │ │                                    │           │
│  T=4:30  │ │ Explain detection logic            │           │
│          │ │ "New MAC not in authorized list"   │           │
│          │ │                                    │           │
│  T=5:00  │ │ Explain response process           │           │
│          │ │ "SOC team investigates..."         │           │
│          │ └────────────────────────────────────┘           │
│          │                                                   │
│  T=5:30  │ ┌────────────────────────────────────┐           │
│          │ │ PHASE 3: DNS TUNNELING             │           │
│          │ ├────────────────────────────────────┤           │
│          │ │ Explain attack scenario            │           │
│          │ │ "Data exfiltration via DNS..."     │           │
│          │ │                                    │           │
│  T=6:00  │ │ Run: ./dns_attack.sh               │           │
│          │ │                                    │           │
│  T=6:30  │ │ Show initial exfil attempts        │           │
│          │ │ - a8f7g6h5.exfil.com               │           │
│          │ │ - x9k2l3m4.exfil.com               │           │
│          │ │                                    │           │
│  T=7:00  │ │ Show high-volume tunneling         │           │
│          │ │ [20 rapid queries with random      │           │
│          │ │  subdomains to exfil.com]          │           │
│          │ │                                    │           │
│  T=7:30  │ │ Switch to Wazuh Dashboard          │           │
│          │ │ Filter: "dns AND exfil"            │           │
│          │ │                                    │           │
│  T=8:00  │ │ Point out pattern:                 │           │
│          │ │ ✓ High frequency                   │           │
│          │ │ ✓ Random subdomains                │           │
│          │ │ ✓ Same suspicious domain           │           │
│          │ │                                    │           │
│  T=8:30  │ │ Explain detection indicators       │           │
│          │ │ "This matches DNS tunneling..."    │           │
│          │ └────────────────────────────────────┘           │
│          │                                                   │
│  T=9:00  │ ┌────────────────────────────────────┐           │
│          │ │ CONCLUSION                         │           │
│          │ ├────────────────────────────────────┤           │
│          │ │ Summarize:                         │           │
│          │ │ ✓ Network intrusion detected       │           │
│          │ │ ✓ Data exfiltration detected       │           │
│          │ │ ✓ SIEM integration working         │           │
│          │ │ ✓ Real-time monitoring active      │           │
│          │ │                                    │           │
│  T=9:30  │ │ Relate to project requirements     │           │
│          │ │ "Meets Phase 1 & 2 objectives..."  │           │
│          │ │                                    │           │
│  T=10:00 │ │ Open for questions                 │           │
│          │ └────────────────────────────────────┘           │
└──────────────────────────────────────────────────────────────┘
```

---

## 🗺️ File Organization Map

```
system4-network/
│
├── 📘 README.md ◄──────────────────── START HERE
│   (Quick start, overview, links to everything)
│
├── 📋 QUICK_REFERENCE.md ◄──────────── PRINT THIS
│   (Cheat sheet for commands and filters)
│
├── 📊 IMPLEMENTATION_SUMMARY.md ◄───── POST-IMPLEMENTATION
│   (Final checklist, next steps, success criteria)
│
├── scripts/ ────────────────────────── EXECUTABLE SCRIPTS
│   │
│   ├── 🔧 make_executable.sh ◄──────── RUN FIRST
│   │   (Makes all scripts executable)
│   │
│   ├── ⚙️  setup.sh ◄─────────────────  RUN SECOND
│   │   (Creates logs, configures Wazuh)
│   │
│   ├── ✅ verify_system.sh ◄──────────  RUN TO TEST
│   │   (Checks if everything is working)
│   │
│   ├── 🎬 demo_flow.sh ◄──────────────  FOR PRESENTATION
│   │   (Complete guided demo)
│   │
│   ├── 📡 dhcp_normal.sh
│   ├── 🚨 dhcp_attack.sh
│   ├── 🌐 dns_normal.sh
│   ├── 🚨 dns_attack.sh
│   │   (Individual simulations)
│   │
│   ├── ▶️  simulate_normal.sh
│   └── ▶️  simulate_attacks.sh
│       (Combined simulations)
│
├── config/ ─────────────────────────── CONFIGURATION
│   └── wazuh_config.xml
│       (Wazuh configuration template)
│
└── docs/ ───────────────────────────── DOCUMENTATION
    │
    ├── 📖 README.md
    │   (Detailed system documentation)
    │
    ├── 📘 IMPLEMENTATION_GUIDE.md ◄──── FOR SETUP
    │   (Step-by-step installation)
    │
    └── 📗 VIVA_PREPARATION.md ◄────────  FOR PRESENTATION
        (Q&A, explanations, pro tips)
```

---

*System 4 - Network Simulation*
*Visual Architecture Guide*
*Ready for Implementation & Presentation*
