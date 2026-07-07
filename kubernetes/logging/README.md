# Logging

Fluent Bit collects all pod logs and ships them to OpenSearch.

## Local Track (kind)

```powershell
kubectl apply -f logging/fluent-bit/00-namespace.yaml
kubectl apply -f logging/fluent-bit/01-rbac.yaml
kubectl apply -f logging/fluent-bit/02-clusterrole.yaml
kubectl apply -f logging/fluent-bit/03-configmap.yaml
kubectl apply -f logging/fluent-bit/04-daemonset.yaml
```

Helm values (optional) are in `logging/fluent-bit/helm/`.

### Verify

```powershell
kubectl get pods -n logging
kubectl logs -n logging -l app.kubernetes.io/name=fluent-bit --tail=20

# Query OpenSearch
curl -s "http://localhost:9200/k8s-logs-*/_count?pretty"
```

## AWS EKS Track

Use `values-eks.yaml` when running on EKS with managed OpenSearch (Phase 3 AWS track).

## Index Pattern

Logs land in indices matching `k8s-logs-*` with Kubernetes metadata:
- `kubernetes.namespace_name`
- `kubernetes.pod_name`
- `kubernetes.container_name`
