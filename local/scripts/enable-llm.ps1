# enable-llm.ps1 — Configure OpenAI for LLM-enhanced copilot responses
#
# Usage:
#   .\local\scripts\enable-llm.ps1 -ApiKey "sk-your-key"
#   .\local\scripts\enable-llm.ps1                  # creates .env template to edit

param(
    [Parameter(Mandatory = $false)]
    [string]$ApiKey
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$EnvFile = "$RepoRoot\ai-copilot\.env"
$ExampleFile = "$RepoRoot\ai-copilot\.env.example"

Write-Host "=== Enable LLM Responses ===" -ForegroundColor Cyan

if ($ApiKey) {
    @"
OPENAI_API_KEY=$ApiKey
OPENAI_MODEL=gpt-4o-mini
OPENSEARCH_HOST=localhost
OPENSEARCH_PORT=9200
"@ | Set-Content -Path $EnvFile -Encoding UTF8
    Write-Host "  Wrote API key to ai-copilot/.env" -ForegroundColor Green
} elseif (-not (Test-Path $EnvFile)) {
    Copy-Item $ExampleFile $EnvFile
    Write-Host "  Created ai-copilot/.env from template." -ForegroundColor Yellow
    Write-Host "  Edit ai-copilot/.env and set OPENAI_API_KEY=sk-..."
    Write-Host "  Then re-run: .\local\scripts\enable-llm.ps1"
    exit 0
} else {
    Write-Host "  Using existing ai-copilot/.env" -ForegroundColor Green
}

# Validate key is not placeholder
$content = Get-Content $EnvFile -Raw
if ($content -match "sk-your-key-here") {
    Write-Host "  ERROR: Replace sk-your-key-here with your real OpenAI API key in ai-copilot/.env" -ForegroundColor Red
    exit 1
}

# Restart copilot API if running on port 8000
$conn = Get-NetTCPConnection -LocalPort 8000 -ErrorAction SilentlyContinue | Select-Object -First 1
if ($conn) {
    $procId = $conn.OwningProcess
    Write-Host "  Stopping existing API on port 8000 (PID $procId)..." -ForegroundColor Yellow
    Stop-Process -Id $procId -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 2
}

Write-Host "  Starting copilot API with LLM enabled..." -ForegroundColor Yellow
$env:Path = [System.Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [System.Environment]::GetEnvironmentVariable('Path', 'User')

Push-Location "$RepoRoot\ai-copilot"
Start-Process -WindowStyle Hidden -FilePath "python" -ArgumentList "-m", "uvicorn", "app.main:app", "--host", "127.0.0.1", "--port", "8000"
Pop-Location

Start-Sleep -Seconds 4

try {
    $health = Invoke-RestMethod -Uri "http://127.0.0.1:8000/health" -UseBasicParsing
    if ($health.llm_enabled) {
        Write-Host "  LLM enabled with model: $($health.llm_model)" -ForegroundColor Green
    } else {
        Write-Host "  WARNING: API started but llm_enabled=false. Check your .env file." -ForegroundColor Yellow
    }
} catch {
    Write-Host "  API may still be starting. Check: http://127.0.0.1:8000/health" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Test LLM response:"
Write-Host '  Invoke-RestMethod -Uri http://127.0.0.1:8000/api/v1/troubleshoot -Method POST -Body ''{"question":"Why is crashloop-app in CrashLoopBackOff?"}'' -ContentType application/json'
