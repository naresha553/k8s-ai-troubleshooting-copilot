# Kubernetes Manifests

YAML manifests and Helm values for workloads, logging, and incident labs.

## Deploy (Local kind Cluster)

```powershell
# After running local/scripts/setup-lab.ps1, or manually:

kubectl apply -f apps/nginx/        # healthy baseline
kubectl apply -f apps/crashloop/      # intentional CrashLoopBackOff

# Fluent Bit → local OpenSearch
helm repo add fluent https://fluent.github.io/helm-charts
helm upgrade --install fluent-bit fluent/fluent-bit `
  -n logging --create-namespace `
  -f logging/fluent-bit/values-local.yaml
```

## Directory Structure

```
kubernetes/
├── apps/
│   ├── nginx/           # Healthy Deployment + Service
│   └── crashloop/       # CrashLoopBackOff practice app
├── logging/
│   └── fluent-bit/
│       ├── values-local.yaml   # kind + Docker OpenSearch (use this)
│       └── values-eks.yaml     # AWS EKS track (future)
├── monitoring/          # Optional metrics (Phase 2+)
└── incidents/           # Phase 5 broken workloads
```

## Verify Phase 2

```powershell
kubectl get pods -n demo
kubectl describe pod -n demo -l app=crashloop-app
kubectl logs -n demo -l app=crashloop-app --previous

# After Fluent Bit is installed:
curl -s "http://localhost:9200/k8s-logs-*/_search?size=1&pretty"
```

## Expected Pod States

| Pod | Status | Why |
|-----|--------|-----|
| `nginx-*` | Running | Healthy app with working probes |
| `crashloop-app-*` | CrashLoopBackOff | Container exits with code 1 on purpose |

## Next

- Phase 3: Index K8s docs into OpenSearch with embeddings
- Phase 5: `incidents/` labs build on the same cluster
