# teardown-lab.ps1 — Remove local lab resources (no AWS charges)
#
# Usage:
#   .\local\scripts\teardown-lab.ps1

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent

Write-Host "=== Tearing down local lab ===" -ForegroundColor Cyan

# Remove K8s workloads
Write-Host "`nRemoving Kubernetes workloads..."
kubectl delete -f "$RepoRoot\kubernetes\apps\crashloop\" --ignore-not-found 2>$null
kubectl delete -f "$RepoRoot\kubernetes\apps\nginx\" --ignore-not-found 2>$null
helm uninstall fluent-bit -n logging 2>$null
kubectl delete namespace logging --ignore-not-found 2>$null
kubectl delete namespace demo --ignore-not-found 2>$null

# Stop OpenSearch
Write-Host "Stopping OpenSearch..."
Push-Location "$RepoRoot\local\docker"
docker compose down -v
Pop-Location

# Delete kind cluster
Write-Host "Deleting kind cluster..."
kind delete cluster --name k8s-copilot 2>$null

Write-Host "`nLocal lab torn down. No AWS resources remain." -ForegroundColor Green
