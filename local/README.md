# Local Lab Track

Run the full Kubernetes Troubleshooting Copilot lab **without AWS EKS** — ideal when your sandbox blocks EKS via SCP.

## What Runs Locally

| Component | Technology | Cost |
|-----------|------------|------|
| Kubernetes | [kind](https://kind.sigs.k8s.io/) (in Docker) | $0 |
| Log storage | OpenSearch (Docker Compose) | $0 |
| Sample apps | kubectl manifests | $0 |
| AI copilot | Python (Phase 4) | $0 (+ optional LLM API) |

## Prerequisites

1. **Docker Desktop** — installed and **running** (Linux containers mode)
2. **kubectl** — already on your machine (v1.34.1 ✓)
3. **Helm** — for Fluent Bit ([install](https://helm.sh/docs/intro/install/))
4. **kind** — auto-installed by setup script via winget, or [manual install](https://kind.sigs.k8s.io/docs/user/quick-start/#installation)

## Quick Start

```powershell
# From repo root — start Docker Desktop first!

# One-command setup (kind + OpenSearch + sample apps)
.\local\scripts\setup-lab.ps1
```

### Verify

```powershell
# Cluster healthy
kubectl get nodes

# Sample apps
kubectl get pods -n demo
# nginx should be Running
# crashloop-app should be CrashLoopBackOff (intentional!)

# Practice troubleshooting the crashloop pod
kubectl describe pod -n demo -l app=crashloop-app
kubectl logs -n demo -l app=crashloop-app --previous

# OpenSearch Dashboards
# http://localhost:5601
```

### Deploy Fluent Bit + index docs + copilot (one command)

```powershell
.\local\scripts\setup-phase3.ps1
```

Or deploy Fluent Bit manually (no Helm required):

```powershell
kubectl apply -f kubernetes/logging/fluent-bit/00-namespace.yaml
kubectl apply -f kubernetes/logging/fluent-bit/01-rbac.yaml
kubectl apply -f kubernetes/logging/fluent-bit/02-clusterrole.yaml
kubectl apply -f kubernetes/logging/fluent-bit/03-configmap.yaml
kubectl apply -f kubernetes/logging/fluent-bit/04-daemonset.yaml

# Verify logs arrive in OpenSearch (after ~30 seconds)
curl -s "http://localhost:9200/k8s-logs-*/_search?size=3&pretty"
```

### Teardown (free — nothing left running)

```powershell
.\local\scripts\teardown-lab.ps1
```

## Architecture (Local)

```
┌─────────────────────────────────────────────┐
│  Your Machine (Docker Desktop)              │
│                                             │
│  ┌──────────────┐    ┌───────────────────┐  │
│  │ kind cluster │    │ OpenSearch        │  │
│  │  - nginx ✓   │───►│ localhost:9200   │  │
│  │  - crashloop │    │ Dashboards :5601 │  │
│  │  - fluent-bit│    └───────────────────┘  │
│  └──────────────┘                           │
│                                             │
│  ┌──────────────┐                           │
│  │ Python API   │─── queries OpenSearch     │
│  │ (Phase 4)    │                           │
│  └──────────────┘                           │
└─────────────────────────────────────────────┘
```

## AWS Track (Optional / Future)

The `terraform/` directory remains for accounts where EKS is allowed. Your sandbox blocks `eks:CreateCluster` via SCP — use this local track instead.

## Troubleshooting

| Problem | Fix |
|---------|-----|
| `Docker is not running` | Start Docker Desktop, wait for "Engine running" |
| `kind not found` after winget | Open a new terminal, or add kind to PATH |
| Fluent Bit can't reach OpenSearch | Confirm OpenSearch is up: `docker compose -f local/docker/docker-compose.yml ps` |
| No logs in OpenSearch | Wait 30s; check `kubectl logs -n logging -l app.kubernetes.io/name=fluent-bit` |
| OpenSearch OOM | Increase Docker Desktop memory to 6GB+ in Settings → Resources |

## Next Phases

- **Phase 3**: Index K8s docs + enable vector search in local OpenSearch
- **Phase 4**: Python copilot queries `https://localhost:9200`
- **Phase 5**: Incident labs deploy into the same kind cluster
