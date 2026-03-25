"""
SOC Project - System 1: Logistics Management System
Windows-based login portal with authentication logging
"""

from flask import Flask, render_template, request, redirect, url_for, session, flash
import logging
from datetime import datetime
import hashlib
import os
import json

app = Flask(__name__)
app.secret_key = 'soc_logistics_secret_key_2026'

# Configure logging
LOG_DIR = 'logs'
os.makedirs(LOG_DIR, exist_ok=True)

# Application log
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler(f'{LOG_DIR}/logistics_app.log'),
        logging.StreamHandler()
    ]
)
logger = logging.getLogger(__name__)

# Security log for authentication events (simulates Windows Event Log)
security_logger = logging.getLogger('security')
security_handler = logging.FileHandler(f'{LOG_DIR}/security_events.log')
security_handler.setFormatter(logging.Formatter('%(asctime)s - Event ID: %(message)s'))
security_logger.addHandler(security_handler)
security_logger.setLevel(logging.INFO)

# Authentication log (simulates IIS logs)
auth_logger = logging.getLogger('authentication')
auth_handler = logging.FileHandler(f'{LOG_DIR}/iis_access.log')
auth_handler.setFormatter(logging.Formatter('%(asctime)s %(message)s'))
auth_logger.addHandler(auth_handler)
auth_logger.setLevel(logging.INFO)

# Simulated user database
USERS = {
    'admin': hashlib.sha256('admin123'.encode()).hexdigest(),
    'logistics_manager': hashlib.sha256('manager456'.encode()).hexdigest(),
    'warehouse_staff': hashlib.sha256('staff789'.encode()).hexdigest(),
}

# Failed login tracking
failed_attempts = {}

def log_windows_event(event_id, username, ip_address, success):
    """
    Simulate Windows Security Event Logs
    Event ID 4624: Successful login
    Event ID 4625: Failed login
    """
    event_data = {
        'EventID': event_id,
        'Username': username,
        'IPAddress': ip_address,
        'Timestamp': datetime.now().isoformat(),
        'Success': success
    }
    security_logger.info(f"{event_id} - {json.dumps(event_data)}")
    logger.info(f"Windows Event: {event_id} - User: {username} - Success: {success}")

def log_iis_access(ip, method, path, status, username=None):
    """Simulate IIS access logs"""
    log_entry = f"{ip} - {username or '-'} [{datetime.now().strftime('%d/%b/%Y:%H:%M:%S')}] \"{method} {path} HTTP/1.1\" {status}"
    auth_logger.info(log_entry)

@app.route('/')
def index():
    if 'username' in session:
        return redirect(url_for('dashboard'))
    return redirect(url_for('login'))

@app.route('/login', methods=['GET', 'POST'])
def login():
    ip_address = request.remote_addr

    if request.method == 'POST':
        username = request.form.get('username', '').strip()
        password = request.form.get('password', '')

        log_iis_access(ip_address, 'POST', '/login', 200, username)

        # Check credentials
        password_hash = hashlib.sha256(password.encode()).hexdigest()

        if username in USERS and USERS[username] == password_hash:
            # Successful login
            session['username'] = username
            log_windows_event(4624, username, ip_address, True)
            logger.info(f"Successful login: {username} from {ip_address}")

            # Reset failed attempts
            if username in failed_attempts:
                del failed_attempts[username]

            flash('Login successful!', 'success')
            return redirect(url_for('dashboard'))
        else:
            # Failed login
            log_windows_event(4625, username, ip_address, False)
            logger.warning(f"Failed login attempt: {username} from {ip_address}")

            # Track failed attempts
            if username not in failed_attempts:
                failed_attempts[username] = []
            failed_attempts[username].append({
                'timestamp': datetime.now(),
                'ip': ip_address
            })

            # Check for brute force (5+ attempts in last 5 minutes)
            recent_attempts = [a for a in failed_attempts[username]
                             if (datetime.now() - a['timestamp']).seconds < 300]

            if len(recent_attempts) >= 5:
                logger.critical(f"BRUTE FORCE DETECTED: {username} from {ip_address} - {len(recent_attempts)} attempts")
                flash('Account locked due to multiple failed attempts. Contact administrator.', 'danger')
            else:
                flash('Invalid username or password', 'danger')

            return redirect(url_for('login'))

    log_iis_access(ip_address, 'GET', '/login', 200)
    return render_template('login.html')

@app.route('/dashboard')
def dashboard():
    if 'username' not in session:
        return redirect(url_for('login'))

    username = session['username']
    ip_address = request.remote_addr
    log_iis_access(ip_address, 'GET', '/dashboard', 200, username)

    # Simulated logistics data
    logistics_data = {
        'active_shipments': 47,
        'pending_deliveries': 23,
        'warehouse_capacity': '68%',
        'vehicles_active': 15,
        'recent_shipments': [
            {'id': 'SHP-1001', 'destination': 'Mumbai', 'status': 'In Transit'},
            {'id': 'SHP-1002', 'destination': 'Delhi', 'status': 'Delivered'},
            {'id': 'SHP-1003', 'destination': 'Bangalore', 'status': 'Processing'},
            {'id': 'SHP-1004', 'destination': 'Chennai', 'status': 'In Transit'},
            {'id': 'SHP-1005', 'destination': 'Kolkata', 'status': 'Pending'},
        ]
    }

    return render_template('dashboard.html', username=username, data=logistics_data)

@app.route('/logout')
def logout():
    username = session.get('username', 'unknown')
    ip_address = request.remote_addr

    logger.info(f"User logout: {username} from {ip_address}")
    log_iis_access(ip_address, 'GET', '/logout', 200, username)

    session.pop('username', None)
    flash('You have been logged out', 'info')
    return redirect(url_for('login'))

if __name__ == '__main__':
    logger.info("Starting Logistics Management System...")
    logger.info("Valid users: admin, logistics_manager, warehouse_staff")
    print("\n" + "="*60)
    print("SOC PROJECT - LOGISTICS MANAGEMENT SYSTEM")
    print("="*60)
    print("\nTest Credentials:")
    print("  Username: admin          Password: admin123")
    print("  Username: logistics_manager   Password: manager456")
    print("  Username: warehouse_staff     Password: staff789")
    print("\nAccess the system at: http://localhost:5000")
    print("Logs are being written to: ./logs/")
    print("="*60 + "\n")

    app.run(host='0.0.0.0', port=5000, debug=True)
