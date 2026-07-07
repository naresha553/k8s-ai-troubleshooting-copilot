# Pending Pod

## Symptom
Pod stays in `Pending` state and never schedules to a node.

## Common Root Causes
1. Insufficient CPU/memory on nodes for pod requests.
2. Node selector or affinity rules match no nodes.
3. PersistentVolumeClaim not bound (no storage class / capacity).
4. Taints on nodes without matching tolerations.
5. Resource quotas exceeded in namespace.

## Diagnosis Commands
```bash
kubectl describe pod <pod-name> -n <namespace>
kubectl get nodes
kubectl describe nodes
kubectl get pvc -n <namespace>
kubectl describe resourcequota -n <namespace>
```

## What to Look For
- Events: `0/X nodes are available: insufficient memory`, `didn't match Pod's node affinity`
- PVC status `Pending`
- Pod `resources.requests` vs node allocatable

## Remediation Steps
1. Reduce resource requests or add nodes to the cluster.
2. Fix nodeSelector/affinity to match available nodes.
3. Create/fix StorageClass or PVC for volume claims.
4. Add tolerations for tainted nodes if intentional.

## Example Fix
Scale node group or lower requests:
```yaml
resources:
  requests:
    cpu: 100m
    memory: 128Mi
```
