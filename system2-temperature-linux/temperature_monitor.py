#!/usr/bin/env python3
"""
Temperature Monitoring Service
Pharmaceutical Supply Chain SOC Project
Simulates IoT temperature sensor readings and logs to syslog
"""

import json
import time
import random
import syslog
import os
import signal
import sys
from datetime import datetime

# Configuration
DATA_FILE = '/tmp/temperature_data.json'
SENSOR_ID = 'TEMP-SENSOR-001'
LOCATION = 'Warehouse Cold Storage'
MONITORING_INTERVAL = 5  # seconds
TEMP_MIN = 2.0  # Safe minimum temperature
TEMP_MAX = 8.0  # Safe maximum temperature

# Temperature simulation parameters
BASE_TEMP = 5.0  # Normal operating temperature
TEMP_VARIATION = 0.5  # Normal variation range

class TemperatureMonitor:
    def __init__(self):
        self.running = True
        self.current_temp = BASE_TEMP
        self.consecutive_alerts = 0

        # Set up signal handlers for graceful shutdown
        signal.signal(signal.SIGTERM, self.signal_handler)
        signal.signal(signal.SIGINT, self.signal_handler)

        # Initialize syslog
        syslog.openlog(ident="temp_monitor", logoption=syslog.LOG_PID, facility=syslog.LOG_DAEMON)

    def signal_handler(self, signum, frame):
        """Handle shutdown signals gracefully"""
        self.log_event("SERVICE_STOPPED", f"Temperature monitoring service stopped by signal {signum}", syslog.LOG_WARNING)
        self.running = False
        sys.exit(0)

    def log_event(self, event_type, message, priority=syslog.LOG_INFO):
        """Log event to syslog and print to console"""
        log_message = f"[{event_type}] {message}"
        syslog.syslog(priority, log_message)
        timestamp = datetime.now().strftime('%Y-%m-%d %H:%M:%S')
        print(f"{timestamp} - {log_message}")

    def read_temperature(self):
        """Simulate reading temperature from IoT sensor"""
        # Simulate realistic temperature variations
        variation = random.uniform(-TEMP_VARIATION, TEMP_VARIATION)
        self.current_temp = BASE_TEMP + variation

        # Occasionally simulate temperature excursions (for testing)
        if random.random() < 0.02:  # 2% chance of anomaly
            if random.choice([True, False]):
                self.current_temp = random.uniform(TEMP_MIN - 2, TEMP_MIN - 0.5)  # Too cold
            else:
                self.current_temp = random.uniform(TEMP_MAX + 0.5, TEMP_MAX + 2)  # Too hot

        return round(self.current_temp, 2)

    def check_temperature_status(self, temp):
        """Check if temperature is within safe range"""
        if temp < TEMP_MIN:
            status = 'CRITICAL_LOW'
            self.consecutive_alerts += 1
            self.log_event(
                "TEMP_ALERT",
                f"CRITICAL: Temperature too low! {temp}°C < {TEMP_MIN}°C | Sensor: {SENSOR_ID} | Location: {LOCATION}",
                syslog.LOG_CRIT
            )
            return status
        elif temp > TEMP_MAX:
            status = 'CRITICAL_HIGH'
            self.consecutive_alerts += 1
            self.log_event(
                "TEMP_ALERT",
                f"CRITICAL: Temperature too high! {temp}°C > {TEMP_MAX}°C | Sensor: {SENSOR_ID} | Location: {LOCATION}",
                syslog.LOG_CRIT
            )
            return status
        else:
            if self.consecutive_alerts > 0:
                self.log_event(
                    "TEMP_NORMAL",
                    f"Temperature returned to normal: {temp}°C | Sensor: {SENSOR_ID}",
                    syslog.LOG_NOTICE
                )
            self.consecutive_alerts = 0
            return 'SAFE'

    def save_temperature_data(self, temp, status):
        """Save current temperature data to file for web dashboard"""
        data = {
            'temperature': temp,
            'status': status,
            'timestamp': datetime.now().strftime('%Y-%m-%d %H:%M:%S'),
            'sensor_id': SENSOR_ID,
            'location': LOCATION
        }

        try:
            with open(DATA_FILE, 'w') as f:
                json.dump(data, f, indent=2)
        except Exception as e:
            self.log_event("FILE_ERROR", f"Failed to save temperature data: {e}", syslog.LOG_ERR)

    def run(self):
        """Main monitoring loop"""
        self.log_event("SERVICE_STARTED", f"Temperature monitoring service started | Sensor: {SENSOR_ID} | Location: {LOCATION}", syslog.LOG_NOTICE)
        self.log_event("CONFIG", f"Monitoring interval: {MONITORING_INTERVAL}s | Safe range: {TEMP_MIN}-{TEMP_MAX}°C", syslog.LOG_INFO)

        while self.running:
            try:
                # Read temperature from sensor
                temp = self.read_temperature()

                # Check temperature status
                status = self.check_temperature_status(temp)

                # Save data for dashboard
                self.save_temperature_data(temp, status)

                # Log normal reading
                if status == 'SAFE':
                    self.log_event(
                        "TEMP_READING",
                        f"Temperature: {temp}°C [SAFE] | Sensor: {SENSOR_ID} | Location: {LOCATION}",
                        syslog.LOG_INFO
                    )

                # Wait for next reading
                time.sleep(MONITORING_INTERVAL)

            except Exception as e:
                self.log_event("ERROR", f"Error in monitoring loop: {e}", syslog.LOG_ERR)
                time.sleep(MONITORING_INTERVAL)

        syslog.closelog()

def main():
    """Entry point for the monitoring service"""
    print("=" * 70)
    print("🌡️  PHARMACEUTICAL TEMPERATURE MONITORING SERVICE")
    print("=" * 70)
    print(f"Sensor ID: {SENSOR_ID}")
    print(f"Location: {LOCATION}")
    print(f"Safe Temperature Range: {TEMP_MIN}°C to {TEMP_MAX}°C")
    print(f"Monitoring Interval: {MONITORING_INTERVAL} seconds")
    print(f"Data File: {DATA_FILE}")
    print("=" * 70)
    print("Press Ctrl+C to stop the service\n")

    monitor = TemperatureMonitor()
    monitor.run()

if __name__ == '__main__':
    main()
