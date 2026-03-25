# Brute Force Attack Simulator for IIS Logistics System
# Tests authentication and logging

param(
    [string]$Url = "http://localhost:8080/index.php",
    [string]$Username = "admin",
    [string]$WrongPassword = "wrongpassword",
    [int]$Attempts = 10,
    [int]$DelaySeconds = 2
)

Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host "SOC PROJECT - BRUTE FORCE ATTACK SIMULATION (IIS Version)" -ForegroundColor Cyan
Write-Host "======================================================================`n" -ForegroundColor Cyan

Write-Host "Target URL: $Url"
Write-Host "Username: $Username"
Write-Host "Attempts: $Attempts"
Write-Host "Delay: $DelaySeconds seconds`n"

# Test if server is reachable
try {
    $testResponse = Invoke-WebRequest -Uri $Url -Method GET -UseBasicParsing -TimeoutSec 5
    Write-Host "✓ Server is reachable`n" -ForegroundColor Green
} catch {
    Write-Host "✗ ERROR: Cannot reach server at $Url" -ForegroundColor Red
    Write-Host "Please ensure IIS and the logistics site are running" -ForegroundColor Yellow
    exit 1
}

Write-Host "Press ENTER to start the attack simulation... " -ForegroundColor Yellow
Read-Host

Write-Host "`nStarting attack simulation...`n" -ForegroundColor Cyan

$failedCount = 0
$successCount = 0

for ($i = 1; $i -le $Attempts; $i++) {
    $timestamp = Get-Date -Format "HH:mm:ss"
    Write-Host "[$timestamp] Attempt $i/$Attempts... " -NoNewline

    try {
        # Create form data
        $body = @{
            username = $Username
            password = $WrongPassword
        }

        # Send POST request
        $response = Invoke-WebRequest -Uri $Url -Method POST -Body $body -UseBasicParsing -SessionVariable session

        if ($response.StatusCode -eq 200) {
            if ($response.Content -match "Invalid|locked") {
                Write-Host "✗ Failed (Invalid credentials)" -ForegroundColor Red
                $failedCount++
            } else {
                Write-Host "✓ Redirected" -ForegroundColor Yellow
                $successCount++
            }

            # Check for lock message
            if ($response.Content -match "locked") {
                Write-Host "`n⚠️  DETECTED: Account locked message received!" -ForegroundColor Yellow
            }
        }
    }
    catch {
        Write-Host "✗ Error: $($_.Exception.Message)" -ForegroundColor Red
    }

    # Delay between attempts
    if ($i -lt $Attempts) {
        Start-Sleep -Seconds $DelaySeconds
    }
}

Write-Host "`n======================================================================" -ForegroundColor Cyan
Write-Host "ATTACK SIMULATION COMPLETED" -ForegroundColor Cyan
Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host "Total Attempts: $Attempts"
Write-Host "Failed: $failedCount"
Write-Host "Successful: $successCount`n"

Write-Host "Next Steps:" -ForegroundColor Green
Write-Host "1. Check IIS logs: C:\inetpub\logs\LogFiles\W3SVC1\"
Write-Host "2. Check application logs: C:\inetpub\logistics\logs\auth.log"
Write-Host "3. Check security events: C:\inetpub\logistics\logs\security_events.log"
Write-Host "4. Check Windows Event Viewer: Application log, Source: LogisticsSystem"
Write-Host "5. Look for 'BRUTE FORCE DETECTED' message"
Write-Host "6. Verify Event ID 4625 entries (failed logins)`n"

Write-Host "View logs with these commands:" -ForegroundColor Cyan
Write-Host "  # IIS Logs"
Write-Host "  Get-Content 'C:\inetpub\logs\LogFiles\W3SVC1\*.log' -Tail 20"
Write-Host ""
Write-Host "  # Application Logs"
Write-Host "  Get-Content 'C:\inetpub\logistics\logs\auth.log' -Tail 20"
Write-Host ""
Write-Host "  # Windows Event Log"
Write-Host "  Get-EventLog -LogName Application -Source LogisticsSystem -Newest 10"
Write-Host ""

Write-Host "======================================================================`n" -ForegroundColor Cyan
