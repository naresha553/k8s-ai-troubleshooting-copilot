# setup-phase3.ps1 - Deploy Fluent Bit, index docs, start copilot API
# Prerequisites: local lab running (setup-lab.ps1), Python 3.11+

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent

Write-Host "=== Phase 3+4 Setup: Logging, Vector Search, Copilot ===" -ForegroundColor Cyan

# --- 1. Switch to kind context ---
kubectl config use-context kind-k8s-copilot

# --- 2. Deploy Fluent Bit ---
Write-Host ""
Write-Host "[1/4] Deploying Fluent Bit..." -ForegroundColor Yellow
kubectl apply -f "$RepoRoot\kubernetes\logging\fluent-bit\00-namespace.yaml"
kubectl apply -f "$RepoRoot\kubernetes\logging\fluent-bit\01-rbac.yaml"
kubectl apply -f "$RepoRoot\kubernetes\logging\fluent-bit\02-clusterrole.yaml"
kubectl apply -f "$RepoRoot\kubernetes\logging\fluent-bit\03-configmap.yaml"
kubectl apply -f "$RepoRoot\kubernetes\logging\fluent-bit\04-daemonset.yaml"
kubectl rollout status daemonset/fluent-bit -n logging --timeout=120s
kubectl get pods -n logging

# --- 3. Wait for logs in OpenSearch ---
Write-Host ""
Write-Host "[2/4] Waiting for logs in OpenSearch (up to 60s)..." -ForegroundColor Yellow
$logsFound = $false
for ($i = 0; $i -lt 12; $i++) {
    Start-Sleep -Seconds 5
    try {
        $resp = Invoke-WebRequest -Uri "http://localhost:9200/k8s-logs-*/_count" -UseBasicParsing -ErrorAction Stop
        if ($resp.Content -match '"count":\s*[1-9]') { $logsFound = $true; break }
    } catch {}
}
if ($logsFound) {
    Write-Host "  Logs detected in OpenSearch." -ForegroundColor Green
} else {
    Write-Host "  No logs yet - Fluent Bit may need more time. Check: kubectl logs -n logging -l app=fluent-bit" -ForegroundColor Yellow
}

# --- 4. Index troubleshooting docs ---
Write-Host ""
Write-Host "[3/4] Indexing K8s docs with embeddings (first run downloads ~90MB model)..." -ForegroundColor Yellow
# Find Python (py launcher or python on PATH)
$python = $null
foreach ($cmd in @("py -3", "python", "python3")) {
    try {
        $ver = Invoke-Expression "$cmd --version" 2>$null
        if ($LASTEXITCODE -eq 0) { $python = $cmd; break }
    } catch {}
}
if (-not $python) {
    Write-Host "  Python not found. Installing via winget..."
    winget install Python.Python.3.12 --accept-package-agreements --accept-source-agreements
    $env:Path = [System.Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [System.Environment]::GetEnvironmentVariable('Path', 'User')
    $python = "python"
}

Push-Location "$RepoRoot\ai-copilot"
Invoke-Expression "$python -m pip install -q -r requirements.txt"
Invoke-Expression "$python scripts/setup_indices.py"
Invoke-Expression "$python scripts/index_docs.py"
Pop-Location

# --- 5. Done ---
Write-Host ""
Write-Host "[4/4] Setup complete!" -ForegroundColor Green
Write-Host ""
Write-Host "Start the copilot API:"
Write-Host "  cd ai-copilot"
Write-Host "  uvicorn app.main:app --reload --port 8000"
Write-Host ""
Write-Host "Test it:"
Write-Host '  curl -X POST http://localhost:8000/api/v1/troubleshoot -H "Content-Type: application/json" -d "{\"question\":\"Why is crashloop-app in CrashLoopBackOff?\"}"'
Write-Host ""
Write-Host "OpenSearch Dashboards: http://localhost:5601"
