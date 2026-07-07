# Apps

Sample Kubernetes workloads for the troubleshooting lab.

## nginx (healthy baseline)

| File | Purpose |
|------|---------|
| `namespace.yaml` | Creates `demo` namespace (file: `00-namespace.yaml`) |
| `deployment.yaml` | nginx with liveness/readiness probes |
| `service.yaml` | ClusterIP service on port 80 |

```powershell
kubectl apply -f nginx/
kubectl get pods -n demo -l app=nginx
```

## crashloop (intentional failure)

| File | Purpose |
|------|---------|
| `deployment.yaml` | busybox container that exits with code 1 |

```powershell
kubectl apply -f crashloop/
kubectl get pods -n demo -l app=crashloop-app
kubectl describe pod -n demo -l app=crashloop-app
kubectl logs -n demo -l app=crashloop-app --previous
```

Expected log line:
```
ERROR: misconfigured startup command — exiting with code 1
```

## Troubleshooting Exercise

1. `kubectl get pods -n demo` — observe CrashLoopBackOff
2. `kubectl describe pod` — check Events and container state
3. `kubectl logs --previous` — read the error message
4. Fix: edit `command` in deployment.yaml to `exit 0` or a valid command
5. `kubectl apply -f crashloop/deployment.yaml` — verify pod becomes Running
