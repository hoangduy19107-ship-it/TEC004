@echo off
REM Robust Student Academic Portal launcher for Windows
REM - Detects venv (.venv or venv), creates if missing
REM - Installs dependencies with fallback to Flask only
REM - Runs app in restart loop and writes logs to logs\app.log

setlocal enabledelayedexpansion

echo.
echo ========================================
echo  Student Academic Portal - Launcher
echo ========================================
echo.

REM Check Python
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo Error: Python is not installed or not in PATH
    echo Please install Python 3.8 or higher from python.org
    pause
    exit /b 1
)

REM Prefer .venv then venv
if exist ".venv\Scripts\activate.bat" (
    set VENV=.venv
) else if exist "venv\Scripts\activate.bat" (
    set VENV=venv
) else (
    rem create .venv by default
    echo Creating virtual environment .venv...
    python -m venv .venv
    if %errorlevel% neq 0 (
        echo Failed to create virtual environment
        pause
        exit /b 1
    )
    set VENV=.venv
)

echo Using virtual environment: %VENV%
echo Activating virtual environment...
call %VENV%\Scripts\activate.bat

echo Upgrading pip and installing dependencies (this may take a while)...
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
if %errorlevel% neq 0 (
    echo requirements install failed, attempting minimal fallback (Flask)
    python -m pip install Flask
)

REM Ensure logs directory exists
if not exist "logs" mkdir logs

:start
echo [%date% %time%] Starting app... >> logs\app.log
echo Open your browser at: http://localhost:5000
echo Press Ctrl+C in this window to stop the server

python app.py >> logs\app.log 2>&1
set EXITCODE=%ERRORLEVEL%
echo [%date% %time%] app.py exited with code %EXITCODE% >> logs\app.log

if %EXITCODE% neq 0 (
    echo App exited unexpectedly (code %EXITCODE%). Restarting in 5s...
    timeout /t 5 /nobreak >nul
    goto start
)

echo App stopped normally.
pause
