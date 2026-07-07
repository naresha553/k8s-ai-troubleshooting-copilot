# Dev Environment — Phase 1 Terraform

Deploys VPC + EKS for the Kubernetes Troubleshooting Copilot lab.

## What Gets Created

| Resource | Count | Est. Monthly Cost |
|----------|-------|-------------------|
| VPC + subnets + IGW | 1 set | Free |
| NAT Gateway + EIP | 1 | ~$32 |
| EKS control plane | 1 | ~$73 |
| t3.small node | 1 | ~$15 |
| **Total** | | **~$120/month** |

> Run `terraform destroy` when not labbing to stop charges.

## Prerequisites

```bash
aws sts get-caller-identity   # Verify AWS credentials
terraform version             # >= 1.5.0
```

## Deploy

```bash
cd terraform/environments/dev

# 1. Configure variables
cp terraform.tfvars.example terraform.tfvars

# 2. Initialize providers
terraform init

# 3. Preview changes
terraform plan

# 4. Apply (takes ~15-20 minutes)
terraform apply
```

## Verify

```bash
# Configure kubectl (command also in terraform output)
terraform output -raw configure_kubectl | bash

# Or manually:
aws eks update-kubeconfig --region us-east-1 --name k8s-copilot-dev

# Check cluster health
kubectl get nodes
kubectl get pods -A
```

Expected output:

```
NAME                          STATUS   ROLES    AGE   VERSION
ip-10-0-xx-xx.ec2.internal    Ready    <none>   5m    v1.29.x
```

## Outputs

```bash
terraform output                    # All outputs
terraform output cluster_name       # EKS cluster name
terraform output configure_kubectl  # kubectl setup command
```

## Destroy

```bash
terraform destroy
```

If destroy fails due to leftover K8s resources, delete LoadBalancer services first:

```bash
kubectl delete svc --all-namespaces --field-selector spec.type=LoadBalancer
terraform destroy
```

## Customization

Edit `terraform.tfvars`:

| Variable | Default | Notes |
|----------|---------|-------|
| `aws_region` | us-east-1 | Pick nearest region |
| `node_instance_types` | t3.small | Bump to t3.medium if pods OOM |
| `node_desired_size` | 1 | Increase for more workloads |
| `node_capacity_type` | ON_DEMAND | SPOT saves ~70% |
| `enable_control_plane_logs` | false | Enable for audit debugging |

## Next Phase

After cluster is healthy, proceed to Phase 2: `../../kubernetes/README.md`
