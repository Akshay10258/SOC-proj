@echo off
REM Startup script for Logistics Management System
REM SOC Project - System 1

echo ============================================================
echo SOC PROJECT - LOGISTICS MANAGEMENT SYSTEM
echo System 1 (Windows) - Startup Script
echo ============================================================
echo.

REM Check if Python is installed
python --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Python is not installed or not in PATH
    echo Please install Python 3.8 or higher
    pause
    exit /b 1
)

echo [OK] Python found
echo.

REM Check if virtual environment exists
if not exist "venv" (
    echo Creating virtual environment...
    python -m venv venv
    echo [OK] Virtual environment created
    echo.
)

REM Activate virtual environment
echo Activating virtual environment...
call venv\Scripts\activate.bat

REM Install dependencies
echo Installing dependencies...
pip install -r requirements.txt --quiet
if errorlevel 1 (
    echo ERROR: Failed to install dependencies
    pause
    exit /b 1
)
echo [OK] Dependencies installed
echo.

REM Create logs directory
if not exist "logs" (
    mkdir logs
    echo [OK] Logs directory created
)

echo ============================================================
echo Starting Logistics Management System...
echo ============================================================
echo.
echo Access the system at: http://localhost:5000
echo Press Ctrl+C to stop the server
echo.

REM Start the application
python app.py

pause
