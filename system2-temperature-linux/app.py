#!/usr/bin/env python3
"""
Temperature Monitoring System - Web Dashboard
Pharmaceutical Supply Chain SOC Project
System 2: Linux Temperature Monitoring
"""

from flask import Flask, render_template, jsonify
import json
import os
import time
from datetime import datetime

app = Flask(__name__)

# Temperature data file (shared with monitoring service)
DATA_FILE = '/tmp/temperature_data.json'
ALERT_THRESHOLD_MIN = 2.0  # Minimum safe temperature (°C)
ALERT_THRESHOLD_MAX = 8.0  # Maximum safe temperature (°C)

def get_temperature_data():
    """Read current temperature data from monitoring service"""
    try:
        if os.path.exists(DATA_FILE):
            with open(DATA_FILE, 'r') as f:
                data = json.load(f)
                return data
        else:
            return {
                'temperature': 0.0,
                'status': 'NO_DATA',
                'timestamp': datetime.now().strftime('%Y-%m-%d %H:%M:%S'),
                'sensor_id': 'TEMP-SENSOR-001',
                'location': 'Warehouse Cold Storage'
            }
    except Exception as e:
        return {
            'temperature': 0.0,
            'status': 'ERROR',
            'timestamp': datetime.now().strftime('%Y-%m-%d %H:%M:%S'),
            'error': str(e)
        }

def get_status_info(temp):
    """Determine temperature status"""
    if temp < ALERT_THRESHOLD_MIN:
        return 'CRITICAL_LOW', 'danger'
    elif temp > ALERT_THRESHOLD_MAX:
        return 'CRITICAL_HIGH', 'danger'
    else:
        return 'SAFE', 'success'

@app.route('/')
def index():
    """Main dashboard page"""
    data = get_temperature_data()
    temp = data.get('temperature', 0.0)
    status, status_class = get_status_info(temp)

    return render_template('dashboard.html',
                         temperature=temp,
                         status=status,
                         status_class=status_class,
                         timestamp=data.get('timestamp', 'Unknown'),
                         sensor_id=data.get('sensor_id', 'Unknown'),
                         location=data.get('location', 'Unknown'))

@app.route('/api/temperature')
def api_temperature():
    """API endpoint for real-time temperature data"""
    data = get_temperature_data()
    temp = data.get('temperature', 0.0)
    status, _ = get_status_info(temp)

    return jsonify({
        'temperature': temp,
        'status': status,
        'timestamp': data.get('timestamp'),
        'sensor_id': data.get('sensor_id'),
        'location': data.get('location'),
        'thresholds': {
            'min': ALERT_THRESHOLD_MIN,
            'max': ALERT_THRESHOLD_MAX
        }
    })

@app.route('/api/health')
def health_check():
    """Health check endpoint"""
    return jsonify({
        'status': 'healthy',
        'service': 'Temperature Monitoring Dashboard',
        'timestamp': datetime.now().strftime('%Y-%m-%d %H:%M:%S')
    })

if __name__ == '__main__':
    # Create data file if it doesn't exist
    if not os.path.exists(DATA_FILE):
        initial_data = {
            'temperature': 5.0,
            'status': 'SAFE',
            'timestamp': datetime.now().strftime('%Y-%m-%d %H:%M:%S'),
            'sensor_id': 'TEMP-SENSOR-001',
            'location': 'Warehouse Cold Storage'
        }
        with open(DATA_FILE, 'w') as f:
            json.dump(initial_data, f)

    print("🌡️  Temperature Monitoring Dashboard Starting...")
    print("📊 Dashboard: http://localhost:5000")
    print("🔌 API Endpoint: http://localhost:5000/api/temperature")
    app.run(host='0.0.0.0', port=5000, debug=False)
