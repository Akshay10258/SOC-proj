@echo off
REM Log Viewer for Logistics Management System
REM SOC Project - System 1

:menu
cls
echo ============================================================
echo SOC PROJECT - LOG VIEWER
echo System 1: Logistics Management System
echo ============================================================
echo.
echo Select log file to view:
echo.
echo 1. Security Events Log (Windows Event Log simulation)
echo 2. IIS Access Log (Web server access)
echo 3. Application Log (System events)
echo 4. View ALL logs
echo 5. Monitor logs in real-time (tail)
echo 6. Search for BRUTE FORCE alerts
echo 7. Count failed logins (Event 4625)
echo 8. Exit
echo.
set /p choice="Enter your choice (1-8): "

if "%choice%"=="1" goto security
if "%choice%"=="2" goto iis
if "%choice%"=="3" goto app
if "%choice%"=="4" goto all
if "%choice%"=="5" goto tail
if "%choice%"=="6" goto brute
if "%choice%"=="7" goto count
if "%choice%"=="8" goto end

echo Invalid choice!
timeout /t 2 >nul
goto menu

:security
cls
echo ============================================================
echo SECURITY EVENTS LOG (Event IDs 4624/4625)
echo ============================================================
echo.
if exist "logs\security_events.log" (
    type logs\security_events.log
) else (
    echo No security events log found. Start the system first.
)
echo.
pause
goto menu

:iis
cls
echo ============================================================
echo IIS ACCESS LOG
echo ============================================================
echo.
if exist "logs\iis_access.log" (
    type logs\iis_access.log
) else (
    echo No IIS access log found. Start the system first.
)
echo.
pause
goto menu

:app
cls
echo ============================================================
echo APPLICATION LOG
echo ============================================================
echo.
if exist "logs\logistics_app.log" (
    type logs\logistics_app.log
) else (
    echo No application log found. Start the system first.
)
echo.
pause
goto menu

:all
cls
echo ============================================================
echo ALL LOGS
echo ============================================================
echo.
echo --- SECURITY EVENTS ---
if exist "logs\security_events.log" (
    type logs\security_events.log
)
echo.
echo --- IIS ACCESS ---
if exist "logs\iis_access.log" (
    type logs\iis_access.log
)
echo.
echo --- APPLICATION ---
if exist "logs\logistics_app.log" (
    type logs\logistics_app.log
)
echo.
pause
goto menu

:tail
cls
echo ============================================================
echo REAL-TIME LOG MONITORING
echo ============================================================
echo.
echo Press Ctrl+C to stop monitoring
echo.
if exist "logs\logistics_app.log" (
    powershell -command "Get-Content logs\logistics_app.log -Wait -Tail 10"
) else (
    echo No logs available yet. Start the system first.
    pause
)
goto menu

:brute
cls
echo ============================================================
echo BRUTE FORCE ATTACK ALERTS
echo ============================================================
echo.
if exist "logs\logistics_app.log" (
    findstr /C:"BRUTE FORCE" logs\logistics_app.log
    if errorlevel 1 (
        echo No brute force attacks detected.
    )
) else (
    echo No logs available yet.
)
echo.
pause
goto menu

:count
cls
echo ============================================================
echo FAILED LOGIN COUNT (Event ID 4625)
echo ============================================================
echo.
if exist "logs\security_events.log" (
    findstr /C:"4625" logs\security_events.log | find /c "4625"
) else (
    echo No security events log found.
)
echo.
pause
goto menu

:end
echo.
echo Exiting log viewer...
exit /b 0
