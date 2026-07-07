# Ingress Failure

## Symptom
External traffic returns 404, 502, or connection refused when accessing the app through an Ingress URL.

## Common Root Causes
1. Ingress controller not installed or not running.
2. Ingress `backend` service name/port mismatch.
3. Backend pods not ready (readiness probe failing).
4. Wrong host/path rule in Ingress spec.
5. TLS secret missing or misconfigured.

## Diagnosis Commands
```bash
kubectl get ingress -n <namespace>
kubectl describe ingress <name> -n <namespace>
kubectl get pods -n ingress-nginx    # or your controller namespace
kubectl get svc -n <namespace>
kubectl get endpoints <service-name> -n <namespace>
```

## What to Look For
- Ingress events and address field populated
- Endpoints list has pod IPs (not empty)
- Service port matches container `targetPort`
- Ingress class matches installed controller

## Remediation Steps
1. Install ingress controller if missing (nginx, traefik, etc.).
2. Fix service port in Ingress `backend` to match Service `port`.
3. Fix readiness probes so pods pass and receive traffic.
4. Match Ingress `host` and `path` to how clients call the URL.

## Example Fix
```yaml
# Ingress backend port must match Service spec.ports[].port
spec:
  rules:
    - host: app.local
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: nginx
                port:
                  number: 80
```
