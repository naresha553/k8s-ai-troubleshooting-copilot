# OOMKilled

## Symptom
Pod restarts frequently. `kubectl describe pod` shows `Last State: Terminated, Reason: OOMKilled`.

## Common Root Causes
1. Container memory limit too low for workload.
2. Memory leak in application.
3. Missing memory requests causing noisy neighbor issues on the node.
4. Java/Node apps without heap limits matching container limits.

## Diagnosis Commands
```bash
kubectl describe pod <pod-name> -n <namespace>
kubectl top pod <pod-name> -n <namespace>   # requires metrics-server
kubectl get pod <pod-name> -n <namespace> -o jsonpath='{.spec.containers[*].resources}'
```

## What to Look For
- `Reason: OOMKilled` in container last state
- Memory `limits` vs actual usage
- Node memory pressure events

## Remediation Steps
1. Increase `resources.limits.memory` in deployment.
2. Set appropriate `resources.requests.memory` for scheduling.
3. Fix application memory leaks or tune JVM heap (`-Xmx`).
4. Redeploy and monitor with `kubectl top pod`.

## Example Fix
```yaml
resources:
  requests:
    memory: 256Mi
  limits:
    memory: 512Mi
```
