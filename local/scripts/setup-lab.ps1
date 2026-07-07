# setup-lab.ps1 - One-command local lab bootstrap (Windows)
# Creates a kind cluster and starts local OpenSearch.
#
# Prerequisites:
#   1. Docker Desktop running (Linux containers mode)
#   2. kubectl installed
#
# Usage:
#   .\local\scripts\setup-lab.ps1

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent

Write-Host "=== K8s Troubleshooting Copilot - Local Lab Setup ===" -ForegroundColor Cyan

# --- 1. Check Docker is running ---
Write-Host ""
Write-Host "[1/5] Checking Docker..." -ForegroundColor Yellow
$dockerOk = $false
try {
    docker info 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) { $dockerOk = $true }
} catch {}

if (-not $dockerOk) {
    Write-Host "  ERROR: Docker is not running." -ForegroundColor Red
    Write-Host "  Start Docker Desktop, wait until Engine running, then re-run this script."
    exit 1
}
Write-Host "  Docker is running." -ForegroundColor Green

# --- 2. Install kind if missing ---
Write-Host ""
Write-Host "[2/5] Checking kind..." -ForegroundColor Yellow
$kindCmd = Get-Command kind -ErrorAction SilentlyContinue
if (-not $kindCmd) {
    Write-Host "  kind not found. Installing via winget..."
    winget install Kubernetes.kind --accept-package-agreements --accept-source-agreements
    $env:Path = [System.Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [System.Environment]::GetEnvironmentVariable('Path', 'User')
    $kindCmd = Get-Command kind -ErrorAction SilentlyContinue
    if (-not $kindCmd) {
        Write-Host "  ERROR: kind install failed."
        Write-Host "  Install manually: https://kind.sigs.k8s.io/docs/user/quick-start/#installation"
        exit 1
    }
}
Write-Host ("  kind " + (kind version)) -ForegroundColor Green

# --- 3. Create kind cluster ---
Write-Host ""
Write-Host "[3/5] Creating kind cluster k8s-copilot..." -ForegroundColor Yellow
$clusters = kind get clusters 2>$null
if ($clusters -match "k8s-copilot") {
    Write-Host "  Cluster already exists - skipping create." -ForegroundColor Green
} else {
    kind create cluster --name k8s-copilot --config "$RepoRoot\local\kind\cluster-config.yaml"
    if ($LASTEXITCODE -ne 0) {
        Write-Host "  ERROR: kind cluster creation failed." -ForegroundColor Red
        exit 1
    }
}
kubectl config use-context kind-k8s-copilot
kubectl get nodes
kubectl wait --for=condition=Ready nodes --all --timeout=120s

# --- 4. Start OpenSearch ---
Write-Host ""
Write-Host "[4/5] Starting local OpenSearch (docker compose)..." -ForegroundColor Yellow
Push-Location "$RepoRoot\local\docker"
docker compose up -d
Pop-Location

Write-Host "  Waiting for OpenSearch to be healthy (up to 2 min)..."
$healthy = $false
for ($i = 0; $i -lt 24; $i++) {
    Start-Sleep -Seconds 5
    try {
        $resp = Invoke-WebRequest -Uri "http://localhost:9200/_cluster/health" -UseBasicParsing -ErrorAction Stop
        if ($resp.Content -match "green|yellow") {
            $healthy = $true
            break
        }
    } catch {}
}
if ($healthy) {
    Write-Host "  OpenSearch is healthy at http://localhost:9200" -ForegroundColor Green
} else {
    Write-Host "  WARNING: OpenSearch may still be starting." -ForegroundColor Yellow
    Write-Host "  Check: docker compose -f local/docker/docker-compose.yml logs"
}

# --- 5. Deploy sample apps (Phase 2) ---
Write-Host ""
Write-Host "[5/5] Deploying sample Kubernetes workloads..." -ForegroundColor Yellow
kubectl apply -f "$RepoRoot\kubernetes\apps\nginx\"
kubectl apply -f "$RepoRoot\kubernetes\apps\crashloop\"

Write-Host ""
Write-Host "=== Setup Complete ===" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next steps:"
Write-Host "  kubectl get pods -n demo"
Write-Host "  kubectl describe pod -n demo -l app=crashloop-app"
Write-Host ""
Write-Host "OpenSearch Dashboards: http://localhost:5601"
Write-Host ""
Write-Host "Deploy Fluent Bit:"
Write-Host "  helm repo add fluent https://fluent.github.io/helm-charts"
Write-Host "  helm upgrade --install fluent-bit fluent/fluent-bit -n logging --create-namespace -f kubernetes/logging/fluent-bit/values-local.yaml"
Write-Host ""
Write-Host "Teardown: .\local\scripts\teardown-lab.ps1"
