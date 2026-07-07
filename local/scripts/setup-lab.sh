#!/usr/bin/env bash
# setup-lab.sh — Local lab bootstrap (Linux / macOS / Git Bash)
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/../.." && pwd)"

echo "=== K8s Troubleshooting Copilot — Local Lab Setup ==="

# 1. Docker
echo -e "\n[1/5] Checking Docker..."
docker info >/dev/null 2>&1 || { echo "ERROR: Start Docker first."; exit 1; }

# 2. kind
echo -e "\n[2/5] Checking kind..."
command -v kind >/dev/null || { echo "Install kind: https://kind.sigs.k8s.io/docs/user/quick-start/#installation"; exit 1; }

# 3. Cluster
echo -e "\n[3/5] Creating kind cluster..."
if kind get clusters 2>/dev/null | grep -q k8s-copilot; then
  echo "  Cluster already exists."
else
  kind create cluster --name k8s-copilot --config "$REPO_ROOT/local/kind/cluster-config.yaml"
fi
kubectl get nodes

# 4. OpenSearch
echo -e "\n[4/5] Starting OpenSearch..."
docker compose -f "$REPO_ROOT/local/docker/docker-compose.yml" up -d

echo "  Waiting for OpenSearch..."
for i in $(seq 1 24); do
  if curl -sf http://localhost:9200/_cluster/health 2>/dev/null | grep -qE 'green|yellow'; then
    echo "  OpenSearch healthy."
    break
  fi
  sleep 5
done

# 5. Apps
echo -e "\n[5/5] Deploying sample apps..."
kubectl apply -f "$REPO_ROOT/kubernetes/apps/nginx/"
kubectl apply -f "$REPO_ROOT/kubernetes/apps/crashloop/"

echo -e "\n=== Setup Complete ==="
echo "  kubectl get pods -n demo"
echo "  Dashboards: http://localhost:5601"
