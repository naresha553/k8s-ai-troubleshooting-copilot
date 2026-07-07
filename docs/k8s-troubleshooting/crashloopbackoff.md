# CrashLoopBackOff

## Symptom
Pod status shows `CrashLoopBackOff`. The container starts, exits with a non-zero code, and kubelet keeps restarting it with increasing backoff delays.

## Common Root Causes
1. Application crashes on startup (bad config, missing env var, bad command).
2. Liveness probe fails immediately and kubelet kills the container.
3. Entrypoint script exits with error.
4. Missing dependency or file the app expects at startup.

## Diagnosis Commands
```bash
kubectl get pods -n <namespace>
kubectl describe pod <pod-name> -n <namespace>
kubectl logs <pod-name> -n <namespace> --previous
kubectl logs <pod-name> -n <namespace>
```

## What to Look For
- **Events** in `kubectl describe`: `Back-off restarting failed container`
- **Last State / Exit Code** in describe output (exit code 1 = generic error)
- **Logs** from the previous crashed container (`--previous`)

## Remediation Steps
1. Read container logs and fix the startup error (command, config, env).
2. Fix or relax liveness probe `initialDelaySeconds` if app needs more startup time.
3. Verify ConfigMaps/Secrets are mounted and keys exist.
4. Redeploy and confirm: `kubectl get pods -w`

## Example Fix
If the container command exits immediately, change the command to a valid entrypoint or fix the script error, then:
```bash
kubectl apply -f deployment.yaml
kubectl rollout status deployment/<name> -n <namespace>
```
