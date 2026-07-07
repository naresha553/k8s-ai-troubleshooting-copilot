# Troubleshooting Guide

Common issues when deploying and using this lab.

## Local Lab Issues

| Problem | Fix |
|---------|-----|
| Docker not running | Start Docker Desktop |
| kind not found | Re-open terminal after winget install, or install manually |
| CrashLoopBackOff on crashloop-app | **Expected** — it's intentional for practice |
| Fluent Bit can't reach OpenSearch | `docker compose -f local/docker/docker-compose.yml ps` |
| OpenSearch won't start | Give Docker Desktop 6GB+ RAM in Settings → Resources |

## Terraform / EKS Issues

### Error: `eks:CreateCluster` denied by SCP

**Cause**: Your AWS sandbox organization blocks EKS via Service Control Policy.

**Fix**: Use the **local lab track** instead — see [local/README.md](../local/README.md). No AWS charges.

## Terraform Issues

**Cause**: IAM user/role lacks EKS permissions.

**Fix**: Ensure your sandbox role has `AmazonEKSClusterPolicy`, `AmazonEKSServicePolicy`, and EC2/VPC permissions. Contact your sandbox admin if needed.

### Error: `InsufficientFreeAddressesInSubnet`

**Cause**: Subnet CIDR is too small for the number of resources.

**Fix**: Default `/24` subnets should be sufficient. If you changed CIDRs, ensure each subnet has at least `/24` (256 addresses).

### NAT Gateway creation fails

**Cause**: No Elastic IP quota, or region capacity issue.

**Fix**:

```bash
aws ec2 describe-account-attributes --attribute-names vpc-max-elastic-ips
```

Request a quota increase if needed, or try a different AZ for the NAT subnet.

### `terraform destroy` fails on EKS

**Cause**: Kubernetes resources (LoadBalancers, ENIs) still exist.

**Fix**: Delete any K8s services of type `LoadBalancer` first:

```bash
kubectl delete svc --all-namespaces --field-selector spec.type=LoadBalancer
terraform destroy
```

## kubectl / EKS Issues

### `Unable to connect to the server`

**Cause**: kubeconfig not updated or wrong cluster name/region.

**Fix**:

```bash
aws eks update-kubeconfig --region <region> --name <cluster-name>
aws sts get-caller-identity  # verify credentials
```

### Nodes not joining cluster

**Cause**: Security group misconfiguration or insufficient node IAM permissions.

**Fix**:

```bash
kubectl get nodes
aws eks describe-nodegroup --cluster-name <name> --nodegroup-name <ng-name>
```

Check node group status in AWS Console → EKS → Compute.

### `nodes showing NotReady`

**Cause**: Node still initializing (normal for first 2–5 minutes).

**Fix**: Wait and retry. If persistent, check node group events in AWS Console.

## Cost Surprises

### Unexpected charges after "destroying"

**Cause**: Resources created outside Terraform (e.g., EBS volumes, Elastic IPs).

**Fix**:

```bash
# Check for orphaned EIPs
aws ec2 describe-addresses --query 'Addresses[?AssociationId==null]'

# Check for unattached EBS volumes
aws ec2 describe-volumes --filters Name=status,Values=available
```

Release/delete orphaned resources manually.

## Phase 2+ Issues (Preview)

| Symptom | Likely Cause | First Check |
|---------|--------------|-------------|
| No logs in OpenSearch | Fluent Bit misconfigured | `kubectl logs -n logging -l app=fluent-bit` |
| Copilot returns empty results | Index not populated | Check OpenSearch index count |
| LLM timeout | API key or network issue | Test embedding endpoint separately |

## Getting Help

1. Check Terraform output: `terraform output`
2. Check AWS CloudTrail for API errors
3. Review EKS cluster health in AWS Console
