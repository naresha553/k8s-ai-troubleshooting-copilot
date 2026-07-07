# Incident Labs (Phase 5)

Hands-on troubleshooting scenarios for interview practice.

## Planned Scenarios

| Lab | Symptom | Key Commands |
|-----|---------|--------------|
| CrashLoopBackOff | Pod restarting | `kubectl logs`, `kubectl describe` |
| ImagePullBackOff | Wrong image tag | `kubectl describe pod` events |
| OOMKilled | Memory limit exceeded | `kubectl describe`, metrics |
| Pending Pod | Insufficient resources | `kubectl describe`, node capacity |
| DNS Failure | Service discovery broken | `nslookup`, CoreDNS logs |
| Ingress Failure | 502/404 from ALB | Ingress events, backend health |

## Status

🔜 Coming in Phase 5

Each lab will include:
- Broken manifest to deploy
- Expected symptoms
- Step-by-step troubleshooting guide
- Fix and verification steps
