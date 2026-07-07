# ImagePullBackOff

## Symptom
Pod stays in `ImagePullBackOff` or `ErrImagePull`. Kubernetes cannot pull the container image.

## Common Root Causes
1. Wrong image name or tag (typo, image deleted from registry).
2. Private registry without `imagePullSecrets`.
3. Registry rate limiting or network issues.
4. Image only exists for a different CPU architecture.

## Diagnosis Commands
```bash
kubectl describe pod <pod-name> -n <namespace>
kubectl get events -n <namespace> --sort-by='.lastTimestamp'
```

## What to Look For
- Events: `Failed to pull image`, `manifest unknown`, `pull access denied`
- Check `image:` field in deployment spec

## Remediation Steps
1. Verify image exists: `docker pull <image>` locally or check registry UI.
2. Fix typo in image tag in deployment YAML.
3. For private registries, create docker-registry secret and add `imagePullSecrets` to pod spec.
4. Re-apply deployment after fix.

## Example Fix
```bash
kubectl set image deployment/<name> <container>=nginx:1.25-alpine -n <namespace>
```
