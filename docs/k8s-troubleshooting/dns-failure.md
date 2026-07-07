# DNS Failure

## Symptom
Pods cannot resolve service names. `nslookup my-service` fails inside the pod. Apps log errors like `no such host` or connection timeouts to cluster DNS names.

## Common Root Causes
1. CoreDNS pods not running or unhealthy.
2. Wrong `dnsPolicy` on pod spec.
3. Network policies blocking DNS (UDP/TCP port 53).
4. Misconfigured custom DNS in pod spec.
5. Service name/namespace typo in application config.

## Diagnosis Commands
```bash
kubectl get pods -n kube-system -l k8s-app=kube-dns
kubectl logs -n kube-system -l k8s-app=kube-dns
kubectl run -it --rm debug --image=busybox --restart=Never -- nslookup kubernetes.default
kubectl run -it --rm debug --image=busybox --restart=Never -- nslookup <service>.<namespace>.svc.cluster.local
```

## What to Look For
- CoreDNS pods `Running` and ready
- DNS resolution from a debug pod
- Correct FQDN: `<service>.<namespace>.svc.cluster.local`

## Remediation Steps
1. Restart or fix CoreDNS deployment if pods are crashlooping.
2. Remove blocking NetworkPolicies on port 53.
3. Fix service name and port in application config.
4. Use fully qualified service DNS when crossing namespaces.

## Example Fix
```bash
kubectl rollout restart deployment/coredns -n kube-system
```
