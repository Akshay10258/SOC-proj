# Register Event Source for Logistics System
# Run as Administrator

$sourceName = "LogisticsSystem"
$logName = "Application"

# Check if event source exists
if ([System.Diagnostics.EventLog]::SourceExists($sourceName)) {
    Write-Host "Event source '$sourceName' already exists." -ForegroundColor Yellow
} else {
    try {
        # Create new event source
        New-EventLog -LogName $logName -Source $sourceName
        Write-Host "Event source '$sourceName' created successfully!" -ForegroundColor Green

        # Test the event source
        Write-EventLog -LogName $logName -Source $sourceName -EventId 1000 -EntryType Information -Message "Logistics System event source registered successfully"

        Write-Host "Test event written to $logName log" -ForegroundColor Green
    } catch {
        Write-Host "Error creating event source: $_" -ForegroundColor Red
        Write-Host "Make sure you are running PowerShell as Administrator" -ForegroundColor Yellow
    }
}

# Display instructions
Write-Host "`nEvent Source Configuration Complete!" -ForegroundColor Cyan
Write-Host "==========================================`n" -ForegroundColor Cyan
Write-Host "The PHP application can now write to Windows Event Log"
Write-Host "Check events in Event Viewer:"
Write-Host "  - Open Event Viewer (eventvwr.msc)"
Write-Host "  - Navigate to: Windows Logs -> Application"
Write-Host "  - Filter by Source: LogisticsSystem`n"

# Show recent logistics events
Write-Host "Recent Logistics System events:" -ForegroundColor Cyan
Get-EventLog -LogName Application -Source $sourceName -Newest 5 -ErrorAction SilentlyContinue | Format-Table TimeGenerated, EventID, Message -AutoSize
