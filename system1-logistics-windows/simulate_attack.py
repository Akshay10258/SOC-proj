"""
Brute Force Attack Simulator
Tests the Logistics Management System's ability to detect and log multiple failed login attempts
"""

import requests
import time
from datetime import datetime

# Configuration
TARGET_URL = "http://localhost:5000/login"
USERNAME = "admin"
WRONG_PASSWORD = "wrongpassword"
ATTEMPTS = 10
DELAY = 1  # seconds between attempts

def simulate_brute_force():
    """Simulate a brute force attack with multiple failed login attempts"""
    print("="*70)
    print("SOC PROJECT - BRUTE FORCE ATTACK SIMULATION")
    print("="*70)
    print(f"\nTarget URL: {TARGET_URL}")
    print(f"Username: {USERNAME}")
    print(f"Attempts: {ATTEMPTS}")
    print(f"Delay: {DELAY} seconds\n")
    print("Starting attack simulation...\n")

    session = requests.Session()
    failed_attempts = 0
    successful_attempts = 0

    for i in range(1, ATTEMPTS + 1):
        try:
            print(f"[{datetime.now().strftime('%H:%M:%S')}] Attempt {i}/{ATTEMPTS}...", end=" ")

            # Send login request
            response = session.post(
                TARGET_URL,
                data={
                    'username': USERNAME,
                    'password': WRONG_PASSWORD
                },
                allow_redirects=False
            )

            if response.status_code == 302:  # Redirect (possibly successful)
                print("✓ Response received (redirected)")
                successful_attempts += 1
            else:
                print(f"✗ Failed (Status: {response.status_code})")
                failed_attempts += 1

            # Check if account locked message in response
            if "locked" in response.text.lower():
                print("\n⚠️  DETECTED: Account locked message received!")

            time.sleep(DELAY)

        except requests.exceptions.ConnectionError:
            print("✗ Connection failed - Is the server running?")
            break
        except Exception as e:
            print(f"✗ Error: {e}")

    print("\n" + "="*70)
    print("ATTACK SIMULATION COMPLETED")
    print("="*70)
    print(f"Total Attempts: {ATTEMPTS}")
    print(f"Failed: {failed_attempts}")
    print(f"Successful: {successful_attempts}")
    print("\nNext Steps:")
    print("1. Check logs in: logs/security_events.log")
    print("2. Check logs in: logs/logistics_app.log")
    print("3. Look for 'BRUTE FORCE DETECTED' message")
    print("4. Verify Event ID 4625 entries")
    print("="*70)

if __name__ == "__main__":
    print("\n⚠️  WARNING: This script simulates a brute force attack")
    print("Only use this against your own test system!\n")

    try:
        response = requests.get("http://localhost:5000/login", timeout=5)
        print("✓ Server is reachable\n")
    except:
        print("✗ ERROR: Cannot reach server at http://localhost:5000")
        print("Please start the logistics system first: python app.py")
        exit(1)

    input("Press ENTER to start the attack simulation... ")
    print()

    simulate_brute_force()
