# PowerShell launcher for Student Academic Portal
# - Creates/uses .venv
# - Installs dependencies with fallback
# - Starts the app and opens the browser automatically

$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Definition
Set-Location $projectRoot

Write-Host "Student Academic Portal - PowerShell Launcher"

function Test-AppRunning {
    try {
        $response = Invoke-WebRequest -Uri "http://127.0.0.1:5000" -UseBasicParsing -TimeoutSec 2
        return $response.StatusCode -eq 200
    } catch {
        return $false
    }
}

# Check python
try {
    python --version > $null 2>&1
} catch {
    Write-Error "Python is not installed or not in PATH. Install Python 3.8+."
    exit 1
}

if (Test-AppRunning) {
    Write-Host "Portal is already running at http://127.0.0.1:5000"
    Start-Process "http://127.0.0.1:5000"
    exit 0
}

# Choose venv
if (Test-Path ".venv\Scripts\Activate.ps1") {
    $venv = ".venv"
} elseif (Test-Path "venv\Scripts\Activate.ps1") {
    $venv = "venv"
} else {
    Write-Host "Creating virtual environment .venv..."
    python -m venv .venv
    if ($LASTEXITCODE -ne 0) { Write-Error "Failed to create venv"; exit 1 }
    $venv = ".venv"
}

Write-Host "Using virtual environment: $venv"
. "$venv\Scripts\Activate.ps1"

Write-Host "Upgrading pip and installing requirements..."
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
if ($LASTEXITCODE -ne 0) {
    Write-Warning "requirements failed, installing Flask only as fallback"
    python -m pip install Flask
}

if (-not (Test-Path logs)) { New-Item -ItemType Directory -Path logs | Out-Null }

$t = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
Add-Content logs\app.log "[$t] Starting app"
Write-Host "Starting app (logs\app.log)..."
Start-Process -FilePath "cmd.exe" -ArgumentList "/k", "python app.py" -WorkingDirectory $projectRoot
Start-Sleep -Seconds 3
Start-Process "http://127.0.0.1:5000"
Write-Host "Browser opened. If the page is still loading, wait a few seconds."
