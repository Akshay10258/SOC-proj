# 🚀 Quick Start Guide - System 1

## Installation & Testing (5 Minutes)

### Step 1: Install Dependencies
```bash
cd soc-project/system1-logistics-windows
pip install -r requirements.txt
```

### Step 2: Start the System
```bash
# Windows
start.bat

# Or manually
python app.py
```

### Step 3: Test Login
1. Open browser: **http://localhost:5000**
2. Login with: `admin` / `admin123`
3. You should see the logistics dashboard

### Step 4: Simulate Attack
Open a new terminal:
```bash
python simulate_attack.py
```

### Step 5: View Logs
```bash
# Windows
view_logs.bat

# Or manually
type logs\security_events.log
type logs\logistics_app.log
```

## Expected Output

### Successful Login
- Dashboard displays with shipment data
- Log shows Event ID 4624

### Failed Login (Brute Force)
- After 5 attempts: "Account locked" message
- Log shows multiple Event ID 4625
- Log shows "BRUTE FORCE DETECTED"

## What This System Provides

✅ **Web Login Portal** - Simulates real logistics system
✅ **Authentication Logs** - Windows Event Log format (4624/4625)
✅ **IIS Access Logs** - Web server access tracking
✅ **Brute Force Detection** - 5+ failed attempts in 5 minutes
✅ **Ready for Wazuh** - All logs in SIEM-friendly format

## Next: Wazuh Integration

See **WAZUH_SETUP.md** for complete Wazuh integration guide.

---

**Total Setup Time: < 5 minutes**
**Demo Ready: ✅ Yes**
**Wazuh Compatible: ✅ Yes**
